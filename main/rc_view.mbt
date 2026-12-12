///|
fn rc_view(emit : @rabbita.Emit[PcbMsg], c : CircuitStudy, rc : Json) -> Html {
  guard rc is { "tau": Number(tau, ..), .. } else { return span("") }
  let win = c.settings.get("node-window").unwrap_or("off")
  let resolution = c.settings.get("node-resolution").unwrap_or("10")
  div(class="pcb-source-card", [
    strong("RC step response · τ = " + time_label(tau)),
    p(
      "Start with zero capacitor voltage. The resistor connects to the selected positive supply at t = 0. The other capacitor terminal stays at 0 V.",
    ),
    div(class="pcb-row", [
      pcb_select(emit, "node-window", "Time window", win, [
        ("off", "DC only"),
        ("1", "1τ · " + time_label(tau)),
        ("5", "5τ · " + time_label(5 * tau)),
        ("10", "10τ · " + time_label(10 * tau)),
      ]),
      pcb_select(emit, "node-resolution", "Integration step", resolution, [
        ("1", "τ · " + time_label(tau)),
        ("10", "τ/10 · " + time_label(tau / 10)),
        ("100", "τ/100 · " + time_label(tau / 100)),
      ]),
    ]),
    if rc
      is {
        "rail": Number(rail, ..),
        "samples": Array(samples),
        "window": Number(w, ..),
        ..
      } {
      let exact = pn(rc, "analytic")
      let calculated = pn(rc, "at_tau")
      let x = fn(t : Double) { 34 + (t * 408).round().to_int() }
      let y = fn(v : Double) { 162 - (v / rail * 134).round().to_int() }
      let analytic = Array::makei(101, i => {
        let t = i.to_double() / 100
        (x(t), y(rail * (1 - @math.exp(-t * w))))
      })
      let points = samples.filter_map(s => {
        match s {
          [Number(t, ..), Number(v, ..)] => Some((x(t), y(v)))
          _ => None
        }
      })
      let high = node_voltage(Some(rail))
      let end = time_label(tau * w)
      let comparison = "At τ · calculated \{node_voltage(Some(calculated))} · analytic \{node_voltage(Some(exact))}"
      div([
        div(
          class="pcb-rc",
          attrs=attrs([
            ("role", "img"),
            ("aria-label", comparison + " over " + end),
          ]),
          [
            @svg.svg(view_box="0 0 482 190", [
              @svg.line(
                x1=34,
                y1=28,
                x2=34,
                y2=162,
                stroke="#9baeb6",
                stroke_width=1,
              ),
              @svg.line(
                x1=34,
                y1=162,
                x2=442,
                y2=162,
                stroke="#9baeb6",
                stroke_width=1,
              ),
              @svg.line(
                x1=x(1 / w),
                y1=28,
                x2=x(1 / w),
                y2=162,
                stroke="#9baeb6",
                stroke_width=1,
              ),
              @svg.polyline(
                points=analytic,
                fill="none",
                stroke="#ce8218",
                stroke_width=4,
              ),
              @svg.polyline(
                points~,
                fill="none",
                stroke="#3977df",
                stroke_width=2,
              ),
              @svg.svg_text(x=13, y=19, text=high, fill="currentColor"),
              @svg.svg_text(x=19, y=180, text="0", fill="currentColor"),
              @svg.svg_text(
                x=x(1 / w) - 4,
                y=19,
                text="τ",
                fill="currentColor",
              ),
              @svg.svg_text(x=393, y=180, text=end, fill="currentColor"),
            ]),
          ],
        ),
        p(
          "Blue · backward Euler, \{ps(rc,"steps")} steps. Amber · analytic exponential.",
        ),
        strong(comparison),
        p(
          "Absolute error at τ · \{node_voltage(Some(pn(rc,"error_volts")))}. Reduce the integration step to compare.",
        ),
      ])
    } else {
      p(ps(rc, "error"))
    },
  ])
}
