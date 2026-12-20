///|
fn t1_pdn_preset(rev : String, id : String) -> Map[String, String]? {
  if rev == "Q" {
    return t1_q_preset(id)
  }
  if rev == "P" {
    return t1_p_preset(id)
  }
  if rev == "O" {
    return t1_o_preset(id)
  }
  if rev != "N" {
    return t1_m_preset(id)
  }
  match id {
    "step" => Some({})
    "heavy" => Some({ "high": "1.4" })
    "bypass" => Some({ "RDM0": "0" })
    "small-ac" =>
      Some({
        "CP01": "7.5",
        "CFB0": "7.5",
        "CF00": "3.2",
        "CF01": "3.2",
        "CF02": "3.2",
        "CF03": "3.2",
        "CF04": "3.2",
        "CF05": "1.5",
        "CF06": "0.65",
      })
    _ => t1_m_preset(id)
  }
}

///|
fn t1_n_band(
  m : @power.PdnLowBand,
  n : @power.PdnLowBand,
  a : @power.PdnBand,
  b : @power.PdnBand,
  target : Double?,
) -> Html {
  fn z(x : Double) -> String {
    pi_round3(x) + " mΩ"
  }
  fn metric(label : String, x : Double, y : Double) -> Html {
    let over = label != "Above band edges" && target is Some(limit) && y > limit
    div(class=if over { "t1-pdn-higher" } else { "" }, [
      span(if over { label + " · over" } else { label }),
      strong(pi_round3(x) + " → " + z(y)),
    ])
  }
  div([
    div(class="t1-pdn-metrics", [
      metric("At 270 kHz", m.at_270_mohm, n.at_270_mohm),
      metric("Max · 100–500 kHz", m.peak_mohm, n.peak_mohm),
      div([
        span("Peak frequency"),
        strong(pi_frequency(m.peak_hz) + " → " + pi_frequency(n.peak_hz)),
      ]),
      metric("Above band edges", m.excess_mohm, n.excess_mohm),
    ]),
    p(
      (if target is Some(limit) { "Target " + z(limit) + ". " } else { "" }) +
      "1 kHz steps. Excess is measured above the higher band edge. Full spectrum uses logarithmic samples.",
    ),
    details([
      summary("Wideband impedance and loop gain"),
      t1_band_summary(a, b, target),
    ]),
  ])
}

///|
fn t1_n_loss(
  trace : @power.Capture,
  lab : ScopeDesk,
  rev~ : String = "N",
) -> Html {
  let amps = trace.signals["CFB0 current"]
  let drop = trace.signals["RDM0 drop"]
  let mut watts = 0.0
  let mut peak = 0.0
  for i, v in amps {
    peak = peak.max(v.abs())
    watts += v * drop[i]
  }
  let mW = watts * 1000 / amps.length().to_double()
  p(
    rev +
    " · CFB0 branch peak " +
    pi_round3(peak * 1000) +
    " mA. RDM0 " +
    lab.edits.get("RDM0").unwrap_or(if rev == "O" { "15" } else { "33" }) +
    " mΩ · " +
    pi_round3(mW) +
    " mW mean over 36 µs. " +
    (if rev == "Q" {
      "P uses 33 mΩ."
    } else if rev == "P" {
      "O uses 15 mΩ."
    } else if rev == "O" {
      "N uses 33 mΩ."
    } else {
      "M has a direct return. Reduced C estimates small-signal capacitance at 1 V."
    }),
  )
}

///|
#derive(Eq, FromJson)
struct T1Envelope {
  samples : Int32
  phase_deg : Double
  dip_mv : Double
  overshoot_mv : Double
  ripple_mv : Double
}

///|
#derive(Eq)
struct T1LowSweep {
  m : @power.PdnLowBand
  n : @power.PdnLowBand
  base : @power.ImpedanceSweep
  actual : @power.ImpedanceSweep
}

///|
fn t1_n_envelopes(s : T1Pdn) -> Html {
  fn row(title : String, e : T1Envelope) -> Html {
    tr([
      td(title),
      td(pi_round3(e.dip_mv)),
      td(pi_round3(e.phase_deg) + "°"),
      td(pi_round3(e.overshoot_mv)),
      td(pi_round3(e.ripple_mv)),
    ])
  }
  details([
    summary("Worst excursions over 32 PWM phases"),
    table([
      thead([
        tr([
          th("1.4 A"),
          th("Dip · mV"),
          th("Dip phase"),
          th("Release · mV"),
          th("Ripple · mV"),
        ]),
      ]),
      tbody([
        row("M", s.phase_m.unwrap()),
        row("N", s.phase_n.unwrap()),
        row("N · Reduced C", s.phase_small_ac.unwrap()),
      ]),
    ]),
    p(
      "Each column reports its own maximum. Reduced C uses 33.15 µF and exceeds 20 mΩ in the low band. Test the actual parts and converter before release.",
    ),
  ])
}

///|
fn t1_n_reference(b : @power.PdnStats) -> Html {
  p(
    "Dip from " +
    pi_round3(b.idle_v * 1000) +
    " mV idle. Minimum " +
    pi_round3(b.minimum_v * 1000) +
    " mV · " +
    pi_round3((1 - b.minimum_v) * 1000) +
    " mV below 1 V.",
  )
}
