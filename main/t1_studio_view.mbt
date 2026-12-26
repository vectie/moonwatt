///|
fn u_header(emit : @rabbita.Emit[T1Msg], m : T1Desk) -> Html {
  header(class="u-bar", [
    a(escape=true, class="mw-logo", href="/", [
      desk_icon("mark"),
      span("MoonWatt"),
    ]),
    details(class="u-revision", [
      summary([
        strong(if m.t2 { "T2 Compute" } else { "T1 Compute" }),
        span(
          if m.synthesis {
            "Rev " + m.t2_letter()
          } else if m.t2 {
            "Compiled"
          } else {
            "Rev U"
          },
        ),
        desk_icon("down"),
      ]),
      div(
        [
          "T2-T", "T2-S", "T2-R", "T2-Q", "T2-P", "T2-O", "T2-N", "T2-M", "T2-L",
          "T2-K", "T2-J", "T2-I", "T2-H", "T2-G", "T2-F", "T2-E", "T2-D", "T2-C",
          "T2-B", "T2", "U", "T", "S", "R", "Q", "P", "O", "N", "M", "L", "K", "J",
          "I", "H", "G", "F", "E", "D", "C", "B",
        ].map(rev => {
          a(
            escape=true,
            href=if rev == "U" || rev.has_prefix("T2") {
              u_share_url({
                ..m,
                t2: rev.has_prefix("T2"),
                synthesis: rev.has_prefix("T2-"),
                dual: rev == "T2-T",
                switching: rev.has_prefix("T2-") && rev >= "T2-S",
                balance: rev.has_prefix("T2-") && rev >= "T2-R",
                share: rev.has_prefix("T2-") && rev >= "T2-Q",
                socket: rev.has_prefix("T2-") && rev >= "T2-P",
                auto: rev.has_prefix("T2-") && rev >= "T2-O",
                corridor: rev.has_prefix("T2-") && rev >= "T2-N",
                usb: rev.has_prefix("T2-") && rev >= "T2-M",
                islands: rev.has_prefix("T2-") && rev >= "T2-L",
                respace: rev.has_prefix("T2-") && rev >= "T2-K",
                co_place: rev.has_prefix("T2-") && rev >= "T2-J",
                fanout: rev.has_prefix("T2-") && rev >= "T2-I",
                ordered: rev.has_prefix("T2-") && rev >= "T2-H",
                regional: rev.has_prefix("T2-") && rev >= "T2-G",
                robust: rev.has_prefix("T2-") && rev >= "T2-D",
                bundle: rev.has_prefix("T2-") && rev >= "T2-F",
                joint: rev.has_prefix("T2-") && rev >= "T2-E",
                tree: rev == "T2-C",
                studio: { ..m.studio, via: -1, },
              })
            } else {
              t1_plot_url({
                ..m,
                rev,
                t2: false,
                synthesis: false,
                tree: false,
                robust: false,
                bundle: false,
                joint: false,
                regional: false,
                ordered: false,
                co_place: false,
                islands: false,
                dual: false,
                switching: false,
                balance: false,
                share: false,
                socket: false,
                auto: false,
                corridor: false,
                usb: false,
                respace: false,
                fanout: false,
              }) +
              "&ref=" +
              pcb_encode(m.selection) +
              "&net=" +
              pcb_encode(m.net)
            },
            if rev == "T2-T" {
              "T2 Rev T"
            } else if rev == "T2-S" {
              "T2 Rev S"
            } else if rev == "T2-R" {
              "T2 Rev R"
            } else if rev == "T2-Q" {
              "T2 Rev Q"
            } else if rev == "T2-P" {
              "T2 Rev P"
            } else if rev == "T2-O" {
              "T2 Rev O"
            } else if rev == "T2-N" {
              "T2 Rev N"
            } else if rev == "T2-M" {
              "T2 Rev M"
            } else if rev == "T2-L" {
              "T2 Rev L"
            } else if rev == "T2-K" {
              "T2 Rev K"
            } else if rev == "T2-J" {
              "T2 Rev J"
            } else if rev == "T2-I" {
              "T2 Rev I"
            } else if rev == "T2-H" {
              "T2 Rev H"
            } else if rev == "T2-G" {
              "T2 Rev G"
            } else if rev == "T2-F" {
              "T2 Rev F"
            } else if rev == "T2-E" {
              "T2 Rev E"
            } else if rev == "T2-D" {
              "T2 Rev D"
            } else if rev == "T2-C" {
              "T2 Rev C"
            } else if rev == "T2-B" {
              "T2 Rev B"
            } else if rev == "T2" {
              rev
            } else {
              "Rev " + rev
            },
          )
        }),
      ),
    ]),
    nav(
      attrs=attrs([("aria-label", "Board views")]),
      [
        ("board", "board", "3D Board"),
        ("copper", "layers", "PCB layout"),
        ("circuit", "circuit", "Circuit"),
      ].map(k => {
        let active = m.view == k.0 ||
          (k.0 == "copper" && ["layout", "nets"].contains(m.view))
        button(
          attrs=attrs([("aria-pressed", active.to_string())]),
          on_click=emit(SetT1("view", k.0)),
          [desk_icon(k.1), span(k.2)],
        )
      }),
    ),
    div(
      class="u-review",
      [
        ..[
          ("compare", if m.t2 { "Compiler" } else { "Compare" }),
          ("power", "Power"),
          ("bom", "BOM"),
        ].map(k => t1_switch(emit, "view", k.0, k.1, m.view == k.0)),
        span(title="Engineering review only. Do not fabricate.", "HOLD"),
      ],
    ),
  ])
}

///|
fn u_layers(emit : @rabbita.Emit[T1Msg], m : T1Desk) -> Html {
  div(
    class="u-layers",
    attrs=attrs([("aria-label", "Copper foils")]),
    Array::makei(6, i => {
      let layer = @studio.foils[i]
      button(
        attrs=attrs([
          ("aria-pressed", (i == m.u_face()).to_string()),
          ("aria-label", "L" + (i + 1).to_string() + " " + layer),
        ]),
        on_click=emit(SetT1("foil", layer)),
        [
          span(class="u-swatch", style=["background:" + @studio.palette[i]], ""),
          strong("L" + (i + 1).to_string()),
          span(layer),
        ],
      )
    }),
  )
}

///|
fn u_tools(emit : @rabbita.Emit[T1Msg], m : T1Desk) -> Html {
  let a = m.studio
  let board = m.view == "board"
  let exploded = board && a.spread > 0
  let face = m.u_face()
  let outer = face == 0 || face == 5
  fn sw(key, title, on) {
    t1_switch(emit, "studio", key, title, on)
  }
  div(class="u-tools", [
    if board {
      div(class="u-group", [
        t1_switch(emit, "side", "front", "Front", !m.rear),
        t1_switch(emit, "side", "back", "Back", m.rear),
        sw("explode", "Explode", exploded),
      ])
    } else {
      div(class="u-group", [
        t1_switch(emit, "view", "copper", "Single layer", true),
        t1_switch(emit, "view", "layout", "Overlay", false),
        t1_switch(emit, "view", "nets", "Net map", false),
      ])
    },
    div(
      class="u-options",
      [
        ..if exploded {
          [
            label([
              span("Spacing"),
              input(
                input_type=Range,
                min=20,
                max=100,
                step=5,
                value=a.spread.to_string(),
                on_input=s => emit(SetT1("spread", s)),
              ),
            ]),
          ]
        } else if board {
          [
            sw("mask", "Mask", a.mask),
            ..if m.rear {
              []
            } else {
              [sw("silk", "Silk", a.silk)]
            },
          ]
        } else if outer {
          [
            sw("coat", "Mask", a.coat),
            sw("paste", "Paste", a.paste),
            ..if face == 0 {
              [sw("print", "Silk", a.print)]
            } else {
              []
            },
          ]
        } else {
          [span("Internal copper")]
        },
        ..if board && (!exploded || face == (if m.rear { 5 } else { 0 })) {
          [
            sw("bodies", "Parts", a.bodies),
            ..if !m.rear && a.bodies {
              [sw("som", "SOM", a.som)]
            } else {
              []
            },
          ]
        } else {
          []
        },
        ..if outer {
          [sw("labels", "Refs", a.labels)]
        } else {
          []
        },
        sw("highlight", "Highlight", a.highlight),
      ],
    ),
  ])
}

///|
fn u_viewport(emit : @rabbita.Emit[T1Msg], d : T1Layout, m : T1Desk) -> Html {
  let board = m.view == "board"
  let peeled = board && m.studio.spread > 0
  fn camera(action : String, name : String, glyph : String) {
    button(
      title=name,
      attrs=attrs([("aria-label", name)]),
      on_click=emit(SetT1("camera", action)),
      if glyph != "" {
        desk_icon(glyph)
      } else {
        span(name)
      },
    )
  }
  div(class="u-work", [
    u_tools(emit, m),
    if !board || peeled {
      u_layers(emit, m)
    } else {
      span("")
    },
    div(class="u-well", [
      @html.canvas(
        id="u-stage",
        attrs=attrs([
          (
            "aria-label",
            if board {
              if m.synthesis {
                "T2 Rev " + m.t2_letter() + " 3D assembly"
              } else if m.t2 {
                "T2 3D assembly"
              } else {
                "T1 Rev U 3D assembly"
              }
            } else {
              (if m.synthesis {
                "T2 Rev " + m.t2_letter() + " "
              } else if m.t2 {
                "T2 "
              } else {
                "T1 Rev U "
              }) +
              @studio.foils[m.u_face()] +
              " copper"
            },
          ),
        ]),
        "Choose a part, pad, net or via in the inspector.",
      ),
      div(class="u-hud", [
        span(
          if peeled {
            "Exploded · peel at " + @studio.foils[m.u_face()]
          } else if board && !m.rear && m.studio.som && m.studio.bodies {
            "FET3588-C · estimated envelope"
          } else if board &&
            m.studio.bodies &&
            (m.plot.pad != "" || m.studio.via >= 0) {
            if m.rear {
              "Back · mirrored · X-ray"
            } else {
              "Front · X-ray"
            }
          } else if board {
            if m.rear {
              "Back · mirrored"
            } else {
              "Front · assembly"
            }
          } else {
            @studio.foils[m.u_face()] + " · top datum"
          },
        ),
        span(id="u-coord", ""),
      ]),
      div(
        class="u-camera",
        [
          camera("out", "Zoom out", "out"),
          span(id="u-scale", "100%"),
          camera("in", "Zoom in", "in"),
          camera("fit", "Fit board", "fit"),
          camera("find", "Focus selection", "find"),
          ..if board {
            [
              camera("top", "Top", ""),
              camera("orbit", "Rotate", ""),
              camera("tilt", "Tilt", ""),
            ]
          } else {
            []
          },
        ],
      ),
    ]),
    div(class="u-status", [
      span(d.size() + " · 6 layers"),
      if m.pending || (m.fills is None && m.comparing) {
        span("Loading fills…")
      } else if m.fills is None {
        button(
          on_click=emit(SetT1("reload-fill", "")),
          "Fills unavailable · retry",
        )
      } else {
        span(
          if board {
            "Drag to orbit · Shift-drag to pan · Scroll to zoom"
          } else {
            "Drag to pan · Scroll to zoom · Click a via to section"
          },
        )
      },
    ]),
  ])
}

///|
fn u_mm(value : Int32) -> String {
  (value.to_double() / 1000).to_string()
}

///|
fn u_xy(x : Int32, y : Int32) -> String {
  u_mm(x) + " , " + u_mm(y) + " mm"
}

///|
fn u_desk(
  emit : @rabbita.Emit[T1Msg],
  d : T1Layout,
  m : T1Desk,
  piece : @t1.Part,
  nets : Array[String],
) -> Html {
  let vias = []
  for i, t in d.traces {
    if t.layer == "via" && t.net == m.net {
      vias.push(i)
    }
  }
  let address = piece.id + ":" + m.plot.pad
  let pin = piece.pads.iter().find_first(a => a.id == m.plot.pad)
  let side = if @opt.rear(piece) { "Back" } else { "Front" }
  let here = if m.view == "board" || m.view == "copper" {
    m.u_face() == (if @opt.rear(piece) { 5 } else { 0 })
  } else {
    true
  }
  div(class="u-desk", [
    if m.view == "circuit" {
      u_circuit(emit, d, m, piece)
    } else {
      u_viewport(emit, d, m)
    },
    aside(
      class="u-inspector",
      [
        div(class="u-selection", [
          h2([
            desk_icon("chip"),
            span(if pin is Some(_) { address } else { piece.id }),
          ]),
          if m.view != "circuit" {
            if !here && m.studio.via < 0 {
              button(on_click=emit(PickT1(piece.id)), "Show " + side)
            } else {
              button(on_click=emit(SetT1("camera", "find")), [
                desk_icon("find"),
                span("Focus"),
              ])
            }
          } else {
            button(on_click=emit(SetT1("view", "copper")), "See copper")
          },
        ]),
        label([
          span("Component"),
          select(
            attrs=attrs([("aria-label", "Component")]),
            on_change=emit.map(id => PickT1(id)),
            d.parts.map(p => {
              option(
                value=p.id,
                selected=p.id == piece.id,
                p.id + " · " + p.value,
              )
            }),
          ),
        ]),
        div(class="u-fields", [
          label([
            span("Pad"),
            select(
              attrs=attrs([("aria-label", "Pad")]),
              on_change=emit.map(value => {
                if value == "" {
                  SetT1("unpin", "")
                } else {
                  SetT1("pad", value)
                }
              }),
              [
                option(value="", selected=m.plot.pad == "", "All"),
                ..piece.pads.map(a => {
                  option(
                    value=piece.id + ":" + a.id,
                    selected=a.id == m.plot.pad,
                    a.id +
                    (if piece.value == "FET3588-C mate" &&
                      @compiler.fet_idle(piece.id + ":" + a.id, a.name, a.net)
                      is Some(pin) {
                      " · " + pin.signal
                    } else if a.name == "" || a.name == a.id {
                      ""
                    } else {
                      " · " + a.name
                    }) +
                    (if a.net == "" {
                      " · NC"
                    } else if a.net == a.name {
                      ""
                    } else {
                      " · " + a.net
                    }),
                  )
                }),
              ],
            ),
          ]),
          label([
            span("Electrical net"),
            select(
              attrs=attrs([("aria-label", "Electrical net")]),
              on_change=emit.map(value => SetT1("net", value)),
              [
                ..if m.net == "" {
                  [option(value="", selected=true, "No net")]
                } else {
                  []
                },
                ..nets.map(n => option(value=n, selected=m.net == n, n)),
              ],
            ),
          ]),
        ]),
        ..if piece.value == "FET3588-C mate" &&
          @compiler.fet_contact(address) is Some(contact) {
          [
            div(
              [
                strong(contact.label()),
                p(
                  "FET3588-C manual V1.6 · " +
                  (if m.net == "" {
                    "Carrier unconnected"
                  } else {
                    "Carrier " + m.net
                  }),
                ),
                ..if contact.signal == "PWRON_L" && m.net == "" {
                  [p("Power key input · verify startup without a switch.")]
                } else {
                  []
                },
              ],
            ),
          ]
        } else {
          []
        },
        label([
          span("Via cross-section · " + vias.length().to_string()),
          select(
            attrs=attrs([("aria-label", "Via cross-section")]),
            on_change=emit.map(value => SetT1("via", value)),
            [
              option(
                value="-1",
                selected=m.studio.via < 0,
                if vias.is_empty() {
                  "No vias on this net"
                } else {
                  "Choose via by X, Y"
                },
              ),
              ..vias.map(i => {
                let t = d.traces[i]
                option(
                  value=i.to_string(),
                  selected=m.studio.via == i,
                  "#" + i.to_string() + " · " + u_xy(t.x, t.y),
                )
              }),
            ],
          ),
        ]),
        if m.studio.via >= 0 {
          u_section(emit, d, m)
        } else {
          span("")
        },
        section(
          class="u-summary",
          [
            h3(if piece.mpn != "" { piece.mpn } else { piece.value }),
            p(
              side +
              " · " +
              @studio.family(piece) +
              " · " +
              piece.footprint +
              " · " +
              piece.fit,
            ),
            code(u_xy(piece.x, piece.y)),
            if pin is Some(a) {
              div(class="u-pin", [
                strong(a.id + "  " + a.name),
                code(u_xy(a.x, a.y)),
                p(
                  u_mm(a.w) +
                  " × " +
                  u_mm(a.h) +
                  " mm" +
                  (if a.drill > 0 {
                    " · Ø " + u_mm(a.drill)
                  } else {
                    " · SMD"
                  }),
                ),
              ])
            } else {
              p(piece.pads.length().to_string() + " pads · " + piece.group)
            },
            p(r_net_state(m)),
            ..if m.t2 && m.io is Some({ build: Some(b), .. }) {
              [p(b.source(m.net))]
            } else {
              []
            },
          ],
        ),
        if m.net != "" {
          u_runs(emit, m, d)
        } else {
          span("")
        },
        details(
          class="u-source",
          [
            summary("Geometry & evidence"),
            p(t1_context(piece)),
            p(
              (if m.synthesis {
                "T2 Rev " + m.t2_letter() + " compiled design · "
              } else if m.t2 {
                "T2 compiled design · "
              } else {
                "Rev U routed design · "
              }) +
              d.parts.length().to_string() +
              " footprints · " +
              nets.length().to_string() +
              " nets. Pads, tracks, drills and refilled contours use PCB coordinates.",
            ),
            p(
              "Package bodies and SOM are parametric estimates. HOLD parts show proposed fit. Refs are annotations. Only the front has printed legends.",
            ),
            p(
              "Nominal stack and 30 µm mask expansion. Via plating and tenting are unverified. No bench or manufacturing approval.",
            ),
            ..[
              ("review.zip", "KiCad project"),
              ("json", "Layout"),
              ("copper.json", "Fills"),
              ("kicad_pcb", "PCB"),
              ("kicad_sch", "Schematic"),
              ("bom.csv", "BOM"),
              ("pins.csv", "Pins"),
              ("placement.csv", "Placement"),
              if m.t2 {
                ("compile.json", "Build record")
              } else {
                ("stubs.csv", "Stubs")
              },
            ].map(k => {
              t1_download(
                k.0,
                k.1,
                rev=if m.synthesis {
                  "T2-" + m.t2_letter()
                } else if m.t2 {
                  "T2"
                } else {
                  "U"
                },
              )
            }),
          ],
        ),
      ],
    ),
  ])
}

///|
fn u_runs(emit : @rabbita.Emit[T1Msg], m : T1Desk, d : T1Layout) -> Html {
  let lengths : Map[String, Double] = Map([])
  let mut total = 0.0
  for t in d.traces {
    if t.net != m.net || t.layer == "via" {
      continue
    }
    let n = @opt.length(t)
    total += n
    lengths[t.layer] = lengths.get(t.layer).unwrap_or(0) + n
  }
  let rows = []
  for i, l in @studio.foils {
    let length = lengths.get(l)
    let fill = m.fills is Some(zs) &&
      zs.any(z => z.layer == l && z.net == m.net)
    if length is None && !fill {
      continue
    }
    rows.push(
      button(on_click=emit(SetT1("see-foil", l)), [
        span(class="u-swatch", style=["background:" + @studio.palette[i]], ""),
        span(l),
        code(
          if length is Some(n) {
            pi_round3(n) + " mm" + (if fill { " + fill" } else { "" })
          } else {
            "Fill"
          },
        ),
      ]),
    )
  }
  if rows.is_empty() {
    return span("")
  }
  details(
    class="u-source u-runs",
    [
      summary("Tracks · " + pi_round3(total) + " mm"),
      ..rows,
      p("Sum of routed segments. Plane paths and barrel depth excluded."),
    ],
  )
}
