///|
fn pcb_source_panel(emit : @rabbita.Emit[PcbMsg], model : PcbInspector) -> Html {
  let catalog = pg(model.catalog, "result")
  let source = pg(model.catalog, "source")
  let nets = pa(pg(catalog, "nets"))
  let filtered = nets.filter(n => {
    match n {
      String(s) => s.contains(model.query)
      _ => false
    }
  })
  aside(class="pcb-sidebar", [
    h2("Board source"),
    label(class="pcb-field", [
      span("KiCad design (.kicad_pcb)"),
      input(id="pcb-design-file", input_type=@html.File, accept=".kicad_pcb"),
    ]),
    pcb_button(
      emit,
      "board-file",
      "Import local design",
      disabled=model.busy,
      primary=true,
    ),
    pcb_button(emit, "demo", "Open ELF UART excerpt", disabled=model.busy),
    p(
      class="muted",
      "The excerpt demonstrates the two UART routes. Import the full ELF design for whole-board context and short checks.",
    ),
    pcb_button(emit, "demo-rc", "Open 100 ns RC example", disabled=model.busy),
    if model.catalog != @json.null {
      div(class="pcb-source-card", [
        span(class="eyebrow", "CURRENT SOURCE"),
        p(ps(source, "path")),
        code(ps(source, "sha256")),
        if !model.loaded {
          badge("Reimport required")
        } else {
          span("")
        },
        p(
          "\{pa(pg(catalog,"components")).length()} components · \{nets.length()} nets · \{ps(catalog,"regions")} copper regions",
        ),
        p("\{pa(pg(catalog,"issues")).length()} omitted geometry items"),
      ])
    } else {
      span("")
    },
    pcb_input(emit, "query", "Filter nets", model.query),
    if model.loaded && known_elf(pcb_digest(model.catalog)) {
      div(class="pcb-row", [
        pcb_button(emit, "lab-tx", "Trace P26:8", disabled=model.busy),
        if pa(pg(catalog, "components")).any(p => ps(p, "reference") == "R81") {
          pcb_button(emit, "lab-pullup", "Explain R81", disabled=model.busy)
        } else {
          span("")
        },
      ])
    } else {
      span("")
    },
    label(class="pcb-field", [
      span("Net"),
      select(
        size=8,
        on_change=emit.map(v => Field("net", v)),
        filtered.map(n => {
          match n {
            String(s) => option(value=s, selected=s == model.net, s)
            _ => option("")
          }
        }),
      ),
    ]),
    pcb_select(
      emit,
      "layer",
      "Copper layer",
      model.layer,
      [("All", "All layers (overlaid)")] +
      pa(pg(catalog, "layers")).filter_map(n => {
        match n {
          String(s) => Some((s, s))
          _ => None
        }
      }),
    ),
    pcb_button(
      emit,
      "analyze",
      "Analyze copper",
      disabled=model.busy || !model.loaded || model.net.is_empty(),
      primary=true,
    ),
    pcb_button(
      emit,
      "audit",
      "Audit all nets",
      disabled=model.busy || !model.loaded,
    ),
    details(
      attrs=if model.component != @json.null {
        attrs([("open", "")])
      } else {
        @html.Attrs::build()
      },
      [
        summary("Inspect a component"),
        pcb_input(emit, "reference", "Reference", model.reference),
        pcb_button(
          emit,
          "component",
          "Inspect component",
          disabled=model.busy || !model.loaded,
        ),
        pcb_component(emit, model),
        if model.component != @json.null {
          pcb_button(
            emit,
            "explore-component",
            "Explore nearby circuit",
            disabled=model.busy,
          )
        } else {
          span("")
        },
        pcb_pullup(emit, model),
      ],
    ),
  ])
}

///|
fn pcb_copper_view(emit : @rabbita.Emit[PcbMsg], model : PcbInspector) -> Html {
  let result = pg(model.report, "result")
  let status = ps(result, "status")
  div(class="pcb-copper-layout", [
    pcb_source_panel(emit, model),
    section(class="pcb-analysis", [
      if model.focus != @json.null {
        pcb_focus_view(emit, model)
      } else {
        span("")
      },
      div(class="pcb-toolbar", [
        div([
          h2(if model.net.is_empty() { "Copper continuity" } else { model.net }),
          p(
            class="muted",
            "Geometry-based paths · layer transitions · drill voids · saved pours",
          ),
        ]),
        pcb_select(emit, "zoom", "Zoom", model.zoom, [
          ("100", "Fit board"),
          ("150", "150%"),
          ("250", "250%"),
          ("400", "400%"),
        ]),
      ]),
      if !status.is_empty() {
        pcb_route_view(emit, model)
      } else {
        span("")
      },
      if !model.overview.is_empty() {
        div(class="pcb-results", [
          div(class="pcb-row", [
            strong("Land overview · enlarged centers"),
            pcb_button(
              emit,
              "draw-full",
              "Draw full copper",
              disabled=model.busy,
            ),
          ]),
          p(
            "Pick a marker for source evidence. The full drawing and SVG export include tracks, holes and saved fills.",
          ),
          pcb_svg(model.overview, model.zoom),
        ])
      } else if model.copper_svg.is_empty() && status != "" {
        pcb_button(
          emit,
          "draw-full",
          "Draw selected layer",
          disabled=model.busy,
        )
      } else if model.copper_svg.is_empty() {
        pcb_empty(
          "Inspect real copper", "Import a design, select a net and analyze. Equal net labels never create a conductive edge.",
        )
      } else {
        pcb_svg(model.copper_svg, model.zoom)
      },
      if !status.is_empty() {
        div(class="pcb-results", [
          div(class="pcb-status \{status}", [
            h3(status.replace_all(old="_", new=" ")),
            p(
              "\{ps(result,"island_count")} geometric islands · \{ps(result,"selected_regions")} selected regions · \{pa(pg(result,"shorts")).length()} detected short contacts",
            ),
          ]),
          p(
            class="muted",
            "Continuity uses the entire copper stack; the layer selector filters the view. This analyzes saved fills, not a continuity-meter result or a fresh zone refill.",
          ),
          div(class="pcb-row", [
            pcb_button(emit, "download-report", "Export analysis"),
            pcb_button(
              emit,
              "download-svg",
              "Export copper SVG",
              disabled=model.busy,
            ),
          ]),
          table([
            thead([tr([th("Island"), th("Pads"), th("Regions")])]),
            tbody(
              pa(pg(result, "islands")).map(i => {
                tr([
                  td(ps(i, "island")),
                  td(
                    pa(pg(i, "pads")).map(p => {
                      match p {
                        String(s) => code(s + " ")
                        _ => span("")
                      }
                    }),
                  ),
                  td(ps(i, "regions")),
                ])
              }),
            ),
          ]),
          pcb_raw_fields(
            emit,
            model,
            "raw-report",
            "Contact witnesses, shorts and uncertainty",
            model.report,
          ),
        ])
      } else {
        span("")
      },
      if model.audit != "{}" {
        pcb_audit_view(emit, model.audit)
      } else {
        span("")
      },
    ]),
  ])
}

///|
fn pcb_audit_view(emit : @rabbita.Emit[PcbMsg], raw : String) -> Html {
  let result = pg(pj(raw), "result")
  let nets = pa(pg(result, "nets"))
  let problems = nets.filter(n => ps(n, "status") != "connected")
  div(class="pcb-results", [
    h3("Whole-board audit"),
    p(
      "\{nets.length() - problems.length()} of \{ps(result,"total_nets")} named nets connected in saved copper geometry.",
    ),
    if problems.is_empty() {
      p("No disconnected, shorted or unresolved named nets were found.")
    } else {
      div([
        p("Filter a net above to inspect its geometry and contact evidence."),
        table([
          thead([tr([th("Net"), th("Result"), th("Islands")])]),
          tbody(
            problems.map(n => {
              tr([
                td(ps(n, "net")),
                td(ps(n, "status").replace_all(old="_", new=" ")),
                td(ps(n, "islands")),
              ])
            }),
          ),
        ]),
      ])
    },
    pcb_button(emit, "download-audit", "Export whole-board audit"),
    details([summary("Whole-board audit results"), pre(class="pcb-json", raw)]),
  ])
}
