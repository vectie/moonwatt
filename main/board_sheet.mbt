///|
struct SheetScope {
  data : SheetBoard
  state : SheetState
  map : Bool
  layers : Array[String]
  part : SheetPart
  terminal : SheetPin?
  net : String
  names : Array[String]
  counts : Map[String, Int32]
  lengths : Map[String, Double]
}

///|
fn SheetBoard::scope(b : SheetBoard, m : PcbInspector) -> SheetScope {
  let s = m.desk.sheet
  let opts = s.options
  let map = m.desk.page == "nets"
  let layers = if map && b.family == "elf" {
    [s.layer]
  } else if b.family == "s3" {
    ["F.Cu"]
  } else if map || (opts.back && opts.front) {
    ["B.Cu", "F.Cu"]
  } else if opts.back {
    ["B.Cu"]
  } else {
    ["F.Cu"]
  }
  let selected = if m.desk.power.active { m.desk.power.display(m) } else { m }
  let part = b.parts
    .iter()
    .find_first(p => p.id == selected.reference)
    .unwrap_or(b.parts[0])
  let terminal = part.pins.iter().find_first(a => a.pin == selected.desk.pin)
  let net = terminal.map(p => p.net).unwrap_or("")
  let counts : Map[String, Int32] = Map([])
  let lengths : Map[String, Double] = Map([])
  for r in b.regions {
    let name = ps(r, "net")
    if name == "" || !layers.contains(ps(r, "layer")) || ps(r, "kind") == "pad" {
      continue
    }
    counts[name] = counts.get(name).unwrap_or(0) + 1
    if pn(r, "width") > 0 {
      let dx = pn(r, "x") - pn(r, "u")
      let dy = pn(r, "y") - pn(r, "v")
      lengths[name] = lengths.get(name).unwrap_or(0.0) +
        (dx * dx + dy * dy).sqrt()
    }
  }
  let names = b.names.filter(n => {
    counts.contains(n) ||
    b.nets[n].any(p => p.drill > 0 || layers.contains(p.side))
  })
  names.sort_by((a, c) => {
    let na = counts.get(a).unwrap_or(0)
    let nc = counts.get(c).unwrap_or(0)
    if na != nc {
      compare(nc, na)
    } else if b.nets[a].length() != b.nets[c].length() {
      compare(b.nets[c].length(), b.nets[a].length())
    } else {
      compare(a, c)
    }
  })
  {
    data: b,
    state: s,
    map,
    layers,
    part,
    terminal,
    net,
    names,
    counts,
    lengths,
  }
}

///|
fn SheetScope::caption(s : SheetScope) -> String {
  match s.data.family {
    "s3" => "ESP32-S3 · Photo reconstruction"
    "prx100" => "PRX100-DDR V1.2 · DDRV1.0 schematic"
    _ => "ELF 2 V1.2 · " + s.layers.join(" + ")
  }
}

///|
fn SheetBoard::basis(s : SheetBoard) -> String {
  match s.family {
    "s3" => "21 legible labels · 23 inferred · copper unknown"
    "prx100" => "Schematic pins · positions estimated · copper unknown"
    _ if s.excerpt => "Partial copper · UART excerpt + reviewed power paths"
    _ => "Local PCB · source geometry · \{s.omissions} parser issues"
  }
}

///|
fn SheetScope::description(s : SheetScope) -> String {
  match s.data.family {
    "s3" =>
      "S3-N16R8 with two USB-C ports and an RF socket. Glare obscures some labels. J1/J3 numbering follows DevKitC-1. WROOM-1 pad numbers are candidates. The YD size drawing has zero nets."
    "prx100" =>
      "Photo silk V1.2. The 2021 and 2020 DDRV1.0 drawings agree on 3,415 of 3,424 pin names and nets. Check Q19 and U9 before using the 2021 graph. The 47 DDR assignments agree with MIG. BGA orientation and physical copper are unknown."
    _ if s.data.excerpt =>
      "Pad locations come from the carrier catalog. Solid copper covers the UART example and reviewed power regions only. Open the complete ELF PCB to inspect the remaining routes."
    _ =>
      "Solid copper comes from the open ELF PCB. Footprint boxes are derived from the pad extents. The module interior and physical continuity are untested."
  }
}

///|
fn SheetScope::status(s : SheetScope) -> String {
  let board = s.data
  if s.net == "" {
    return "Unknown · no net assignment"
  }
  if board.family == "s3" {
    if s.part.id == "S3.MODULE" {
      return "Inferred module port · copper unknown"
    }
    if s.terminal is Some(a) && !a.known {
      return "Inferred header assignment · copper unknown"
    }
    return "Verified photo label · copper unknown"
  }
  if board.family == "prx100" {
    return "2021 schematic pin · copper unknown"
  }
  if s.counts.get(s.net) is Some(n) {
    let length = if s.lengths.get(s.net) is Some(mm) {
      " · \{pi_round3(mm)} mm of segments"
    } else {
      ""
    }
    return "Verified geometry · " +
      (if n == 1 { "1 region" } else { "\{n} regions" }) +
      length
  }
  if board.excerpt {
    "Assigned pad · route unknown here"
  } else {
    "No track or pour on this layer"
  }
}

///|
fn SheetScope::peers(s : SheetScope) -> Array[SheetPin] {
  s.data.nets.get(s.net).unwrap_or([])
}

///|
fn SheetScope::guides(s : SheetScope) -> Array[SheetPin] {
  // A few spokes show which endpoints to investigate. Never estimate path
  // length or fabricate a spanning tree across hundreds of ground contacts.
  guard s.state.inferred &&
    s.net != "" &&
    s.terminal is Some(a) &&
    (s.layers.contains(a.side) || a.drill > 0) &&
    (
      s.data.family != "elf" ||
      (
        s.data.excerpt &&
        !s.layers[0].has_prefix("In") &&
        !s.data.regions.any(r => ps(r, "net") == s.net && ps(r, "kind") != "pad")
      )
    ) else {
    return []
  }
  let candidates = s
    .peers()
    .filter(b => {
      b.key() != a.key() && (s.layers.contains(b.side) || b.drill > 0)
    })
  if candidates.length() > 12 {
    []
  } else {
    candidates
  }
}

///|
fn sheet_button(
  emit : @rabbita.Emit[PcbMsg],
  key : String,
  label : String,
  active : Bool,
  locked~ : Bool = false,
) -> Html {
  button(
    attrs=attrs([("aria-pressed", active.to_string())]),
    disabled=locked,
    on_click=emit(Field("sheet", key)),
    label,
  )
}

///|
fn sheet_panel(emit : @rabbita.Emit[PcbMsg], s : SheetScope) -> Html {
  let b = s.data
  let opts = s.state.options
  let address = s.terminal.map(p => p.key()).unwrap_or(s.part.id)
  let rail = s.peers()
  let key = if s.map {
    b.colors.get(s.net).unwrap_or("#94a3b8")
  } else {
    "#6edacf"
  }
  aside(class="mw-sheet-panel", [
    div(class="mw-sheet-caption", [
      strong(
        if s.map {
          if b.family == "elf" {
            "Copper by net"
          } else {
            "Pins by net"
          }
        } else {
          "PCB layout"
        },
      ),
      code(
        if b.family == "elf" {
          s.layers.join(" + ")
        } else if s.state.trace_view {
          "Photo · px"
        } else {
          "Reconstruction"
        },
      ),
    ]),
    div(class="mw-sheet-selection", [
      div([
        span(class="t1-swatch", style=["background:" + key], ""),
        strong(if s.net == "" { "Unassigned" } else { power_short(s.net) }),
      ]),
      code(power_short(address) + " · " + s.part.title),
      span(s.status()),
      div([
        button(
          disabled=s.net == "",
          attrs=attrs([
            ("aria-pressed", (opts.isolate && s.net != "").to_string()),
          ]),
          on_click=emit(Field("sheet", "isolate")),
          if opts.isolate && s.net != "" {
            "Show all"
          } else {
            "Isolate net"
          },
        ),
        button(on_click=emit(Field("desk-page", "circuit")), [
          span("Circuit"),
          desk_icon("arrow"),
        ]),
      ]),
    ]),
    if b.family != "elf" {
      board_review(
        emit,
        s.part.id,
        s.terminal.map(a => a.pin).unwrap_or(""),
        s.net,
      )
    } else {
      span("")
    },
    div(
      class="mw-sheet-evidence",
      [
        strong("Evidence"),
        ..[
          (
            "verified",
            "Verified",
            if s.state.trace_view {
              "Photo landmarks"
            } else {
              match b.family {
                "elf" => "Source copper"
                "s3" => "Legible labels"
                _ => "Schematic pins"
              }
            },
            s.state.verified,
          ),
          (
            "inferred",
            "Inferred",
            if s.state.trace_view {
              "Trace fragments"
            } else {
              "Dashed guides"
            },
            s.state.inferred,
          ),
          (
            "unknown",
            "Unknown",
            if s.state.trace_view {
              "Ends & possible vias"
            } else {
              "Missing routes"
            },
            s.state.unknown,
          ),
        ].map(k => {
          button(
            class="mw-sheet-" + k.0,
            attrs=attrs([("aria-pressed", k.3.to_string())]),
            on_click=emit(Field("sheet", k.0)),
            [span(""), span(k.1), span(k.2)],
          )
        }),
      ],
    ),
    details([
      summary("Source and limits"),
      p(s.description()),
      if b.family == "elf" && b.excerpt {
        desk_btn(emit, Field("desk-popup", "open"), "Open full PCB", "open")
      } else {
        span("")
      },
    ]),
    if rail.length() > 0 {
      details([
        summary("\{rail.length()} terminals"),
        div(
          class="mw-sheet-ends",
          [
            ..rail.map(a => {
              button(
                on_click=emit(Field("desk-part", a.key())),
                attrs=attrs([("aria-pressed", (a.key() == address).to_string())]),
                power_short(a.key()),
              )
            }),
          ],
        ),
      ])
    } else {
      span("")
    },
    if s.state.trace_view && b.family != "elf" {
      photo_controls(emit, s)
    } else if !s.map {
      div(class="mw-sheet-layers", [
        strong("Overlays"),
        if b.family != "s3" {
          div([
            sheet_button(
              emit,
              "front",
              if b.family == "elf" {
                "F.Cu · Front"
              } else {
                "Front model"
              },
              opts.front,
              locked=!opts.back,
            ),
            sheet_button(
              emit,
              "back",
              if b.family == "elf" {
                "B.Cu · Back"
              } else {
                "Back model"
              },
              opts.back,
              locked=!opts.front,
            ),
          ])
        } else {
          span("")
        },
        div([
          sheet_button(emit, "bodies", "Footprints & refs", opts.bodies),
          sheet_button(emit, "pins", "Pin labels", opts.pins),
        ]),
        p(
          if b.family == "elf" {
            "Red front · blue back · gold footprint guides"
          } else {
            "Positions are approximate. No physical layer data."
          },
        ),
      ])
    } else {
      div(class="mw-sheet-index", [
        div(class="mw-sheet-caption", [
          strong("Nets · \{s.names.length()}"),
          span("Terminals"),
        ]),
        div(
          class="t1-net-list",
          [
            ..s.names.map(n => {
              button(
                attrs=attrs([
                  ("title", n),
                  ("aria-pressed", (n == s.net).to_string()),
                ]),
                on_click=emit(Field("sheet-net", n)),
                [
                  span(
                    class="t1-swatch",
                    style=["background:" + b.colors[n]],
                    "",
                  ),
                  span(power_short(n)),
                  code(b.nets[n].length().to_string()),
                ],
              )
            }),
          ],
        ),
      ])
    },
  ])
}

///|
fn board_sheet(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let d = m.desk
  guard d.sheet.board is Some(b) else {
    return div(class="t1-plot-message", attrs=attrs([("role", "status")]), [
      if d.sheet.failed {
        div([
          p("Board drawing data unavailable for this source."),
          desk_btn(emit, Field("sheet", "retry"), "Retry", "open"),
        ])
      } else {
        span("Reading board geometry…")
      },
    ])
  }
  let s = b.scope(m)
  let layers = s.layers
  let summary = if s.state.trace_view && b.family != "elf" {
    "Front photo · pixels · net identity unproven"
  } else if b.family == "elf" {
    "120 × 75 mm · Front projection"
  } else {
    "Estimated placement · Front projection"
  }
  let no_evidence = !d.sheet.verified && !d.sheet.inferred && !d.sheet.unknown
  div(class="mw-stage mw-sheet", [
    input(hidden=true, id="t1-pad", on_input=v => emit(Field("desk-part", v))),
    input(hidden=true, id="t1-net", on_input=v => emit(Field("sheet-net", v))),
    input(hidden=true, id="sheet-land", on_input=v => {
      emit(Field("sheet-land", v))
    }),
    div(class="t1-work", [
      div(class="t1-tools", [
        @html.select(
          attrs=attrs([("aria-label", "Component")]),
          on_change=emit.map(id => Field("desk-part", id)),
          b.parts.map(c => {
            @html.option(
              value=c.id,
              selected=s.part.id == c.id,
              power_short(c.id) + " · " + c.title,
            )
          }),
        ),
        @html.select(
          attrs=attrs([("aria-label", "Electrical net")]),
          on_change=emit.map(n => Field("sheet-net", n)),
          [
            if s.net == "" {
              @html.option(value="", selected=true, disabled=true, "Unassigned")
            } else {
              @html.option(value="", disabled=true, "Net")
            },
            ..b.names.map(n => {
              @html.option(value=n, selected=s.net == n, power_short(n))
            }),
          ],
        ),
        if s.map && b.family == "elf" {
          @html.select(
            attrs=attrs([("aria-label", "Copper layer")]),
            on_change=emit.map(n => Field("sheet", n)),
            ["F.Cu", "In1.Cu", "In2.Cu", "B.Cu"].map(l => {
              @html.option(value=l, selected=layers[0] == l, t1_layer_title(l))
            }),
          )
        } else {
          span("")
        },
        div(
          class="t1-plot-tools",
          [
            if b.family == "elf" && !layers[0].has_prefix("In") {
              sheet_button(
                emit,
                "enhance",
                "Bold traces",
                s.state.options.enhance,
              )
            } else if b.family != "elf" {
              sheet_button(emit, "traces", "Photo traces", s.state.trace_view)
            } else {
              span("")
            },
            ..plot_control_buttons(false),
          ],
        ),
      ]),
      div(class=if s.map { "t1-plot t1-map" } else { "t1-plot t1-eda" }, [
        if no_evidence {
          div(class="mw-warning", [
            span("All evidence is hidden."),
            sheet_button(emit, "verified", "Show verified", false),
          ])
        } else {
          span("")
        },
        div(
          id="t1-pan",
          class=if d.sheet.options.enhance { "t1-bold" } else { "" },
          attrs=attrs([("tabindex", "0"), ("aria-label", "PCB drawing")]),
          [s.drawing()],
        ),
        div(class="t1-plot-readout", [
          code(id="t1-hover", attrs=attrs([("data-summary", summary)]), summary),
          span("Scroll to zoom · Drag to pan"),
        ]),
      ]),
    ]),
    if d.collapsed {
      span("")
    } else {
      sheet_panel(emit, s)
    },
  ])
}
