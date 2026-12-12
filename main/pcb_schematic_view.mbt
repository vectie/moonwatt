///|
fn pcb_schematic_view(
  emit : @rabbita.Emit[PcbMsg],
  model : PcbInspector,
) -> Html {
  let photo = pj(model.photo_report)
  let from_photo = model.schematic_origin == "photo"
  let source = pg(model.schematic, "result")
  let svg = if from_photo { ps(photo, "svg") } else { ps(source, "svg") }
  section(class="pcb-analysis", [
    div(class="pcb-toolbar", [
      div([
        h2(
          if from_photo {
            "Photo reconstruction"
          } else {
            "Copper connectivity schematic"
          },
        ),
        p(
          class="muted",
          "Generic external-pin symbols. Component internals are not inferred.",
        ),
      ]),
      pcb_select(
        emit,
        "schematic_origin",
        "Schematic origin",
        model.schematic_origin,
        [("source", "Selected copper net"), ("photo", "Photo evidence")],
      ),
    ]),
    if !from_photo && pa(pg(source, "nodes")).length() > 50 {
      div([
        pcb_route_view(emit, model),
        if svg == "" {
          pcb_button(
            emit,
            "diagram",
            "Draw all \{pa(pg(source,"nodes")).length()} terminals",
            disabled=model.busy,
          )
        } else {
          pcb_svg(svg, model.zoom, fit=false)
        },
      ])
    } else if svg.is_empty() {
      pcb_empty(
        "No schematic yet", "Analyze a source net, or calibrate a photograph and reconstruct its recorded connection evidence.",
      )
    } else {
      pcb_svg(svg, model.zoom, fit=false)
    },
    pcb_select(emit, "zoom", "Schematic zoom", model.zoom, [
      ("100", "Fit width"),
      ("150", "150%"),
      ("250", "250%"),
      ("400", "400%"),
    ]),
    div(class="pcb-row", [
      pcb_button(
        emit,
        "download-schematic",
        "Export schematic SVG",
        disabled=svg.is_empty(),
      ),
      pcb_button(
        emit,
        "download-netlist",
        "Export reconstructed netlist",
        disabled=ps(if from_photo { photo } else { source }, "netlist") == "",
      ),
    ]),
    if from_photo {
      div(class="pcb-results", [
        pcb_disputes(emit, model, photo),
        if svg != "" && ps(photo, "netlist") == "" {
          p(
            "Unknown or repeated terminals stay separate in the diagram. Export the evidence project to retain physical mark IDs.",
          )
        } else {
          span("")
        },
        div(class="pcb-row", [
          metric(
            "Accepted links",
            pa(pg(photo, "accepted_connections")).length().to_string(),
          ),
          metric(
            "Hypotheses excluded from netlist",
            pa(pg(photo, "hypotheses")).length().to_string(),
          ),
          metric("Unconnected pads", ps(photo, "unconnected_pads")),
        ]),
        p(class="muted", ps(photo, "scope")),
        if model.photo_report != "{}" {
          pcb_observations(emit, model, photo)
        } else {
          span("")
        },
        pcb_button(emit, "download-project", "Export editable evidence"),
        details([
          summary("Registration, matched source pins and link evidence"),
          pre(class="pcb-json", model.photo_report),
        ]),
      ])
    } else if !svg.is_empty() {
      div([
        p(
          class="muted",
          "Each bus represents a geometric island. Equal source labels on separate islands remain disconnected here.",
        ),
        if ps(source, "netlist") == "" {
          p(
            "Netlist unavailable for repeated or unnamed physical terminals. Inspect the individual lands below.",
          )
        } else {
          span("")
        },
        div(
          class="pcb-row",
          pa(pg(source, "nodes")).map(n => {
            pcb_button(
              emit,
              "pick:\{ps(n,"offset")}",
              "\{ps(n,"reference")}:\{ps(n,"pin")} · line \{ps(pg(n,"evidence"),"line")}",
              disabled=model.busy,
            )
          }),
        ),
      ])
    } else {
      span("")
    },
  ])
}
