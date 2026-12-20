///|
#derive(Eq)
struct ScopeDesk {
  integrity : Bool
  elf_rail : Bool
  frequency : Int32
  spans : Map[String, Double]
  bench : Bench
  rail : String
  title : String
  open : Bool
  mode : String
  parts : Array[Dial]
  part : String
  edits : Map[String, String]
  target : Int32
  first : String
  second : String
  trace : @power.Capture?
  held : @power.Capture?
  dirty : Bool
  error : String
  span : Int32
  cursor : Int32
}

///|
fn ScopeDesk::new(mode : String, s : PowerStudy) -> ScopeDesk {
  let equivalent = mode == "rail"
  let spans : Map[String, Double] = Map([])
  if equivalent && s.plane() != @json.null {
    for cap in s.sites() {
      if ps(cap, "cap") != "" && !power_excluded(cap) {
        spans[ps(cap, "cap")] = s.pad_span(cap)
      }
    }
  }
  let parts = if equivalent { rail_parts(s) } else { scope_parts(mode) }
  let rail = ps(s.rail, "net")
  let mut target = 1
  for i, name in scope_rails {
    if rail == name && i > 0 {
      target = i
    }
  }
  let cap = ps(s.site, "cap")
  let part = if equivalent && rail_drive(s.rail) == 0 {
    "drive"
  } else if equivalent && s.bypass != "" && parts.any(d => d.id == s.bypass) {
    s.bypass
  } else if (mode == "elf" || equivalent) && parts.any(d => d.id == cap) {
    cap
  } else if equivalent && parts.any(d => d.id == "extra" && d.value > 0) {
    "extra"
  } else {
    parts[0].id
  }
  let first = if equivalent {
    if ps(s.site, "return") != ps(s.rail, "ground_net") {
      "Pad"
    } else {
      "Rail"
    }
  } else if mode == "elf" {
    if scope_rails.contains(rail) {
      rail
    } else {
      "VCC_5V"
    }
  } else {
    "Out"
  }
  let second = if equivalent {
    "Load"
  } else if mode == "elf" {
    ["P5", "L1", "L2", "U1"][target]
  } else {
    "L"
  }
  {
    bench: Bench::new(s),
    integrity: false,
    elf_rail: equivalent && s.plane() != @json.null,
    frequency: 144,
    spans,
    rail,
    title: ps(s.rail, "name"),
    open: true,
    mode,
    parts,
    part,
    edits: {},
    target: if equivalent {
      rail_profile(rail)
    } else {
      target
    },
    first,
    second,
    trace: None,
    held: None,
    dirty: true,
    error: "",
    span: 180,
    cursor: 2400,
  }
}

///|
fn ScopeDesk::values(self : ScopeDesk) -> Map[String, Double] raise {
  if self.mode == "rail" &&
    self.parts[0].value == 0 &&
    !self.edits.contains("drive") {
    raise @power.Invalid(
      "Voltage unknown. Enter an assumed source in volts, then Run.",
    )
  }
  let values = scope_values(
    self.parts + scope_loads(self.mode, self.target),
    self.edits,
    self.target,
  )
  if self.elf_rail {
    let settings = scope_values(self.study_dials(), self.edits, self.target)
    for id, v in settings {
      values[id] = v
    }
    for id, span in self.spans {
      values["span/" + id] = span
    }
  }
  if self.mode == "rail" && prx_divider(self.rail) is Some((upper, lower, _)) {
    let target = values["feedback"] *
      (1.0 + values["PRX100." + upper] / values["PRX100." + lower])
    if target >= (if upper == "R445" { 12.0 } else { 5.0 }) {
      raise @power.Invalid(
        "Divider target reaches the nominal input. Reduce the ratio.",
      )
    }
    values["drive"] = target
  }
  values
}

///|
fn PcbInspector::scope_state(
  m : PcbInspector,
  scope : ScopeDesk,
) -> PcbInspector {
  {
    ..m,
    desk: {
      ..m.desk,
      power: { ..m.desk.power, scope: Some(scope), },
      popup: "",
    },
  }
}

///|
fn PcbInspector::receive_scope(m : PcbInspector, reply : Json) -> PcbInspector {
  let ready = { ..m, busy: false, }
  guard m.desk.power.scope is Some(lab) else { return ready }
  if ps(reply, "error") != "" {
    return ready.scope_state({ ..lab, error: ps(reply, "error"), dirty: true, })
  }
  let trace : @power.Capture = @json.from_json(pg(reply, "capture")) catch {
    _ =>
      return ready.scope_state({
        ..lab,
        error: "Could not read samples. Run again.",
        dirty: true,
      })
  }
  let b = lab.bench
  let prior_fit : Json? = if b.undo is Some(_) && b.replay is Some(run) {
    Some({
      "file": report_value(b.file),
      "mapping_and_conditions": @json.to_json(b.settings),
      "fit": @json.to_json(run.fit),
    })
  } else {
    b.prior_fit
  }
  let bench = if lab.trace is Some(t) && t.start != trace.start {
    b.new_run()
  } else {
    b
  }
  ready.scope_state({
    ..lab,
    bench: {
      ..bench,
      prior_fit,
      driven: false,
      replay: None,
      undo: None,
      error: "",
    },
    held: if b.driven {
      None
    } else {
      lab.held
    },
    trace: Some(trace),
    dirty: false,
    error: "",
    cursor: (trace.start * trace.rate.to_double()).round().to_int(),
  })
}

///|
fn PcbInspector::scope_run(
  m : PcbInspector,
  lab : ScopeDesk,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let values = lab.values() catch {
    @power.Invalid(s) =>
      return (m.scope_state({ ..lab, error: s, }), @rabbita.none)
    e => return (m.scope_state({ ..lab, error: e.to_string(), }), @rabbita.none)
  }
  let next = m.scope_state({ ..lab, error: "", })
  (
    { ..next, busy: true, },
    pcb_effect(
      {
        "command": "power-scope",
        "mode": lab.mode,
        "values": @json.to_json(values),
      },
      emit,
    ),
  )
}

///|
fn PcbInspector::scope_step(
  m : PcbInspector,
  key : String,
  value : String,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let s = m.desk.power
  if key == "scope-open" || key == "scope-integrity" {
    let integrity = key == "scope-integrity" && m.is_elf()
    let (next, _) = m.move_view("circuit", true, emit)
    let desk = { ..next, desk: { ..next.desk, collapsed: false, }, }
    let net = ps(s.rail, "net")
    if integrity ||
      m.catalog_only() ||
      !scope_rails.contains(net) ||
      (s.scope is Some(prior) && prior.mode == "rail" && prior.rail == net) {
      let initial = { ..ScopeDesk::new("rail", s), integrity, }
      if s.scope is Some(lab) &&
        lab.mode == "rail" &&
        lab.rail == net &&
        lab.bench.same_probe(initial.bench) &&
        (s.plane() == @json.null || lab.bench.pair == initial.bench.pair) {
        return (
          desk.scope_state({
            ..lab,
            bench: if integrity {
              { ..lab.bench, open: false, }
            } else {
              lab.bench.for_probe(s)
            },
            integrity,
            open: true,
            part: initial.part,
            first: initial.first,
          }),
          @rabbita.none,
        )
      }
      if integrity &&
        s.scope is Some(prior) &&
        prior.mode == "elf" &&
        prior.rail == net &&
        prior.bench.pair == initial.bench.pair {
        let bench = if prior.trace is Some(t) && t.start == 40 && !prior.dirty {
          prior.bench
        } else {
          prior.bench.new_run()
        }
        return desk.scope_run(
          { ..initial, bench: { ..bench, open: false, }, },
          emit,
        )
      }
      return desk.scope_run(initial, emit)
    }
    if s.scope is Some(lab) && lab.mode == "elf" {
      let cap = ps(s.site, "cap")
      let part = if lab.parts.any(d => d.id == cap) { cap } else { lab.part }
      let first = if scope_rails.contains(net) { net } else { lab.first }
      return (
        desk.scope_state({
          ..lab,
          rail: net,
          open: true,
          part,
          first,
          bench: lab.bench.for_probe(s),
        }),
        @rabbita.none,
      )
    }
    return desk.scope_run(ScopeDesk::new("elf", s), emit)
  }
  guard s.scope is Some(lab) && lab.open else { return (m, @rabbita.none) }
  if key.has_prefix("scope-bench-") &&
    m.is_elf() &&
    lab.mode is ("rail" | "elf") {
    return m.bench_step(
      lab,
      key["scope-bench-".length():].to_owned(),
      value,
      emit,
    )
  }
  let updated = match key {
    "scope-pi" if lab.elf_rail =>
      {
        ..lab,
        integrity: !lab.integrity,
        bench: { ..lab.bench, open: false, },
      }
    "scope-frequency" =>
      {
        ..lab,
        frequency: (@string.parse_int(value) catch { _ => 144 }).clamp(
          min=0,
          max=240,
        ),
      }
    "scope-report" if lab.integrity && !lab.dirty => {
      if lab.integrity_report(s) is Some(data) {
        pcb_download(
          "moonwatt-" + lab.rail + "-integrity.json",
          data.stringify(),
          "application/json",
        )
      }
      lab
    }
    "scope-close" => { ..lab, open: false, }
    "scope-locate" => {
      if s.locate(lab.part) is Some(study) {
        return (
          { ..m, desk: { ..m.desk, power: study, fit: m.desk.fit + 1, }, },
          @rabbita.none,
        )
      }
      lab
    }
    "scope-mode" => {
      let fresh = ScopeDesk::new(value, s)
      return m.scope_run(
        {
          ..fresh,
          bench: { ..lab.bench.for_probe(s).new_run(), prior_fit: None, },
        },
        emit,
      )
    }
    "scope-reset" =>
      return m.scope_run(
        { ..ScopeDesk::new(lab.mode, s), integrity: lab.integrity, },
        emit,
      )
    "scope-run" => return m.scope_run(lab, emit)
    "scope-part" => { ..lab, part: value, }
    "scope-first" => { ..lab, first: value, }
    "scope-second" => { ..lab, second: value, }
    "scope-span" =>
      { ..lab, span: @string.parse_int(value) catch { _ => 180 }, }
    "scope-cursor" =>
      { ..lab, cursor: @string.parse_int(value) catch { _ => 0 }, }
    "scope-hold" =>
      { ..lab, held: if lab.held is Some(_) { None } else { lab.trace }, }
    "scope-target" => {
      let edits = lab.edits.copy()
      edits.remove("pulse")
      let target = @string.parse_int(value) catch { _ => 1 }
      // "Load" changes meaning with the stepped rail. Never relabel samples
      // from the previous rail with a new rail's current.
      return m.scope_run(
        {
          ..lab,
          bench: lab.bench.new_run(),
          edits,
          target,
          dirty: true,
          error: "",
          first: scope_rails[target],
          second: "Load",
          trace: None,
          held: None,
        },
        emit,
      )
    }
    "scope-csv" => {
      if lab.trace is Some(trace) {
        pcb_download(
          "moonwatt-" +
          (if lab.mode == "rail" { lab.rail } else { lab.mode }) +
          "-simulation.csv",
          scope_csv(trace),
          "text/csv",
        )
      }
      lab
    }
    _ if key.has_prefix("scope-edit-") => {
      let edits = lab.edits.copy()
      let id = key[11:].to_owned()
      if lab.parts.any(d => d.id == id && d.value.to_string() == value) {
        edits.remove(id)
      } else {
        edits[id] = value
      }
      { ..lab, edits, dirty: true, error: "", bench: lab.bench.edited(id), }
    }
    _ => lab
  }
  (m.scope_state(updated), @rabbita.none)
}

///|
fn scope_unit(name : String) -> String {
  if [
      "Source K", "Source L", "Source M", "Source N", "CFB0 current", "CFB0 current M",
      "CFB0 current N", "Load N", "Load K", "Load L", "Load M", "Source O", "CFB0 current O",
      "Load O", "Load P", "Source P", "CFB0 current P", "Load Q", "Source Q", "CFB0 current Q",
    ].contains(name) {
    return "A"
  }
  match name {
    "L" | "L1" | "L2" | "U1" | "P5" | "Load" | "Cap" | "C9" | "C6" => "A"
    "Source" | "Return" => "A"
    "Path loss" | "FET loss" | "U1 loss" => "W"
    _ => "V"
  }
}

///|
fn scope_csv(trace : @power.Capture) -> String {
  let buf = StringBuilder()
  buf.write_string("simulation_us")
  let names = trace.signals.keys().to_array()
  for n in names {
    buf.write_string(",\{n} (\{scope_unit(n)})")
  }
  let series = names.map(n => trace.signals[n])
  for i = 0; i < series[0].length(); i = i + 1 {
    buf.write_string("\n\{i.to_double()/trace.rate.to_double()}")
    for ys in series {
      buf.write_string(",\{ys[i]}")
    }
  }
  buf.to_string()
}
