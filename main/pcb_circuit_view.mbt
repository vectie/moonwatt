///|
fn circuit_pin(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  side : Int32,
  pin : Json,
) -> Html {
  let number = ps(pin, "pin")
  let net = ps(pin, "net")
  let title = if net == "" { "No source assignment" } else { net }
  let groups = pa(pg(pin, "groups"))
  let offset = ps(pin, "offset")
  div(class="pcb-source-card", [
    div(class="pcb-row", [
      pcb_button(
        emit,
        "pick:\{offset}",
        "Pin \{number} · L\{ps(pg(pin,"evidence"),"line")}",
        disabled=m.busy,
      ),
      strong(title),
    ]),
    if pg(pin, "folded") == Json::boolean(true) {
      pcb_button(
        emit,
        "expand-net:\{offset}",
        "Check island · \{ps(pin,"declared")} declared lands",
        disabled=m.busy,
      )
    } else if groups.is_empty() {
      p("\{ps(pin,"status")} · no modeled neighbors available")
    } else {
      div(
        class="pcb-links",
        [
          pcb_button(
            emit,
            "probe:\{offset}",
            "Model \{ps(pg(pin,"land"),"reference")}:\{number}",
            disabled=m.busy,
          ),
          ..groups.map(group => {
            let others = m.circuit.neighbors(pin, group)
            div([
              p(
                "Island \{ps(group,"island")} · other lands \{others.length()} · net \{ps(pin,"status")}",
              ),
              div(
                class="pcb-list",
                others.map(p => {
                  let name = ps(p, "reference")
                  let target = ps(p, "offset")
                  let action = if side == 0 {
                    "branch-left"
                  } else {
                    "branch-right"
                  }
                  div(class="pcb-link", [
                    pcb_button(
                      emit,
                      "\{action}:\{target}",
                      "Follow \{name}:\{ps(p,"pin")}",
                      disabled=m.busy || name == "",
                    ),
                    span(ps(p, "value")),
                    pcb_button(
                      emit,
                      "pick:\{target}",
                      "L\{ps(pg(p,"evidence"),"line")}",
                      disabled=m.busy,
                    ),
                  ])
                }),
              ),
            ])
          }),
        ],
      )
    },
  ])
}

///|
fn pcb_circuit_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  if !m.loaded {
    return pcb_empty(
      "Open a PCB first", "Use Copper & continuity to import a design or open the ELF excerpt.",
    )
  }
  let c = m.circuit
  let columns = c.columns()
  let is_elf = known_elf(pcb_digest(m.catalog)) &&
    pa(pg(pg(m.catalog, "result"), "components")).any(p => {
      ps(p, "reference") == "R83"
    })
  section(class="pcb-analysis", id="local-circuit", [
    h2("Follow a local circuit"),
    p(
      "Each branch shows the lands reached through saved copper. Follow a component to inspect its other pins. A connection through the device needs its own model.",
    ),
    div(class="pcb-results", [
      div(class="pcb-row", [
        pcb_input(emit, "circuit-left", "Start at component", c.left),
        pcb_input(emit, "circuit-right", "Compare with · optional", c.right),
        pcb_button(
          emit,
          "neighborhood",
          "Read circuit",
          primary=true,
          disabled=m.busy || c.left.trim() == "",
        ),
        if !c.back.is_empty() {
          pcb_button(emit, "circuit-back", "Previous circuit", disabled=m.busy)
        } else {
          span("")
        },
        if is_elf {
          pcb_button(emit, "open-chain", "Trace R37 to R36", disabled=m.busy)
        } else {
          span("")
        },
        if is_elf {
          pcb_button(
            emit,
            "open-divider",
            "Explore R29 and R32",
            disabled=m.busy,
          )
        } else {
          span("")
        },
        if is_elf {
          pcb_button(
            emit,
            "compare-pullups",
            "Compare R81 and R83",
            disabled=m.busy,
          )
        } else {
          span("")
        },
      ]),
      if columns.is_empty() {
        p(
          if m.busy {
            "Reading local islands…"
          } else {
            "Enter a reference from this design or choose Explore nearby circuit in the component inspector."
          },
        )
      } else {
        div([
          node_view(emit, m),
          if c.probe == "" && is_elf && c.left == "R37" && c.right == "R36" {
            p(
              "Model R37:1 at the module connector. Follow R37 to include the supply branch through R36.",
            )
          } else {
            span("")
          },
          if c.left == "R1" &&
            c.right == "C1" &&
            ps(pg(m.catalog, "source"), "path") == "rc-step.kicad_pcb" &&
            c.probe == "" {
            p(
              "Select Model R1:2. Choose five time constants and compare the curves as you refine the step.",
            )
          } else {
            span("")
          },
          if is_elf && c.left == "R29" && c.right == "R32" && c.probe == "" {
            p(
              "Select Model R29:2 to test the divider. Predict the voltage if either resistor is removed.",
            )
          } else if is_elf && c.left == "R81" && c.right == "R83" {
            div(class="pcb-status", [
              strong(
                "Two 10 kΩ resistors · which branch has an extra capacitor?",
              ),
              p(
                "Compare pin 2 on each side. Follow Q8 and Q9, then compare their first pins. Select a source line to inspect the evidence or test the resistor.",
              ),
            ])
          } else if is_elf && c.left == "Q8" && c.right == "Q9" {
            p(
              "Look for C71 and R84 on the Q9 side. Pad assignments alone cannot establish the device behavior.",
            )
          } else {
            span("")
          },
          div(
            class="pcb-branches",
            columns.mapi((side, col) => {
              let pins = pa(pg(col, "pins"))
              div(
                class="pcb-results",
                [
                  h3("\{ps(col,"reference")} · \{ps(col,"value")}"),
                  if pins.is_empty() {
                    p("No pad records.")
                  } else {
                    span("")
                  },
                  ..pins.map(pin => circuit_pin(emit, m, side, pin)),
                ],
              )
            }),
          ),
        ])
      },
    ]),
  ])
}
