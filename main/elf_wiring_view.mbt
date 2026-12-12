///|
fn elf_wiring_view(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let contacts = @lab.elf_contacts()
  let query = model.elf_boundary_query.to_lower()
  let filtered = contacts.filter(c => {
    "\{c.carrier}:\{c.number} \{c.net} \{c.role}".to_lower().contains(query)
  })
  div(
    class="elf-wiring",
    [
      div(class="lesson-caption", [
        h2("Our board · wiring atlas"),
        badge("ELF / FET3588-C"),
      ]),
      p(
        class="muted",
        "Trace the original carrier nets through all four module connectors. The logical module contacts use carrier numbering; the module’s own designators and internal BGA wiring are still unknown.",
      ),
      div(class="wiring-metrics", [
        metric("Carrier footprints", "468 from PCB"),
        metric("Boundary contacts", "400 / 400 mapped"),
        metric(
          "Named contacts",
          "\{contacts.filter(c => c.net != "").length()} / 400",
        ),
        metric("SOM internal netlist", "Not supplied"),
      ]),
      div(class="hardware-actions", [
        a(
          class="small-button",
          escape=true,
          href="/elf-module-boundary.csv",
          download="elf-module-boundary.csv",
          "Module pin map",
        ),
        a(
          class="small-button",
          escape=true,
          href="/elf-carrier-bom.csv",
          download="elf-carrier-bom.csv",
          "Carrier parts",
        ),
        a(
          class="small-button",
          escape=true,
          href="/elf-carrier-netlist.csv",
          download="elf-carrier-netlist.csv",
          "Carrier netlist",
        ),
        a(
          class="small-button",
          escape=true,
          href="/elf-wiring-audit.txt",
          target=Blank,
          "Evidence & gaps",
        ),
      ]),
      label(class="hardware-field", [
        span("Find a boundary contact"),
        input(
          input_type=Search,
          value=model.elf_boundary_query,
          placeholder="P3:91, UART9, CSI, Ground…",
          on_input=s => emit(Hardware("elf_boundary_query", s)),
        ),
      ]),
      p(
        class="hardware-note",
        "\{filtered.length()} contacts match. Empty carrier nets remain unassigned; they are not assumed to be NC. CORE.J1–J4 are logical mirrors of P1–P4, not recovered Forlinx designators.",
      ),
      ..["P1", "P2", "P3", "P4"].map(id => {
        let pins = filtered.filter(c => c.carrier == id)
        details(class="boundary-connector", [
          summary("\{id} · \{pins.length()} / 100 contacts"),
          action(
            emit,
            Hardware("select", "CORE.J\{id.replace_all(old="P", new="")}"),
            "Inspect module boundary",
            "chip",
            class="small-button",
          ),
          div(class="kit-pin-map", [
            table([
              thead([
                tr([
                  th("Contact"),
                  th("Carrier net · verified"),
                  th("Role"),
                  th("Internal destination · inferred / unknown"),
                ]),
              ]),
              tbody(
                pins.map(c => {
                  tr([
                    td("\{c.carrier}:\{c.number}"),
                    td(
                      if c.net == "" {
                        span(class="muted", "Unassigned")
                      } else {
                        button(
                          class="net-button",
                          on_click=emit(Hardware("net", c.net)),
                          c.net,
                        )
                      },
                    ),
                    td(c.role),
                    td(c.destination),
                  ])
                }),
              ),
            ]),
          ]),
        ])
      }),
      div(class="inference-panel", [
        div(class="lesson-caption", [
          h3("Inside the module"),
          badge("Functional inference"),
        ]),
        p(
          "ELF’s source fixes the external signals. The independent ECB design supports the broad RK3588 / memory / eMMC / power architecture, but cannot supply Forlinx ball assignments, component values or power sequencing.",
        ),
        button(
          class=if model.elf_hypothesis {
            "small-button active"
          } else {
            "small-button"
          },
          attrs=attrs([("aria-pressed", model.elf_hypothesis.to_string())]),
          on_click=emit(Hardware("elf_hypothesis", "")),
          if model.elf_hypothesis {
            "Hide inferred architecture"
          } else {
            "Show inferred architecture"
          },
        ),
        if model.elf_hypothesis {
          div([
            div(
              class="functional-map",
              [
                ..[
                  (
                    "CORE.PMIC", "Power management", "Input conversion / rail sequencing unknown",
                  ),
                  (
                    "CORE.RK3588", "RK3588", "Peripheral, memory and storage domains",
                  ),
                  (
                    "CORE.RAM1", "Memory packages", "DDR bus / topology / fitted parts unknown",
                  ),
                  (
                    "CORE.EMMC", "eMMC storage", "Storage bus / fitted part unknown",
                  ),
                ].map(item => {
                  let (id, name, note) = item
                  button(
                    class="functional-block",
                    on_click=emit(Hardware("select", id)),
                    [span(name), span(class="muted", note)],
                  )
                }),
              ],
            ),
            p(
              class="hardware-note",
              "Dashed lines in 3D show functional relationships only. They are excluded from electrical analysis. No DDR length matching, PMIC output voltage, BGA pin or guessed passive value is treated as verified wiring.",
            ),
          ])
        } else {
          div("")
        },
      ]),
      robot_board_proposal(emit, model),
    ],
  )
}

///|
fn robot_board_proposal(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let target = model.robot_board_target
  div(class="robot-board-proposal", [
    div(class="lesson-caption", [
      h2("One platform · two robot profiles"),
      badge("Design proposal"),
    ]),
    p(
      "A shared compute carrier, sensor hub and supervisor with replaceable motor-interface and power modules. These proposed interfaces are separate from both existing board netlists.",
    ),
    div(
      class="hardware-actions",
      [
        ..[("e1", "E1 + external neck"), ("t1", "Vectie T1")].map(item => {
          let (id, title) = item
          button(
            class=if target == id {
              "small-button active"
            } else {
              "small-button"
            },
            attrs=attrs([("aria-pressed", (target == id).to_string())]),
            on_click=emit(Hardware("robot_board_target", id)),
            title,
          )
        }),
        a(
          class="small-button",
          escape=true,
          href="/robot-board-proposal.txt",
          target=Blank,
          "Interface specification",
        ),
      ],
    ),
    div(
      class="robot-module-grid",
      @lab.robot_board_modules(target).map(item => {
        div(class="robot-module", [
          h3(item.name),
          p(class="module-connection", item.connection),
          p(item.requirement),
          span(class="component-source", item.status),
        ])
      }),
    ),
    p(
      class="hardware-note",
      "Next design gates: confirm power envelopes and actuator protocols, assign keyed connectors, calculate bus/power budgets, then review schematic, layout and bench measurements. This is an interface architecture, not a fabrication-ready PCB or physical controller.",
    ),
  ])
}
