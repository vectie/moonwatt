///|
/// Drawing options are shared by the two inspection sheets. The layer picker
/// follows Copper. The front/back switches affect only the layout overlay.
#derive(Eq)
struct T1Plot {
  inner_2 : Bool
  inner_3 : Bool
  front : Bool
  back : Bool
  bodies : Bool
  pins : Bool
  isolate : Bool
  pad : String
  enhance : Bool
}

///|
fn T1Plot::toggle(self : T1Plot, key : String, net : String) -> T1Plot {
  match key {
    "In2.Cu" => { ..self, inner_2: !self.inner_2, }
    "In3.Cu" => { ..self, inner_3: !self.inner_3, }
    "front" if self.back => { ..self, front: !self.front, }
    "back" if self.front => { ..self, back: !self.back, }
    "bodies" => { ..self, bodies: !self.bodies, }
    "pins" => { ..self, pins: !self.pins, }
    "enhance" => { ..self, enhance: !self.enhance, }
    "isolate" if net != "" => { ..self, isolate: !self.isolate, }
    _ => self
  }
}

///|
fn t1_plot_layers(m : T1Desk) -> Array[String] {
  if m.view == "layout" {
    let layers = []
    // Back first, so front-side copper wins at overlaps.
    if m.plot.back {
      layers.push("B.Cu")
    }
    if t1_io_rev(m.rev) && m.plot.inner_3 {
      layers.push("In3.Cu")
    }
    if t1_io_rev(m.rev) && m.plot.inner_2 {
      layers.push("In2.Cu")
    }
    if m.plot.front {
      layers.push("F.Cu")
    }
    layers
  } else {
    [if m.layer == "All" { "F.Cu" } else { m.layer }]
  }
}

///|
fn t1_net_colors(names : Array[String]) -> Map[String, String] {
  let colors : Map[String, String] = { "": "#d4d9df" }
  // Index the full sorted board list, never the subset on one layer.
  for i, net in names {
    colors[net] = match net {
      "GND" => "#4086c5"
      "SOM12" => "#d55364"
      "CTRL12" => "#b16aa8"
      "CTRL_IN" => "#a34173"
      "RT5" => "#169e85"
      "AUX5" => "#dd8323"
      "VBUS" => "#ca9d13"
      "A33" => "#7364c6"
      "B33" => "#5e9746"
      _ =>
        "hsl(\{(i * 13751 % 36000).to_double()/100},\{52 + 7 * (i % 4)}%,\{39 + 6 * (i % 3)}%)"
    }
  }
  colors
}

///|
struct T1NetInk {
  name : String
  mut pads : Int32
  mut vias : Int32
  mut length : Double
  mut plane : Bool
}

///|
fn t1_plot_nets(
  d : T1Layout,
  layers : Array[String],
  fills : Array[T1Fill]?,
) -> Array[T1NetInk] {
  let nets : Map[String, T1NetInk] = Map([])
  fn row(net : String) -> T1NetInk {
    if nets.get(net) is Some(r) {
      return r
    }
    let r = { name: net, pads: 0, vias: 0, length: 0.0, plane: false, }
    nets[net] = r
    r
  }
  if fills is Some(zones) {
    for z in zones {
      if layers.contains(z.layer) {
        row(z.net).plane = true
      }
    }
  }
  for t in d.traces {
    if t.layer == "via" {
      row(t.net).vias += 1
    } else if layers.contains(t.layer) {
      let dx = (t.u - t.x).to_double()
      let dy = (t.v - t.y).to_double()
      row(t.net).length += (dx * dx + dy * dy).sqrt() / 1000
    }
  }
  for part in d.parts {
    if part.footprint == "NPTH" {
      continue
    }
    for a in part.pads {
      if a.drill > 0 || layers.contains(t1_face(part)) {
        row(a.net).pads += 1
      }
    }
  }
  let result = nets.values().to_array()
  result.sort_by((a, b) => {
    if (a.name == "") != (b.name == "") {
      compare(a.name == "", b.name == "")
    } else if a.plane != b.plane {
      compare(b.plane, a.plane)
    } else if a.length != b.length {
      compare(b.length, a.length)
    } else {
      compare(a.name, b.name)
    }
  })
  result
}

///|
fn t1_net_label(net : String) -> String {
  if net == "" {
    "Unassigned"
  } else {
    net
  }
}

///|
fn t1_ink_summary(row : T1NetInk) -> String {
  let length = if row.plane && row.length == 0.0 {
    "Pour"
  } else {
    pi_round3(row.length) + " mm"
  }
  let pads = if row.pads == 1 { "1 pad" } else { "\{row.pads} pads" }
  let vias = if row.vias == 1 { "1 via" } else { "\{row.vias} vias" }
  "\{length} · \{pads} · \{vias}"
}

///|
fn t1_layer_title(layer : String) -> String {
  match layer {
    "F.Cu" => "F.Cu · Top"
    "B.Cu" => "B.Cu · Bottom"
    _ => layer
  }
}

///|
fn t1_plot_tools(emit : @rabbita.Emit[T1Msg], m : T1Desk) -> Html {
  div(
    class="t1-plot-tools",
    [
      button(
        on_click=emit(SetT1("plot", "enhance")),
        disabled=m.view == "nets" && m.layer.has_prefix("In"),
        title="Thicken fine lines at low zoom. Turn off for true track widths.",
        attrs=attrs([("aria-pressed", m.plot.enhance.to_string())]),
        "Bold traces",
      ),
      ..plot_control_buttons(
        m.view == "nets" && m.layer.has_prefix("In") && m.fills is None,
      ),
    ],
  )
}

///|
fn plot_control_buttons(disabled : Bool) -> Array[Html] {
  [
    ("out", "Zoom out"),
    ("fit", "Fit board"),
    ("in", "Zoom in"),
    ("find", "Focus selection"),
    ("export", "Save SVG"),
  ].map(pair => {
    button(
      disabled~,
      attrs=attrs([
        ("aria-label", pair.1),
        ("title", pair.1),
        ("data-t1-tool", pair.0),
      ]),
      [desk_icon(pair.0)],
    )
  })
}

///|
fn t1_mate(m : T1Desk) -> String {
  guard (m.rev == "T" || m.rev == "U") &&
    m.design is Some(d) &&
    (m.net.has_suffix("_P") || m.net.has_suffix("_N")) else {
    return ""
  }
  let mate = m.net[:m.net.length() - 1].to_owned() +
    (if m.net.has_suffix("_P") { "N" } else { "P" })
  if d.traces.any(t => t.net == mate) {
    mate
  } else {
    ""
  }
}

///|
fn t1_mate_pin(m : T1Desk, part : @t1.Part, mate : String) -> @t1.Pad? {
  // A6/B6 and A7/B7 share nets. Keep the contact of the inspected path.
  if m.selection == part.id && m.io is Some(r) && r.channels is Some(paths) {
    let at = part.id + ":" + m.plot.pad
    for _, legs in paths {
      for i, leg in legs {
        if legs.length() != 2 || (leg.first != at && leg.last != at) {
          continue
        }
        let other = legs[1 - i]
        let target = if leg.first == at { other.first } else { other.last }
        if part.pads
          .iter()
          .find_first(p => p.net == mate && part.id + ":" + p.id == target)
          is Some(pin) {
          return Some(pin)
        }
      }
    }
  }
  part.pads.iter().find_first(a => a.net == mate)
}

///|
fn t1_plot_panel(
  emit : @rabbita.Emit[T1Msg],
  m : T1Desk,
  part : @t1.Part,
  layers : Array[String],
  visible : Array[T1NetInk],
  colors : Map[String, String],
) -> Html {
  let map = m.view == "nets"
  let selected = visible.iter().find_first(r => r.name == m.net)
  let mate = if map { "" } else { t1_mate(m) }
  let name = if part.footprint == "NPTH" {
    "Mounting hole"
  } else {
    t1_net_label(m.net)
  }
  fn swatch(color : String) -> Html {
    span(class="t1-swatch", style=["background:" + color], "")
  }
  fn toggle(
    key : String,
    title : String,
    color : String,
    active : Bool,
    locked : Bool,
  ) -> Html {
    button(
      disabled=locked,
      on_click=emit(SetT1("plot", key)),
      attrs=attrs([("aria-pressed", active.to_string())]),
      [swatch(color), span(title), code(if active { "On" } else { "Off" })],
    )
  }
  aside(class="t1-side t1-plot-panel", [
    div(class="t1-plot-head", [
      span(if map { "Copper by net" } else { "PCB layout" }),
      code(
        if map {
          layers[0]
        } else if m.synthesis {
          "T2-" + m.t2_letter()
        } else if m.t2 {
          "T2"
        } else {
          "Rev " + m.rev
        },
      ),
    ]),
    div(
      class="t1-plot-selection",
      [
        div([
          if map && part.footprint != "NPTH" {
            swatch(colors[m.net])
          } else {
            span("")
          },
          strong(name),
          code(part.id + (if m.plot.pad == "" { "" } else { "." + m.plot.pad })),
        ]),
        if !layers.contains(t1_face(part)) &&
          m.plot.pad != "" &&
          part.pads.any(a => a.id == m.plot.pad && a.drill == 0) {
          span("Selected pad is on " + t1_face(part))
        } else {
          span("")
        },
        span(
          if part.footprint == "NPTH" {
            "Non-plated drill"
          } else if selected is Some(row) {
            t1_ink_summary(row)
          } else {
            "No copper on this layer"
          },
        ),
        ..if t1_io_rev(m.rev) {
          [span(r_net_state(m))]
        } else {
          []
        },
        ..if mate != "" && m.design is Some(board) {
          let other = if part.pads.any(a => a.net == mate) {
            Some(part)
          } else {
            board.parts.iter().find_first(p => p.pads.any(a => a.net == mate))
          }
          if other is Some(p) && t1_mate_pin(m, p, mate) is Some(pad) {
            let length = board.traces.fold(init=0.0, fn(total, t) {
              if t.net == mate {
                total + @opt.length(t)
              } else {
                total
              }
            })
            [
              button(
                class="t1-return-zoom",
                on_click=emit(SetT1("inspect", p.id + ":" + pad.id)),
                [
                  swatch("#ffd184"),
                  span(
                    "Mate " +
                    mate +
                    " · " +
                    p.id +
                    ":" +
                    pad.id +
                    " · " +
                    comparison_number(length) +
                    " mm tracks",
                  ),
                ],
              ),
            ]
          } else {
            []
          }
        } else {
          []
        },
        ..if m.design is Some(board) {
          let labels = if m.net == "FP10" &&
            [
              "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U",
            ].contains(m.rev) {
            @opt.core_returns(board.parts, board.traces).map(t => t.ball) catch {
              _ => []
            }
          } else {
            []
          }
          t1_return_sites(m, board).mapi((i, t) => {
            if i < labels.length() {
              let ball = labels[i]
              button(
                class="t1-return-zoom",
                attrs=attrs([
                  (
                    "aria-pressed",
                    (m.selection == "U22" && m.plot.pad == ball).to_string(),
                  ),
                ]),
                on_click=emit(SetT1("escape", ball)),
                [
                  desk_icon("find"),
                  span("Focus \{ball} · \{comparison_number(t.mm)} mm"),
                ],
              )
            } else {
              button(
                class="t1-return-zoom",
                attrs=attrs([("data-t1-tool", "return-\{i}")]),
                [
                  desk_icon("find"),
                  span("Focus return \{i+1} · \{comparison_number(t.mm)} mm"),
                ],
              )
            }
          })
        } else {
          []
        },
        div(class="t1-selection-actions", [
          button(
            disabled=m.net == "" || (selected is None && !m.plot.isolate),
            attrs=attrs([("aria-pressed", m.plot.isolate.to_string())]),
            on_click=emit(SetT1("plot", "isolate")),
            if m.plot.isolate {
              "Show all"
            } else if mate != "" {
              "Isolate pair"
            } else {
              "Isolate net"
            },
          ),
          button(
            disabled=m.net == "",
            on_click=emit(SetT1("view", "circuit")),
            [span("Circuit"), desk_icon("arrow")],
          ),
        ]),
      ],
    ),
    if map {
      div(class="t1-plot-index", [
        div(class="t1-plot-head", [span("Net"), span("Track · mm")]),
        div(
          class="t1-net-list",
          [
            ..visible.map(r => {
              button(
                disabled=r.name == "",
                on_click=emit(SetT1("net", r.name)),
                attrs=attrs([
                  (
                    "aria-pressed",
                    (r.name == m.net && part.footprint != "NPTH").to_string(),
                  ),
                  ("title", t1_ink_summary(r)),
                ]),
                [
                  swatch(colors[r.name]),
                  span(t1_net_label(r.name)),
                  code(
                    if r.plane {
                      "Pour"
                    } else if r.length == 0.0 {
                      "—"
                    } else {
                      pi_round3(r.length)
                    },
                  ),
                ],
              )
            }),
          ],
        ),
      ])
    } else {
      div(
        class="t1-layout-layers",
        [
          div(class="t1-plot-head", [span("Layers"), span("Visibility")]),
          toggle(
            "front",
            "F.Cu · Front",
            t1_front_ink,
            m.plot.front,
            !m.plot.back,
          ),
          toggle(
            "back",
            "B.Cu · Back",
            t1_back_ink,
            m.plot.back,
            !m.plot.front,
          ),
          ..if t1_io_rev(m.rev) {
            [
              toggle(
                "In2.Cu",
                "In2.Cu · Tracks",
                t1_inner_two,
                m.plot.inner_2,
                false,
              ),
              toggle(
                "In3.Cu",
                "In3.Cu · Tracks",
                t1_inner_three,
                m.plot.inner_3,
                false,
              ),
            ]
          } else {
            []
          },
          toggle(
            "bodies",
            "Footprints & refs",
            t1_fab_ink,
            m.plot.bodies,
            false,
          ),
          toggle("pins", "Pad numbers & nets", "#b4bdc9", m.plot.pins, false),
          div(class="t1-plot-head", [span("Through board")]),
          div([swatch(t1_through_ink), span("Plated holes & vias")]),
          div([swatch(t1_edge_ink), span("Board outline")]),
          ..if t1_io_rev(m.rev) {
            [
              ..if m.io is Some(report) && report.gaps > 0 {
                [div([swatch("#ff9651"), span("Dashed · open branch")])]
              } else {
                []
              },
              p("Inspect refilled planes in Net map."),
            ]
          } else {
            []
          },
          if ["J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"].contains(
              m.rev,
            ) &&
            m.selection == "U23" &&
            m.plot.pad == "57" &&
            m.plot.front {
            div([swatch("#e3c477"), span("U23 · Mask openings")])
          } else {
            span("")
          },
          if m.design is Some(board) &&
            (
              t1_signal_returns(m) ||
              @opt.local_returns().contains(m.net) ||
              (
                m.net == "FP10" &&
                [
                  "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T",
                  "U",
                ].contains(m.rev)
              )
            ) &&
            [
              "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S",
              "T", "U",
            ].contains(m.rev) {
            let sites = t1_return_sites(m, board)
            div([
              swatch(t1_return_ink),
              span(
                if sites.is_empty() {
                  "GND distance unavailable"
                } else {
                  "Nearest GND · distance guide"
                },
              ),
            ])
          } else {
            span("")
          },
          @html.p(
            "Front projection. Reference labels follow the footprint drawings. They are inspection aids, separate from printed silkscreen.",
          ),
        ],
      )
    },
  ])
}
