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
    pcb_raw_fields(
      emit,
      model,
      "raw-component",
      "All extracted source fields",
      model.component,
    ),
  ])
}

///|
fn pcb_raw_fields(
  emit : @rabbita.Emit[PcbMsg],
  model : PcbInspector,
  action : String,
  title : String,
  data : Json,
) -> Html {
  // Some ground-plane reports exceed a megabyte. Serialize only on demand.
  let open = model.raw_panel == action
  div([
    pcb_button(emit, action, if open { "Hide raw fields" } else { title }),
    if open {
      pre(class="pcb-json", data.stringify())
    } else {
      span("")
    },
  ])
}

///|
fn pcb_svg(
  value : String,
  zoom : String,
  fit~ : Bool = true,
  background~ : String = "",
) -> Html {
  // Only our XML-escaped generated diagrams reach this sink, never uploaded SVG.
  div(class="pcb-diagram-scroll", [
    div(
      class=if zoom == "100" && fit {
        "pcb-diagram pcb-fit"
      } else {
        "pcb-diagram"
      },
      attrs=attrs([("style", "width:\{zoom}%;min-width:100%;")]).inner_html(
        background + value,
      ),
      "",
    ),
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
        a(class="button", escape=true, href="/?lab=1", "Return to lab"),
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
        ("circuit", "Local circuit"),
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
        "circuit" => pcb_circuit_view(emit, model)
        "fabrication" => pcb_fabrication_view(emit, model)
        "compare" => pcb_compare_view(emit, model)
        _ => pcb_copper_view(emit, model)
      },
    ),
  ])
}

///|
fn mount_pcb_inspector(page~ : String = "") -> Unit {
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=fn(emit) {
        (
          {
            ..pcb_lab_entry(route_value("land"), route_value("pin")),
            desk: BoardDesk::new(page),
            busy: page != "" && page != "library" && page != "investigations",
            lab_context: pj(route_value("study")),
          }.restore_library(),
          @commands.custom_cmd(scheduler => {
            pcb_listen(reply => scheduler.add(emit(Reply(reply))))
            if page != "" {
              desk_start(
                (v, source) => {
                  scheduler.add(
                    emit(
                      if source == "" {
                        Field("desk-history", v)
                      } else {
                        Field("desk-previous", source)
                      },
                    ),
                  )
                },
                () => scheduler.add(emit(Action("desk-init"))),
              )
            }
          }),
        )
      },
      update=fn(model, msg, emit) {
        let (next, command) = if page == "" {
          pcb_update(model, msg, emit)
        } else {
          desk_update(model, msg, emit)
        }
        if next.project != model.project &&
          next.image_hash != "" &&
          ps(pj(next.project), "image_sha256") == next.image_hash &&
          ps(pj(next.project), "side") == next.side {
          pcb_case_save(next.project)
        }
        if next.library.entries != model.library.entries &&
          !save_parts(next.library.export_json().stringify()) {
          return (
            {
              ..next,
              error: "Local storage is unavailable. Export the research library to keep it.",
            },
            command,
          )
        }
        (next, command)
      },
    )
    model.map(model => {
      if page == "" {
        render_pcb_inspector(emit, model)
      } else {
        desk_view(emit, model)
      }
    })
  }).mount("app")
}
