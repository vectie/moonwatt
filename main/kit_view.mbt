///|
fn kit_pin_name(id : String, number : Int32) -> String {
  if @lab.hardware_component(id) is Some(c) {
    for p in c.pins {
      if p.number == number.to_string() {
        return if p.net == "" { "NC" } else { p.net }
      }
    }
  }
  "NC"
}

///|
fn kit_net_button(emit : @rabbita.Emit[Msg], net : String) -> Html {
  if net == "NC" {
    span(class="muted", "NC")
  } else {
    button(class="net-button", on_click=emit(Hardware("net", net)), net)
  }
}

///|
fn kit_view(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let links = @lab.ecb_links()
  let contacts = @lab.ecb_link_wires(model.kit_links, model.hardware_edits).length()
  let fitted = links
    .filter(l => {
      model.kit_links.contains(l.id) &&
      @lab.hardware_enabled(l.a, model.hardware_edits) &&
      @lab.hardware_enabled(l.b, model.hardware_edits)
    })
    .length()
  div(class="explore-layout kit-layout", [
    section(class="explore-main panel", [
      div(class="bench-toolbar", [
        div([
          span(class="eyebrow", "SOURCE CONNECTED SYSTEM"),
          h2("RK3588 · four-board kit"),
        ]),
        badge("ECB 69064b6"),
      ]),
      scene(emit, model),
      div(
        class="kit-connections",
        [
          div(class="lesson-caption", [
            h2("Board connections"),
            badge("\{fitted} / 6 fitted"),
          ]),
          p(
            class="muted",
            "Fit the four 100-pin core connectors, the 30-pin display cable and the 24-pin camera cable. Each connection links the original numbered pads; tracing follows the joined nets.",
          ),
          p(
            class="hardware-note",
            "The fitted core stacks over the carrier. Explode separates the boards for inspection. Cable paths and exploded connector guides are schematic.",
          ),
          div(class="hardware-actions", [
            action(emit, Hardware("kit_all", ""), "Connect kit", "circuit"),
            action(
              emit,
              Hardware("kit_none", ""),
              "Disconnect kit",
              "undo",
              class="small-button",
            ),
            a(
              class="small-button",
              escape=true,
              href="/ecb-wiring.csv",
              download="ecb-wiring.csv",
              "Download pin map",
            ),
          ]),
          p(
            class="hardware-note",
            attrs=attrs([("role", "status")]),
            "\{contacts} contacts join named nets. NC pads remain unconnected. Board-local net names stay separate until a connector or jumper joins them.",
          ),
          ..links.map(link => {
            let active = model.kit_links.contains(link.id)
            let present = @lab.hardware_enabled(link.a, model.hardware_edits) &&
              @lab.hardware_enabled(link.b, model.hardware_edits)
            div(class="kit-link", [
              button(
                class=if active {
                  "kit-link-toggle active"
                } else {
                  "kit-link-toggle"
                },
                attrs=attrs([("aria-pressed", active.to_string())]),
                on_click=emit(Hardware("kit_link", link.id)),
                [
                  span(link.title),
                  span(
                    if active && !present {
                      "Connector removed"
                    } else if active {
                      "Connected"
                    } else {
                      "Disconnected"
                    },
                  ),
                ],
              ),
              details([
                summary("\{link.pins} numbered contacts · inspect mapping"),
                p(
                  class="hardware-note",
                  "\{link.a} ↔ \{link.b}. Pin n connects to pin n. Cable contact orientation must preserve this map.",
                ),
                div(class="kit-pin-map", [
                  table([
                    thead([
                      tr([th("Pin"), th("First board"), th("Second board")]),
                    ]),
                    tbody(
                      [
                        for i in 1..<=link.pins => {
                          tr([
                            td(i.to_string()),
                            td(kit_net_button(emit, kit_pin_name(link.a, i))),
                            td(kit_net_button(emit, kit_pin_name(link.b, i))),
                          ])
                        }
                      ],
                    ),
                  ]),
                ]),
              ]),
            ])
          }),
          details([
            summary("Source, coverage & known limitations"),
            p(
              "1405 original footprints across the core, carrier, display adapter and camera board. Component locations, values, pin numbers and nets come from the Altium PCB files. Missing CAD bodies use meshes at their source footprint; off-board footprints remain in the catalog and are omitted from the scene.",
            ),
            p(
              "This is SuperPixelElectronics’ PixelCard design, distinct from the Forlinx ELF. The source reports HDMI instability/failures and untested interfaces. Connectivity does not establish signal integrity, power sequencing or CPU/peripheral operation.",
            ),
            a(
              escape=true,
              href="https://github.com/vectie/ecb/tree/69064b647bad5d2a34caebd172718c8dbe3fe998/RK3588",
              target=Blank,
              "Source design & test notes",
            ),
            a(
              escape=true,
              href="/licenses/ecb-rk3588.txt",
              target=Blank,
              "CC BY-NC-SA 4.0 hardware license",
            ),
          ]),
        ],
      ),
    ]),
    aside(class="panel detail-panel", [hardware_panel(emit, model)]),
  ])
}
