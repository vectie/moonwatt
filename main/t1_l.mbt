///|
#derive(Eq, FromJson)
struct T1Pdn {
  k : @power.Pdn?
  l : @power.Pdn?
  m : @power.Pdn?
  n : @power.Pdn?
  o : @power.Pdn?
  p : @power.Pdn?
  q : @power.Pdn?
  cold : Array[T1Cold]?
  q_sensitivity : Array[T1Sensitivity]?
  startup : Array[@power.BuckStart]?
  prior_regulator : @power.PdnRegulator?
  band_q : @power.PdnBand?
  at_282_q : Double?
  delay_scan : Array[T1Delay]?
  mixed : Array[T1Mixed]?
  low_p : @power.PdnLowBand?
  band_p : @power.PdnBand?
  at_282_p : Double?
  reference_drive : @power.PdnDrive?
  regulator : @power.PdnRegulator?
  low_o : @power.PdnLowBand?
  band_o : @power.PdnBand?
  at_282_n : Double?
  at_282_o : Double?
  interior_peaks : Int32?
  envelopes : Array[T1Window]?
  retention : Array[T1Retention]?
  reference_pf : Double?
  rdm_mohm : Double?
  low_m : @power.PdnLowBand?
  low_n : @power.PdnLowBand?
  phase_m : T1Envelope?
  phase_n : T1Envelope?
  phase_small_ac : T1Envelope?
  band_n : @power.PdnBand?
  cff_pf : Double?
  band_l : @power.PdnBand?
  band_m : @power.PdnBand?
  before : @power.PdnStats
  after : @power.PdnStats
  drive : @power.PdnDrive
  measured : Bool
}

///|
fn T1Pdn::prior(s : T1Pdn) -> @power.Pdn {
  if s.q is Some(_) {
    return s.p.unwrap()
  }
  if s.p is Some(_) {
    return s.o.unwrap()
  }
  if s.o is Some(_) {
    return s.n.unwrap()
  }
  match (s.k, s.l) {
    (Some(k), _) => k
    (_, Some(l)) => l
    _ => s.m.unwrap()
  }
}

///|
fn T1Pdn::current(s : T1Pdn) -> @power.Pdn {
  if s.q is Some(q) {
    return q
  }
  if s.p is Some(p) {
    return p
  }
  if s.o is Some(o) {
    return o
  }
  match (s.n, s.m) {
    (Some(n), _) => n
    (_, Some(m)) => m
    _ => s.l.unwrap()
  }
}

///|
fn T1Pdn::rev(s : T1Pdn) -> String {
  if s.q is Some(_) {
    return "Q"
  }
  if s.p is Some(_) {
    return "P"
  }
  if s.o is Some(_) {
    return "O"
  }
  if s.n is Some(_) {
    "N"
  } else if s.m is Some(_) {
    "M"
  } else {
    "L"
  }
}

///|
fn t1_pdn(report : Json, rev~ : String = "L") -> T1Pdn raise {
  guard report is { "pdn": data, .. } else { fail("Missing FP10 study") }
  let s : T1Pdn = @json.from_json(data)
  let s = if rev == "Q" && data is { "checks": cases, .. } {
    { ..s, q_sensitivity: Some(@json.from_json(cases)), }
  } else {
    s
  }
  guard !s.measured &&
    rev == s.rev() &&
    ["O", "P", "Q"].contains(rev) == (s.regulator is Some(_)) else {
    fail("Review simulation inputs")
  }
  match (s.k, s.l, s.m, s.n) {
    (None, None, None, None) if rev == "Q" &&
      s.o is None &&
      s.p is Some(_) &&
      s.q
      is Some({ lp_uh: 1, load_mohm: Some(0.51), restoration_us: Some(4), .. }) &&
      s.regulator
      is Some({ upper_ohm: 3300, lower_ohm: 4700, pwm_mhz: 2.25, .. }) &&
      s.prior_regulator
      is Some({ upper_ohm: 3600, lower_ohm: 4990, pwm_mhz: 2.4, .. }) &&
      s.startup is Some(starts) &&
      starts.length() == 30 &&
      s.cold is Some(cold) &&
      cold.length() == 48 &&
      s.q_sensitivity is Some(_) &&
      s.band_q is Some(_) &&
      s.band_p is Some(_) &&
      s.at_282_q is Some(_) &&
      s.at_282_p is Some(_) &&
      s.envelopes is Some(rows) &&
      !rows.is_empty() &&
      rows.all(r => r.stats.samples == 32) &&
      s.cff_pf == Some(680) &&
      s.reference_pf == Some(820) &&
      s.rdm_mohm == Some(33) => ()
    (None, None, None, None) if rev == "P" &&
      s.p is Some(p) &&
      s.o is Some(o) &&
      p.lp_uh == 1 &&
      o.lp_uh == 1 &&
      s.drive.response_ns == 800 &&
      s.reference_drive == Some(s.drive) &&
      s.regulator
      is Some({ upper_ohm: 3600, lower_ohm: 4990, pwm_mhz: 2.4, .. }) &&
      s.envelopes is Some(rows) &&
      !rows.is_empty() &&
      rows.all(r => r.stats.samples == 32) &&
      s.delay_scan is Some(grid) &&
      grid.length() == 21 &&
      s.mixed is Some(combos) &&
      combos.length() == 32 &&
      combos.filter(r => r.paired).length() == 16 &&
      s.band_p is Some(_) &&
      s.band_o is Some(_) &&
      s.low_p is Some(_) &&
      s.low_o is Some(_) &&
      s.at_282_o is Some(_) &&
      s.at_282_p is Some(_) &&
      s.interior_peaks is Some(_) &&
      s.reference_pf == Some(330) &&
      s.cff_pf == Some(820) &&
      s.rdm_mohm == Some(33) => ()
    (None, None, None, Some(n)) if s.o is Some(o) &&
      n.lp_uh == 1 &&
      o.lp_uh == 1 &&
      s.regulator
      is Some({ upper_ohm: 3600, lower_ohm: 4990, pwm_mhz: 2.4, .. }) &&
      s.reference_drive is Some({ response_ns: 800, .. }) &&
      s.drive.response_ns == 500 &&
      s.envelopes is Some(rows) &&
      rows.length() >= 8 &&
      rows.all(r => r.stats.samples == 32) &&
      s.retention is Some(scan) &&
      !scan.is_empty() &&
      s.band_n is Some(_) &&
      s.band_o is Some(_) &&
      s.low_n is Some(_) &&
      s.low_o is Some(_) &&
      s.at_282_n is Some(_) &&
      s.at_282_o is Some(_) &&
      s.interior_peaks is Some(_) &&
      s.reference_pf == Some(100) &&
      s.cff_pf == Some(330) &&
      s.rdm_mohm == Some(15) => ()
    (Some(k), Some(l), None, None) if l.lp_uh == 2.2 &&
      k.lp_uh == 1 &&
      s.cff_pf is None &&
      s.reference_pf is None => ()
    (None, Some(l), Some(m), None) if l.lp_uh == 2.2 &&
      m.lp_uh == 1 &&
      s.reference_pf is None &&
      s.cff_pf == Some(47) &&
      s.band_l is Some(_) &&
      s.band_m is Some(_) => ()
    (None, None, Some(m), Some(n)) if m.lp_uh == 1 &&
      n.lp_uh == 1 &&
      [s.phase_m, s.phase_n, s.phase_small_ac].all(e => {
        e is Some({ samples: 32, .. })
      }) &&
      s.reference_pf == Some(47) &&
      s.cff_pf == Some(100) &&
      s.rdm_mohm == Some(33) &&
      s.band_m is Some(_) &&
      s.band_n is Some(_) &&
      s.low_m is Some(_) &&
      s.low_n is Some(_) => ()
    _ => fail("Missing reference or feedback model")
  }
  guard s.prior().branches.map(b => b.id) == s.current().branches.map(b => b.id) else {
    fail("Unmatched FP10 branches")
  }
  for model in [s.prior(), s.current()] {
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
fn t1_pdn_summary(
  a : @power.PdnStats,
  b : @power.PdnStats,
  rev~ : String = "L",
) -> Html {
  fn item(label : String, x : Double, y : Double, unit : String) -> Html {
    let higher = unit == "mV" && y > x + 0.005
    let over = rev != "L" && label == "Load dip" && y > 20
    div(class=if higher || over { "t1-pdn-higher" } else { "" }, [
      span(
        if over {
          label + " · over 20 mV"
        } else if higher {
          label + " · higher in " + rev
        } else {
          label
        },
      ),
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
  if s.rev() == "Q" {
    return t1_q_heading(emit, s)
  }
  if s.rev() == "P" {
    return t1_p_heading(emit, s)
  }
  if s.rev() == "O" {
    return t1_o_heading(emit, s)
  }
  if s.rev() == "N" {
    return div([
      div(class="t1-compare-title", [
        h2("Rev N · FPGA rail damping"),
        button(on_click=emit(SetT1("view", "scope")), "Open virtual scope →"),
      ]),
      code(
        "M → N   /   U22 · FP10   /   Simulated 0.4 → 1.4 → 0.4 A · 50 ns",
      ),
      t1_pdn_summary(s.before, s.after, rev="N"),
      t1_n_reference(s.after),
      t1_n_band(
        s.low_m.unwrap(),
        s.low_n.unwrap(),
        s.band_m.unwrap(),
        s.band_n.unwrap(),
        Some(20),
      ),
      t1_n_envelopes(s),
    ])
  }
  if s.band_l is Some(a) && s.band_m is Some(b) {
    return div([
      div(class="t1-compare-title", [
        h2("Rev M · FPGA load release"),
        button(on_click=emit(SetT1("view", "scope")), "Open virtual scope →"),
      ]),
      code(
        "L → M   /   U22 · FP10   /   Simulated 0.4 → 1.4 → 0.4 A · 50 ns",
      ),
      t1_pdn_summary(s.before, s.after, rev="M"),
      t1_band_summary(a, b, Some(20)),
    ])
  }
  let warning = if (Some(s.current().sweep(s.drive, 20)) catch { _ => None })
    is Some(z) &&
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
      (if s.rev() == "Q" {
        "TPS628503DRLR · FPWM 2.25 MHz · COMP/FSET low. LP0 1 µH, CP01 47 µF, CFB0 10 µF, RDM0 33 mΩ, CF00–04 10 µF each, CF05 4.7 µF and CF06 2.2 µF. CFF0 680 pF across 3.3 kΩ. Confirm the input retains ≥5 µF at 5 V."
      } else if s.rev() == "P" {
        "TPS62A02APDDCR · LP0 1 µH. CP01 and CFB0 22 µF each, CF00–06 10 µF each, RDM0 33 mΩ, CFF0 820 pF. HOLD · distributed 114 µF exceeds the converter’s 47 µF design range. Verify stability and startup."
      } else if s.rev() == "O" {
        "TPS62A02APDDCR · LP0 1 µH. CP01 4.7 µF, CFB0 22 µF, RDM0 15 mΩ. CF00–02 4.7 µF, CF03–04 2.2 µF, CF05 1 µF and CF06 470 nF. CFF0 330 pF across RP00."
      } else if s.rev() == "N" {
        "LP0 · 1 µH. CP01 and CFB0 · 10 µF each. CF00–04 · 4.7 µF each. CF05 · 2.2 µF. CF06 · 1 µF. CFF0 · 100 pF. RDM0 adds 33 mΩ in the CFB0 return, separate from capacitor ESR."
      } else if s.rev() == "M" {
        "LP0 · 1 µH. CP01 and CFB0 · 10 µF each. CF00–03 · 4.7 µF each. CF04–06 · 2.2 µF each. CFF0 · 47 pF across RP00."
      } else {
        "LP0 changes from 1 to 2.2 µH. CP01 and CFB0 each use 22 µF. Six local parts use 470 nF and CF04 keeps 100 nF."
      }) +
      " Values below include estimated DC bias. Select a pad to inspect its leads.",
    ),
    table([
      thead([
        tr([
          th("Part"),
          th(t1_previous(s.rev()) + " → " + s.rev() + " · µF"),
          th("ESR · mΩ"),
          th("ESL · nH"),
          th("Via pair · nH"),
          th("Leads · nH"),
        ]),
      ]),
      tbody(
        s.current().branches
        .filter(b => b.id.has_prefix("C"))
        .map(b => {
          let a = s.prior().branches
            .iter()
            .find_first(v => v.id == b.id)
            .unwrap()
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
    div(
      class="t1-quick",
      [
        ..if s.regulator is Some(_) {
          [
            button(on_click=emit(SetT1("inspect", "U30:6")), "U30 · FB0 →"),
            button(
              on_click=emit(SetT1("inspect", "RP00:1")),
              "RP00 · FP10 →",
            ),
          ]
        } else {
          []
        },
        ..if s.rdm_mohm is Some(_) {
          [
            button(
              on_click=emit(SetT1("inspect", "RDM0:2")),
              "RDM0 · DAMP0 →",
            ),
          ]
        } else {
          []
        },
        ..if s.rev() != "L" {
          [button(on_click=emit(SetT1("inspect", "CFF0:2")), "CFF0 · FB0 →")]
        } else {
          []
        },
        button(on_click=emit(SetT1("inspect", "LP0:2")), "LP0 →"),
        button(on_click=emit(SetT1("inspect", "TP_OUT0:1")), "TP_OUT0 →"),
        button(on_click=emit(SetT1("view", "scope")), "Simulate FP10 →"),
      ],
    ),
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
  bands : (@power.PdnBand, @power.PdnBand)?
  ripple20 : (Double, Double)?
  start : @power.BuckStart?
  start_cursor : Int32
  detail : T1LowSweep?
  zoom : Bool
}

///|
fn T1Instrument::new(s : T1Pdn) -> T1Instrument {
  let d = s.drive
  let parts = [
    dial("idle", "Idle", "A", d.idle, 0.3, 1.8),
    dial("high", "High", "A", d.high, 0.3, 1.8),
    dial("rise", "Rise & fall", "ns", d.rise_ns, 10, 2000),
    dial("phase", "PWM phase", "°", 0, 0, 360),
    dial(
      "pole",
      if s.rev() == "O" {
        "O response"
      } else {
        "Source response"
      },
      "ns",
      d.response_ns,
      100,
      3000,
    ),
    dial("via", "Via L", "×", 1, 0.1, 4),
    dial("plane", "Plane R + L", "×", 1, 0.1, 4),
    dial("esr", "Cap ESR", "×", 1, 0.1, 4),
    dial("esl", "Cap ESL", "×", 1, 0.1, 4),
    dial("retain", "Effective C", "×", 1, 0.1, 1.25),
    dial("budget", "AC allowance", "mV", 20, 1, 100),
    dial("LP0", s.rev() + " · LP0", "µH", s.current().lp_uh, 0.5, 4),
  ]
  if s.cff_pf is Some(pf) {
    parts.push(
      dial(
        "CFF0",
        s.rev() + " · CFF0",
        "pF",
        pf,
        0,
        if s.regulator is Some(_) {
          1000
        } else {
          220
        },
      ),
    )
  }
  if s.rdm_mohm is Some(r) {
    parts.push(dial("RDM0", s.rev() + " · RDM0", "mΩ", r, 0, 150))
  }
  if s.regulator is Some(r) {
    if s.rev() == "O" {
      parts.push(
        dial(
          "prior-pole",
          "N response",
          "ns",
          s.reference_drive.unwrap().response_ns,
          100,
          3000,
        ),
      )
    }
    let prefix = if s.rev() == "P" { "Both · " } else { s.rev() + " · " }
    parts.push(dial("RP00", prefix + "RP00", "Ω", r.upper_ohm, 1000, 10000))
    parts.push(dial("RP01", prefix + "RP01", "Ω", r.lower_ohm, 1000, 10000))
    parts.push(dial("ref", prefix + "VFB", "mV", r.ref_v * 1000, 580, 620))
    parts.push(dial("leak", prefix + "FB bias", "nA", r.leak_na, -100, 100))
    parts.push(dial("pwm", prefix + "PWM", "MHz", r.pwm_mhz, 1, 4))
    if s.rev() == "Q" {
      parts.push(dial("slope", "Q · DC slope", "mΩ", 0.51, 0.1, 12))
      parts.push(dial("tau", "Q · DC recovery", "µs", 4, 0.1, 50))
      parts.push(dial("delay", "Q · EN delay", "µs", 200, 135, 520))
      parts.push(dial("ramp", "Q · ramp to PG", "µs", 1300, 800, 1800))
      parts.push(dial("threshold", "Q · PG rise", "%", 95, 92, 98))
      parts.push(dial("p-cold", "P · cold limit", "±", 0, -1, 1))
    }
  }
  for b in s.current().branches {
    if b.id.has_prefix("C") {
      parts.push(
        dial(b.id, s.rev() + " · " + b.id, "µF", scope_round(b.uf), 0, 50),
      )
    }
  }
  let lab : ScopeDesk = {
    integrity: false,
    elf_rail: false,
    frequency: if s.regulator is Some(_) {
      182
    } else if s.rev() == "N" {
      170
    } else if s.rev() == "M" {
      162
    } else {
      144
    },
    spans: {},
    bench: Bench::new(PowerStudy::new()),
    rail: "FP10",
    title: "Rev " + s.rev(),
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
    cursor: if s.rev() == "M" {
      14400
    } else {
      3600
    },
  }
  let inst : T1Instrument = {
    study: s,
    lab,
    before: s.before,
    after: s.after,
    sweep: None,
    bands: None,
    ripple20: None,
    start: None,
    start_cursor: 1500,
    detail: None,
    zoom: s.rdm_mohm is Some(_),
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
  let prior = t.study.prior()
  let current : @power.Pdn = {
    load_mohm: v.get("slope"),
    restoration_us: v.get("tau"),
    lp_uh: v["LP0"],
    branches: t.study.current().branches
    .filter(b => !v.contains(b.id) || v[b.id] > 0)
    .map(b => if b.id.has_prefix("C") { { ..b, uf: v[b.id], } } else { b }),
  }
  guard current.branches.any(b => b.id == "CP01") else {
    raise @power.Invalid("Keep CP01 fitted at the converter output.")
  }
  let rate = if drive.rise_ns < 30 { 1200 } else { 600 }
  let probe_fb = t.study.rev() != "L"
  let probe_bulk = t.study.rdm_mohm is Some(_)
  let regulator = t.study.regulator.map(_ => t1_o_source(v))
  if regulator is Some(r) {
    guard (Some(r.setpoint()) catch { _ => None }) is Some(_) else {
      raise @power.Invalid(
        "Check RP00 / RP01. Use a setpoint within 0.85–1.15 V.",
      )
    }
  }
  let prior_drive = {
    ..drive,
    response_ns: v.get("prior-pole").unwrap_or(drive.response_ns),
  }
  let current = if t.study.rdm_mohm is Some(r) {
    current.bulk_resistor(r, v["RDM0"])
  } else {
    current
  }
  let reference = t.study.reference_pf.unwrap_or(0)
  let previous_regulator = if t.study.rev() == "Q" {
    Some(t1_q_prior(t.study.prior_regulator.unwrap(), v["p-cold"]))
  } else if t.study.rev() == "P" {
    regulator
  } else {
    None
  }
  let cff_pf = v.get("CFF0").unwrap_or(0)
  let (held, before) = prior.simulate(
    prior_drive,
    regulator=previous_regulator,
    rate~,
    cff_pf=reference,
    probe_fb~,
    probe_bulk~,
  )
  let (trace, after) = current.simulate(
    drive,
    regulator~,
    rate~,
    cff_pf~,
    probe_fb~,
    probe_bulk~,
  )
  if probe_bulk {
    held.signals["RDM0 drop"] = held.signals["CFB0 current"].map(i => {
      if t.study.rev() == "P" {
        i * 0.015
      } else if regulator is Some(_) {
        i * 0.033
      } else {
        0.0
      }
    })
    trace.signals["RDM0 drop"] = trace.signals["CFB0 current"].map(i => {
      i * v["RDM0"] / 1000
    })
  }
  let sweep = Some(
    (
      current.sweep(drive, v["budget"], cff_pf~, regulator~),
      prior.sweep(
        prior_drive,
        v["budget"],
        cff_pf=reference,
        regulator=previous_regulator,
      ),
    ),
  )
  let bands = if probe_fb {
    Some(
      (
        prior.band(prior_drive, cff_pf=reference, regulator=previous_regulator),
        current.band(drive, cff_pf~, regulator~),
      ),
    )
  } else {
    None
  }
  let cursor = lab.cursor * rate / lab.trace.map(a => a.rate).unwrap_or(600)
  {
    ..t,
    before,
    after,
    sweep,
    bands,
    start: if t.study.rev() == "Q" {
      let near = v["CP01"] * drive.retain
      Some(
        @power.buck_start(
          after.effective_uf,
          near,
          drive.high,
          current.lp_uh,
          regulator.unwrap(),
          delay_us=v["delay"],
          ramp_us=v["ramp"],
          pg=v["threshold"] / 100,
        ),
      )
    } else {
      None
    },
    ripple20: if previous_regulator is Some(r) {
      Some(
        (
          prior.pwm_ripple_mv(prior_drive, r, reference),
          current.pwm_ripple_mv(drive, regulator.unwrap(), cff_pf),
        ),
      )
    } else {
      None
    },
    detail: if probe_bulk {
      let (m, base) = prior.low_sweep(
        prior_drive,
        regulator=previous_regulator,
        v["budget"],
        cff_pf=reference,
      )
      let (n, actual) = current.low_sweep(
        drive,
        v["budget"],
        cff_pf~,
        regulator~,
      )
      Some({ m, n, base, actual, })
    } else {
      None
    },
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
  if k == "startup-cursor" {
    let n = @string.parse_int(v) catch { _ => return t }
    return { ..t, start_cursor: n.clamp(min=0, max=2600), }
  }
  if k == "reset" {
    return T1Instrument::new(t.study)
  }
  if k == "preset" && t.study.rev() != "L" {
    guard t1_pdn_preset(t.study.rev(), v) is Some(edits) else { return t }
    let rate = lab.trace.map(a => a.rate).unwrap_or(600)
    let load = t.study.rdm_mohm is Some(_) && v != "heavy"
    let next = {
      ..t,
      lab: {
        ..lab,
        edits,
        span: 12,
        cursor: (if load { 6 } else { 24 }) * rate,
        frequency: if t.zoom && t.study.regulator is Some(_) {
          182
        } else if t.zoom {
          170
        } else if t.study.rdm_mohm is Some(_) {
          117
        } else {
          162
        },
      },
    }
    return next.update("run", "")
  }
  if k == "range" && t.detail is Some(_) {
    let zoom = v == "low"
    return {
      ..t,
      zoom,
      lab: {
        ..lab,
        frequency: if zoom {
          if t.study.regulator is Some(_) {
            182
          } else {
            170
          }
        } else {
          117
        },
      },
    }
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
    "scope-frequency" =>
      { ..lab, frequency: n.clamp(min=0, max=if t.zoom { 400 } else { 240 }), }
    "mode" => { ..lab, integrity: v == "z", }
    "csv" if !lab.dirty && lab.trace is Some(a) && lab.held is Some(b) => {
      let signals : Map[String, Array[Double]] = Map([])
      let rev = t.study.rev()
      let prev = t1_previous(rev)
      for name, ys in a.signals {
        signals[name + " " + prev] = b.signals[name]
        signals[name + " " + rev] = ys
      }
      pcb_download(
        "FP10-" + prev + "-" + rev + "-simulation.csv",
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
  let rev = t.study.rev()
  let prev = t1_previous(rev)
  let run = "Run " + prev + " + " + rev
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
  fn preset(id : String, label : String) -> Html {
    let active = Some(lab.edits) == t1_pdn_preset(rev, id)
    button(
      attrs=attrs([("aria-pressed", active.to_string())]),
      on_click=emit(Probe("preset", id)),
      label,
    )
  }
  section(
    class="t1-scroll t1-pdn",
    [
      div(class="t1-compare-title", [
        h2("FP10 · Virtual scope"),
        code(prev + " → " + rev + "   /   Simulation · board side of U22"),
      ]),
      ..if rev == "Q" {
        [
          div(class="t1-quick", [
            preset("step", "1.4 A step"),
            preset("heavy", "Release"),
            preset("reduced", "50% C"),
            preset("cold-low", "Cold low"),
            preset("cold-high", "Cold high"),
            preset("mixed", "Mixed high"),
            preset("fast-start", "Fast startup"),
            preset("slow-start", "Slow startup"),
            preset("steady", "Hold 1.4 A"),
          ]),
          div(class="t1-quick", [
            span("Replay limits"),
            preset("worst-low", "Minimum"),
            preset("worst-high", "Maximum"),
            preset("delay", "2000 ns"),
            preset("slope-limit", "4 mΩ"),
          ]),
          p(
            "Q · TPS628503 · independent dividers. Cold uses 50% C, 20 ns edges and 1600 ns response. P retains its own 2.4 MHz source. The voltage window applies after startup.",
          ),
          ..if !lab.dirty && t.start is Some(start) {
            [t1_q_start(emit, start, t.start_cursor)]
          } else {
            []
          },
        ]
      } else if rev == "P" {
        [
          div(class="t1-quick", [
            preset("step", "1.4 A step"),
            preset("heavy", "Release"),
            preset("reduced", "50% C"),
            preset("stress", "Slow · 1600 ns"),
            preset("cold-low", "Cold low"),
            preset("cold-high", "Cold high"),
            preset("mixed", "Mixed high"),
            preset("screened", "Screened high"),
          ]),
          p(
            "Cold uses 50% effective C, 20 ns edges and 1600 ns response. Mixed high requires divider screening. HOLD · 114 µF exceeds U30’s 47 µF design range.",
          ),
        ]
      } else if rev == "O" {
        [
          div(class="t1-quick", [
            preset("step", "1.4 A step"),
            preset("heavy", "Release"),
            preset("reduced", "75% C"),
            preset("equal", "Equal delay"),
            preset("stress", "Combined stress"),
            preset("lower", "Low limit"),
            preset("upper", "High limit"),
          ]),
        ]
      } else if rev == "N" {
        [
          div(class="t1-quick", [
            span("Load presets"),
            preset("step", "1.4 A step"),
            preset("heavy", "1.4 A release"),
            preset("small-ac", "Reduced C"),
            preset("bypass", "RDM0 short"),
            preset("stress", "Combined stress"),
          ]),
        ]
      } else if rev == "M" {
        [
          div(class="t1-quick", [
            span("Load presets"),
            preset("heavy", "1.4 A release"),
            preset("nominal", "1 A release"),
            preset("open", "1.4 A · CFF0 off"),
            preset("stress", "Combined stress"),
          ]),
        ]
      } else {
        []
      },
      group(0, 4),
      details(
        [
          summary("Parasitics, converter and capacitor values"),
          ..if rev == "P" {
            [
              div(class="t1-quick", [
                preset("fast", "500 ns"),
                preset("lower", "Warm low"),
                preset("upper", "Warm high"),
                preset("paired-low", "Paired low"),
                preset("paired-high", "Paired high"),
                preset("beyond", "Cold high · 2400 ns"),
              ]),
            ]
          } else if rev == "O" {
            [
              p(
                "N uses 1.5 MHz. O defaults to 2.4 MHz. The default delays assume 1.2 PWM cycles. Equal delay sets both to 800 ns. Limits include divider, reference and leakage errors with combined stress.",
              ),
              div(class="t1-quick", [
                preset("cold-low", "−40 °C low"),
                preset("cold-high", "−40 °C high"),
                preset("paired-low", "Paired low"),
                preset("paired-high", "Paired high"),
              ]),
            ]
          } else {
            []
          },
          p(
            "Common multipliers apply to both boards. Adjust " +
            rev +
            " components below using effective capacitance. Set a bypass to zero to remove it from this run.",
          ),
          group(4, 11),
          group(11, lab.parts.length()),
        ],
      ),
      div(class="t1-quick", [
        button(on_click=emit(Probe("run", "")), run),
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
            run + " to apply the new inputs."
          },
        )
      } else if lab.trace is Some(a) && t.sweep is Some(full) {
        let (z, base) = if t.zoom && t.detail is Some(q) {
          (q.actual, q.base)
        } else {
          full
        }
        div(
          [
            if lab.integrity && t.bands is Some((x, y)) {
              if t.study.regulator is Some(_) && t.detail is Some(q) {
                t1_o_band(
                  q.m,
                  q.n,
                  q.base.milliohms[182],
                  q.actual.milliohms[182],
                  q.actual.peaks.length(),
                  x,
                  y,
                  z.target,
                  rev~,
                )
              } else if t.detail is Some(q) {
                t1_n_band(q.m, q.n, x, y, z.target)
              } else {
                t1_band_summary(x, y, z.target)
              }
            } else if t.study.regulator is Some(_) {
              t1_o_voltage(t.before, t.after, rev~)
            } else {
              t1_pdn_summary(t.before, t.after, rev~)
            },
            ..if t.ripple20 is Some((x, y)) && !lab.integrity {
              [
                p(
                  "20 MHz steady PWM ripple · " +
                  pi_round3(x) +
                  " → " +
                  pi_round3(y) +
                  " mV p–p. Harmonic estimate. Voltage limits use unfiltered samples.",
                ),
              ]
            } else {
              []
            },
            ..if rev == "N" && !lab.integrity {
              [t1_n_reference(t.after)]
            } else {
              []
            },
            div(class="sc-stage", [
              if lab.integrity {
                div(class="sc-screen", [
                  pi_plot(
                    scope,
                    z,
                    base,
                    lab.frequency,
                    fp10=true,
                    reference=prev,
                    linear=t.zoom,
                  ),
                  span(
                    if z.first_over is Some(i) {
                      "First sample above target · " + pi_frequency(z.hz[i])
                    } else if z.target is None {
                      "Choose a nonzero step for an impedance target."
                    } else {
                      rev + " stays within the sampled budget."
                    },
                  ),
                  div(
                    class="sc-time",
                    [
                      ..if t.detail is Some(q) {
                        [
                          button(
                            class="sc-edge",
                            on_click=emit(
                              Probe(
                                "range",
                                if t.zoom {
                                  "full"
                                } else {
                                  "low"
                                },
                              ),
                            ),
                            if t.zoom {
                              "Full spectrum"
                            } else {
                              "100–500 kHz"
                            },
                          ),
                          ..if t.zoom {
                            [
                              button(
                                class="sc-edge",
                                on_click=emit(
                                  Probe(
                                    "scope-frequency",
                                    if t.study.regulator is Some(_) {
                                      "182"
                                    } else {
                                      "170"
                                    },
                                  ),
                                ),
                                if t.study.regulator is Some(_) {
                                  "282 kHz"
                                } else {
                                  "270 kHz"
                                },
                              ),
                              button(
                                class="sc-edge",
                                on_click=emit(
                                  Probe(
                                    "scope-frequency",
                                    q.base.peak.to_string(),
                                  ),
                                ),
                                prev + " max · " + pi_frequency(q.m.peak_hz),
                              ),
                            ]
                          } else {
                            []
                          },
                        ]
                      } else if rev == "M" {
                        [
                          button(
                            class="sc-edge",
                            on_click=emit(Probe("scope-frequency", "162")),
                            "L reference · 2.371 MHz",
                          ),
                        ]
                      } else {
                        []
                      },
                      span(
                        if z.peaks.is_empty() {
                          rev + " · no interior peaks"
                        } else {
                          rev + " peaks"
                        },
                      ),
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
              "Idle mean · 2–6 µs. Dip · 6–24 µs. Ripple · 20–24 µs. Release rise · 24–36 µs. " +
              rev +
              " range · " +
              scope_text(t.after.minimum_v) +
              "–" +
              scope_text(t.after.maximum_v) +
              " V.",
            ),
            ..if t.detail is Some(_) {
              [t1_n_loss(a, lab, rev~)]
            } else {
              []
            },
            ..if rev != "L" {
              [
                p(
                  "Source peak · " +
                  pi_round3(t.before.peak_a) +
                  " → " +
                  pi_round3(t.after.peak_a) +
                  (if t.study.regulator is Some(_) {
                    " A. " +
                    rev +
                    " samples LP0 out through RP00 / RP01. The pink lines mark 980 and 1050 mV at U22."
                  } else {
                    " A. FB0 uses the 20 kΩ / 30 kΩ divider, sampled at LP0 out. Set CFF0 to 0 pF to open the feed-forward path."
                  }),
                ),
              ]
            } else {
              []
            },
            p(
              "CP01 and CFB0 show the plane at their supply vias. Assumed 5 V input, " +
              (if t.study.regulator is Some(_) {
                "forced PWM"
              } else {
                "1.5 MHz PWM"
              }) +
              " and averaged feedback. Verify loop response, anti-resonance and load on hardware. Package and die are excluded.",
            ),
          ],
        )
      } else {
        p("Run to capture FP10.")
      },
      ..if t.study.cold is Some(rows) {
        [t1_q_cold(rows)]
      } else {
        []
      },
      ..if t.study.q_sensitivity is Some(rows) {
        [t1_q_checks(rows)]
      } else {
        []
      },
      ..if t.study.envelopes is Some(rows) {
        [t1_o_windows(rows, rev~)]
      } else {
        []
      },
      ..if t.study.delay_scan is Some(rows) {
        [t1_p_scan(rows)]
      } else {
        []
      },
      ..if t.study.mixed is Some(rows) {
        [t1_p_mixed(rows)]
      } else {
        []
      },
      t1_pdn_parts(emit, t.study),
      div(class="t1-quick", [
        button(on_click=emit(SetT1("view", "compare")), "Compare boards"),
        t1_download("compare.json", "Simulation + sensitivity", rev~),
      ]),
    ],
  )
}
