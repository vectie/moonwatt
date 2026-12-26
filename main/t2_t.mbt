///|
#derive(Eq, FromJson)
struct TTControl {
  cap_uf : Double
  upper_uf : Double
  passive_k : Double
  leakage_budget_ua : Double
  low_v : Double
  high_v : Double
  sense_ms : Double
  decay_ms : Double
  residual_v : Double
  full_uf : Double
  full_ms : Double
  injected_ms : Double
  max_injection_ua : Double
  rd_ms : Int32
  measured : Bool
}

///|
#derive(Eq, FromJson)
struct TTCorner {
  high : Double
  supply : Double
  ground : Double
  pin : Double
  mask : Int32
  linked_hot : Double
  linked_tj : Double
  linked_pin : Double
  linked_drop : Double
  fallback_hot : Double
  b9_floor : Double
}

///|
#derive(Eq, FromJson)
struct TTStress {
  rc : Double
  junction : Double
  shell : Double
  weak : Double
  screen_ma : Int32
  sink_junction : Double
  sink_hottest : Double
  max_kw : Int32
}

///|
#derive(Eq, FromJson)
struct TTStudy {
  supply_matrix : Array[Array[Double]]
  ground_matrix : Array[Array[Double]]
  control : TTControl
  corners : Array[TTCorner]
  stress : Array[TTStress]
  sweep : Array[SSample]
}

///|
fn tt_complete(d : TTStudy) -> Bool {
  !d.control.measured &&
  d.corners.length() == 4 &&
  d.stress.length() == 4 &&
  d.sweep.length() == 16 &&
  d.sweep.all(t => {
    t.b9_ma.length() == 2 &&
    t.spread_ma.length() == 2 &&
    t.ground_ma.length() == 2
  })
}

///|
fn tt_view(
  rows : Array[RTrial],
  d : TTStudy,
  url : String,
  emit : @rabbita.Emit[T1Msg],
  readings : Array[String],
) -> Array[Html] {
  let c = d.control
  fn change(a : Double, b : Double) {
    td(pi_round3(a) + " → " + pi_round3(b))
  }
  fn pair(x : Array[Double]) {
    change(x[0], x[1])
  }
  let hot = rows[14]
  let weak = rows[9]
  let base = rows[0]
  [
    table([
      thead([tr([th("Simulated corner"), th("Rev S → T")])]),
      tbody([
        tr([
          td("B9 ×2 · VBUS spread · mA"),
          change(weak.prior.spread_ma, weak.now.spread_ma),
        ]),
        tr([
          td("B9 current loss · mA"),
          change(
            (base.prior.supply[3] - weak.prior.supply[3]) * 1000,
            (base.now.supply[3] - weak.now.supply[3]) * 1000,
          ),
        ]),
        tr([
          td("Hot junction · 1.5 A, 50 °C, 20 mΩ · °C"),
          change(50 + hot.prior.rise_k[1], 50 + hot.now.rise_k[1]),
        ]),
      ]),
    ]),
    p(
      "HOLD · 40 mΩ initial contact limit does not guarantee matched pins. Check B12, pegs, slots, mating depth and both plug orientations before ordering.",
    ),
    tt_contacts(d, emit, readings),
    details([
      summary("B9 resistance sweep and four-pin sharing"),
      p(
        "1 A at 25 °C · all other contacts at 10 mΩ. Compare both grids before interpreting small differences.",
      ),
      ss_graph(d.sweep, dual=true),
      table([
        thead([
          tr([
            th("Grid · µm"),
            th("B9 · mΩ"),
            th("B9 · mA · S → T"),
            th("VBUS spread · mA"),
            th("GND spread · mA"),
          ]),
        ]),
        tbody(
          d.sweep.map(s => {
            tr([
              td(s.pitch_um.to_string()),
              td(pi_round3(s.b9_mohm)),
              pair(s.b9_ma),
              pair(s.spread_ma),
              pair(s.ground_ma),
            ])
          }),
        ),
      ]),
      p(
        "All 256 high/low combinations per row at 1 A. Each column reports its own maximum. 10–12 mΩ is a proposed incoming screen. Verify all eight contacts by four-wire measurement after mating and wear.",
      ),
      table([
        thead([
          tr([
            th("Contact range · mΩ"),
            th("VBUS spread · mA"),
            th("GND spread · mA"),
            th("Highest pin · mA"),
            th("Minimum B9 · mA"),
          ]),
        ]),
        tbody(
          d.corners.map(r => {
            tr([
              td("10–" + pi_round3(r.high)),
              td(pi_round3(r.supply)),
              td(pi_round3(r.ground)),
              td(pi_round3(r.pin)),
              td(pi_round3(r.b9_floor)),
            ])
          }),
        ),
      ]),
      p(
        "50 °C ambient · high switch resistance · 20% weaker cooling. Compare 0.9 A without a thermal link and 1.5 A with an added 100 K/W path. The low/high combinations include simultaneous pin mismatches.",
      ),
      table([
        thead([
          tr([
            th("Range · mΩ"),
            th("0.9 A · J33 °C"),
            th("1.5 A · J33 °C"),
            th("U215 °C"),
            th("Peak pin · mA"),
            th("Loop · mV"),
          ]),
        ]),
        tbody(
          d.corners.map(r => {
            tr([
              td("10–" + pi_round3(r.high)),
              td(pi_round3(r.fallback_hot)),
              td(pi_round3(r.linked_hot)),
              td(pi_round3(r.linked_tj)),
              td(pi_round3(r.linked_pin)),
              td(pi_round3(r.linked_drop)),
            ])
          }),
        ),
      ]),
    ]),
    details([
      summary("Reset, source, sink and detach"),
      p(
        "Self-powered USB-C. EN stays low during reset. Require " +
        c.rd_ms.to_string() +
        " ms of Rd and VBUS ≤ 0.8 V before sourcing. Rp, conflicting CC, lost control or a fault removes drive. Sink mode senses external power only.",
      ),
      table([
        thead([tr([th("Port check"), th("Rev T model")])]),
        tbody([
          tr([
            td("EN · reset / driven"),
            td(pi_round3(c.low_v) + " / " + pi_round3(c.high_v) + " V"),
          ]),
          tr([
            td("Direct VBUS · nominal / tolerance"),
            td(pi_round3(c.cap_uf) + " / " + pi_round3(c.upper_uf) + " µF"),
          ]),
          tr([
            td("VBUSDET · ratio / time constant"),
            td("0.6 / " + pi_round3(c.sense_ms) + " ms"),
          ]),
          tr([
            td("Passive minimum / extra load at 5 V"),
            td(
              pi_round3(c.passive_k) +
              " kΩ / " +
              pi_round3(c.leakage_budget_ua) +
              " µA",
            ),
          ]),
          tr([
            td("Fall to 0.8 V / voltage at 650 ms"),
            td(
              pi_round3(c.decay_ms) + " ms / " + pi_round3(c.residual_v) + " V",
            ),
          ]),
          tr([
            td("With X7R drift · capacitance"),
            td(pi_round3(c.full_uf) + " µF"),
          ]),
          tr([
            td("With drift · 2 µA / 3 µA incl. 30 ms"),
            td(
              pi_round3(c.full_ms + 30) +
              " / " +
              (if c.injected_ms > 0 {
                pi_round3(c.injected_ms + 30)
              } else {
                ">680"
              }) +
              " ms",
            ),
          ]),
          tr([
            td("Maximum sustained injection · 650 ms"),
            td(pi_round3(c.max_injection_ua) + " µA"),
          ]),
        ]),
      ]),
      p(
        "No forced discharge in the B switch. Decay assumes 3 µA injected and no cable or partner capacitance. Measure startup, leakage, external backfeed, detach timing and load steps. FLT has a pull-up only.",
      ),
    ]),
    details([
      summary("U215 thermal limits at 50 °C"),
      p(
        "All eight contacts equal · 1.5 A · fixed 110 mΩ. Weak cooling adds 20% thermal resistance. The current screen uses 125 °C junction and 85 °C connector thresholds. These are sensitivity estimates.",
      ),
      table([
        thead([
          tr([
            th("Contact · mΩ"),
            th("Junction · °C"),
            th("Shell · °C"),
            th("Weak cooling · °C"),
            th("Weak limit · mA"),
          ]),
        ]),
        tbody(
          d.stress.map(r => {
            tr([
              td(pi_round3(r.rc)),
              td(pi_round3(r.junction)),
              td(pi_round3(r.shell)),
              td(pi_round3(r.weak)),
              td(r.screen_ma.to_string()),
            ])
          }),
        ),
      ]),
      p(
        "Proposed thermal link from shell to ambient through the chassis · 100 K/W including interfaces, before the 20% penalty. Check the hottest contact or shell as well as the junction. The link is unverified.",
      ),
      table([
        thead([
          tr([
            th("Contact · mΩ"),
            th("Linked junction · °C"),
            th("J33 hottest · °C"),
            th("Maximum path · K/W"),
          ]),
        ]),
        tbody(
          d.stress.map(r => {
            tr([
              td(pi_round3(r.rc)),
              td(pi_round3(r.sink_junction)),
              td(pi_round3(r.sink_hottest)),
              td(r.max_kw.to_string()),
            ])
          }),
        ),
      ]),
    ]),
    div(class="t2-files", [
      a(
        escape=true,
        href=url + "circuit&ref=R301&net=NetR101_2&pad=2",
        "EN pull-down",
      ),
      a(
        escape=true,
        href=url + "circuit&ref=U215&net=NetR102_1&pad=3",
        "FLT pull-up",
      ),
      a(escape=true, href=url + "copper&ref=J33&net=GND&pad=A1", "A1 return"),
      a(
        escape=true,
        href=url + "circuit&ref=R601&net=USB2_OTG0_VBUSDET&pad=2",
        "VBUS detect",
      ),
      a(
        escape=true,
        href="https://cdn.amphenol-cs.com/media/wysiwyg/files/drawing/10163749.pdf",
        "J33 drawing",
      ),
      a(
        escape=true,
        href="https://www.sg-micro.com/rect/assets/1cd591fb-7a94-477c-80ab-cdb7ca421660/SGM2594.pdf",
        "U215 data",
      ),
    ]),
  ]
}

///|
fn tt_contacts(
  d : TTStudy,
  emit : @rabbita.Emit[T1Msg],
  readings : Array[String],
) -> Html {
  let pins = ["A4", "A9", "B4", "B9", "A1", "A12", "B1", "B12"]
  fn group(start : Int32, title : String, z : Array[Array[Double]]) -> Html {
    let fields = []
    let values = []
    let mut error = ""
    for k in start..<(start + 4) {
      let id = "J33 " + pins[k] + " milliohms"
      let r = @string.parse_double(readings[k].trim()) catch { _ => 0.0 }
      if !r.is_finite() || r <= 0 {
        if error == "" {
          error = pins[k] + " needs a positive resistance in mΩ."
        }
      }
      values.push(r)
      fields.push(
        label([
          span(pins[k] + " · mΩ"),
          input(
            value=readings[k],
            attrs=attrs([
              ("aria-label", id),
              ("inputmode", "decimal"),
              ("style", "display:block;width:6em"),
            ]),
            on_input=emit.map(s => SetContact(k, s)),
          ),
        ]),
      )
    }
    fn result() -> Html {
      if error != "" {
        return p(error)
      }
      let solution = @power.split_contacts(z, values, 1, 1) catch {
        _ => return p("Cannot solve this contact set. Check each resistance.")
      }
      let screened = values.all(r => r >= 10 && r <= 12)
      div([
        p(
          pi_round3(solution.spread * 1000) +
          " mA spread · " +
          pi_round3(solution.mv) +
          " mV · " +
          (if screened {
            "within the proposed 10–12 mΩ sample band"
          } else {
            "outside the proposed sample band"
          }),
        ),
        table([
          thead([tr([th("Pin"), th("Current · mA"), th("Contact loss · mW")])]),
          tbody(
            Array::makei(4, i => {
              tr([
                td(pins[start + i]),
                td(pi_round3(solution.amps[i] * 1000)),
                td(pi_round3(solution.heat[i])),
              ])
            }),
          ),
        ]),
      ])
    }
    div([strong(title), div(class="t2-files", fields), result()])
  }
  details([
    summary("Try eight contact resistances"),
    p(
      "Enter four-wire readings or use a preset. This 1 A DC estimate uses the archived copper at 25 °C, with no self-heating. Values stay in this view and cannot qualify a connector.",
    ),
    div(class="t2-files", [
      button(on_click=emit(SetT1("j33-example", "B9")), "Double B9"),
      button(on_click=emit(SetT1("j33-example", "equal")), "Reset to 10 mΩ"),
    ]),
    group(0, "VBUS", d.supply_matrix),
    group(4, "GND", d.ground_matrix),
  ])
}
