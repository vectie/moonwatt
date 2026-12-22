///|
fn t1_download(name : String, label : String, rev~ : String = "B") -> Html {
  a(
    escape=true,
    href=t1_path(rev) + name,
    attrs=attrs([
      (
        "download",
        (if rev.has_prefix("T2") { rev } else { "T1-" + rev }) + "." + name,
      ),
    ]),
    [desk_icon("export"), span(label)],
  )
}

///|
fn t1_switch(
  emit : @rabbita.Emit[T1Msg],
  key : String,
  value : String,
  title : String,
  active : Bool,
) -> Html {
  button(
    attrs=attrs([("aria-pressed", active.to_string())]),
    on_click=emit(SetT1(key, value)),
    title,
  )
}

///|
fn t1_workspace(emit : @rabbita.Emit[T1Msg], m : T1Desk) -> Html {
  div(class="mw-desk t1", [
    if m.rev == "U" {
      u_header(emit, m)
    } else {
      header(class="mw-header", [
        a(escape=true, class="mw-logo", href="/", [
          desk_icon("mark"),
          span("MoonWatt"),
        ]),
        strong("T1 Compute"),
        div(
          class="t1-revs",
          [
            "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O",
            "P", "Q", "R", "S", "T", "U",
          ].map(rev => {
            a(
              escape=true,
              href=t1_plot_url({ ..m, rev, }) +
                "&ref=" +
                m.selection +
                "&net=" +
                m.net,
              attrs=attrs([
                ("aria-current", if m.rev == rev { "page" } else { "false" }),
              ]),
              "Rev " + rev,
            )
          }),
        ),
        nav(
          attrs=attrs([("aria-label", "Carrier design")]),
          [
            ..[
              ("board", "3D Board"),
              ("copper", "Copper"),
              ("nets", "Net map"),
              ("layout", "PCB layout"),
              ("compare", "Compare"),
              ("circuit", "Circuit"),
              ("power", "Power"),
              ..if ["L", "M", "N", "O", "P", "Q"].contains(m.rev) {
                [("scope", "Scope")]
              } else {
                []
              },
              ("bom", "BOM"),
              ("pilot", "Pilot"),
            ]
            .filter(k => !t1_onboard(m.rev) || k.0 != "pilot")
            .map(k => t1_switch(emit, "view", k.0, k.1, k.0 == m.view)),
          ],
        ),
        span(
          class="t1-state",
          if t1_onboard(m.rev) {
            if m.rev == "S" || m.rev == "T" || m.rev == "U" {
              "Routing review · HOLD"
            } else if m.rev == "R" {
              "Partial routing · HOLD"
            } else {
              "Engineering review"
            }
          } else {
            "Awaiting bench tests"
          },
        ),
      ])
    },
    input(hidden=true, id="u-via", on_input=s => emit(SetT1("via", s))),
    input(hidden=true, id="u-foil", on_input=s => emit(SetT1("foil", s))),
    input(hidden=true, id="u-som", on_input=s => emit(SetT1("studio", s))),
    input(hidden=true, id="t1-pick", on_input=s => emit(PickT1(s))),
    input(hidden=true, id="t1-net", on_input=s => emit(SetT1("net", s))),
    input(hidden=true, id="t1-pad", on_input=s => emit(SetT1("pad", s))),
    if m.design is Some(d) &&
      d.parts.iter().find_first(p => p.id == m.selection) is Some(current) {
      let nets : Set[String] = Set([])
      for p in d.parts {
        for a in p.pads {
          if a.net != "" {
            nets.insert(a.net)
          }
        }
      }
      let choices = nets.to_array()
      choices.sort()
      if m.t2 && ["compare", "power", "bom"].contains(m.view) {
        t2_report(emit, m, d)
      } else if m.rev == "U" && ["board", "copper", "circuit"].contains(m.view) {
        u_desk(emit, d, m, current, choices)
      } else {
        let plot = m.view == "nets" || m.view == "layout"
        let layers = t1_plot_layers(m)
        let colors = t1_net_colors(choices)
        let visible = if plot { t1_plot_nets(d, layers, m.fills) } else { [] }
        div(class="t1-body", [
          div(class="t1-work", [
            div(
              class="t1-tools",
              [
                ..if m.rev == "U" && plot {
                  [t1_switch(emit, "view", "copper", "Single layer", false)]
                } else {
                  []
                },
                select(
                  attrs=attrs([("aria-label", "Component")]),
                  on_change=emit.map(id => PickT1(id)),
                  d.parts.map(p => {
                    option(
                      value=p.id,
                      selected=p.id == m.selection,
                      p.id + " · " + p.value,
                    )
                  }),
                ),
                select(
                  attrs=attrs([("aria-label", "Electrical net")]),
                  on_change=emit.map(n => SetT1("net", n)),
                  [
                    if m.net == "" {
                      option(value="", selected=true, "No net")
                    } else {
                      option(value="", disabled=true, "Net")
                    },
                    ..choices.map(n => option(value=n, selected=n == m.net, n)),
                  ],
                ),
                if m.view == "nets" {
                  select(
                    attrs=attrs([("aria-label", "Copper layer")]),
                    on_change=emit.map(n => SetT1("layer", n)),
                    t1_layers(m.rev).map(n => {
                      option(
                        value=n,
                        selected=n == layers[0],
                        t1_layer_title(n),
                      )
                    }),
                  )
                } else if m.view == "copper" {
                  select(
                    attrs=attrs([("aria-label", "Copper layer")]),
                    on_change=emit.map(n => SetT1("layer", n)),
                    ["All", ..t1_layers(m.rev)].map(n => {
                      option(
                        value=n,
                        selected=n == m.layer,
                        if n == "All" {
                          "Both sides"
                        } else {
                          n
                        },
                      )
                    }),
                  )
                } else if m.view == "board" && t1_onboard(m.rev) {
                  div(class="t1-quick", [
                    t1_switch(
                      emit,
                      "mode",
                      "rear",
                      if m.rear {
                        "Show front"
                      } else {
                        "Show back"
                      },
                      m.rear,
                    ),
                    if m.rear {
                      span("")
                    } else {
                      t1_switch(
                        emit,
                        "mode",
                        "lift",
                        if m.lifted {
                          "Fit SOM"
                        } else {
                          "Lift SOM"
                        },
                        m.lifted,
                      )
                    },
                  ])
                } else if m.view == "board" {
                  t1_switch(
                    emit,
                    "mode",
                    "lift",
                    if m.lifted {
                      "Fit SOM"
                    } else {
                      "Lift SOM"
                    },
                    m.lifted,
                  )
                } else {
                  span("")
                },
                if plot {
                  t1_plot_tools(emit, m)
                } else if m.view == "board" || m.view == "copper" {
                  t1_switch(
                    emit,
                    "mode",
                    "zoom",
                    if m.zoomed {
                      "Fit board"
                    } else {
                      "Focus"
                    },
                    m.zoomed,
                  )
                } else {
                  span("")
                },
              ],
            ),
            match m.view {
              "compare" =>
                if t1_io_rev(m.rev) {
                  t1_r_view(emit, m, d)
                } else {
                  t1_compare_view(emit, m, d)
                }
              "scope" => t1_scope(emit, m)
              "nets" | "layout" =>
                t1_plot_view(d, m, current, layers, visible, colors)
              "pilot" => t1_pilot(emit, m)
              "bom" => t1_table(emit, d)
              "power" =>
                if t1_onboard(m.rev) {
                  t1_power_d(emit, m)
                } else {
                  t1_power(emit, m)
                }
              "circuit" => t1_circuit(emit, d, m)
              _ =>
                div(class="t1-stage", [
                  if m.view == "board" {
                    t1_assembly(d, m, current)
                  } else {
                    t1_copper(d, m, current)
                  },
                  span(
                    if m.view == "board" {
                      d.size() +
                      "   /   " +
                      t1_layers(m.rev).length().to_string() +
                      " layers   /   " +
                      (if m.rear { "Rear · mirrored" } else { "Front" }) +
                      " · estimated heights"
                    } else if m.layer.has_prefix("In") {
                      if m.pending {
                        "Loading copper fills…"
                      } else if m.fills is None {
                        "Fill data unavailable. Change layer to retry."
                      } else {
                        "Refilled design · " +
                        d.planes
                        .filter(z => z.layer == m.layer)
                        .map(z => z.net)
                        .join(" / ")
                      }
                    } else {
                      "Front in teal · back in blue · selected net in gold"
                    },
                  ),
                ])
            },
          ]),
          if plot {
            t1_plot_panel(emit, m, current, layers, visible, colors)
          } else {
            t1_sidebar(emit, d, m, current)
          },
        ])
      }
    } else {
      section(class="t1-body", [
        if m.error {
          a(escape=true, href=t1_plot_url(m), "Carrier file unavailable. Retry")
        } else {
          p(if m.t2 { "Loading T2 design…" } else { "Loading T1 design…" })
        },
      ])
    },
  ])
}

///|
fn t1_context(p : @t1.Part) -> String {
  if @opt.rear(p) {
    return t1_context({ ..p, group: p.group[5:].to_owned(), })
  }
  if p.group.has_prefix("CAN") {
    let b = @t1.trunks()[@string.parse_int(p.group[3:]) catch {
        _ => return "Unknown bus"
      }]
    let ids = b.first.map(i => i.to_string()).join(" → ")
    return b.role +
      " · " +
      ids +
      (if b.other.is_empty() {
        " · 120 Ω fitted here"
      } else {
        "  /  " +
        b.other.map(i => i.to_string()).join(" → ") +
        " · Mid-trunk, no local termination"
      })
  }
  match p.group {
    "Compute" =>
      "ELF socket geometry. Confirm the mate, 12 V window, boot and I/O levels on the installed SOM."
    "Realtime" =>
      "Three FDCAN buses per G474. SWD bring-up and the 400 Hz port are pending."
    "Fabric" =>
      "JTAG-only observer · M[2:0] 101. Load the bitstream after power-up."
    "Radio" =>
      "Receive-only telemetry · external antenna. RF matching is open until tuned."
    "Buck" | "Sense" | "Sequence" =>
      "Review EN, PG, feedback and switch loops in Power. Load and thermal tests pending."
    "Control" =>
      "Two RT controllers, three classic CAN buses each. See Pilot for timing and fault tests. No motion or stop authority."
    "Telemetry" =>
      "XIAO ESP32-S3 receives diagnostic data only. D6 has no carrier connection."
    "Timing" =>
      "Cmod A7-35T observes timing. Confirm DIP orientation and configure pins as inputs before use."
    "Input" =>
      "Protected 12 V inputs only. P3.87 enables U6. Compare J2.1 with TP5 and TP6 during startup."
    "Vision" =>
      "USB3 host to a separately powered hub. Verify the connector and controlled impedance."
    "Link" =>
      "UART9_M2 · 3.3 V per Forlinx. U5 follows P3.87. Confirm TP11 and the actual bank before attaching the host."
    "Mount" =>
      "H1–4 chassis M3 · H5–8 SOM M2. Verify spacer height, insulation and clearance."
    "FPGA bypass" | "FPGA bulk" => {
      let rail = p.pads[0].net
      "FPGA decoupling between \{rail} and GND. Inspect both rear leads in PCB layout."
    }
    "Probe" =>
      "Test point on \{p.value} at (\{pi_round3(p.x.to_double()/1000)}, \{pi_round3(p.y.to_double()/1000)}) mm, front-view coordinates."
    _ if p.footprint == "SIP3" =>
      "5 V / 2 A module. Check startup and thermal margin under real load."
    _ => "Inspect the connected pads in PCB layout."
  }
}

///|
fn t1_sidebar(
  emit : @rabbita.Emit[T1Msg],
  d : T1Layout,
  m : T1Desk,
  p : @t1.Part,
) -> Html {
  let pins = p.pads.filter(a => a.net != "" && a.net != "GND")
  pins.append(p.pads.filter(a => a.net == "GND"))
  let active = d.traces.filter(t => t.net == m.net && t.layer != "via")
  let mut length = 0.0
  for t in active {
    let x = (t.x - t.u).to_double()
    let y = (t.y - t.v).to_double()
    length += (x * x + y * y).sqrt() / 1000
  }
  aside(class="t1-side", [
    code(
      (if t1_onboard(m.rev) && !@opt.rear(p) { "Front · " } else { "" }) +
      p.group +
      "  /  " +
      p.fit,
    ),
    h2(p.id + " · " + p.value),
    code(p.mpn),
    @html.p(
      if ["K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"].contains(m.rev) &&
        p.id == "J3" {
        "USB3 host · check finished holes and the shell datum 11.78 mm from the edge. See Connector tolerances below."
      } else if t1_onboard(m.rev) && p.group == "Control" {
        "3.3 V IMU interface on STM32 A."
      } else if t1_onboard(m.rev) &&
        (p.group == "Timing" || p.group == "Telemetry") {
        "Series isolation for passive monitoring."
      } else {
        t1_context(p)
      },
    ),
    if m.net != "" {
      div(class="t1-stat", [
        strong(
          if m.rev == "U" && m.plot.pad != "" {
            p.id + ":" + m.plot.pad + " · " + m.net
          } else {
            m.net
          },
        ),
        span("\{pi_round3(length)} mm · all tracks"),
      ])
    } else {
      span("")
    },
    div(
      class="t1-pins",
      [
        ..pins.map(a => {
          button(
            on_click=emit(
              if m.rev == "U" {
                SetT1("pad", p.id + ":" + a.id)
              } else {
                SetT1("net", a.net)
              },
            ),
            attrs=attrs([
              (
                "aria-pressed",
                (a.net == m.net &&
                (m.rev != "U" || m.plot.pad == "" || m.plot.pad == a.id)).to_string(),
              ),
              (
                "title",
                a.name +
                " · " +
                (a.x.to_double() / 1000).to_string() +
                ", " +
                (a.y.to_double() / 1000).to_string() +
                " mm",
              ),
            ]),
            [
              code(a.id),
              span(
                if a.name != a.net && a.name != a.id {
                  a.name + " → " + a.net
                } else {
                  a.net
                },
              ),
            ],
          )
        }),
      ],
    ),
    if pins.length() < p.pads.length() {
      details(
        [
          summary("\{p.pads.length()-pins.length()} unused lands"),
          ..p.pads
          .filter(a => a.net == "")
          .map(a => div([code(a.id + " · " + a.name)])),
        ],
      )
    } else {
      span("")
    },
    if t1_onboard(m.rev) {
      div(
        class="t1-files",
        [
          h3("Rev " + m.rev + " · review only"),
          ..[
            ("review.zip", "KiCad project + libraries"),
            ("kicad_pcb", "PCB layout"),
            ("kicad_sch", "Schematic"),
            ("bom.csv", "Candidate BOM"),
            ("pins.csv", "Pin assignments"),
            ("placement.csv", "Two-sided placement"),
            (
              "compare.json",
              if ["L", "M", "N", "O", "P", "Q"].contains(m.rev) {
                "Power and routing audit"
              } else {
                "Routing audit"
              },
            ),
            ..if m.rev == "S" || m.rev == "T" || m.rev == "U" {
              [
                ..if m.rev == "U" {
                  []
                } else {
                  [
                    ("search.json", "Routing passes"),
                    ("finish.json", "Routing adjustments"),
                  ]
                },
                ..if m.rev == "T" || m.rev == "U" {
                  [
                    ("tuning.json", "Differential tuning"),
                    ("stubs.csv", "Stub locations · review only"),
                  ]
                } else {
                  []
                },
                ("contacts.csv", "Socket and USB-A checks"),
                ("sites.json", "R and S coordinates"),
                ("copper.json", "Refilled copper report"),
              ]
            } else if m.rev == "R" {
              [
                ("gaps.json", "Open branches"),
                ("sites.json", "Placement trials"),
              ]
            } else if ["K", "L", "M", "N", "O", "P", "Q"].contains(m.rev) {
              [("contacts.csv", "Connector tolerances")]
            } else {
              []
            },
          ].map(f => t1_download(f.0, f.1, rev=m.rev)),
        ],
      )
    } else {
      div(
        class="t1-files",
        [
          h3("Design files"),
          ..[
            ("review.zip", "Rev " + m.rev + " · review package"),
            ("Gerber.zip", "Gerbers + drills · DFM review"),
            ("JLC-BOM.csv", "JLC top SMT · BOM"),
            ("JLC-CPL.csv", "JLC top SMT · placement"),
            ("pdf", "Schematic PDF"),
            ("fit.svg", "1:1 mechanical check"),
            ("kicad_sch", "Schematic"),
            ("kicad_pcb", "PCB layout"),
            ("pins.csv", "Pin map"),
            ("bom.csv", "Bill of materials"),
          ].map(f => t1_download(f.0, f.1, rev=m.rev)),
          t1_download("M7.zip", "Rev B · shared Cortex-M7 core"),
          a(
            escape=true,
            href="https://github.com/vectie/moonwatt/tree/main/public/t1" +
              (if m.rev == "C" { "-c" } else { "" }),
            attrs=attrs([("target", "_blank"), ("rel", "noopener")]),
            [desk_icon("external"), span("Project and libraries")],
          ),
        ],
      )
    },
    @html.p(
      "Ordering on hold. Confirm P1–P4, J3, impedance and assembly with the supplier.",
    ),
  ])
}

///|
fn t1_circuit(emit : @rabbita.Emit[T1Msg], d : T1Layout, m : T1Desk) -> Html {
  let connected = d.parts.filter(p => p.pads.any(a => a.net == m.net))
  if m.net == "" {
    return section(class="t1-scroll", [
      p("Mechanical feature. Choose a net to trace an electrical connection."),
    ])
  }
  section(class="t1-scroll", [
    h2(m.net),
    p(
      if t1_io_rev(m.rev) {
        r_net_state(m)
      } else {
        "Shared net · choose a terminal, then a different pin to follow the circuit."
      },
    ),
    div(
      class="t1-tree",
      [
        ..connected.map(p => {
          let pins = p.pads.filter(a => a.net == m.net)
          div(class="t1-node", [
            button(
              on_click=emit(PickT1(p.id)),
              attrs=attrs([("aria-pressed", (p.id == m.selection).to_string())]),
              [strong(p.id + "  " + p.value), code(p.fit + " · " + p.mpn)],
            ),
            code(
              "Pins  " +
              pins
              .map(a => {
                if a.id == a.name || a.name == a.net {
                  a.id
                } else {
                  a.id + " " + a.name
                }
              })
              .join(", "),
            ),
            div(
              class="t1-neighbors",
              [
                ..p.pads
                .filter(a => a.net != "" && a.net != m.net && a.net != "GND")
                .map(a => button(on_click=emit(SetT1("net", a.net)), a.net)),
              ],
            ),
          ])
        }),
      ],
    ),
  ])
}

///|
fn t1_table(emit : @rabbita.Emit[T1Msg], d : T1Layout) -> Html {
  section(class="t1-scroll", [
    h2("Assembly · \{d.parts.length()} footprints"),
    p(
      "HOLD and TBD need confirmation. DNP stays open. BARE is a PCB feature. FIT describes design intent only.",
    ),
    table([
      thead([
        tr([th("Ref"), th("Side"), th("Value"), th("Candidate"), th("Fit")]),
      ]),
      tbody(
        d.parts.map(p => {
          tr([
            td([button(on_click=emit(PickT1(p.id)), p.id)]),
            td(if @opt.rear(p) { "Back" } else { "Front" }),
            td(p.value),
            td(p.mpn),
            td(p.fit),
          ])
        }),
      ),
    ]),
  ])
}

///|
fn T1Desk::budget(m : T1Desk) -> @t1.Budget? {
  let a = m.loads.map(s => @string.parse_int(s) catch { _ => -1 })
  @t1.budget(
    som_ma=a[0],
    controller_ma=a[1],
    phy_ma=a[2],
    imu_ma=a[3],
    radio_ma=a[4],
    fpga_ma=a[5],
    usb_ma=a[6],
    efficiency=a[7],
  )
}

///|
fn t1_power(emit : @rabbita.Emit[T1Msg], m : T1Desk) -> Html {
  section(class="t1-scroll", [
    h2("Power budget"),
    p(
      "12 V maintained logic supply · editable allocations only. Includes each load once. Excludes the external hub, stop and motors.",
    ),
    if m.budget() is Some(b) {
      div(
        class="t1-budget",
        [
          h2("\{pi_round3(b.watts)} W  ·  \{pi_round3(b.watts/12)} A at 12 V"),
          strong(
            if b.within {
              "Within design allocations"
            } else {
              "Over budget · reduce the load"
            },
          ),
          p(
            "\{pi_round3(b.loss_w)} W conversion loss · \{b.margin_ma} mA minimum 5 V margin",
          ),
          ..[
            ("SOM12", "J1 → FET3588-C", b.som_ma, 3000),
            (
              "CTRL12",
              "J2 → U6 · estimated \{pi_round3(b.junction_c)} °C at 40 °C ambient",
              b.switch_ma.round().to_int(),
              2000,
            ),
            ("RT5", "U6 → U2 → RT A/B + CAN + IMU", b.rt_ma, 2000),
            ("AUX5", "U6 → U1 → Radio + timing + USB", b.aux_ma, 2000),
          ].map(item => {
            div([
              button(on_click=emit(SetT1("net", item.0)), item.1),
              code("\{item.2} / \{item.3} mA"),
              div(class="t1-meter", [
                span(
                  attrs=attrs([
                    (
                      "style",
                      "width:\{(100*item.2/item.3).min(100)}%;background:" +
                      (if item.2 > item.3 { "#e55a40" } else { "#2ca695" }),
                    ),
                  ]),
                  "",
                ),
              ]),
            ])
          }),
        ],
      )
    } else {
      p(
        "Check the load and efficiency. No valid input-power solution for these values.",
      )
    },
    div(
      class="t1-loads",
      [
        ..[
          "SOM", "Each RT", "Each CAN PHY", "IMU + translation", "Radio", "Artix",
          "USB port", "Buck efficiency",
        ].mapi((i, name) => {
          label([
            span(name),
            input(
              value=m.loads[i],
              inputmode="numeric",
              on_input=emit.map(s => LoadT1(i, s)),
            ),
            code(if i == 7 { "%" } else { "mA" }),
          ])
        }),
      ],
    ),
    button(on_click=emit(SetT1("mode", "reset")), "Restore allocations"),
  ])
}
