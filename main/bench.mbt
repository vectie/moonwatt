///|
#derive(Eq, ToJson, FromJson)
priv struct WaveFile {
  sha256 : String
  name : String
  columns : Array[String]
  generated : Bool
  count : Int32
}

///|
/// A record belongs to a particular positive AND negative probe. Neither
/// the carrier graph nor its measured node ledger is modified by a fit.
#derive(Eq)
priv struct Bench {
  enabled : Bool
  open : Bool
  pair : String
  file : WaveFile?
  settings : Map[String, String]
  window : @power.WaveWindow?
  replay : @power.Replay?
  driven : Bool
  prior_fit : Json?
  undo : Map[String, String]?
  error : String
}

///|
fn Bench::new(s : PowerStudy) -> Bench {
  {
    enabled: ps(s.rail, "family") == "" &&
    ps(s.site, "a") != "" &&
    !power_excluded(s.site),
    open: false,
    pair: power_site_id(s.site),
    file: None,
    settings: Map([]),
    window: None,
    replay: None,
    driven: false,
    prior_fit: None,
    undo: None,
    error: "",
  }
}

///|
fn Bench::same_probe(self : Bench, b : Bench) -> Bool {
  (self.file is None && self.prior_fit is None) || self.pair == b.pair
}

///|
fn Bench::for_probe(self : Bench, s : PowerStudy) -> Bench {
  let fresh = Bench::new(s)
  if self.pair == fresh.pair {
    self
  } else {
    fresh
  }
}

///|
fn Bench::new_run(self : Bench) -> Bench {
  { ..self, window: None, replay: None, driven: false, undo: None, error: "", }
}

///|
fn Bench::edited(self : Bench, id : String) -> Bench {
  if self.driven {
    return self
  }
  if id == "start" {
    return self.new_run()
  }
  { ..self, replay: None, undo: None, error: "", }
}

///|
fn Bench::get(self : Bench, k : String) -> String {
  self.settings.get(k).unwrap_or("")
}

///|
fn Bench::source(self : Bench, file : WaveFile) -> Bench {
  let mut time = 0
  let mut voltage = 1
  let mut current = -1
  for i, c in file.columns {
    let name = c.to_lower()
    if name.has_prefix("time") ||
      name == "simulation_us" ||
      name.has_prefix("x (") {
      time = i
    }
    if name.has_prefix("ch1") ||
      name.has_prefix("volt") ||
      name.has_prefix("rail") {
      voltage = i
    }
    if name.has_prefix("current") || name.has_prefix("load (a") {
      current = i
    }
  }
  let t = file.columns[time].to_lower()
  let v = file.columns[voltage].to_lower()
  let scale = if t.contains("ns") {
    "0.001"
  } else if t.contains("us") || t.contains("µs") || t.contains("μs") {
    "1"
  } else if t.contains("ms") {
    "1000"
  } else {
    "1000000"
  }
  let demo = file.generated &&
    file.name == "elf-5v-synthetic.csv" &&
    file.columns.length() == 3
  let settings : Map[String, String] = {
    "time": time.to_string(),
    "voltage": voltage.to_string(),
    "current": if demo {
      "2"
    } else {
      current.to_string()
    },
    "time-scale": scale,
    "v-scale": if v.contains("mv") {
      "0.001"
    } else {
      "1"
    },
    "gain": if demo {
      "0.5"
    } else if current >= 0 && file.columns[current].to_lower().contains("ma") {
      "1000"
    } else {
      "1"
    },
    "trigger": if t == "simulation_us" {
      "40"
    } else {
      "0"
    },
    "origin": if file.generated {
      "synthetic"
    } else {
      "unverified"
    },
    "conditions": "",
  }
  { ..self.new_run(), file: Some(file), settings, open: true, }
}

///|
fn Bench::mapping(self : Bench) -> @power.WaveMap raise {
  fn number(key : String) -> Double raise {
    let n = @string.parse_double(self.get(key).trim()) catch {
      _ => raise @power.Invalid("Enter numeric units, gain and trigger time.")
    }
    guard n.is_finite() else {
      raise @power.Invalid("Check the scale and trigger.")
    }
    n
  }
  let current = @string.parse_int(self.get("current"))
  let gain = if current < 0 { 1.0 } else { number("gain") }
  guard gain > 0 else {
    raise @power.Invalid("Current scale must be positive.")
  }
  {
    time: @string.parse_int(self.get("time")),
    voltage: @string.parse_int(self.get("voltage")),
    current,
    us_per_unit: number("time-scale"),
    volts_per_unit: number("v-scale"),
    amps_per_unit: 1.0 / gain,
    trigger_us: number("trigger"),
  }
}

///|
fn ScopeDesk::observed(
  self : ScopeDesk,
  name : String,
) -> (Int32, Array[Double])? {
  guard self.bench.window is Some(w) && !w.voltage.is_empty() else {
    return None
  }
  if (self.mode == "rail" && name == "Rail") ||
    (self.mode == "elf" && name == self.rail) {
    Some((w.offset, w.voltage))
  } else if self.mode == "rail" && name == "Load" && !w.current.is_empty() {
    Some((w.offset, w.current))
  } else {
    None
  }
}

///|
fn ScopeDesk::voltage_channel(self : ScopeDesk) -> String {
  if self.mode == "rail" {
    "Rail"
  } else {
    self.rail
  }
}

///|
fn PcbInspector::receive_wave(m : PcbInspector, packet : Json) -> PcbInspector {
  let ready = { ..m, busy: false, }
  guard m.desk.power.scope is Some(lab) && lab.bench.enabled else {
    return ready
  }
  let b = lab.bench
  fn update(bench : Bench) -> PcbInspector {
    ready.scope_state({ ..lab, bench, })
  }
  let cmd = ps(packet, "command")
  if cmd == "wave-error" {
    return update({ ..b, error: ps(packet, "error"), })
  }
  if cmd == "wave-open" {
    let file : WaveFile = @json.from_json(packet) catch {
      _ => return update({ ..b, error: "Invalid capture header.", })
    }
    return update(b.source(file))
  }
  guard b.file is Some(file) && file.sha256 == ps(packet, "sha256") else {
    return ready
  }
  if cmd == "wave-align" {
    let w : @power.WaveWindow = @json.from_json(pg(packet, "window")) catch {
      _ => return update({ ..b, error: "Could not read aligned samples.", })
    }
    return ready.scope_state({
      ..lab,
      first: lab.voltage_channel(),
      second: if lab.mode == "rail" {
        "Load"
      } else {
        lab.second
      },
      bench: { ..b, window: Some(w), replay: None, error: "", },
    })
  }
  if cmd == "wave-drive" {
    guard lab.mode == "rail" && b.window is Some(_) else { return ready }
    let trace : @power.Capture = @json.from_json(pg(packet, "capture")) catch {
      _ => return update({ ..b, error: "Could not replay the current.", })
    }
    return ready.scope_state({
      ..lab,
      trace: Some(trace),
      held: None,
      first: "Rail",
      second: "Load",
      bench: { ..b, driven: true, replay: None, error: "", },
    })
  }
  let replay : @power.Replay = @json.from_json(pg(packet, "replay")) catch {
    _ => return update({ ..b, error: "Could not read fit results.", })
  }
  update({ ..b, replay: Some(replay), error: "", })
}

///|
fn[T : ToJson] report_value(x : T?) -> Json {
  match x {
    Some(v) => v.to_json()
    None => @json.null
  }
}

///|
fn ScopeDesk::comparison_report(self : ScopeDesk) -> Json? {
  let b = self.bench
  guard !self.dirty &&
    b.file is Some(file) &&
    b.window is Some(w) &&
    self.trace is Some(trace) else {
    return None
  }
  let ys = trace.signals[self.voltage_channel()]
  let params = self.values() catch { _ => return None }
  let report : Json = {
    "schema": "moonwatt.elf.capture.v1",
    "board": "ELF 2 V1.2",
    "carrier_sha256": elf_power_hash,
    "rail": self.rail,
    "probe": b.pair,
    "file": @json.to_json(file),
    "mapping_and_conditions": @json.to_json(b.settings),
    "mode": self.mode,
    "values": @json.to_json(params),
    "model_rate_msps": trace.rate,
    "start_us": trace.start,
    "stop_us": trace.stop,
    "grid_offset": w.offset,
    "largest_gap_us": w.largest_gap_us,
    "model_current_source": if b.driven {
      "csv"
    } else {
      "simulation"
    },
    "previous_calibration": report_value(b.prior_fit),
    "record_first_us_relative": w.first_us,
    "record_last_us_relative": w.last_us,
    "raw_min_v": w.raw_min,
    "raw_max_v": w.raw_max,
    "raw_sample_mean_v": w.raw_mean,
    "mean_watts": report_value(w.mean_watts),
    "joules": report_value(w.joules),
    "imported_grid_v": w.voltage,
    "imported_grid_a": w.current,
    "model_v": ys,
    "model_load_a": trace.signals["Load"],
    "model_load_rail": if self.mode == "rail" {
      self.rail
    } else {
      scope_rails[self.target]
    },
    "rmse_v": report_value(@power.waveform_rmse(ys, w.voltage, w.offset)),
    "fit": report_value(b.replay.map(x => x.fit)),
    "applied": b.undo is Some(_),
    "prior_edits": report_value(b.undo),
    "notice": "Local comparison. Original CSV required. Mapping and conditions are user supplied. Fit estimates aggregate impedance only.",
  }
  Some(report)
}

///|
fn PcbInspector::bench_step(
  m : PcbInspector,
  lab : ScopeDesk,
  key : String,
  value : String,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let b = lab.bench
  guard b.enabled else { return (m, @rabbita.none) }
  fn show(x : Bench) -> (PcbInspector, @rabbita.Cmd) {
    (m.scope_state({ ..lab, bench: x, integrity: false, }), @rabbita.none)
  }
  fn send(packet : Json) -> (PcbInspector, @rabbita.Cmd) {
    (
      {
        ..m.scope_state({ ..lab, bench: { ..b, error: "", }, }),
        busy: true,
        error: "",
      },
      pcb_effect(packet, emit),
    )
  }
  match key {
    "toggle" => return show({ ..b, open: !b.open, })
    "undo" if b.undo is Some(edits) =>
      return m.scope_run(
        {
          ..lab,
          edits,
          held: None,
          trace: None,
          bench: { ..b, undo: None, replay: None, driven: false, },
          dirty: true,
        },
        emit,
      )
    "export" => {
      if lab.comparison_report() is Some(report) {
        pcb_download(
          "moonwatt-" + lab.rail + "-" + b.get("origin") + "-comparison.json",
          report.stringify(),
          "application/json",
        )
      }
      return show(b)
    }
    _ if b.driven =>
      return show({
        ..b,
        error: "Undo or run the model before replacing this replay.",
      })
    "open" =>
      return send({
        "command": "file",
        "kind": "wave-open",
        "input": "scope-wave-file",
      })
    "example" => return send({ "command": "wave-example" })
    "clear" =>
      return show({
        ..Bench::new(m.desk.power),
        open: true,
        prior_fit: b.prior_fit,
      })
    "remap" => return show(b.new_run())
    "rail" =>
      return m.scope_run(
        { ..ScopeDesk::new("rail", m.desk.power), bench: b.new_run(), },
        emit,
      )
    "align" | "fit" | "drive" => {
      if key != "align" && (lab.mode != "rail" || b.window is None) {
        return show({ ..b, error: "Compare the single rail before replay.", })
      }
      guard b.file is Some(file) && lab.trace is Some(trace) && !lab.dirty else {
        return show({ ..b, error: "Load a CSV and run the model first.", })
      }
      let mapping = b.mapping() catch {
        @power.Invalid(reason) => return show({ ..b, error: reason, })
        _ => return show({ ..b, error: "Check the column selection.", })
      }
      let params = lab.values() catch {
        _ => return show({ ..b, error: "Check model inputs.", })
      }
      return send({
        "command": "wave-" + key,
        "sha256": file.sha256,
        "mapping": @json.to_json(mapping),
        "start": trace.start,
        "values": @json.to_json(params),
      })
    }
    "apply" if lab.mode == "rail" &&
      b.window is Some(_) &&
      b.replay is Some(run) &&
      !lab.dirty => {
      let fit = run.fit
      let edits = lab.edits.copy()
      edits["drive"] = fit.drive.to_string()
      edits["rf"] = fit.rf.to_string()
      edits["rr"] = fit.rr.to_string()
      return (
        m.scope_state({
          ..lab,
          edits,
          trace: Some(run.candidate),
          held: Some(run.baseline),
          first: "Rail",
          second: "Load",
          bench: { ..b, driven: true, undo: Some(lab.edits), },
        }),
        @rabbita.none,
      )
    }
    "origin" if b.file is Some(file) && file.generated => return show(b)
    _ => {
      let settings = b.settings.copy()
      settings[key] = value
      let base = if key == "conditions" || key == "origin" {
        b
      } else {
        b.new_run()
      }
      return show({ ..base, settings, error: "", })
    }
  }
}
