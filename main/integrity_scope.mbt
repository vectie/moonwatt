///|
fn ScopeDesk::study_dials(self : ScopeDesk) -> Array[Dial] {
  [
    dial("budget", "Allowed excursion", "mV", self.parts[0].value * 10, 0, 5000),
    dial("retain", "Retained C", "%", 100, 0, 100),
    dial("spread", "Added loop ESL", "nH/mm", 0, 0, 10),
  ]
}

///|
fn pi_frequency(f : Double) -> String {
  if f >= 1.0e6 {
    pi_round3(f / 1.0e6) + " MHz"
  } else if f >= 1000 {
    pi_round3(f / 1000) + " kHz"
  } else {
    pi_round3(f) + " Hz"
  }
}

///|
fn ScopeDesk::sweeps(
  self : ScopeDesk,
  trace : @power.Capture,
) -> (@power.ImpedanceSweep, @power.ImpedanceSweep) raise {
  let p = self.values()
  let current = trace.signals["Load"]
  let step = scope_stats(current, 0, current.length() - 1)
  let delta = step.high - step.low
  let actual = @power.rail_impedance(p, p["budget"], delta)
  let base = p.copy()
  base["retain"] = 100
  base["spread"] = 0
  for d in self.parts {
    if d.bank != "" {
      base[d.bank + "/" + d.id] = d.value
    }
  }
  (actual, @power.rail_impedance(base, p["budget"], delta))
}

///|
fn pi_plot(
  emit : @rabbita.Emit[PcbMsg],
  z : @power.ImpedanceSweep,
  base : @power.ImpedanceSweep,
  k : Int32,
  fp10~ : Bool = false,
  reference~ : String = "K",
  linear~ : Bool = false,
) -> Html {
  let mut low = 1.0e9
  let mut high = 0.0
  for v in z.milliohms + base.milliohms + [z.target.unwrap_or(z.milliohms[0])] {
    high = high.max(v)
    low = low.min(v.max(0.001))
  }
  let bottom = if linear { low.floor() } else { @math.log10(low).floor() }
  let top = if linear {
    high.ceil().max(bottom + 1)
  } else {
    @math.log10(high.max(0.001)).ceil().max(bottom + 1)
  }
  let last = z.hz.length() - 1
  fn x(i : Int32) -> Int32 {
    i * 1200 / last
  }
  fn y(v : Double) -> Int32 {
    let value = if linear { v } else { @math.log10(v.max(0.001)) }
    ((top - value) * 300 / (top - bottom)).round().to_int()
  }
  fn line(data : Array[Double]) -> String {
    let path = StringBuilder()
    path.write_string("M")
    for i, v in data {
      path.write_string("\{x(i)} \{y(v)} ")
    }
    path.to_string()
  }
  let objects : Array[@svg.Svg] = []
  let labels : Array[Html] = []
  let ticks = if linear { 4 } else { (top - bottom).to_int() }
  for j in 0..<=ticks {
    let val = if linear {
      top - j.to_double() * (top - bottom) / 4
    } else {
      @math.pow(10, top - j.to_double())
    }
    let level = y(val)
    labels.push(span(pi_round3(val)))
    objects.push(@svg.path(d="M0 \{level}h1200", stroke="#375066"))
  }
  let columns = if linear { 4 } else { 5 }
  for i in 1..<columns {
    objects.push(@svg.path(d="M\{1200*i/columns} 0v300", stroke="#375066"))
  }
  if z.target is Some(limit) {
    objects.push(
      @svg.path(
        d="M0 \{y(limit)}h1200",
        stroke="#ff90c3",
        attrs=@svg.Attrs::build().stroke_dasharray("6 5"),
      ),
    )
  }
  objects.push(
    @svg.path(
      d=line(base.milliohms),
      stroke="#97b3d4",
      fill="none",
      attrs=@svg.Attrs::build().stroke_dasharray("4 4"),
    ),
  )
  objects.push(@svg.path(d=line(z.milliohms), stroke="#ffbf4d", fill="none"))
  objects.push(@svg.path(d="M\{x(k)} 0v300", stroke="#fff"))
  objects.push(@svg.circle(cx=x(k), cy=y(z.milliohms[k]), r=6, fill="#ffbf4d"))
  div(class="sc-ch sc-one", [
    div(class="sc-legend", [
      strong("|Z| · mΩ"),
      span(
        if fp10 {
          "Dashed " + reference + " · " + pi_round3(base.milliohms[k]) + " mΩ"
        } else {
          "Dashed · nominal bank"
        },
      ),
      if z.target is Some(target) {
        span(class="sc-csv", "Budget " + pi_round3(target) + " mΩ")
      } else {
        span("No impedance target")
      },
      strong(pi_round3(z.milliohms[k]) + " mΩ"),
    ]),
    div(class="sc-graph", [
      div(class="sc-scale", labels),
      div(class="sc-grid pi-grid", [
        @svg.svg(
          view_box="0 0 1200 300",
          attrs=@svg.Attrs::build().preserve_aspect_ratio("none"),
          objects,
        ),
      ]),
    ]),
    div(
      class="sc-axis",
      (if linear {
        ["100", "200", "300", "400", "500 kHz"]
      } else {
        ["1k", "10k", "100k", "1M", "10M", "100M Hz"]
      }).map(t => span(t)),
    ),
    div(class="sc-slider", [
      code(pi_frequency(z.hz[k])),
      input(
        input_type=Range,
        min=0,
        max=last,
        value=k.to_string(),
        attrs=attrs([("aria-label", "Frequency cursor")]),
        on_input=emit.map(v => Field("scope-frequency", v)),
      ),
    ]),
  ])
}

///|
fn pi_event(label : String, event : @power.Excursion?, budget : Double) -> Html {
  guard event is Some(e) else {
    return p(label + " · complete transient unavailable")
  }
  let settle = if budget <= 0 {
    "band off"
  } else if e.recovery_us is Some(t) {
    pi_round3(t) + " µs to stay in band"
  } else {
    "outside band at end"
  }
  div([
    strong(label),
    p(
      "Dip " +
      pi_round3(e.dip_mv) +
      " mV · overshoot " +
      pi_round3(e.overshoot_mv) +
      " mV · " +
      settle,
    ),
  ])
}

///|
fn integrity_screen(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  trace : @power.Capture,
) -> Html {
  if lab.dirty {
    return div(
      class="sc-wait",
      "Run to update the impedance sweep and load step.",
    )
  }
  let params = lab.values() catch {
    _ => return div(class="sc-wait", "Check model inputs.")
  }
  let (z, base) = lab.sweeps(trace) catch {
    @power.Invalid(reason) => return div(class="sc-wait", reason)
    _ => return div(class="sc-wait", "Check the rail assumptions.")
  }
  let budget = params["budget"]
  let ground = trace.signals["Ground rise"]
  let g = scope_stats(ground, 0, ground.length() - 1)
  fn jump(i : Int32, label : String) -> Html {
    button(
      class="sc-edge",
      on_click=emit(Field("scope-frequency", i.to_string())),
      label +
      " · " +
      pi_frequency(z.hz[i]) +
      " · " +
      pi_round3(z.milliohms[i]) +
      " mΩ",
    )
  }
  let peaks = z.peaks.copy()
  peaks.sort_by_key(i => -z.milliohms[i])
  div(class="sc-screen pi-screen", [
    div(class="sc-time", [
      strong(lab.rail + " · " + lab.bench.pair.replace(old="|", new=" / ")),
      span("Simulated · " + pi_round3(z.effective_uf) + " µF effective"),
    ]),
    pi_plot(emit, z, base, lab.frequency),
    div(class="sc-time", [
      if z.first_over is Some(i) {
        jump(i, "First above target")
      } else if z.target is Some(_) {
        span("No sampled point above target")
      } else {
        span("Set a budget and nonzero load step.")
      },
      if peaks.get(0) is Some(i) {
        jump(i, "Largest interior peak")
      } else {
        jump(z.peak, "Band maximum")
      },
    ]),
    div(class="pi-results", [
      pi_event(
        "Simulation · " +
        pi_round3(g.low * 1000) +
        " to " +
        pi_round3(g.high * 1000) +
        " mV ground rise",
        trace.excursion(trace.signals["Rail"], budget),
        budget,
      ),
      if lab.bench.window is Some(w) {
        let label = match lab.bench.get("origin") {
          "bench" => "Bench CSV · user supplied"
          "synthetic" => "Synthetic CSV"
          _ => "Unverified CSV"
        }
        pi_event(
          label,
          if w.offset == 0 && w.largest_gap_us <= 1.000001 {
            trace.excursion(w.voltage, budget)
          } else {
            None
          },
          budget,
        )
      } else {
        p("No aligned CSV at this probe. Actual droop and impedance unknown.")
      },
    ]),
    if z.resonances.get(lab.part) is Some(f) {
      p(
        lab.part +
        " · model self-resonance " +
        pi_frequency(f) +
        " · pad span " +
        pi_round3(lab.spans.get(lab.part).unwrap_or(0)) +
        " mm",
      )
    } else {
      span("")
    },
    if lab.bench.prior_fit is Some(history) {
      p(
        "Previous calibration · " +
        ps(pg(history, "mapping_and_conditions"), "origin") +
        " · " +
        ps(pg(history, "file"), "name"),
      )
    } else {
      span("")
    },
    details([
      summary("Interpret the sweep"),
      p(
        "AC model · ideal source, path R/L and individual series RLC shunts. Dashed restores marked capacitance, 100% retention, zero added ESL and no extra capacitor.",
      ),
      p(
        "Target = allowed mV / simulated load swing in A, including CSV replay when active. Recovery uses the same band about the pre-step mean. No hardware pass criterion.",
      ),
      p(
        "241 logarithmic samples. Narrow peaks may be missed. Ground rise is the simulated local return relative to source ground. No field solver, converter loop or measured impedance.",
      ),
    ]),
  ])
}

///|
fn ScopeDesk::integrity_report(self : ScopeDesk, s : PowerStudy) -> Json? {
  guard self.elf_rail &&
    !self.dirty &&
    self.trace is Some(t) &&
    self.rail == ps(s.rail, "net") &&
    self.bench.pair == power_site_id(s.site) else {
    return None
  }
  let settings = self.values() catch { _ => return None }
  let (z, nominal) = self.sweeps(t) catch { _ => return None }
  let budget = settings["budget"]
  let g = scope_stats(
    t.signals["Ground rise"],
    0,
    t.signals["Rail"].length() - 1,
  )
  let event = if self.bench.window is Some(w) &&
    w.offset == 0 &&
    w.largest_gap_us <= 1.000001 {
    t.excursion(w.voltage, budget)
  } else {
    None
  }
  fn sweep(data : @power.ImpedanceSweep) -> Json {
    let body = @json.to_json(data)
    if body is Object(fields) {
      fields["target"] = report_value(data.target)
      fields["first_over"] = report_value(data.first_over)
    }
    body
  }
  fn transient(data : @power.Excursion?) -> Json {
    guard data is Some(e) else { return @json.null }
    let body = @json.to_json(e)
    if body is Object(fields) {
      fields["recovery_us"] = report_value(e.recovery_us)
    }
    body
  }
  let (a, b) = s.ends(false)
  let (c, d) = s.ends(true)
  Some({
    "schema": "moonwatt.elf.integrity.v1",
    "carrier_sha256": elf_power_hash,
    "rail": self.rail,
    "probe": self.bench.pair,
    "design": {
      "reference": ps(s.plane(), "layer"),
      "fill_areas_mm2": pg(s.plane(), "layers"),
      "feed": [a, b],
      "return": [c, d],
      "feed_tracks": s.tracks(),
      "capacitor_bank": report_value(s.bank()),
      "return_lines": s.regions(true).map(r => pn(r, "line")),
      "nearest_ground_barrels": @json.to_json(s.barrels()),
      "span_xy_mm": @json.to_json(self.spans),
    },
    "simulation": {
      "assumptions": @json.to_json(settings),
      "sweep": sweep(z),
      "nominal_bank": sweep(nominal),
      "transient": transient(t.excursion(t.signals["Rail"], budget)),
      "ground_rise_v": [g.low, g.high],
      "previous_calibration": report_value(self.bench.prior_fit),
      "stimulus": if self.bench.driven {
        "csv"
      } else {
        "model"
      },
    },
    "csv": if self.bench.window is Some(_) {
      {
        "file": report_value(self.bench.file),
        "declaration": self.bench.get("origin"),
        "mapping": @json.to_json(self.bench.settings),
        "transient": transient(event),
      }
    } else {
      @json.null
    },
    "unknown": [
      "actual current distribution", "mounted impedance and tolerance", "DC bias curve",
      "converter dynamics", "hardware compliance",
    ],
  })
}
