///|
using @html {select, option, textarea}

///|
fn pcb_button(
  emit : @rabbita.Emit[PcbMsg],
  action : String,
  caption : String,
  disabled~ : Bool = false,
  primary~ : Bool = false,
) -> Html {
  button(
    type_="button",
    class=if primary { "button primary" } else { "button" },
    disabled~,
    on_click=emit(Action(action)),
    caption,
  )
}

///|
fn pcb_input(
  emit : @rabbita.Emit[PcbMsg],
  key : String,
  caption : String,
  value : String,
) -> Html {
  label(class="pcb-field", [
    span(caption),
    input(value~, on_input=emit.map(v => Field(key, v))),
  ])
}

///|
fn pcb_select(
  emit : @rabbita.Emit[PcbMsg],
  key : String,
  caption : String,
  value : String,
  choices : Array[(String, String)],
) -> Html {
  label(class="pcb-field", [
    span(caption),
    select(
      attrs=attrs([("aria-label", caption)]),
      on_change=emit.map(v => Field(key, v)),
      choices.map(pair => option(value=pair.0, selected=pair.0 == value, pair.1)),
    ),
  ])
}

///|
fn pcb_empty(title : String, message : String) -> Html {
  div(class="pcb-empty", [icon("circuit"), h2(title), p(message)])
}

///|
fn pcb_mm(nm : String) -> String {
  let n = @string.parse_double(nm) catch { _ => return "unknown" }
  (n / 1000000.0).to_string()
}

///|
fn pcb_component(emit : @rabbita.Emit[PcbMsg], model : PcbInspector) -> Html {
  let result = pg(model.component, "result")
  if ps(result, "kind") != "component" {
    return span("")
  }
  div([
    h3(ps(result, "reference") + " · " + ps(result, "value")),
    p(class="muted", ps(result, "footprint")),
    p(
      "\{ps(result,"total_pads")} pad records · \{ps(result,"layer")} · \{ps(result,"angle_degrees")}°",
    ),
    div(class="pcb-component-pads", [
      table([
        thead([tr([th("Pin / net"), th("Board XY, mm"), th("Evidence")])]),
        tbody(
          pa(pg(result, "pads")).map(pad => {
            let anchor = pg(pad, "board_anchor")
            let evidence = pg(pad, "evidence")
            tr([
              td([
                code(ps(pad, "number")),
                p(
                  if ps(pad, "net").is_empty() {
                    "unassigned"
                  } else {
                    ps(pad, "net")
                  },
                ),
                if model.objects().any(o => pg(o, "evidence") == evidence) {
                  badge("selected")
                } else {
                  span("")
                },
              ]),
              td("\{pcb_mm(ps(anchor,"x_nm"))}, \{pcb_mm(ps(anchor,"y_nm"))}"),
              td(
                pcb_button(
                  emit,
                  "pick:\{ps(evidence,"start_utf16")}",
                  "Line \{ps(evidence,"line")}",
                  disabled=model.busy,
                ),
              ),
            ])
          }),
        ),
      ]),
    ]),
    if pg(result, "next_offset") != @json.null {
      pcb_button(
        emit,
        "component-next",
        "Next pad records",
        disabled=model.busy,
      )
    } else {
      span("")
    },
    details([
      summary("All extracted source fields"),
      pre(class="pcb-json", model.component.stringify()),
    ]),
  ])
}

///|
fn pcb_svg(value : String, zoom : String, fit~ : Bool = true) -> Html {
  // Only our XML-escaped generated diagrams reach this sink, never uploaded SVG.
  div(class="pcb-diagram-scroll", [
    div(
      class=if zoom == "100" && fit {
        "pcb-diagram pcb-fit"
      } else {
        "pcb-diagram"
      },
      attrs=attrs([("style", "width:\{zoom}%;min-width:100%;")]).inner_html(
        value,
      ),
      "",
    ),
  ])
}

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
      if model.copper_svg.is_empty() {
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
            pcb_button(emit, "download-svg", "Export copper SVG"),
          ]),
          pcb_route_view(emit, model),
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
          details([
            summary("Contact witnesses, shorts and uncertainty"),
            pre(class="pcb-json", model.report.stringify()),
          ]),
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

///|
fn render_pcb_inspector(
  emit : @rabbita.Emit[PcbMsg],
  model : PcbInspector,
) -> Html {
  div(class="app-shell pcb-inspector", [
    a(
      class="skip-link",
      escape=true,
      href="#workspace",
      "Skip to board workspace",
    ),
    header(class="app-header", [
      a(class="brand", escape=true, href="/", [
        span(class="brand-symbol", [icon("circuit")]),
        span("MoonWatt"),
        span(class="byline", "REAL BOARD INSPECTOR"),
      ]),
      span(class="muted", "Local files · offline analysis"),
      div(class="pcb-row", [
        button(
          class="icon-button",
          type_="button",
          title="Toggle theme",
          attrs=attrs([("data-action", "theme"), ("aria-label", "Toggle theme")]),
          [icon("sun")],
        ),
        a(class="button", escape=true, href="/", "Return to lab"),
      ]),
    ]),
    div(class="page-heading", [
      div([
        p(class="eyebrow", "FROM EVIDENCE TO CIRCUIT"),
        h1("Follow the copper."),
        p(
          class="muted",
          "Inspect exact source geometry and reconstruct what the photograph can support.",
        ),
      ]),
    ]),
    nav(
      class="page-tabs",
      attrs=attrs([("aria-label", "PCB inspection views")]),
      [
        ("copper", "Copper & continuity"),
        ("photo", "Photo reconstruction"),
        ("schematic", "Schematic"),
        ("fabrication", "Manufacturing review"),
        ("compare", "Compare & reopen"),
      ].map(pair => {
        button(
          type_="button",
          class=tab_class(model.tab == pair.0),
          attrs=attrs([
            ("aria-pressed", if model.tab == pair.0 { "true" } else { "false" }),
          ]),
          on_click=emit(Field("tab", pair.0)),
          pair.1,
        )
      }),
    ),
    div(
      class="pcb-live",
      attrs=attrs([("role", "status"), ("aria-live", "polite")]),
      [
        span(
          class=if model.busy { "pcb-working" } else { "" },
          if model.busy {
            "Working… "
          } else {
            ""
          },
        ),
        span(model.notice),
        if model.busy {
          pcb_button(emit, "cancel", "Cancel analysis")
        } else {
          span("")
        },
      ],
    ),
    if !model.error.is_empty() {
      div(class="pcb-error", attrs=attrs([("role", "alert")]), [
        h3("Could not complete this step"),
        p(model.error),
      ])
    } else {
      span("")
    },
    main_(
      id="workspace",
      attrs=attrs([("aria-busy", if model.busy { "true" } else { "false" })]),
      match model.tab {
        "photo" => pcb_photo_view(emit, model)
        "schematic" => pcb_schematic_view(emit, model)
        "fabrication" => pcb_fabrication_view(emit, model)
        "compare" => pcb_compare_view(emit, model)
        _ => pcb_copper_view(emit, model)
      },
    ),
  ])
}

///|
fn mount_pcb_inspector() -> Unit {
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=fn(emit) {
        (
          pcb_lab_entry(route_value("land"), route_value("pin")),
          @commands.custom_cmd(scheduler => {
            pcb_listen(reply => scheduler.add(emit(Reply(reply))))
          }),
        )
      },
      update=fn(model, msg, emit) {
        let (next, command) = pcb_update(model, msg, emit)
        if next.project != model.project &&
          next.image_hash != "" &&
          ps(pj(next.project), "image_sha256") == next.image_hash &&
          ps(pj(next.project), "side") == next.side {
          pcb_case_save(next.project)
        }
        (next, command)
      },
    )
    model.map(model => render_pcb_inspector(emit, model))
  }).mount("app")
}
