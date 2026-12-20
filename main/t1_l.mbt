///|
#derive(Eq, FromJson)
struct T1Pdn {
  k : @power.Pdn
  l : @power.Pdn
  before : @power.PdnStats
  after : @power.PdnStats
  drive : @power.PdnDrive
  measured : Bool
}

///|
fn t1_pdn(report : Json) -> T1Pdn raise {
  guard report is { "pdn": data, .. } else { fail("Missing FP10 study") }
  let s : T1Pdn = @json.from_json(data)
  guard !s.measured && s.k.lp_uh == 1 && s.l.lp_uh == 2.2 else {
    fail("Review simulation inputs")
  }
  guard s.k.branches.map(b => b.id) == s.l.branches.map(b => b.id) else {
    fail("Unmatched FP10 branches")
  }
  for model in [s.k, s.l] {
    guard model.branches.filter(b => b.id.has_prefix("U22.")).length() == 9 &&
      model.branches.filter(b => b.id.has_prefix("CF0")).length() == 7 &&
      model.branches.any(b => b.id == "CP01" && b.src == 1) &&
      model.branches.any(b => b.id == "CFB0" && b.src == 2) &&
      model.branches.any(b => b.id.has_prefix("In3")) else {
      fail("Incomplete FP10 network")
    }
  }
  s
}

///|
fn t1_pdn_summary(a : @power.PdnStats, b : @power.PdnStats) -> Html {
  fn item(label : String, x : Double, y : Double, unit : String) -> Html {
    let higher = unit == "mV" && y > x + 0.005
    div(class=if higher { "t1-pdn-higher" } else { "" }, [
      span(if higher { label + " · higher in L" } else { label }),
      strong(comparison_number(x) + " → " + comparison_number(y) + " " + unit),
    ])
  }
  div(class="t1-pdn-metrics", [
    item("Load dip", a.dip_mv, b.dip_mv, "mV"),
    item("Ripple · p–p", a.ripple_mv, b.ripple_mv, "mV"),
    item("Release rise", a.overshoot_mv, b.overshoot_mv, "mV"),
    item("Effective C", a.effective_uf, b.effective_uf, "µF"),
  ])
}

///|
fn t1_l_heading(emit : @rabbita.Emit[T1Msg], s : T1Pdn) -> Html {
  let warning = if (Some(s.l.sweep(s.drive, 20)) catch { _ => None }) is Some(z) &&
    z.target is Some(limit) &&
    !z.peaks.is_empty() {
    let i = z.peaks.fold(init=z.peaks[0], fn(a, b) {
      if z.milliohms[b] > z.milliohms[a] {
        b
      } else {
        a
      }
    })
    "Local peak · " +
    pi_frequency(z.hz[i]) +
    " at " +
    comparison_number(z.milliohms[i]) +
    " mΩ. Study target · " +
    comparison_number(limit) +
    " mΩ. Inspect the sweep in Scope."
  } else {
    "Review impedance in Scope."
  }
  div([
    div(class="t1-compare-title", [
      h2("Rev L · FPGA power integrity"),
      button(on_click=emit(SetT1("view", "scope")), "Open virtual scope →"),
    ]),
    code("K → L   /   U22 · FP10   /   Simulated 0.4 → 1 A · 50 ns"),
    t1_pdn_summary(s.before, s.after),
    p(warning),
  ])
}

///|
fn t1_pdn_parts(emit : @rabbita.Emit[T1Msg], s : T1Pdn) -> Html {
  details([
    summary("FP10 · nominal parts and mounted loop estimates"),
    p(
      "LP0 changes from 1 to 2.2 µH. CP01 and CFB0 each use 22 µF. Six local parts use 470 nF and CF04 keeps 100 nF. Values below include estimated DC bias. Select a pad to inspect its leads.",
    ),
    table([
      thead([
        tr([
          th("Part"),
          th("K → L · µF"),
          th("ESR · mΩ"),
          th("ESL · nH"),
          th("Via pair · nH"),
          th("Leads · nH"),
        ]),
      ]),
      tbody(
        s.l.branches
        .filter(b => b.id.has_prefix("C"))
        .map(b => {
          let a = s.k.branches.iter().find_first(v => v.id == b.id).unwrap()
          tr([
            td([
              button(
                on_click=emit(SetT1("inspect", b.id + ":1")),
                b.id + " →",
              ),
            ]),
            td(pi_round3(a.uf) + " → " + pi_round3(b.uf)),
            td(pi_round3(b.esr)),
            td(pi_round3(b.esl)),
            td(pi_round3(b.via_nh)),
            td(pi_round3(b.nh)),
          ])
        }),
      ),
    ]),
    p(
      "Board-side estimate. Verify capacitor bias, LP0 footprint, source dynamics, package impedance and load on hardware.",
    ),
    div(class="t1-quick", [
      button(on_click=emit(SetT1("inspect", "LP0:2")), "LP0 →"),
      button(on_click=emit(SetT1("inspect", "TP_OUT0:1")), "TP_OUT0 →"),
      button(on_click=emit(SetT1("view", "scope")), "Simulate FP10 →"),
    ]),
  ])
}

///|
#derive(Eq)
struct T1Instrument {
  study : T1Pdn
  lab : ScopeDesk
  before : @power.PdnStats
  after : @power.PdnStats
  sweep : (@power.ImpedanceSweep, @power.ImpedanceSweep)?
}

///|
fn T1Instrument::new(s : T1Pdn) -> T1Instrument {
  let d = s.drive
  let parts = [
    dial("idle", "Idle", "A", d.idle, 0.3, 1.8),
    dial("high", "High", "A", d.high, 0.3, 1.8),
    dial("rise", "Rise & fall", "ns", d.rise_ns, 10, 2000),
    dial("phase", "PWM phase", "°", 0, 0, 360),
    dial("pole", "Source response", "ns", d.response_ns, 100, 3000),
    dial("via", "Via L", "×", 1, 0.1, 4),
    dial("plane", "Plane R + L", "×", 1, 0.1, 4),
    dial("esr", "Cap ESR", "×", 1, 0.1, 4),
    dial("esl", "Cap ESL", "×", 1, 0.1, 4),
    dial("retain", "Effective C", "×", 1, 0.1, 1.25),
    dial("budget", "AC allowance", "mV", 20, 1, 100),
    dial("LP0", "L · LP0", "µH", s.l.lp_uh, 0.5, 4),
  ]
  for b in s.l.branches {
    if b.id.has_prefix("C") {
      parts.push(dial(b.id, "L · " + b.id, "µF", scope_round(b.uf), 0, 50))
    }
  }
  let lab : ScopeDesk = {
    integrity: false,
    elf_rail: false,
    frequency: 144,
    spans: {},
    bench: Bench::new(PowerStudy::new()),
    rail: "FP10",
    title: "U22",
    open: true,
    mode: "fp10",
    parts,
    part: "LP0",
    edits: {},
    target: 0,
    first: "U22 FP10",
    second: "Load",
    trace: None,
    held: None,
    dirty: true,
    error: "",
    span: 36,
    cursor: 3600,
  }
  let inst : T1Instrument = {
    study: s,
    lab,
    before: s.before,
    after: s.after,
    sweep: None,
  }
  inst.update("run", "")
}

///|
fn T1Instrument::run(t : T1Instrument) -> T1Instrument raise {
  let lab = t.lab
  let v = scope_values(lab.parts, lab.edits, 0)
  guard v["high"] >= v["idle"] else {
    raise @power.Invalid("High load must be at least the idle load.")
  }
  let drive : @power.PdnDrive = {
    idle: v["idle"],
    high: v["high"],
    rise_ns: v["rise"],
    phase: v["phase"] / 360,
    response_ns: v["pole"],
    esl: v["esl"],
    esr: v["esr"],
    via: v["via"],
    plane: v["plane"],
    retain: v["retain"],
    ripple: true,
  }
  let k = t.study.k
  let l : @power.Pdn = {
    lp_uh: v["LP0"],
    branches: t.study.l.branches
    .filter(b => !v.contains(b.id) || v[b.id] > 0)
    .map(b => if b.id.has_prefix("C") { { ..b, uf: v[b.id], } } else { b }),
  }
  guard l.branches.any(b => b.id == "CP01") else {
    raise @power.Invalid("Keep CP01 fitted at the converter output.")
  }
  let rate = if drive.rise_ns < 30 { 1200 } else { 600 }
  let (held, before) = k.simulate(drive, rate~)
  let (trace, after) = l.simulate(drive, rate~)
  let sweep = Some((l.sweep(drive, v["budget"]), k.sweep(drive, v["budget"])))
  let cursor = lab.cursor * rate / lab.trace.map(a => a.rate).unwrap_or(600)
  {
    ..t,
    before,
    after,
    sweep,
    lab: {
      ..lab,
      trace: Some(trace),
      held: Some(held),
      cursor,
      dirty: false,
      error: "",
    },
  }
}

///|
fn T1Instrument::update(
  t : T1Instrument,
  k : String,
  v : String,
) -> T1Instrument {
  let lab = t.lab
  if k == "reset" {
    return T1Instrument::new(t.study)
  }
  if k == "run" {
    return t.run() catch {
      @power.Invalid(reason) =>
        { ..t, lab: { ..lab, error: reason, dirty: true, }, }
      _ =>
        {
          ..t,
          lab: {
            ..lab,
            error: "Check the FP10 inputs or restore defaults.",
            dirty: true,
          },
        }
    }
  }
  let n = @string.parse_int(v) catch { _ => -1 }
  let next = match k {
    "scope-first" if lab.trace is Some(a) && a.signals.contains(v) =>
      { ..lab, first: v, }
    "scope-second" if lab.trace is Some(a) && a.signals.contains(v) =>
      { ..lab, second: v, }
    "scope-cursor" if lab.trace is Some(a) =>
      { ..lab, cursor: n.clamp(min=0, max=36 * a.rate), }
    "scope-span" if [1, 3, 12, 36].contains(n) => { ..lab, span: n, }
    "scope-frequency" => { ..lab, frequency: n.clamp(min=0, max=240), }
    "mode" => { ..lab, integrity: v == "z", }
    "csv" if !lab.dirty && lab.trace is Some(a) && lab.held is Some(b) => {
      let signals : Map[String, Array[Double]] = Map([])
      for name, ys in a.signals {
        signals[name + " K"] = b.signals[name]
        signals[name + " L"] = ys
      }
      pcb_download(
        "FP10-K-L-simulation.csv",
        scope_csv({ ..a, signals, }),
        "text/csv",
      )
      lab
    }
    _ if k.has_prefix("scope-edit-") => {
      let edits = lab.edits.copy()
      edits[k["scope-edit-".length():].to_owned()] = v
      { ..lab, edits, dirty: true, error: "", }
    }
    _ => lab
  }
  { ..t, lab: next, }
}

///|
fn t1_scope(emit : @rabbita.Emit[T1Msg], m : T1Desk) -> Html {
  guard m.instrument is Some(t) else {
    if m.scope_failed {
      return section(class="t1-scroll", [
        p("FP10 model unavailable."),
        button(on_click=emit(Probe("retry", "")), "Retry"),
      ])
    }
    return section(class="t1-scroll", [p("Loading FP10 model…")])
  }
  let lab = t.lab
  let scope : @rabbita.Emit[PcbMsg] = emit.map(msg => {
    match msg {
      Field(k, v) => Probe(k, v)
      _ => Probe("", "")
    }
  })
  fn group(a : Int32, b : Int32) -> Html {
    div(
      class="t1-pdn-inputs",
      lab.parts[a:b].to_owned().map(d => scope_field(scope, lab, d)),
    )
  }
  fn tab(value : String, name : String, active : Bool) -> Html {
    button(
      attrs=attrs([("aria-pressed", active.to_string())]),
      on_click=emit(Probe("mode", value)),
      name,
    )
  }
  section(class="t1-scroll t1-pdn", [
    div(class="t1-compare-title", [
      h2("FP10 · Virtual scope"),
      code("K → L   /   Simulation · board side of U22"),
    ]),
    group(0, 4),
    details([
      summary("Parasitics, converter and capacitor values"),
      p(
        "Common multipliers apply to both boards. Adjust L components below using effective capacitance. Set a bypass to zero to remove it from this run.",
      ),
      group(4, 11),
      group(11, lab.parts.length()),
    ]),
    div(class="t1-quick", [
      button(on_click=emit(Probe("run", "")), "Run K + L"),
      button(on_click=emit(Probe("reset", "")), "Reset"),
      tab("time", "Waveforms", !lab.integrity),
      tab("z", "Impedance", lab.integrity),
      button(
        disabled=lab.dirty,
        on_click=emit(Probe("csv", "")),
        "Waveform CSV",
      ),
    ]),
    if lab.dirty {
      p(
        if lab.error != "" {
          lab.error
        } else {
          "Run K + L to apply the new inputs."
        },
      )
    } else if lab.trace is Some(a) && t.sweep is Some((z, base)) {
      div([
        t1_pdn_summary(t.before, t.after),
        div(class="sc-stage", [
          if lab.integrity {
            div(class="sc-screen", [
              pi_plot(scope, z, base, lab.frequency, fp10=true),
              span(
                if z.first_over is Some(i) {
                  "First sample above target · " + pi_frequency(z.hz[i])
                } else if z.target is None {
                  "Choose a nonzero step for an impedance target."
                } else {
                  "L stays within the sampled budget."
                },
              ),
              div(
                class="sc-time",
                [
                  span("L peaks"),
                  ..z.peaks.map(i => {
                    button(
                      class="sc-edge",
                      on_click=emit(Probe("scope-frequency", i.to_string())),
                      pi_frequency(z.hz[i]) +
                      " · " +
                      pi_round3(z.milliohms[i]) +
                      " mΩ",
                    )
                  }),
                ],
              ),
            ])
          } else {
            scope_screen(scope, lab, a)
          },
        ]),
        p(
          "Idle mean · 2–6 µs. Dip · 6–24 µs. Ripple · 20–24 µs. Release rise · 24–36 µs. L range · " +
          scope_text(t.after.minimum_v) +
          "–" +
          scope_text(t.after.maximum_v) +
          " V.",
        ),
        p(
          "CP01 and CFB0 show the plane at their supply vias. Assumed 5 V input, 1.5 MHz PWM and averaged feedback. Verify loop response, anti-resonance and load on hardware. Package and die are excluded.",
        ),
      ])
    } else {
      p("Run to capture FP10.")
    },
    t1_pdn_parts(emit, t.study),
    div(class="t1-quick", [
      button(on_click=emit(SetT1("view", "compare")), "Compare boards"),
      t1_download("compare.json", "Nominal study + sensitivity", rev="L"),
    ]),
  ])
}
