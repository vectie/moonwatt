///|
fn pcb_pullup(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let part = pg(m.component, "result")
  let pads = pa(pg(part, "pads"))
  let value = ps(part, "value")
  guard ps(part, "reference").has_prefix("R") &&
    pads.length() == 2 &&
    pn(part, "total_pads") == 2 &&
    pads.any(p => ps(p, "net") == "VCC_3V3") &&
    pads.filter(p => ps(p, "net") != "VCC_3V3") is [signal] &&
    !["", "GND"].contains(ps(signal, "net")) &&
    @lab.electrical_value(value, "resistor") is Some(r) &&
    r > 0 else {
    return span("")
  }
  let s = m.study
  div(class="pcb-source-card", [
    h3("Why this resistor?"),
    p(
      "Source · VCC_3V3 → \{ps(part,"reference")} (\{value}) → \{ps(signal,"net")}. Inspect both pad lines above.",
    ),
    pcb_button(emit, "signal", "Check signal island", disabled=m.busy),
    p(
      "Inference · A pull-up could hold an undriven input high. The label alone cannot tell us its configured function.",
    ),
    h3("Isolated DC experiment"),
    p(
      "Ideal 3.3 V rail and one resistor. Omits all other loads, transistors, module internals and firmware.",
    ),
    pcb_input(
      emit,
      "resistance",
      "Substitute Ω · blank uses \{value}",
      s.resistance,
    ),
    pcb_select(emit, "load", "Input and resistor", s.load, [
      ("open", "High impedance"),
      ("low", "Ideal low sink"),
      ("removed", "Remove · high impedance"),
      ("removed-low", "Remove · low sink"),
    ]),
    if pcb_resistor(s, value) is Some(result) && result.issues.is_empty() {
      let current = if result.branches is [b] {
        b.amps.map(a => a.abs() * 1000)
      } else {
        Some(0.0)
      }
      div([
        strong(measured(@lab.net_voltage(result.nets, "node"), "V")),
        p("Resistor current · \{measured(current,"mA")}"),
      ])
    } else {
      p("Enter a positive resistance such as 4K7.")
    },
    pcb_button(emit, "restore-study", "Reset experiment"),
  ])
}

///|
fn pcb_route_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let nodes = pa(pg(pg(m.schematic, "result"), "nodes"))
  let choices = nodes.map(n => {
    (
      ps(n, "offset"),
      "\{ps(n,"reference")}:\{ps(n,"pin")} · L\{ps(pg(n,"evidence"),"line")}",
    )
  })
  let s = m.study
  let steps = pa(pg(s.route, "steps"))
  let elf = known_elf(pcb_digest(m.catalog))
  div(class="pcb-results", [
    h3("Walk a contact path"),
    p(
      class="muted",
      "One geometric path across the copper stack. This does not predict how current divides.",
    ),
    if choices.length() > 1 {
      div(class="pcb-row", [
        pcb_select(emit, "start", "From", s.start, choices),
        pcb_select(emit, "finish", "To", s.finish, choices),
        pcb_button(
          emit,
          "analyze",
          "Trace path",
          disabled=m.busy || s.start == s.finish,
        ),
      ])
    } else {
      span("")
    },
    if steps.is_empty() {
      p(
        if s.route == @json.null {
          "Trace again to update the path."
        } else {
          ps(s.route, "reason")
        },
      )
    } else {
      div(class="pcb-results", [
        strong(
          "\{choices.filter(p => p.0 == s.start).map(p => p.1).join("")} → \{choices.filter(p => p.0 == s.finish).map(p => p.1).join("")}",
        ),
        p(
          "\{pa(pg(s.route,"reachable")).length()} of \{nodes.length()} lands reachable from this start · independent of the exported contact sample",
        ),
        pcb_svg(ps(s.route, "svg"), "100"),
        p(
          "① Start · ② Destination · amber front · blue back · violet inner · \{steps.length()} witnessed regions",
        ),
        details([
          summary("Walk the \{steps.length()} regions and inspect source lines"),
          div(
            class="pcb-list",
            steps.mapi((i, step) => {
              let r = pg(step, "region")
              let ev = pg(r, "evidence")
              let contact = pg(step, "contact")
              div(class="pcb-entry", [
                div([
                  strong(
                    "\{i+1} · \{ps(r,"kind")} \{ps(r,"reference")} \{ps(r,"pin")} · \{ps(r,"layer")}",
                  ),
                  p(
                    if i == 0 {
                      "Starting land"
                    } else if ps(contact, "basis") == "plated_barrel" {
                      "Layer transition through a shared plated barrel"
                    } else {
                      "Copper overlaps at \{pg(contact,"witness_mm").stringify()} mm"
                    },
                  ),
                ]),
                pcb_button(
                  emit,
                  "pick:\{ps(ev,"start_utf16")}",
                  "L\{ps(ev,"line")}",
                  disabled=m.busy,
                ),
              ])
            }),
          ),
        ]),
      ])
    },
    if elf && m.net == "UART6--UART9--TX" {
      div(class="pcb-source-card", [
        h3("Where does TX stop?"),
        p(
          "The lesson calls this TX. The carrier path ends at P4:21. The FET3588-C socket is hidden in the assembled photo. No module routing or configured function is assumed.",
        ),
        p(
          "Keep the pad labels. Change only an isolated copy of the copper and predict what the solver will find.",
        ),
        div(class="pcb-row", [
          pcb_select(emit, "change", "Change", s.change, [
            ("segment", "Cut one track"),
            ("via", "Remove one via"),
            ("bridge", "Bridge TX to RX"),
          ]),
          pcb_select(emit, "prediction", "Prediction", s.prediction, [
            ("", "Choose a result"),
            ("connected", "Connected"),
            ("disconnected", "Disconnected"),
            ("short_detected", "Short"),
          ]),
          pcb_button(
            emit,
            "experiment",
            "Test prediction",
            primary=true,
            disabled=m.busy || s.prediction == "",
          ),
        ]),
        if s.experiment != @json.null {
          let res = pg(s.experiment, "result")
          let after = ps(res, "after")
          div([
            strong(
              "\{if after==s.prediction {"Prediction matched"}else{"Prediction differed"}} · \{ps(res,"before")} → \{after}",
            ),
            p(
              match after {
                "short_detected" => "Different named nets now share copper."
                "disconnected" =>
                  "The edit broke a contact chain. Equal labels cannot restore it."
                _ => "Inspect the retained witnesses and coverage."
              },
            ),
            details([
              summary("Edit and copy evidence"),
              pre(class="pcb-json", res.stringify(indent=2)),
            ]),
          ])
        } else {
          span("")
        },
      ])
    } else {
      span("")
    },
  ])
}
