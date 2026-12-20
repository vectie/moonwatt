///|
#derive(Eq, FromJson)
struct T1Window {
  id : String
  stats : T1WindowStats
  interior_peaks : Int32
  in_window : Bool
  at_282 : Double
}

///|
#derive(Eq, FromJson)
struct T1WindowStats {
  samples : Int32
  minimum_v : Double
  maximum_v : Double
  phase_deg : Double
  dip_mv : Double
  overshoot_mv : Double
  ripple_mv : Double
}

///|
#derive(Eq, FromJson)
struct T1Retention {
  percent : Int32
  effective_uf : Double
  low : T1WindowStats
  high : T1WindowStats
  cold_low : T1WindowStats
  cold_high : T1WindowStats
}

///|
fn t1_o_source(v : Map[String, Double]) -> @power.PdnRegulator {
  {
    upper_ohm: v["RP00"],
    lower_ohm: v["RP01"],
    ref_v: v["ref"] / 1000,
    leak_na: v["leak"],
    pwm_mhz: v["pwm"],
  }
}

///|
fn t1_o_preset(id : String) -> Map[String, String]? {
  match id {
    "step" => Some({})
    "heavy" => Some({ "high": "1.4" })
    "reduced" => Some({ "retain": "0.75" })
    "equal" => Some({ "pole": "800" })
    "stress"
    | "lower"
    | "upper"
    | "cold-low"
    | "cold-high"
    | "paired-low"
    | "paired-high" => {
      let edits = t1_m_preset("stress").unwrap()
      edits["prior-pole"] = "1600"
      if id != "stress" {
        let paired = id.has_prefix("paired")
        let cold = id.has_prefix("cold") || paired
        let sign = if id == "lower" || id.has_suffix("-low") {
          -1.0
        } else {
          1.0
        }
        let spread = sign * (if cold { 0.002125 } else { 0.003 })
        edits["RP00"] = scope_round(3600 * (1 + spread)).to_string()
        edits["RP01"] = scope_round(
          4990 *
          (if paired { (1 + spread) / (1 + sign * 0.0005) } else { 1 - spread }),
        ).to_string()
        edits["ref"] = (600.0 + sign * (if cold { 9 } else { 6 })).to_string()
        edits["leak"] = (sign * 100).to_string()
      }
      Some(edits)
    }
    _ => None
  }
}

///|
fn t1_o_pair(
  label : String,
  a : Double,
  b : Double,
  unit : String,
  miss~ : Bool = false,
) -> Html {
  div(class=if miss { "t1-pdn-higher" } else { "" }, [
    span(label),
    strong(pi_round3(a) + " → " + pi_round3(b) + " " + unit),
  ])
}

///|
fn t1_o_voltage(
  a : @power.PdnStats,
  b : @power.PdnStats,
  rev~ : String = "O",
) -> Html {
  let below = b.minimum_v < 0.98
  let above = b.maximum_v > 1.05
  div([
    div(class="t1-pdn-metrics", [
      t1_o_pair(
        if below {
          "Minimum · below 980 mV"
        } else {
          "Minimum"
        },
        a.minimum_v * 1000,
        b.minimum_v * 1000,
        "mV",
        miss=below,
      ),
      t1_o_pair(
        if above {
          "Maximum · above 1050 mV"
        } else {
          "Maximum"
        },
        a.maximum_v * 1000,
        b.maximum_v * 1000,
        "mV",
        miss=above,
      ),
      t1_o_pair(
        "Release rise",
        a.overshoot_mv,
        b.overshoot_mv,
        "mV",
        miss=b.overshoot_mv > a.overshoot_mv,
      ),
      t1_o_pair(
        "Ripple · p–p",
        a.ripple_mv,
        b.ripple_mv,
        "mV",
        miss=b.ripple_mv > a.ripple_mv,
      ),
    ]),
    p(
      rev +
      " · " +
      (if below || above {
        "Outside 980–1050 mV"
      } else {
        "Within 980–1050 mV"
      }) +
      " in this run. Dip " +
      pi_round3(b.dip_mv) +
      " mV from " +
      pi_round3(b.idle_v * 1000) +
      " mV idle. Effective C " +
      pi_round3(b.effective_uf) +
      " µF.",
    ),
  ])
}

///|
fn t1_o_band(
  a : @power.PdnLowBand,
  b : @power.PdnLowBand,
  x : Double,
  y : Double,
  count : Int32,
  prior : @power.PdnBand,
  current : @power.PdnBand,
  target : Double?,
  rev~ : String = "O",
) -> Html {
  fn over(z : Double) -> Bool {
    target is Some(t) && z > t
  }
  div([
    div(class="t1-pdn-metrics", [
      t1_o_pair("At 282 kHz", x, y, "mΩ", miss=over(y)),
      t1_o_pair(
        if over(b.peak_mohm) {
          "Band max · over"
        } else {
          "Band max"
        },
        a.peak_mohm,
        b.peak_mohm,
        "mΩ",
        miss=over(b.peak_mohm),
      ),
      t1_o_pair("Max location", a.peak_hz / 1000, b.peak_hz / 1000, "kHz"),
      div([
        span(rev + " · interior peaks"),
        strong(count.to_string() + " in 100–500 kHz"),
      ]),
    ]),
    p(
      "1 kHz spacing. Endpoints count toward the maximum. " +
      (if target is Some(t) {
        "AC target " + pi_round3(t) + " mΩ."
      } else {
        "No load change."
      }),
    ),
    details([
      summary("Wideband impedance and loop gain"),
      t1_band_summary(prior, current, target),
    ]),
  ])
}

///|
fn t1_o_windows(rows : Array[T1Window], rev~ : String = "O") -> Html {
  details([
    summary("32 PWM phases · minimum and maximum by corner"),
    table(class="t1-o-scan", [
      thead([
        tr(
          [
            "Run", "Min mV", "Max mV", "Min phase", "Dip mV", "Rise mV", "Ripple mV",
            "282 kHz · mΩ", "Peaks", "Window",
          ].map(s => th(s)),
        ),
      ]),
      tbody(
        rows.map(item => {
          let e = item.stats
          tr([
            td(item.id),
            td(pi_round3(e.minimum_v * 1000)),
            td(pi_round3(e.maximum_v * 1000)),
            td(pi_round3(e.phase_deg) + "°"),
            td(pi_round3(e.dip_mv)),
            td(pi_round3(e.overshoot_mv)),
            td(pi_round3(e.ripple_mv)),
            td(pi_round3(item.at_282)),
            td(item.interior_peaks.to_string()),
            td(if item.in_window { "Inside" } else { "Outside" }),
          ])
        }),
      ),
    ]),
    p(
      if rev == "Q" {
        "32 phases per row. Cold limits include independent divider, reference and leakage errors at 50% effective C, 20 ns edges and 1600 ns response. Mixed uses the same load with nominal plane and ESR."
      } else if rev == "P" {
        "Independent extrema over 32 phases. O and P use 800 ns unless marked. Stress and temperature rows combine 50% C, 20 ns edges and 1600 ns response. The − and + rows include opposite divider, reference and leakage errors. Paired uses a screened divider ratio."
      } else {
        "Independent extrema across 32 phase samples. Reduced C uses 75% of estimated values. Stress holds both response times at 1600 ns. Lower and upper include opposite divider errors, FB leakage and the 0–125 °C reference range. Cold uses the wider limits at −40 °C. Paired assumes the measured RP00 / RP01 ratio tracks within 0.05% over temperature."
      },
    ),
  ])
}

///|
fn t1_o_retention(rows : Array[T1Retention]) -> Html {
  fn voltage(v : Double) -> Html {
    let flag = if v < 0.98 {
      " ↓ Low"
    } else if v > 1.05 {
      " ↑ High"
    } else {
      ""
    }
    td(pi_round3(v * 1000) + flag)
  }
  details([
    summary("Effective capacitance · 50–100% under combined stress"),
    p(
      "Min and max in mV over 32 phases at both tolerance limits. Cold adds the wider reference range and requires a screened divider pair. Each capacitor scales by the same fraction.",
    ),
    table(class="t1-o-scan", [
      thead([
        tr(
          ["Retained", "Effective µF", "Min", "Max", "Cold min", "Cold max"].map(s => {
              th(s)
            },
          ),
        ),
      ]),
      tbody(
        rows.map(r => {
          tr([
            td(r.percent.to_string() + "%"),
            td(pi_round3(r.effective_uf)),
            voltage(r.low.minimum_v.min(r.high.minimum_v)),
            voltage(r.low.maximum_v.max(r.high.maximum_v)),
            voltage(r.cold_low.minimum_v.min(r.cold_high.minimum_v)),
            voltage(r.cold_low.maximum_v.max(r.cold_high.maximum_v)),
          ])
        }),
      ),
    ]),
    p(
      "To replay one phase, choose a limit in Scope, change Effective C and PWM phase, then run N + O.",
    ),
  ])
}

///|
fn t1_o_heading(emit : @rabbita.Emit[T1Msg], s : T1Pdn) -> Html {
  div([
    div(class="t1-compare-title", [
      h2("Rev O · FPGA voltage window"),
      button(on_click=emit(SetT1("view", "scope")), "Open virtual scope →"),
    ]),
    code("N → O   /   Simulated 0.4 → 1.4 → 0.4 A · 50 ns · 0° PWM"),
    t1_o_voltage(s.before, s.after),
    t1_o_band(
      s.low_n.unwrap(),
      s.low_o.unwrap(),
      s.at_282_n.unwrap(),
      s.at_282_o.unwrap(),
      s.interior_peaks.unwrap(),
      s.band_n.unwrap(),
      s.band_o.unwrap(),
      Some(20),
    ),
    t1_o_windows(s.envelopes.unwrap()),
    t1_o_retention(s.retention.unwrap()),
    p(
      "O uses a 1.033 V divider target. The assumed 500 ns response needs measurement. Use Equal delay to compare both boards at 800 ns. Unscreened dividers can exceed 1050 mV in cold stress.",
    ),
  ])
}
