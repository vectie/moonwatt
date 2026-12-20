///|
#derive(Eq, FromJson)
struct T1Delay {
  ns : Int32
  percent : Int32
  low : T1WindowStats
  high : T1WindowStats
  margin_mv : Double
  band : @power.PdnBand
  low_band : @power.PdnLowBand
}

///|
fn t1_p_preset(id : String) -> Map[String, String]? {
  match id {
    "fast" => Some({ "pole": "500" })
    "step" | "heavy" => t1_o_preset(id)
    "reduced" => Some({ "retain": "0.5" })
    _ => {
      let source = match id {
        "beyond" | "mixed" => "cold-high"
        "screened" => "paired-high"
        _ => id
      }
      guard t1_o_preset(source) is Some(v) else { return None }
      v.remove("prior-pole")
      v["retain"] = "0.5"
      if id == "beyond" {
        v["pole"] = "2400"
      }
      if id == "mixed" || id == "screened" {
        v["plane"] = "1"
        v["esr"] = "1"
      }
      Some(v)
    }
  }
}

///|
fn t1_p_scan(rows : Array[T1Delay]) -> Html {
  details([
    summary("Cold limits · response time × effective capacitance"),
    p(
      "Rev P · 32 PWM phases at each divider extreme, 20 ns edges and stressed parasitics. Headroom is the smaller distance to 980 or 1050 mV. Negative values indicate a violation. 2000 ns extends beyond the design sweep.",
    ),
    table(class="t1-o-scan", [
      thead([
        tr(
          [
            "Response", "C left", "Min mV", "Max mV", "Headroom mV", "100–500 kHz",
            "1–5 MHz", "Phase margin",
          ].map(s => th(s)),
        ),
      ]),
      tbody(
        rows.map(r => {
          tr([
            td(r.ns.to_string() + " ns"),
            td(r.percent.to_string() + "%"),
            td(pi_round3(r.low.minimum_v.min(r.high.minimum_v) * 1000)),
            td(pi_round3(r.low.maximum_v.max(r.high.maximum_v) * 1000)),
            td(
              pi_round3(r.margin_mv) +
              (if r.margin_mv < 0 { " · Outside" } else { "" }),
            ),
            td(pi_round3(r.low_band.peak_mohm) + " mΩ"),
            td(pi_round3(r.band.peak_mohm) + " mΩ"),
            td(pi_round3(r.band.margin_deg) + "°"),
          ])
        }),
      ),
    ]),
    p(
      "Use Cold low or Cold high, edit Source response and Effective C, then Run O + P. The scope shows one PWM phase.",
    ),
  ])
}

///|
fn t1_p_heading(emit : @rabbita.Emit[T1Msg], s : T1Pdn) -> Html {
  let rows = s.delay_scan.unwrap()
  let mixed = s.mixed.unwrap()
  let mv = mixed
    .filter(t => t.paired)
    .fold(init=1000.0, fn(x, r) { x.min(r.margin_mv) })
  let prior = s.band_o.unwrap()
  let current = s.band_p.unwrap()
  div([
    div(class="t1-compare-title", [
      h2("Rev P · cold load limits"),
      button(on_click=emit(SetT1("view", "scope")), "Open virtual scope →"),
    ]),
    code(
      "O → P   /   Simulated 0.4 → 1.4 → 0.4 A · 50 ns · 800 ns response · 0° PWM",
    ),
    t1_o_voltage(s.before, s.after, rev="P"),
    div(class="t1-pdn-metrics", [
      t1_o_pair("1–5 MHz max", prior.peak_mohm, current.peak_mohm, "mΩ"),
      t1_o_pair("At 2.37 MHz", prior.at_237_mohm, current.at_237_mohm, "mΩ"),
      t1_o_pair("At 282 kHz", s.at_282_o.unwrap(), s.at_282_p.unwrap(), "mΩ"),
      div(class=if mv < 0 { "t1-pdn-higher" } else { "" }, [
        span("Paired · cold headroom"),
        strong(pi_round3(mv) + " mV"),
      ]),
    ]),
    p(
      "HOLD · 2 of 16 cold combinations exceed 1050 mV without ratio screening. Distributed 114 µF exceeds U30’s 47 µF design range. Verify startup, PG0, capacitance and stability on hardware.",
    ),
    t1_p_mixed(mixed),
    t1_p_scan(rows),
    t1_o_windows(s.envelopes.unwrap(), rev="P"),
    details([
      summary("Wideband impedance and loop gain"),
      t1_band_summary(prior, current, Some(20)),
    ]),
  ])
}

///|
#derive(Eq, FromJson)
struct T1Mixed {
  paired : Bool
  drive : @power.PdnDrive
  low : T1WindowStats
  high : T1WindowStats
  margin_mv : Double
}

///|
fn t1_p_mixed(rows : Array[T1Mixed]) -> Html {
  let pairs = rows.filter(t => t.paired)
  let raw = rows.filter(t => !t.paired)
  fn voltage(v : Double) -> String {
    pi_round3(v * 1000) +
    (if v < 0.98 || v > 1.05 { " · Outside" } else { "" })
  }
  details([
    summary(
      "Cold · 16 parasitic combinations with and without ratio screening",
    ),
    p(
      "50% effective C · 1600 ns · 20 ns edges. Min and max in mV across both limits and 32 phases. Screen RP00 / RP01 to within 0.05% of 3600 / 4990 over temperature. Use Mixed high and Screened high to replay the worst combination at one phase.",
    ),
    table(class="t1-o-scan", [
      thead([
        tr(
          [
            "Plane ×", "Via ×", "ESL ×", "ESR ×", "Raw min", "Raw max", "Paired min",
            "Paired max",
          ].map(s => th(s)),
        ),
      ]),
      tbody(
        pairs.mapi((i, x) => {
          let d = x.drive
          let y = raw[i]
          tr([
            td(pi_round3(d.plane)),
            td(pi_round3(d.via)),
            td(pi_round3(d.esl)),
            td(pi_round3(d.esr)),
            td(voltage(y.low.minimum_v)),
            td(voltage(y.high.maximum_v)),
            td(voltage(x.low.minimum_v)),
            td(voltage(x.high.maximum_v)),
          ])
        }),
      ),
    ]),
  ])
}
