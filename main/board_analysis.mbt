///|
fn desk_destination(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let choices = m.desk_nodes().filter(n => ps(n, "offset") != m.study.start)
  if choices.length() == 0 {
    return span("")
  }
  select(
    attrs=attrs([("aria-label", "Destination")]),
    disabled=m.busy,
    on_change=emit.map(s => Field("desk-end", s)),
    choices.map(n => {
      option(
        value=ps(n, "offset"),
        selected=ps(n, "offset") == m.study.finish,
        land_title(n),
      )
    }),
  )
}

///|
/// The highlighted segment represents an evidenced path between two
/// physical lands. No contact path means no connecting line.
fn desk_diagram(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  other : Json,
) -> Html {
  let connected = m.desk_steps() > 0 && other != @json.null
  let net = m.desk_net()
  div(class="mw-diagram", [
    div(class="mw-terminal mw-left", [
      strong(m.reference),
      span("Pin " + m.desk.pin),
    ]),
    if connected {
      div(class="mw-wire", [
        code(net),
        @svg.svg(
          view_box="0 0 400 120",
          attrs=@svg.Attrs::build().preserve_aspect_ratio("none"),
          [
            @svg.path(
              d="M0 20H330V100H400",
              stroke="currentColor",
              stroke_width=3,
              fill="none",
            ),
          ],
        ),
      ])
    } else {
      p(if m.busy { "Reading path…" } else { "No path established" })
    },
    if other != @json.null {
      button(
        class="mw-terminal mw-right",
        disabled=m.busy,
        title="Select destination as probe",
        on_click=emit(Field("desk-node", m.study.finish)),
        [strong(ps(other, "reference")), span("Pin " + ps(other, "pin"))],
      )
    } else {
      span("")
    },
  ])
}

///|
fn desk_circuit(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let other = m.desk_terminal(m.study.finish)
  let steps = m.desk_steps()
  let solved = match m.circuit.node_record() {
    Some(item) => pg(item, "after")
    None => @json.null
  }
  div(class="mw-study", [
    aside(class="mw-browser", [
      div(class="mw-row", [
        button(class="mw-btn", on_click=emit(Field("desk-popup", "search")), [
          desk_icon("find"),
          strong(m.reference),
        ]),
        span("\{m.pin_list().length()} pins"),
      ]),
      desk_pins(emit, m, false),
    ]),
    section(class="mw-model pcb-inspector", [
      div(class="mw-row", [
        h1([
          span(m.desk_title()),
          if other != @json.null {
            desk_icon("arrow")
          } else {
            span("")
          },
          if other != @json.null {
            span(desk_id(other))
          } else {
            span("")
          },
        ]),
        desk_destination(emit, m),
      ]),
      if m.report == @json.null {
        desk_missing(emit, m)
      } else {
        div([
          desk_diagram(emit, m, other),
          div(class="mw-reading", [
            strong("Saved copper"),
            span(
              if steps > 0 {
                "Connected · \{steps} regions"
              } else {
                "No verified path"
              },
            ),
            span("Net · " + ps(pg(m.report, "result"), "status")),
          ]),
          div(class="mw-reading", [
            strong("DC model"),
            span(
              if solved == @json.null || ps(solved, "state") == "no branches" {
                "Unknown voltage"
              } else {
                ps(solved, "reading")
              },
            ),
            span(
              if solved == @json.null {
                "No model"
              } else if ps(solved, "state") == "no branches" {
                "No passive branches"
              } else {
                "Model prediction"
              },
            ),
          ]),
          div(class="mw-controls", [
            desk_btn(
              emit,
              Field("desk-page", "copper"),
              "Trace in copper",
              "copper",
              primary=true,
            ),
            if solved != @json.null {
              desk_btn(emit, Action("desk-model"), "Edit model", "circuit")
            } else {
              span("")
            },
            desk_btn(
              emit,
              Action("download-handoff"),
              "Export case",
              "export",
              disabled=m.busy,
            ),
          ]),
          node_view(emit, m),
        ])
      },
    ]),
  ])
}
