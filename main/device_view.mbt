///|
fn hardware_ground(model : Model) -> String {
  if model.page == "kit" {
    "ECB.base.GND"
  } else if model.page == "devices" {
    if model.device_board == "s3" {
      "S3.GND"
    } else {
      "PRX100.GND"
    }
  } else {
    "GND"
  }
}

///|
fn device_ready(model : Model) -> Bool {
  @lab.hardware_enabled(
    if model.device_board == "s3" {
      "S3.MODULE"
    } else {
      "PRX100.U7"
    },
    model.hardware_edits,
  )
}

///|
fn device_output(model : Model) -> Int32 {
  if model.device_mode == "counter" {
    model.device_ticks
  } else {
    model.device_value
  }
}

///|
fn select_device(model : Model, raw : String) -> Model {
  let s3 = raw == "s3"
  invalidate_hardware({
    ..model,
    page: "devices",
    workspace: "circuits",
    device_board: if s3 {
      "s3"
    } else {
      "prx100"
    },
    hardware_id: if s3 {
      "S3.MODULE"
    } else {
      "PRX100.U7"
    },
    hardware_query: "",
    hardware_pin_query: "",
    hardware_draft: "",
    hardware_net: "",
    hardware_pad: "",
    hardware_supply_net: if s3 {
      "S3.VCC_3V3"
    } else {
      "PRX100.VCC3V3"
    },
    hardware_supply: "3.3",
    camera: "iso",
    part: -1,
    explode: false,
    device_running: false,
    device_ticks: 0,
    device_value: 0,
  })
}

///|
fn device_view(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let s3 = model.device_board == "s3"
  let count = @lab.connected_components(model.device_board).length()
  let output = device_output(model)
  div(class="explore-layout", [
    section(class="explore-main panel", [
      div(class="bench-toolbar", [
        div([
          span(class="eyebrow", "YOUR HARDWARE · RECONSTRUCTED"),
          h2(if s3 { "ESP32-S3 · N16R8" } else { "FII PRX100-D · Artix-7" }),
        ]),
        badge(
          if s3 {
            "Photo + reference pinout"
          } else {
            "Original schematic nets"
          },
        ),
      ]),
      div(
        class="device-selector hardware-actions",
        [
          ..[("prx100", "Artix-7 · PRX100-D"), ("s3", "ESP32-S3 · N16R8")].map(item => {
              let (id, name) = item
              button(
                class=if id == model.device_board {
                  "small-button active"
                } else {
                  "small-button"
                },
                attrs=attrs([
                  ("aria-pressed", (id == model.device_board).to_string()),
                ]),
                on_click=emit(Hardware("device_board", id)),
                name,
              )
            },
          ),
        ],
      ),
      scene(emit, model),
      div(class="elf-wiring", [
        div(class="lesson-caption", [
          h2("Components & connections"),
          badge("\{count} identities"),
        ]),
        p(
          if s3 {
            "Matched to your black, dual USB-C photo board marked S3-N16R8. Both 22-pin headers and logical module ports are inspectable. The manufacturer, revision, internal component pins and hidden routes have not been verified; this is not relabeled Espressif or ECB CAD."
          } else {
            "Matched to your blue PRX100-D DDR board. All 936 schematic component identities and 3,424 pins are recovered from its own Altium PDF bookmarks, including all 676 FPGA balls. The DDRV1.0 source and photographed physical board revision still require reconciliation."
          },
        ),
        p(
          class="hardware-note",
          "Every rendered package is a separate mesh. Main positions follow your photo and the PRX guide; small parts, package dimensions, PCB dimensions and pad positions are approximate. The source netlist does not establish fitted/DNP state or manufacturing geometry. Unknown passive values stay out of analysis until you assign a value.",
        ),
        div(class="hardware-actions", [
          a(
            class="small-button",
            escape=true,
            href="/\{model.device_board}-netlist.csv",
            download="\{model.device_board}-netlist.csv",
            "Download pin/net map",
          ),
          a(
            class="small-button",
            escape=true,
            href="/connected-boards-evidence.txt",
            target=Blank,
            "Sources & fidelity",
          ),
        ]),
        details(
          [
            summary("Trace a known connection"),
            ..(if s3 {
              [
                ("GPIO4", "S3.GPIO4"),
                ("UART TX · GPIO43", "S3.GPIO43"),
                ("USB D+ · GPIO20", "S3.GPIO20"),
                ("Ground", "S3.GND"),
              ]
            } else {
              [
                ("UART receive · L17", "PRX100.TTL_TX"),
                ("UART transmit · L18", "PRX100.TTL_RX"),
                ("50 MHz clock", "PRX100.C10_50MCLK"),
                ("Ground", "PRX100.GND"),
              ]
            }).map(pair => {
              let (name, net) = pair
              action(
                emit,
                Hardware("net", net),
                name,
                "circuit",
                class="small-button",
              )
            }),
          ],
        ),
        if s3 {
          p(
            class="hardware-note",
            "Header labels match the DevKitC-1 arrangement. GPIO35–37 may be occupied by octal PSRAM on this module variant. USB D−/D+ uses GPIO19/20 at the chip; actual board routing and the RGB LED pin remain unverified. GPIO48 versus GPIO38 differs between reference revisions.",
          )
        } else {
          p(
            class="hardware-note",
            "The CP2102 UART and FT2232HL CPU_JTAG are distinct interfaces. The high-speed edge slot is not a PC PCIe socket. Selectable bank supplies, JTAG jumpers and 12 V power entry must follow this board’s own schematic, never ECB’s XC7A35T pin map.",
          )
        },
        div(class="device-lesson", [
          div(class="lesson-caption", [
            h2(
              if s3 {
                "Virtual RGB lesson"
              } else {
                "Virtual switch & counter lesson"
              },
            ),
            badge("Behavioral model"),
          ]),
          p(
            if s3 {
              "Toggle red, green and blue channels, or step a counter through eight colors. This teaches an RGB output without asserting which GPIO drives this clone’s LED."
            } else {
              "Mirror eight switches to eight LEDs and the six-digit display, or run an 8-bit counter. This predefined lesson demonstrates the board’s I/O; it does not synthesize or execute arbitrary HDL."
            },
          ),
          div(
            class="hardware-actions",
            [
              ..[
                for i in 0..<(if s3 { 3 } else { 8 }) => {
                  button(
                    class=if (model.device_value & (1 << i)) != 0 {
                      "small-button active"
                    } else {
                      "small-button"
                    },
                    attrs=attrs([
                      (
                        "aria-pressed",
                        ((model.device_value & (1 << i)) != 0).to_string(),
                      ),
                    ]),
                    on_click=emit(Hardware("device_switch", i.to_string())),
                    if s3 {
                      ["Red", "Green", "Blue"][i]
                    } else {
                      "SW\{i}"
                    },
                  )
                }
              ],
            ],
          ),
          div(class="hardware-actions", [
            action(
              emit,
              Hardware("device_run", ""),
              if model.device_running {
                "Pause counter"
              } else {
                "Run virtual counter"
              },
              "play",
              class="small-button",
            ),
            action(
              emit,
              Hardware("device_step", ""),
              "Step counter",
              "plus",
              class="small-button",
            ),
            action(
              emit,
              Hardware("device_reset", ""),
              "Reset lesson",
              "undo",
              class="small-button",
            ),
          ]),
          p(
            class="hardware-note",
            attrs=attrs([("role", "status")]),
            if !device_ready(model) {
              "Controller removed. Restore it to run the virtual lesson."
            } else {
              "\{if model.device_running {"Running"} else {"Stopped"}} · output \{output} · mode \{model.device_mode}. Browser simulation only."
            },
          ),
        ]),
      ]),
    ]),
    aside(class="panel detail-panel", [hardware_panel(emit, model)]),
  ])
}
