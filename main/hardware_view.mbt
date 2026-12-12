///|
fn measured(value : Double?, unit : String) -> String {
  match value {
    Some(v) => "\{(v*1000).to_int().to_double()/1000.0} \{unit}"
    None => "Floating / unknown"
  }
}

///|
fn hardware_panel(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let query = model.hardware_query.to_lower()
  let kit = model.page == "kit"
  let device = model.page == "devices"
  let has_elf = if device {
    false
  } else if model.page == "workbench" {
    model.nodes.any(n => n.kind == "elf")
  } else {
    model.board == "elf"
  }
  let catalog = if device {
    @lab.connected_components(model.device_board)
  } else if kit {
    @lab.ecb_components()
  } else if has_elf {
    @lab.elf_components()
  } else {
    []
  }
  let defaults = if device {
    if model.device_board == "s3" {
      ["S3.MODULE", "S3.J1", "S3.J3", "S3.RGB", "S3.USB_UART", "S3.USB_NATIVE"]
    } else {
      [
        "PRX100.U7", "PRX100.U3", "PRX100.U2", "PRX100.U14", "PRX100.P1", "PRX100.SEG1",
        "PRX100.R9",
      ]
    }
  } else if kit {
    [
      "ECB.core.U8", "ECB.core.U1", "ECB.core.BTB_1", "ECB.base.J14", "ECB.base.J1",
      "ECB.camera.U1", "ECB.lcd.FPC1",
    ]
  } else {
    ["CORE.RK3588", "P26", "P28", "P13", "R81", "C20"]
  }
  let filtered = catalog.filter(c => {
    if query == "" {
      defaults.contains(c.id)
    } else {
      "\{c.id} \{c.value} \{c.footprint}".to_lower().contains(query) ||
      c.pins.any(p => p.net.to_lower().contains(query))
    }
  })
  let visible = filtered.iter().take(24).to_array()
  div(class="hardware-panel", [
    div(class="lesson-caption", [
      h2(
        if device {
          "Board components"
        } else if kit {
          "RK3588 components"
        } else if has_elf {
          "ELF components"
        } else {
          "Bench components"
        },
      ),
      badge(
        if has_elf || kit || device {
          "\{catalog.length()} objects"
        } else {
          "Editable parts"
        },
      ),
    ]),
    p(
      class="muted",
      "Select a component on the board or search its reference. Geometry, pins and electrical edits share the same component identity.",
    ),
    div(class="hardware-actions", [
      if has_elf && !kit {
        action(
          emit,
          Hardware("core", ""),
          if model.core_visible {
            "Hide core module"
          } else {
            "Show core module"
          },
          "layers",
          class="small-button",
        )
      } else {
        span("")
      },
      if has_elf && !kit && model.page != "workbench" {
        action(
          emit,
          Mission(0),
          "Wiring lesson",
          "circuit",
          class="small-button",
        )
      } else {
        span("")
      },
      action(
        emit,
        Hardware("reset", ""),
        "Reset edits",
        "undo",
        class="small-button",
      ),
    ]),
    label(class="hardware-field", [
      span("Find a component"),
      input(
        input_type=Search,
        value=model.hardware_query,
        placeholder=if device {
          if model.device_board == "s3" {
            "MODULE, J1, RGB, USB…"
          } else {
            "U7, R9, P1, DDR, TTL_TX…"
          }
        } else if kit {
          "U8, BTB_1, IMX415, MIPI…"
        } else {
          "P26, R81, RK3588, 100nF…"
        },
        on_input=s => emit(Hardware("query", s)),
      ),
    ]),
    div(
      class="component-list",
      [
        ..visible.map(c => {
          button(
            class=if c.id == model.hardware_id {
              "component-result selected"
            } else {
              "component-result"
            },
            on_click=emit(Hardware("select", c.id)),
            [
              span(c.id),
              span(class="muted", @lab.hardware_value(c, model.hardware_edits)),
            ],
          )
        }),
        ..if model.page == "workbench" {
          model.nodes
          .filter(n => ["resistor", "capacitor"].contains(n.kind))
          .map(n => {
            button(
              class="component-result",
              on_click=emit(Hardware("select", "NODE.\{n.id}")),
              [span(n.id), span(@lab.component_name(n.kind))],
            )
          })
        } else {
          []
        },
      ],
    ),
    if filtered.length() > 24 {
      p(
        class="muted",
        "Showing 24 of \{filtered.length()} matches. Refine the search.",
      )
    } else {
      div("")
    },
    match selected_hardware(model) {
      Some(c) => component_details(emit, model, c)
      None => p("Select a component to inspect it.")
    },
    electrical_panel(emit, model, catalog),
    if has_elf && !kit {
      details([
        summary("Assembly groups"),
        div(
          class="anatomy-list",
          @lab.board_parts_for("elf").mapi((i, name) => {
            action(emit, Part(i), name, "chip", class="small-button")
          }),
        ),
      ])
    } else {
      div("")
    },
    if has_elf && !kit {
      elf_details()
    } else {
      div("")
    },
  ])
}

///|
fn component_details(
  emit : @rabbita.Emit[Msg],
  model : Model,
  c : @lab.HardwareComponent,
) -> Html {
  let enabled = @lab.hardware_enabled(c.id, model.hardware_edits)
  let source_link = model.page != "kit" &&
    model.page != "devices" &&
    @lab.elf_components().any(part => part.id == c.id) &&
    !c.id.has_prefix("CORE.")
  let fragment = if source_link { lab_fragment(model) } else { "" }
  let editable = ["resistor", "capacitor"].contains(c.kind)
  let branch = model.hardware_report.branches.filter(b => b.id == c.id).get(0)
  div(class="component-details", [
    div(class="lesson-caption", [h3(c.id), badge(c.side)]),
    p(class="component-value", @lab.hardware_value(c, model.hardware_edits)),
    p(
      class="muted",
      c.footprint.split(":").last().unwrap_or(c.footprint[:]).to_owned(),
    ),
    p(class="component-source", c.source),
    div(class="hardware-actions", [
      action(
        emit,
        Hardware("focus", ""),
        "Focus",
        "search",
        class="small-button",
      ),
      if c.kind != "assembly" {
        action(
          emit,
          Hardware("presence", ""),
          if enabled {
            "Remove component"
          } else {
            "Restore component"
          },
          "layers",
          class="small-button",
        )
      } else {
        div("")
      },
    ]),
    if !enabled {
      p(
        class="hardware-note",
        "Removed from the model and electrical analysis.",
      )
    } else {
      div("")
    },
    if editable {
      div(class="hardware-edit", [
        passive_note(c, model.hardware_edits),
        label(class="hardware-field", [
          span("Value"),
          input(
            value=if model.hardware_draft == "" {
              @lab.hardware_value(c, model.hardware_edits)
            } else {
              model.hardware_draft
            },
            on_input=s => emit(Hardware("draft", s)),
          ),
        ]),
        action(
          emit,
          Hardware("apply", ""),
          "Apply value",
          "check",
          class="small-button",
        ),
        if model.hardware_draft != "" &&
          @lab.electrical_value(model.hardware_draft, c.kind) is None {
          p(
            class="hardware-note",
            "Use a value such as 4K7, 10K, 100nF or 1uF.",
          )
        } else {
          div("")
        },
      ])
    } else {
      div("")
    },
    if branch is Some(b) {
      div(class="hardware-readings", [
        metric(
          if c.id.has_prefix("NODE.") {
            "Current · A to B"
          } else {
            "Current · pin 1 to 2"
          },
          measured(b.amps.map(v => v * 1000), "mA"),
        ),
        metric("Dissipation", measured(b.watts.map(v => v * 1000), "mW")),
      ])
    } else {
      div("")
    },
    if c.pins.is_empty() {
      p(
        class="hardware-note",
        "No source pin/net model is available for this reconstructed object.",
      )
    } else {
      div([
        h3("Pins & nets"),
        if c.pins.length() > 40 {
          label(class="hardware-field", [
            span("Find a pin or net"),
            input(
              input_type=Search,
              value=model.hardware_pin_query,
              placeholder="AN30, MIPI, GND…",
              on_input=s => emit(Hardware("pin_query", s)),
            ),
          ])
        } else {
          span("")
        },
        if model.hardware_pad != "" {
          p(
            class="hardware-note",
            "Jumper start: \{model.hardware_pad}. Choose a destination pad.",
          )
        } else {
          p(
            class="muted",
            "Trace highlights a net. Jumper connects two source pads.",
          )
        },
        div(class="hardware-pins", [
          table([
            thead([tr([th("Pin"), th("Net / voltage"), th("Connect")])]),
            tbody(
              c.pins
              .filter(p => {
                p.number != "" &&
                (
                  model.hardware_pin_query == "" ||
                  p.number
                  .to_lower()
                  .contains(model.hardware_pin_query.to_lower()) ||
                  p.net.to_lower().contains(model.hardware_pin_query.to_lower())
                )
              })
              .map(p => {
                tr([
                  td(
                    if source_link && p.net != "" {
                      a(
                        class="net-button",
                        escape=true,
                        href=pcb_link(c.id, p.number) + fragment,
                        title="Inspect \{c.id}:\{p.number} in board source",
                        "\{p.number} ↗",
                      )
                    } else {
                      span(p.number)
                    },
                  ),
                  td([
                    button(
                      class=if p.net == model.hardware_net {
                        "net-button active"
                      } else {
                        "net-button"
                      },
                      on_click=emit(Hardware("net", p.net)),
                      if p.net == "" {
                        if c.id.has_prefix("CORE.J") {
                          "Unassigned"
                        } else {
                          "Unconnected"
                        }
                      } else {
                        p.net
                      },
                    ),
                    if !model.hardware_report.nets.is_empty() {
                      span(
                        class="net-reading",
                        measured(
                          @lab.net_voltage(model.hardware_report.nets, p.net),
                          "V",
                        ),
                      )
                    } else {
                      span("")
                    },
                  ]),
                  td([
                    if p.net != "" && !c.id.has_prefix("NODE.") {
                      button(
                        class="pin-connect",
                        title="Jumper from \{c.id}:\{p.number}",
                        on_click=emit(Hardware("pad", "\{c.id}:\{p.number}")),
                        if model.hardware_pad == "\{c.id}:\{p.number}" {
                          "Selected"
                        } else {
                          "Jumper"
                        },
                      )
                    } else {
                      span("")
                    },
                    if model.page == "workbench" && c.id == "P26" {
                      div(
                        model.nodes
                        .filter(n => n.kind == "elf")
                        .iter()
                        .take(1)
                        .map(n => {
                          button(
                            class="pin-connect",
                            on_click=emit(Pin("\{n.id}.P\{p.number}")),
                            "Wire",
                          )
                        })
                        .to_array(),
                      )
                    } else if c.id.has_prefix("NODE.") {
                      button(
                        class="pin-connect",
                        on_click=emit(Pin(p.net)),
                        "Wire",
                      )
                    } else {
                      span("")
                    },
                  ]),
                ])
              }),
            ),
          ]),
        ]),
      ])
    },
    if model.hardware_net != "" {
      p(
        class="hardware-note",
        "Tracing \{model.hardware_net} · \{traced_components(model).length()} components across \{traced_nets(model).length()} linked nets.",
      )
    } else {
      div("")
    },
    if !active_jumpers(model).is_empty() {
      details(
        [
          summary("PCB jumpers · \{active_jumpers(model).length()}"),
          ..active_jumpers(model).map(pair => {
            let (i, w) = pair
            button(
              class="jumper-row",
              on_click=emit(Hardware("remove_jumper", i.to_string())),
              "\{w.a} to \{w.b} · Remove",
            )
          }),
        ],
      )
    } else {
      div("")
    },
  ])
}

///|
fn electrical_panel(
  emit : @rabbita.Emit[Msg],
  model : Model,
  catalog : Array[@lab.HardwareComponent],
) -> Html {
  let parts = electrical_parts(model)
  let report = model.hardware_report
  let solved = report.nets.filter(n => n.volts is Some(_)).length()
  details(class="electrical-panel", [
    summary("Electrical analysis · DC & RC"),
    coverage_note(catalog, model.hardware_edits),
    label(class="hardware-field", [
      span("RC window · 80 samples"),
      select(
        on_change=emit.map(v => Hardware("interval", v)),
        [
          "1 ns", "10 ns", "100 ns", "1 µs", "10 µs", "100 µs", "1 ms", "10 ms",
        ].map(k => {
          option(
            value=k,
            selected=k == model.hardware_interval,
            time_label(sample_interval(k) * 80) + " · step " + k,
          )
        }),
      ),
    ]),
    p(
      class="muted",
      "Changing the window resets the trace. Playback advances one simulation step per display tick.",
    ),
    p(
      class="muted",
      "Analyze known resistor/capacitor values and your wires. Apply an explicit supply relative to \{hardware_ground(model)}. Unknown values and semiconductor behavior are excluded.",
    ),
    label(class="hardware-field", [
      span("Supply net"),
      input(value=model.hardware_supply_net, on_input=s => {
        emit(Hardware("supply_net", s))
      }),
    ]),
    label(class="hardware-field", [
      span("Supply voltage · V"),
      input(
        input_type=Number,
        min=0,
        max=24,
        value=model.hardware_supply,
        on_input=s => emit(Hardware("supply", s)),
        attrs=attrs([("step", "0.1")]),
      ),
    ]),
    if model.hardware_dirty {
      p(
        class="hardware-note",
        attrs=attrs([("role", "status")]),
        "Source changed. Solve or step to update the previous readings.",
      )
    } else {
      div("")
    },
    if model.hardware_net != "" {
      action(
        emit,
        Hardware("source_probe", ""),
        "Use probe as supply net",
        "circuit",
        class="small-button",
      )
    } else {
      div("")
    },
    div(class="hardware-actions", [
      action(
        emit,
        Hardware("dc", ""),
        "Solve DC",
        "circuit",
        class="small-button",
      ),
      action(
        emit,
        Hardware("step", ""),
        "Step " + model.hardware_interval,
        "play",
        class="small-button",
      ),
      action(
        emit,
        Hardware("transient", ""),
        if model.hardware_running {
          "Pause RC"
        } else {
          "Run RC"
        },
        "play",
        class="small-button",
      ),
      action(
        emit,
        Hardware("analysis_reset", ""),
        "Reset analysis",
        "undo",
        class="small-button",
      ),
    ]),
    p(
      class="hardware-note",
      "\{parts.filter(p=>p.kind=="resistor").length()} resistor/link models · \{parts.filter(p=>p.kind=="capacitor").length()} capacitor models · \{time_label(model.hardware_time)} simulated",
    ),
    if !report.issues.is_empty() {
      p(
        class="hardware-error",
        attrs=attrs([("role", "alert")]),
        report.issues.join(" "),
      )
    } else if !report.nets.is_empty() {
      p(
        class="hardware-note",
        "\{solved} referenced nets solved · \{report.nets.length()-solved} floating nets. Select a net in the pin table to probe it.",
      )
    } else {
      div("")
    },
    if model.hardware_net != "" {
      div(class="electrical-probe", [
        h3(model.hardware_net),
        p(
          class="probe-value",
          measured(@lab.net_voltage(report.nets, model.hardware_net), "V"),
        ),
        waveform(model.hardware_samples, model.hardware_interval),
      ])
    } else {
      div("")
    },
    p(
      class="hardware-note",
      "Coverage: linear DC and RC transients. Semiconductor, CPU, memory, RF and regulator behavior is unmodeled. A source pin list establishes connectivity, not a device behavior model. Zero-ohm links and added wires use 1 mΩ.",
    ),
  ])
}

///|
fn waveform(samples : Array[Double], interval : String) -> Html {
  if samples.length() < 2 {
    return p(
      class="muted",
      "Run RC while probing a net to collect its voltage trace.",
    )
  }
  let mut lo = 0.0
  let mut hi = 0.1
  for value in samples {
    lo = lo.min(value)
    hi = hi.max(value)
  }
  let span_ = (hi - lo).max(0.1)
  let points = samples.mapi((i, v) => {
    (
      12 + i * 266 / (samples.length() - 1),
      120 - ((v - lo) / span_ * 96).to_int(),
    )
  })
  div(
    class="waveform",
    attrs=attrs([
      ("role", "img"),
      ("aria-label", "Voltage samples every " + interval),
    ]),
    [
      @svg.svg(view_box="0 0 300 148", [
        @svg.line(
          x1=12,
          y1=120,
          x2=280,
          y2=120,
          stroke="#a8b3c1",
          stroke_width=1,
        ),
        @svg.polyline(points~, fill="none", stroke="#5473d4", stroke_width=2),
        @svg.svg_text(x=12, y=14, text=measured(Some(hi), "V"), fill="#607086"),
        @svg.svg_text(
          x=12,
          y=142,
          text="\{samples.length()} samples · Δt \{interval}",
          fill="#607086",
        ),
      ]),
    ],
  )
}
