///|
fn pcb_pullup(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let part = pg(m.component, "result")
  let value = ps(part, "value")
  guard pullup_signal(part) is Some(signal) else { return span("") }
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
    if s.load.has_prefix("removed") {
      span("")
    } else {
      pcb_input(
        emit,
        "resistance",
        "Substitute Ω · blank uses \{value}",
        s.resistance,
      )
    },
    pcb_select(emit, "load", "Input and resistor", s.load, [
      ("open", "High impedance"),
      ("low", "Ideal low sink"),
      ("removed", "Remove · high impedance"),
      ("removed-low", "Remove · low sink"),
    ]),
    if dc_record(part, s) is Some(item) {
      let before = pg(item, "before")
      let after = pg(item, "after")
      let change = if s.load.has_prefix("removed") {
        "Removed"
      } else if s.resistance == "" {
        value
      } else {
        s.resistance
      }
      div([
        strong(
          if ps(pg(item, "trial"), "baseline_load") == "low" {
            "Same ideal low sink"
          } else {
            "Same high impedance"
          },
        ),
        p(
          "Original \{value} · \{ps(before,"voltage")} · \{ps(before,"current")}",
        ),
        p("\{change} · \{ps(after,"voltage")} · \{ps(after,"current")}"),
        strong("Current change · \{measured(Some(pn(item,"delta_ma")),"mA")}"),
        if m.journal.history.contains(item) {
          p("Kept in Compare & reopen")
        } else {
          pcb_button(emit, "keep-dc", "Keep comparison", disabled=m.busy)
        },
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
  let elf = known_elf(pcb_digest(m.catalog)) && m.net == "UART6--UART9--TX"
  let changes = []
  if !s.targets("segment").is_empty() {
    changes.push(("segment", "Cut one track"))
  }
  if !s.targets("via").is_empty() {
    changes.push(("via", "Remove one via"))
  }
  if elf {
    changes.push(("bridge", "Bridge TX to RX"))
  }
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
        if ps(s.route, "svg") == "" {
          div(class="pcb-results", [
            div(
              class="pcb-walk",
              steps.mapi((i, step) => {
                let r = pg(step, "region")
                let ev = pg(r, "evidence")
                let part = if ps(r, "reference") == "" {
                  ps(r, "kind")
                } else {
                  "\{ps(r,"reference")}:\{ps(r,"pin")}"
                }
                pcb_button(
                  emit,
                  "pick:\{ps(ev,"start_utf16")}",
                  "\{i+1} · \{part} · \{ps(r,"layer")} · L\{ps(ev,"line")}",
                  disabled=m.busy,
                )
              }),
            ),
            pcb_button(
              emit,
              "route-context",
              "Draw path context",
              disabled=m.busy,
            ),
          ])
        } else {
          div([
            pcb_svg(ps(s.route, "svg"), "100"),
            p(
              "① Start · ② Destination · amber front · blue back · violet inner · \{steps.length()} witnessed regions",
            ),
          ])
        },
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
                      "Copper overlaps at \{contact_xy(contact)}"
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
    if !steps.is_empty() && !changes.is_empty() {
      div(class="pcb-source-card", [
        h3(if elf { "Where does TX stop?" } else { "Test this route" }),
        if elf {
          p(
            "The lesson calls this TX. The carrier path ends at P4:21. The FET3588-C socket is hidden in the assembled photo. No module routing or configured function is assumed.",
          )
        } else {
          p(
            "Another branch may still provide a path. Check both selected lands and the rest of the net.",
          )
        },
        p(copper_question(s.change)),
        div(class="pcb-row", [
          pcb_select(emit, "change", "Change", s.change, changes),
          if s.change == "bridge" {
            span("P26:8 → P26:10 · front layer")
          } else {
            pcb_select(
              emit,
              "target",
              "Experiment target",
              s.target,
              s.targets(s.change),
            )
          },
          pcb_select(emit, "prediction", "Prediction", s.prediction, [
            ("", "Choose a result"),
            ("connected", "Connected"),
            ("disconnected", "Disconnected"),
            if s.change == "bridge" {
              ("short_detected", "Short")
            } else {
              ("indeterminate", "Insufficient evidence")
            },
          ]),
          pcb_button(
            emit,
            "experiment",
            "Test prediction",
            primary=true,
            disabled=m.busy || s.prediction == "" || s.target == "",
          ),
        ]),
        if s.experiment != @json.null {
          pcb_pair_result(emit, m)
        } else {
          span("")
        },
      ])
    } else {
      span("")
    },
  ])
}
