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
/// Trace evidence follows the physical route, even when the drawing is
/// filtered to a single layer. Each expandable row identifies its source.
fn desk_steps_view(m : PcbInspector) -> Html {
  let steps = pa(pg(m.study.route, "steps"))
  if m.desk_steps() == 0 {
    return p(
      if m.busy {
        "Checking path…"
      } else {
        "No verified path to another land."
      },
    )
  }
  div(
    class="mw-steps",
    [
      div(class="mw-row", [
        h3("Path across layers"),
        span("\{steps.length()} regions"),
      ]),
      ..steps.mapi((i, step) => {
        let r = pg(step, "region")
        let ev = pg(r, "evidence")
        let contact = pg(step, "contact")
        let layer = ps(r, "layer")
        let label = if ps(r, "reference") == "" {
          ps(r, "kind")
        } else {
          desk_id(r)
        }
        details(
          attrs=attrs([
            ("data-region", ps(ev, "start_utf16")),
            ("data-layer", layer),
          ]),
          [
            summary([
              span((i + 1).to_string()),
              strong(label),
              span(class="mw-foil", layer),
              code("L" + ps(ev, "line")),
            ]),
            p(
              if i == 0 {
                "Starting land"
              } else if ps(contact, "basis") == "plated_barrel" {
                "Layer transition through a plated barrel"
              } else {
                "Copper overlaps at " + contact_xy(contact)
              },
            ),
          ],
        )
      }),
    ],
  )
}

///|
fn desk_copper(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let layers = pa(pg(pg(m.catalog, "result"), "layers")).filter_map(v => {
    match v {
      String(name) => Some(name)
      _ => None
    }
  })
  let drawing = if m.overview != "" { m.overview } else { m.copper_svg }
  let net = m.desk_net()
  div(class="mw-stage", [
    section(class="mw-traces", [
      div(
        class="mw-layerbar",
        [
          ..(["All"] + layers).map(s => {
            button(
              class="mw-btn",
              attrs=attrs([
                ("data-layer", s),
                ("aria-pressed", if m.layer == s { "true" } else { "false" }),
              ]),
              on_click=emit(Field("desk-layer", s)),
              disabled=m.busy || m.report == @json.null,
              span(class="mw-foil", s),
            )
          }),
          if drawing != "" {
            select(
              attrs=attrs([("aria-label", "Copper zoom")]),
              on_change=emit.map(s => Field("zoom", s)),
              [
                ("100", "Fit"),
                ("150", "150%"),
                ("250", "250%"),
                ("400", "400%"),
              ].map(p => option(value=p.0, selected=m.zoom == p.0, p.1)),
            )
          } else {
            span("")
          },
          if drawing != "" {
            desk_btn(
              emit,
              Action("download-svg"),
              "Export copper SVG",
              "export",
              compact=true,
              disabled=m.busy,
            )
          } else {
            span("")
          },
        ],
      ),
      if drawing == "" {
        div(class="mw-wait", [desk_missing(emit, m)])
      } else {
        pcb_svg(drawing, m.zoom)
      },
    ]),
    aside(class="mw-panel", [
      div(class="mw-trace-head", [
        h1(desk_signal(net)),
        if net != "" && net != desk_signal(net) {
          code(net)
        } else {
          span("")
        },
        div(class="mw-endpoints", [
          strong(m.desk_title()),
          if m.desk_nodes().length() > 1 {
            desk_icon("arrow")
          } else {
            span("")
          },
          desk_destination(emit, m),
        ]),
        if m.overview != "" {
          div([
            p("Showing land centers only."),
            pcb_button(emit, "draw-full", "Draw full copper", disabled=m.busy),
          ])
        } else {
          span("")
        },
        desk_btn(
          emit,
          Field("desk-page", "circuit"),
          "Open circuit",
          "circuit",
          primary=true,
        ),
      ]),
      if m.report != @json.null {
        desk_steps_view(m)
      } else {
        div([
          desk_btn(
            emit,
            Field("desk-popup", "search"),
            "Choose a different pin",
            "find",
          ),
        ])
      },
    ]),
  ])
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
