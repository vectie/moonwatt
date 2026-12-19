///|
// Lookup is scoped to this photo study. Neither collection is a probe graph.
let pp_cases : Array[@pp.Candidate] = [
  ..@pp.inferred_nets, ..@pp.possible_rail_ties, ..@pp.test_pairs,
]

///|
fn pp_matches(route : String, owner : String, pin : String) -> Bool {
  route != "" &&
  pp_cases.any(n => {
    n.id == route &&
    n.ends.any(e => e.owner == owner && (pin == "" || e.pin == pin))
  })
}

///|
fn pp_pin(m : PcbInspector) -> String {
  if m.desk.pp.terminal != "" {
    m.desk.pp.terminal
  } else {
    m.desk.pin
  }
}

///|
fn pp_case(m : PcbInspector) -> @pp.Candidate? {
  let state = m.desk.pp
  if state.mode is ("verified" | "readings") || state.comparing() {
    return None
  }
  let pin = pp_pin(m)
  for n in pp_cases {
    if state.route != "" && state.route != n.id {
      continue
    }
    if state.route == "" &&
      pin == "" &&
      n.group == "Test pair" &&
      m.reference.has_prefix("J") {
      continue
    }
    if n.ends.any(e => e.owner == m.reference && (pin == "" || e.pin == pin)) {
      return Some(n)
    }
  }
  None
}

///|
fn PcbInspector::pp_route(m : PcbInspector, id : String) -> PcbInspector {
  for n in pp_cases {
    if n.id != id {
      continue
    }
    let first = n.ends[0]
    let next = m.pp_select(first.owner, first.pin)
    let d = next.desk
    return {
      ..next,
      desk: {
        ..d,
        pp: {
          ..d.pp,
          route: id,
          mode: "pins",
          detail: n.group != "Rail tie" ||
          n.id.has_prefix("DRAM.") ||
          first.owner == n.ends[1].owner,
        },
      },
    }
  }
  m
}

///|
fn pp_controls(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let state = m.desk.pp
  let current = pp_case(m)
  let circuit = m.desk.page == "circuit"
  let verified = state.mode == "verified"
  let blocks = state.mode == "blocks" && circuit
  let nearby = pp_cases.filter(n => n.ends.any(e => e.owner == m.reference))
  let other = pp_cases.filter(n => !n.ends.any(e => e.owner == m.reference))
  div(class="pp-evidence", [
    div(class="pp-lanes", [
      desk_btn(
        emit,
        Field("pp-mode", "pins"),
        "Pin map",
        "",
        active=!verified && !blocks && !state.comparing(),
      ),
      desk_btn(
        emit,
        Field("pp-compare", pp_default_focus(m)),
        "DJI study",
        "",
        active=state.comparing(),
      ),
      desk_btn(emit, Field("pp-check", pp_suggest(m)), "Probe guide", ""),
      pp_log_button(emit, state.book, ""),
      desk_btn(
        emit,
        Field("pp-mode", "verified"),
        "Verified · 0",
        "",
        active=verified,
      ),
      if circuit {
        desk_btn(emit, Field("pp-mode", "blocks"), "Blocks", "", active=blocks)
      } else {
        span("")
      },
    ]),
    if state.comparing() {
      pp_comparison_controls(emit, m)
    } else if verified {
      p(
        "No independently verified connections. Meter readings stay in the reading log.",
      )
    } else if blocks {
      span("")
    } else {
      div(class="pp-choices", [
        pcb_select(
          emit,
          "pp-route",
          "Wiring candidates",
          current.map(n => n.id).unwrap_or(""),
          [
            ..if current is None {
              [("", "Choose a candidate…")]
            } else {
              []
            },
            ..nearby.map(n => (n.id, n.group + " · " + n.id)),
            ..other.map(n => (n.id, n.group + " · " + n.id)),
          ],
        ),
        div(
          class="pp-lanes",
          [
            ..["J1", "J2", "J3", "J4"].map(id => {
              desk_btn(
                emit,
                Field("desk-part", id),
                id,
                "",
                active=m.reference == id,
              )
            }),
          ],
        ),
        if !circuit && current is Some(n) {
          div([
            strong(
              if n.group == "Test pair" {
                "Geometry only · " + n.id
              } else {
                "Inferred · " + n.id
              },
            ),
            p(n.basis),
            pp_reading_links(emit, m, n),
            pp_projection_note(m, n),
            details([
              summary("\{n.ends.length()} endpoints and checks"),
              div(
                class="pp-lanes",
                [..n.ends.map(e => pp_end_button(emit, m, e))],
              ),
              p(n.check),
              pp_citations(n.refs),
            ]),
          ])
        } else {
          span("")
        },
      ])
    },
  ])
}

///|
fn pp_end_button(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  e : @pp.End,
) -> Html {
  let key = e.key()
  let active = m.reference == e.owner && pp_pin(m) == e.pin
  desk_btn(
    emit,
    Field("desk-part", key),
    key + " · " + e.signal,
    "",
    active~,
    disabled=@pp.part(e.owner) is None ||
      (e.pin == "" && e.owner == m.reference),
  )
}

///|
fn pp_end_row(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  e : @pp.End,
) -> Html {
  let selected = m.reference == e.owner && pp_pin(m) == e.pin
  let body = @pp.part(e.owner)
  let face = match body {
    Some(p) => if p.back { "Back" } else { "Front" }
    None => "Unknown part"
  }
  let description = match e.kind {
    "package" => "Package pin"
    "photo" => "Photo contact"
    "search area" => "Search area"
    _ => "Pin unknown"
  }
  div(class=if e.pin == "" { "pp-branch open" } else { "pp-branch" }, [
    button(
      class=if selected { "pp-end chosen" } else { "pp-end" },
      disabled=body is None || (e.pin == "" && e.owner == m.reference),
      on_click=emit(Field("desk-part", e.key())),
      [
        strong(e.key()),
        span(e.signal),
        span(class="pp-meta", face + " · " + description),
      ],
    ),
  ])
}

///|
fn pp_net_sheet(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  part : @pp.Part,
) -> Html {
  let current = pp_case(m)
  let verified = m.desk.pp.mode == "verified"
  let lands = @pp.pads(part)
  let choices = pp_cases.filter(n => n.ends.any(e => e.owner == part.id))
  let selected = pp_pin(m)
  let name = if selected == "" { part.id } else { part.id + ":" + selected }
  div(class="mw-diagram pp-map", [
    div(class="pp-legend", [
      strong(if verified { "Verified nets · 0" } else { "Pin map · " + name }),
      if !verified {
        span(
          "Dashed branches are hypotheses · hollow ends have no assigned pin",
        )
      } else {
        span("")
      },
    ]),
    div(class="pp-sheet", [
      if verified {
        div(class="pp-empty", [
          h2("No verified nets on PP002111.02"),
          p(
            "No independent route evidence has been recorded. Low resistance alone can include components or shared returns.",
          ),
          desk_btn(emit, Field("pp-mode", "pins"), "Show pin candidates", ""),
        ])
      } else {
        div(class="pp-paper", [
          if current is Some(n) {
            div([
              div(class="mw-row", [
                div([
                  span(
                    class="pp-meta",
                    if n.group == "Test pair" {
                      "GEOMETRY ONLY · NO NET"
                    } else {
                      "INFERRED · " + n.group.to_upper()
                    },
                  ),
                  h2(n.id),
                ]),
                desk_btn(emit, Action("pp-locate"), "Show in Copper", "copper"),
              ]),
              p(n.basis),
              pp_reading_links(emit, m, n),
              pp_probe_links(emit, n),
              pp_projection_note(m, n),
              div(
                class=if n.group == "Test pair" {
                  "pp-tree pair"
                } else {
                  "pp-tree"
                },
                [..n.ends.map(e => pp_end_row(emit, m, e))],
              ),
              div(class="pp-check", [
                strong("How to check"),
                p(n.check),
                if n.refs.is_empty() {
                  span("Photo placement only")
                } else {
                  details([summary("Device evidence"), pp_citations(n.refs)])
                },
              ]),
            ])
          } else {
            div([
              h2(name + " · Unassigned"),
              if @pp.terminal(part.id, selected) is Some(t) {
                p("Package function · " + t.signal)
              } else {
                span("")
              },
              p("No destination is established for this selection."),
              desk_btn(emit, Action("pp-locate"), "Show in Copper", "copper"),
            ])
          },
          if !lands.is_empty() {
            div(class="pp-more", [
              strong("\{part.id} · \{lands.length()} local contacts"),
              p(
                "Photo order only. All signals and supply assignments remain open.",
              ),
              div(
                class="pp-lanes",
                [
                  ..lands.map(p => {
                    desk_btn(
                      emit,
                      Field("desk-pin", p.id),
                      p.id,
                      "",
                      active=p.id == selected,
                    )
                  }),
                ],
              ),
            ])
          } else {
            span("")
          },
          if choices.length() > 1 {
            div(class="pp-more", [
              strong("More on " + part.id),
              div(
                class="pp-lanes",
                [
                  ..choices.map(n => {
                    desk_btn(
                      emit,
                      Field("pp-route", n.id),
                      n.id,
                      "",
                      active=current is Some(other) && other.id == n.id,
                    )
                  }),
                ],
              ),
            ])
          } else {
            span("")
          },
        ])
      },
    ]),
  ])
}
