///|
fn pcb_schematic_view(
  emit : @rabbita.Emit[PcbMsg],
  model : PcbInspector,
) -> Html {
  let photo = pj(model.photo_report)
  let from_photo = model.schematic_origin == "photo"
  let source = pg(pj(model.schematic), "result")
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
    if svg.is_empty() {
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
        disabled=svg.is_empty(),
      ),
    ]),
    if from_photo {
      div(class="pcb-results", [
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
        pcb_button(emit, "download-project", "Export editable evidence"),
        details([
          summary("Registration, matched source pins and link evidence"),
          pre(class="pcb-json", model.photo_report),
        ]),
      ])
    } else if !svg.is_empty() {
      p(
        class="muted",
        "Each bus represents a geometric island. Equal source labels on separate islands remain disconnected here.",
      )
    } else {
      span("")
    },
  ])
}
