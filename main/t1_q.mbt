///|
#derive(Eq, FromJson)
struct T1Cold {
  mask : Int32
  clock : Double
  low : T1WindowStats
  high : T1WindowStats
  band : @power.PdnBand
  margin_mv : Double
}

///|
fn t1_q_prior(r : @power.PdnRegulator, sign : Double) -> @power.PdnRegulator {
  let e = sign * 0.002125
  {
    ..r,
    upper_ohm: r.upper_ohm * (1 + e),
    lower_ohm: r.lower_ohm * (1 - e),
    ref_v: r.ref_v + sign * 0.009,
    leak_na: sign * 100,
  }
}

///|
fn t1_q_preset(id : String) -> Map[String, String]? {
  match id {
    "step" | "heavy" | "reduced" | "stress" => t1_p_preset(id)
    "fast-start" => Some({ "delay": "135", "ramp": "800", "threshold": "92" })
    "slow-start" => Some({ "delay": "520", "ramp": "1800", "threshold": "98" })
    "steady" => Some({ "idle": "1.4", "high": "1.4", "retain": "0.5" })
    "worst-low" => {
      let v = t1_q_preset("cold-low").unwrap()
      v["esl"] = "1"
      v["pwm"] = "2.025"
      v["phase"] = "281.25"
      Some(v)
    }
    "worst-high" => {
      let v = t1_q_preset("mixed").unwrap()
      v["pwm"] = "2.475"
      v["phase"] = "225"
      Some(v)
    }
    "delay" | "slope-limit" | "cold-low" | "cold-high" | "mixed" => {
      let v = t1_p_preset("stress").unwrap()
      let sign = if id == "cold-high" || id == "mixed" { 1.0 } else { -1.0 }
      if id == "delay" {
        v["pole"] = "2000"
      }
      if id == "slope-limit" {
        v["slope"] = "4"
      }
      v["RP00"] = scope_round(3300.0 * (1 + sign * 0.00115)).to_string()
      v["RP01"] = scope_round(4700.0 * (1 - sign * 0.00115)).to_string()
      v["ref"] = (600.0 + sign * 6).to_string()
      v["leak"] = (sign * 70).to_string()
      v["p-cold"] = sign.to_string()
      if id == "mixed" {
        v["plane"] = "1"
        v["esr"] = "1"
      }
      Some(v)
    }
    _ => None
  }
}

///|
fn t1_q_cold(rows : Array[T1Cold]) -> Html {
  details([
    summary("Cold limits · 16 parasitic combinations × 3 PWM clocks"),
    p(
      "−40 °C assumptions · 50% C · 1.4 A · 20 ns · 1600 ns. Both independent divider extremes and 32 phases per clock. Mask bits 1, 2 and 4 raise plane, via and ESL to 1.5×. Bit 8 halves ESR. Margins are averaged model estimates.",
    ),
    table(class="t1-o-scan", [
      thead([
        tr(
          ["Mask", "MHz", "Min mV", "Max mV", "Headroom mV", "Phase margin"].map(s => {
              th(s)
            },
          ),
        ),
      ]),
      tbody(
        rows.map(r => {
          tr([
            td(r.mask.to_string()),
            td(pi_round3(r.clock)),
            td(pi_round3(r.low.minimum_v.min(r.high.minimum_v) * 1000)),
            td(pi_round3(r.low.maximum_v.max(r.high.maximum_v) * 1000)),
            td(
              pi_round3(r.margin_mv) +
              (if r.margin_mv < 0 { " · Outside" } else { "" }),
            ),
            td(pi_round3(r.band.margin_deg) + "°"),
          ])
        }),
      ),
    ]),
  ])
}

///|
fn t1_q_heading(emit : @rabbita.Emit[T1Msg], s : T1Pdn) -> Html {
  let cold = s.cold.unwrap()
  let a = s.band_p.unwrap()
  let b = s.band_q.unwrap()
  let starts = s.startup.unwrap()
  let margin = cold.fold(init=1000.0, fn(x, r) { x.min(r.margin_mv) })
  let phase = cold.fold(init=180.0, fn(x, r) { x.min(r.band.margin_deg) })
  let peak = starts.fold(init=0.0, fn(x, r) { x.max(r.peak_a) })
  let lo = cold.fold(init=2.0, fn(x, r) {
    x.min(r.low.minimum_v).min(r.high.minimum_v)
  })
  let hi = cold.fold(init=0.0, fn(x, r) {
    x.max(r.low.maximum_v).max(r.high.maximum_v)
  })
  div([
    div(class="t1-compare-title", [
      h2("Rev Q · FPGA startup and regulation"),
      button(on_click=emit(SetT1("view", "scope")), "Open virtual scope →"),
    ]),
    code(
      "P → Q   /   Simulated 0.4 → 1.4 → 0.4 A · 50 ns · 800 ns response · 0° PWM",
    ),
    t1_o_voltage(s.before, s.after, rev="Q"),
    div(class="t1-pdn-metrics", [
      div([
        span("Cold · voltage range"),
        strong(pi_round3(lo * 1000) + "–" + pi_round3(hi * 1000) + " mV"),
      ]),
      div(class=if margin < 0 { "t1-pdn-higher" } else { "" }, [
        span("Cold · unscreened headroom"),
        strong(pi_round3(margin) + " mV"),
      ]),
      div([
        span("Cold · minimum phase margin"),
        strong(pi_round3(phase) + "°"),
      ]),
      div([
        span("Startup · worst peak current"),
        strong(pi_round3(peak) + " A"),
      ]),
      t1_o_pair("1–5 MHz max", a.peak_mohm, b.peak_mohm, "mΩ"),
      t1_o_pair("At 282 kHz", s.at_282_p.unwrap(), s.at_282_q.unwrap(), "mΩ"),
    ]),
    p(
      "TPS628503DRLR · 113.9 µF fitted. The local 47 µF capacitor is modeled at 16 µF after bias and 50% retention. Minimum 10 µF local, maximum 200 µF total. No pair sorting in the cold sweep.",
    ),
    p(
      "HOLD · Verify startup, PG0, effective C and measured loop gain. The 980–1050 mV window applies to regulation after soft start. DC slope and recovery are model assumptions.",
    ),
    details([
      summary("Soft start · 30 cases including 114 µF"),
      p(
        "5.25 V input · 0.8 µH · 2.025 MHz · 1.4 A from startup. Full-scale charging current bound. PG estimates assume valid VIN before enable.",
      ),
      table(class="t1-o-scan", [
        thead([
          tr(
            [
              "Total µF", "Local µF", "PG µs", "PG mV", "Charge mA", "Peak A",
              "C / current",
            ].map(n => th(n)),
          ),
        ]),
        tbody(
          starts.map(r => {
            tr([
              td(pi_round3(r.total_uf)),
              td(pi_round3(r.local_uf)),
              td(pi_round3(r.pg_us)),
              td(pi_round3(r.pg_v * 1000)),
              td(pi_round3(r.charge_a * 1000)),
              td(pi_round3(r.peak_a)),
              td(if r.limited || !r.cap_ok { "Outside" } else { "Inside" }),
            ])
          }),
        ),
      ]),
    ]),
    t1_q_cold(cold),
    t1_q_checks(s.q_sensitivity.unwrap()),
    t1_o_windows(s.envelopes.unwrap(), rev="Q"),
    details([
      summary("Wideband impedance and loop gain"),
      t1_band_summary(a, b, Some(20)),
    ]),
  ])
}

///|
fn t1_q_start(
  emit : @rabbita.Emit[T1Msg],
  s : @power.BuckStart,
  cursor : Int32,
) -> Html {
  let (v, amps, pg) = s.sample(cursor.to_double()) catch {
    _ =>
      return p(
        "Startup estimate unavailable · check current, CP01 ≥ " +
        pi_round3(s.local_min_uf) +
        " µF and total ≤ 200 µF.",
      )
  }
  let x = cursor.to_double()
  let y = 210.0 - v * 175
  let end_y = 210.0 - s.pg_v * 175 * (s.finish_us - s.delay_us) / s.ramp_us
  div([
    div(class="sc-screen t1-start", [
      div(class="t1-quick", [
        strong("Q · Soft start"),
        span("FP10  " + pi_round3(v) + " V"),
        span("Cap  " + pi_round3(amps * 1000) + " mA"),
        span(if pg { "PG0  released" } else { "PG0  low" }),
      ]),
      div(class="sc-graph", [
        div(class="sc-grid", [
          @svg.svg(
            view_box="0 0 2600 240",
            attrs=@svg.Attrs::build().preserve_aspect_ratio("none"),
            [
              @svg.path(
                d="M0 210 H\{s.delay_us} L\{s.finish_us} \{end_y} H2600",
                stroke="#5bedc6",
                stroke_width=2,
                fill="none",
              ),
              @svg.path(
                d="M0 225 H\{s.pg_us} V10 H2600",
                stroke="#ffbc6e",
                stroke_width=2,
                fill="none",
                attrs=@svg.Attrs::build().stroke_dasharray("5 5"),
              ),
              @svg.path(
                d="M\{x} 0 V240",
                stroke="#fff",
                stroke_width=1,
                fill="none",
              ),
              @svg.path(
                d="M\{x-14} \{y} h28",
                stroke="#fff",
                stroke_width=4,
                fill="none",
              ),
            ],
          ),
        ]),
      ]),
      div(class="sc-axis", [
        span("0"),
        span("0.65"),
        span("1.30"),
        span("1.95"),
        span("2.60 ms"),
      ]),
      div(class="sc-slider", [
        code("t  " + cursor.to_string() + " µs"),
        input(
          input_type=Range,
          min=0,
          max=2600,
          value=cursor.to_string(),
          attrs=attrs([("aria-label", "Startup cursor")]),
          on_input=emit.map(v => Probe("startup-cursor", v)),
        ),
      ]),
    ]),
    p(
      "Solid FP10 · dashed PG0 release at " +
      pi_round3(s.pg_us) +
      " µs. Estimated peak " +
      pi_round3(s.peak_a) +
      " A including the high load. Linear ramp from valid VIN. PG0 can release below 980 mV. Check TP_OUT0 and TP_PG0 together.",
    ),
  ])
}

///|
#derive(Eq, FromJson)
struct T1Sensitivity {
  id : String
  low : T1WindowStats
  high : T1WindowStats
  margin_mv : Double
  band : @power.PdnBand
}

///|
fn t1_q_checks(rows : Array[T1Sensitivity]) -> Html {
  details([
    summary("Beyond the design sweep · sensitivity and violations"),
    p(
      "Cold stress at 2.25 MHz, one change per row. DC slope defaults to 0.51 mΩ and recovery to 4 µs. Verify both on hardware.",
    ),
    table(class="t1-o-scan", [
      thead([
        tr(
          ["Change", "Min mV", "Max mV", "Headroom mV", "Phase margin"].map(s => {
            th(s)
          }),
        ),
      ]),
      tbody(
        rows.map(r => {
          tr([
            td(
              match r.id {
                "recovery-2us" => "Recovery 2 µs"
                "recovery-8us" => "Recovery 8 µs"
                "slope-2m" => "DC slope 2 mΩ"
                "slope-4m" => "DC slope 4 mΩ"
                "legacy-12m" => "Legacy 12 mΩ"
                "L-min" => "LP0 0.8 µH"
                "L-max" => "LP0 1.2 µH"
                "delay-2000" => "Response 2000 ns"
                _ => "Effective C " + r.id
              },
            ),
            td(pi_round3(r.low.minimum_v.min(r.high.minimum_v) * 1000)),
            td(pi_round3(r.low.maximum_v.max(r.high.maximum_v) * 1000)),
            td(
              pi_round3(r.margin_mv) +
              (if r.margin_mv < 0 { " · Outside" } else { "" }),
            ),
            td(pi_round3(r.band.margin_deg) + "°"),
          ])
        }),
      ),
    ]),
  ])
}
