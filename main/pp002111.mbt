///|
/// Local display state only. A reference never loads a KiCad source, acquires
/// a probe, or enters the electrical or robot catalogs.
#derive(Eq)
struct ReferenceDisplay {
  front : String
  back : String
  overlay : Bool
  detail : Bool
  opposite : Bool
  terminal : String
  corner : String
  orientations : Array[(String, String)]
  route : String
  mode : String
  book : ProbeBook
  guide : ProbeGuide
  pmic_corner : String
  bundle : String
}

///|
fn ReferenceDisplay::at_corner(s : ReferenceDisplay, id : String) -> String {
  for (owner, corner) in s.orientations {
    if id == owner {
      return corner
    }
  }
  @pp.corners(id).get(0).unwrap_or("")
}

///|
fn ReferenceDisplay::orient(
  s : ReferenceDisplay,
  id : String,
  corner : String,
) -> ReferenceDisplay {
  {
    ..s,
    corner,
    orientations: [
      ..s.orientations.filter(entry => entry.0 != id),
      (id, corner),
    ],
  }
}

///|
fn PcbInspector::is_pp(m : PcbInspector) -> Bool {
  !m.loaded && m.desk.family == "pp002111"
}

///|
fn PcbInspector::pp_select(
  m : PcbInspector,
  id : String,
  pin : String,
) -> PcbInspector {
  guard @pp.part(id) is Some(part) else { return m }
  let package_pin = pin != "" && @pp.terminal(id, pin) is Some(_)
  if pin != "" && !package_pin && !@pp.pads(part).any(p => p.id == pin) {
    return m
  }
  let d = m.desk
  let side = if part.back { "back" } else { "front" }
  let camera = if d.camera == "component" || side == d.side {
    d.camera
  } else if part.back {
    "bottom"
  } else {
    "top"
  }
  let corner = d.pp.at_corner(id)
  let keep = if d.pp.route != "" {
    d.pp.route
  } else {
    pp_case(m).map(n => n.id).unwrap_or("")
  }
  let pp = {
    ..d.pp,
    mode: if d.pp.comparing() && !pp_target(d.pp.mode, id) {
      "pins"
    } else {
      d.pp.mode
    },
    corner,
    route: if pp_matches(keep, id, pin) && (pin != "" || m.reference != id) {
      keep
    } else {
      ""
    },
    terminal: if package_pin {
      pin
    } else {
      ""
    },
    detail: d.pp.detail || (package_pin && corner != ""),
  }
  {
    ..m,
    reference: id,
    desk: {
      ..d,
      side,
      camera,
      pp,
      pin: if package_pin {
        ""
      } else {
        pin
      },
      popup: "",
      search: "",
      collapsed: false,
    },
  }
}

///|
fn PcbInspector::pp_attach(m : PcbInspector, reply : Json) -> PcbInspector {
  let hash = ps(reply, "source")
  let url = ps(reply, "url")
  let back = hash == @pp.photo_hash(true)
  guard back || hash == @pp.photo_hash(false) else {
    return { ..m, busy: false, }
  }
  let part = @pp.part(m.reference).unwrap()
  let next = if back == part.back || m.desk.pp.mode == "probe" {
    m
  } else {
    m.pp_select(if back { "F3" } else { "F1" }, "")
  }
  let state = next.desk.pp
  let photo = if back {
    { ..state, back: url, overlay: true, }
  } else {
    { ..state, front: url, overlay: true, }
  }
  { ..next, busy: false, error: "", desk: { ..next.desk, pp: photo, }, }
}

///|
fn pp_sources(emit : @rabbita.Emit[PcbMsg]) -> Html {
  div(class="mw-open", [
    strong("PP002111.02 · T1 design reference"),
    p(
      "Two 1080 × 2400 photographs, aligned by four mounting holes. The FPGA face is the front. Dimensions and heights are estimates.",
    ),
    p(
      "Local IDs identify visible features. U marks packages, J connectors, F exposed footprints and P small two-terminal bodies. Original designators are unknown.",
    ),
    p(
      "The layout and markings suggest an imaging module. Manufacturer and product are unconfirmed. The photos cannot establish hidden copper, supply voltages or a power pinout.",
    ),
    p(
      "Compare how this module groups processing, logic and memory. Its parts and proposals stay outside T1’s wiring and BOM.",
    ),
    desk_btn(emit, Action("pp-export"), "Export reference JSON", "export"),
    desk_btn(emit, Action("pp-table"), "Export pin study CSV", "export"),
  ])
}

///|
fn pp_short_name(part : @pp.Part) -> String {
  if part.label != "" {
    part.label
  } else {
    part.name
  }
}

///|
fn pp_opposite(
  emit : @rabbita.Emit[PcbMsg],
  part : @pp.Part,
  pin : String,
  state : ReferenceDisplay,
) -> Html {
  let (x, y) = if @pp.estimate(part.id, state.terminal, state.corner)
    is Some(pt) {
    pt.opposite_px
  } else {
    match @pp.pads(part).filter(p => p.id == pin) {
      [land] => @pp.opposite(part.back, land.x, land.y)
      _ => @pp.opposite(part.back, part.x, part.y)
    }
  }
  let behind = @pp.parts.filter(p => {
    p.back != part.back &&
    (x - p.x).abs() * 2 <= p.w &&
    (y - p.y).abs() * 2 <= p.h
  })
  div(
    [
      p(
        "Opposite photo ≈ (\{x}, \{y}) px. Purple outlines mark major packages. Overlap alone gives no electrical connection.",
      ),
      ..behind.map(p => {
        desk_btn(emit, Field("desk-part", p.id), "Behind · " + p.id, "layers")
      }),
    ],
  )
}

///|
fn pp_palette(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  part : @pp.Part,
) -> Html {
  let pins = @pp.pads(part)
  let circuit = m.desk.page == "circuit"
  let copper = m.desk.page == "copper"
  let paths = @pp.fragments.filter(t => {
    t.near == part.id && (m.desk.pin == "" || t.contact == m.desk.pin)
  })
  let links = @pp.proposals.filter(t => t.a == part.id || t.b == part.id)
  let face = if part.back { "Back" } else { "Front" }
  aside(
    class=if circuit { "mw-browser pp-panel" } else { "mw-panel pp-panel" },
    [
      div([
        div(class="mw-row", [
          h1(m.desk_title()),
          desk_btn(
            emit,
            Field("desk-popup", "search"),
            "Select component",
            "find",
            compact=true,
          ),
        ]),
        strong(part.name),
        span(
          class="pp-origin",
          "\{face} · photo centre (\{part.x}, \{part.y}) px",
        ),
        p(part.note),
        if copper || circuit {
          pp_controls(emit, m)
        } else {
          span("")
        },
        if (m.desk.pp.mode == "verified" || m.desk.pp.comparing()) &&
          (copper || circuit) {
          span("")
        } else {
          pp_package(emit, m, part)
        },
        if pins.is_empty() {
          span("")
        } else {
          div([
            pcb_select(
              emit,
              "desk-pin",
              "Local contact",
              m.desk.pin,
              [
                ("", "Entire footprint"),
                ..pins.map(pin => (pin.id, "\{pin.id} · \{pin.x}, \{pin.y} px")),
              ],
            ),
            p("Photo order only. Signal and manufacturer pin number unknown."),
          ])
        },
      ]),
      if !circuit {
        div([
          h2("Surface evidence"),
          if paths.is_empty() {
            p("No trace fragment indexed at this selection.")
          } else {
            p(
              "\{paths.length()} visible line fragments · endpoints unresolved",
            )
          },
          if copper {
            div([
              div(
                class="pp-lanes",
                [
                  ..paths
                  .filter(t => t.contact != "")
                  .map(t => {
                    desk_btn(
                      emit,
                      Field("desk-pin", t.contact),
                      t.contact,
                      "",
                      active=t.contact == m.desk.pin,
                    )
                  }),
                ],
              ),
              if paths.length() == 1 {
                p(paths[0].stop)
              } else {
                span("")
              },
              if m.desk.pp.opposite {
                pp_opposite(emit, part, m.desk.pin, m.desk.pp)
              } else {
                span("")
              },
              span(class="pp-origin", "Inspect a trace group"),
              div(
                class="pp-lanes",
                [
                  ..[
                    ("F1", "Front fan-out"),
                    ("F3", "Back fan-out"),
                    ("U1", "FPGA"),
                    ("U6", "eMMC"),
                  ].map(pair => {
                    desk_btn(
                      emit,
                      Field("pp-group", pair.0),
                      pair.1,
                      "",
                      active=part.id == pair.0,
                    )
                  }),
                ],
              ),
            ])
          } else {
            desk_btn(
              emit,
              Field("desk-page", "copper"),
              "Inspect surface",
              "copper",
            )
          },
        ])
      } else {
        span("")
      },
      if (m.desk.pp.mode == "verified" || m.desk.pp.comparing()) &&
        (copper || circuit) {
        span("")
      } else {
        div([
          h2(if links.is_empty() { "Circuit role" } else { "Inferred links" }),
          if links.is_empty() {
            p("No destination established. This feature remains unassigned.")
          } else {
            div(
              class="pp-links",
              [
                ..links.map(link => {
                  let other = if link.a == part.id { link.b } else { link.a }
                  div([
                    button(
                      class="pp-peer",
                      on_click=emit(Field("desk-part", other)),
                      [
                        strong(
                          other +
                          " · " +
                          pp_short_name(@pp.part(other).unwrap()),
                        ),
                        span(link.bus),
                        desk_icon("arrow"),
                      ],
                    ),
                    if circuit {
                      div([
                        span(class="pp-origin", link.support + " · unverified"),
                        p(link.basis),
                      ])
                    } else {
                      span("")
                    },
                    if circuit {
                      details([
                        summary("How to verify"),
                        p(link.check),
                        pp_citations(link.refs),
                      ])
                    } else {
                      span("")
                    },
                  ])
                }),
              ],
            )
          },
          if !circuit {
            desk_btn(
              emit,
              Field("desk-page", "circuit"),
              "View hypotheses",
              "circuit",
            )
          } else {
            desk_btn(emit, Field("desk-page", "board"), "Locate in 3D", "board")
          },
        ])
      },
      if copper {
        div([
          h2("Photo overlay"),
          p(
            "Choose either original screenshot to compare it locally. The file hash identifies the face.",
          ),
          input(
            id="pp-photo-file",
            input_type=@html.File,
            accept="image/png",
            attrs=attrs([("aria-label", "Reference screenshot")]),
          ),
          desk_btn(
            emit,
            Action("pp-photo"),
            "Compare photo",
            "photo",
            disabled=m.busy,
          ),
        ])
      } else {
        span("")
      },
      div([
        h2("PP002111.02"),
        p(
          "\{@pp.parts.length()} indexed features · \{@pp.fragments.length()} trace fragments · \{@pp.proposals.length()} block links · \{@pp.inferred_nets.length()} wiring candidates",
        ),
        p(
          "Body sizes and the positions of small parts are estimates. Local contact IDs follow photo order.",
        ),
        desk_btn(emit, Action("pp-export"), "Export reference JSON", "export"),
        desk_btn(emit, Action("pp-table"), "Export pin study CSV", "export"),
      ]),
    ],
  )
}

///|
fn pp_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let part = @pp.part(m.reference).unwrap()
  if m.desk.pp.mode == "readings" && m.desk.page is ("copper" | "circuit") {
    return pp_log_workspace(emit, m, part)
  }
  if m.desk.pp.mode == "probe" && m.desk.page is ("copper" | "circuit") {
    return pp_probe_workspace(emit, m)
  }
  let rail = pp_palette(emit, m, part)
  if m.desk.page == "circuit" {
    div(class="mw-study pp-study", [
      rail,
      if m.desk.pp.comparing() {
        pp_comparison_sheet(emit, m)
      } else if m.desk.pp.mode == "blocks" {
        pp_schematic(emit, m)
      } else {
        pp_net_sheet(emit, m, part)
      },
    ])
  } else {
    div(class="mw-stage", [
      if m.desk.page == "copper" {
        pp_surface(emit, m, part)
      } else {
        div(class="mw-board-surface", [desk_canvas(emit, m)])
      },
      rail,
    ])
  }
}
