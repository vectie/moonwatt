///|
fn layer_runs(steps : Array[Json]) -> Array[Array[Json]] {
  let runs : Array[Array[Json]] = []
  let mut active = ""
  for step in steps {
    let layer = ps(pg(step, "region"), "layer")
    if runs.is_empty() || active != layer {
      runs.push([])
      active = layer
    }
    runs[runs.length() - 1].push(step)
  }
  runs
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
  let mut start = 0
  div(
    class="mw-steps",
    [
      div(class="mw-row", [
        h3("Path across layers"),
        span("\{steps.length()} regions"),
      ]),
      ..layer_runs(steps).map(run => {
        let base = start
        start += run.length()
        let foil = ps(pg(run[0], "region"), "layer")
        details(
          class="mw-run",
          attrs=attrs([("data-layer", foil)]),
          [
            summary([
              span(class="mw-foil", foil),
              strong(
                if run.length() == 1 {
                  "Region \{start}"
                } else {
                  "Regions \{base+1}–\{start}"
                },
              ),
            ]),
            ..run.mapi((j, step) => {
              let i = base + j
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
    section(
      class="mw-traces" +
        (if m.is_elf() { " mw-elf" } else { "" }) +
        (if m.desk.side == "back" { " mw-back" } else { "" }) +
        (if m.desk.isolated { " mw-solo" } else { "" }),
      [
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
            desk_btn(
              emit,
              Action("desk-flip"),
              if m.desk.side == "back" {
                "Bottom"
              } else {
                "Top"
              },
              "board",
              active=m.desk.side == "back",
            ),
            desk_btn(
              emit,
              Action("desk-isolate"),
              "Isolate net",
              "layers",
              active=m.desk.isolated,
              disabled=drawing == "",
            ),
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
          pcb_svg(
            drawing,
            m.zoom,
            background=if m.desk.drawn_layer == m.layer {
              m.desk.backdrop
            } else {
              ""
            },
          )
        },
      ],
    ),
    aside(class="mw-panel", [
      div(class="mw-trace-head", [
        h1(desk_signal(net)),
        if net != "" && net != desk_signal(net) {
          code(net)
        } else {
          span("")
        },
        div(class="mw-endpoints", [
          button(
            class="mw-btn",
            on_click=emit(Field("desk-popup", "search")),
            title="Change starting pin",
            [desk_icon("find"), strong(m.desk_title())],
          ),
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
