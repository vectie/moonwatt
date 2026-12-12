///|
fn pcb_xml(text : String) -> String {
  text
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
  .replace_all(old="\"", new="&quot;")
}

///|
fn pcb_photo_svg(model : PcbInspector) -> String {
  let project = pj(model.project)
  let overlay = StringBuilder()
  let radius = model.photo_width.to_double() / 220.0
  let candidates = if model.show_candidates {
    pa(pg(pj(model.candidates), "candidates"))
  } else {
    []
  }
  for c in candidates {
    overlay.write_string(
      "<circle cx=\"\{pn(c,"x")}\" cy=\"\{pn(c,"y")}\" r=\"\{radius}\" fill=\"none\" stroke=\"#ffbd69\" stroke-width=\"1\" opacity=\"0.4\"/>",
    )
  }
  let ids = @investigation.photo_mark_ids(pa(pg(project, "pads")))
  let nodes = pa(pg(pj(model.photo_report), "nodes"))
  for key in ["landmarks", "pads"] {
    for i, mark in pa(pg(project, key)) {
      let x = pn(mark, "pixel_x")
      let y = pn(mark, "pixel_y")
      let caption = if key == "pads" {
        let label = ps(mark, "reference") + ":" + ps(mark, "pin")
        if label == ":" || label == ids[i] {
          ids[i]
        } else {
          ids[i] + " · " + label
        }
      } else {
        ps(mark, "id")
      }
      if key == "pads" && nodes.get(i) is Some(node) && ps(node, "id") == ids[i] {
        let error = pn(pg(node, "position"), "approx_error_pixels")
        overlay.write_string(
          "<circle cx=\"\{x}\" cy=\"\{y}\" r=\"\{error}\" fill=\"none\" stroke=\"#ffe198\" stroke-dasharray=\"5 3\" stroke-width=\"2\"/>",
        )
      }
      let color = if key == "pads" {
        "#64d5ff"
      } else if pg(mark, "check") == Json::boolean(true) {
        "#ffbd69"
      } else {
        "#79f5b7"
      }
      overlay.write_string(
        "<circle cx=\"\{x}\" cy=\"\{y}\" r=\"\{radius*1.5}\" fill=\"none\" stroke=\"\{color}\" stroke-width=\"2\"/><text x=\"\{x+radius*2.0}\" y=\"\{y-radius*2.0}\" font-size=\"\{radius*3.0}\" fill=\"\{color}\" stroke=\"#10241e\" stroke-width=\"1\" paint-order=\"stroke\">\{pcb_xml(caption)}</text>",
      )
    }
  }
  let points = pa(pj(model.trace_points))
  if !points.is_empty() {
    let d = points.map(p => "\{pn(p,"x")},\{pn(p,"y")}").join(" ")
    overlay.write_string(
      "<polyline points=\"\{d}\" fill=\"none\" stroke=\"#79f5b7\" stroke-width=\"3\"/>",
    )
  }
  "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 \{model.photo_width} \{model.photo_height}\" role=\"img\" aria-label=\"Board photo with evidence landmarks and pad annotations\"><image href=\"\{pcb_xml(model.photo_url)}\" width=\"\{model.photo_width}\" height=\"\{model.photo_height}\"/>\{overlay.to_string()}</svg>"
}

///|
fn pcb_photo_view(emit : @rabbita.Emit[PcbMsg], model : PcbInspector) -> Html {
  let project = pj(model.project)
  let pads = pa(pg(project, "pads"))
  let ids = @investigation.photo_mark_ids(pads)
  let choices = [("", "Choose a mark")] +
    ids.mapi((i, id) => {
      let label = ps(pads[i], "reference") + ":" + ps(pads[i], "pin")
      (
        id,
        if label == ":" {
          id + " · unknown"
        } else if label == id {
          id
        } else {
          id + " · " + label
        },
      )
    })
  div(class="pcb-copper-layout", [
    aside(class="pcb-sidebar", [
      h2("Photo evidence"),
      pcb_select(emit, "photo_side", "Photographed side", model.side, [
        ("front", "Front"),
        ("back", "Back"),
      ]),
      p(
        class="muted",
        if model.other.hash == "" {
          "Import each side separately."
        } else {
          "Opposite side saved in this session. Switch sides to review its independent calibration."
        },
      ),
      label(class="pcb-field", [
        span("PNG or JPEG photo"),
        input(
          id="pcb-photo-file",
          input_type=@html.File,
          accept="image/png,image/jpeg",
        ),
      ]),
      pcb_button(
        emit,
        "photo-file",
        "Import photo",
        disabled=model.busy,
        primary=true,
      ),
      pcb_button(
        emit,
        "candidates",
        if model.show_candidates {
          "Hide feature candidates"
        } else {
          "Show feature candidates"
        },
      ),
      p(
        class="muted",
        "Original encoded pixel orientation is used. Green fit datums, amber independent checks, blue identified pads. Faint amber candidates are unreviewed.",
      ),
      pcb_select(emit, "mode", "Photo tool", model.mode, [
        ("inspect", "Inspect / no marking"),
        ("fit", "Fitting datum"),
        ("check", "Independent check datum"),
        ("unknown", "Unknown feature"),
        ("pad", "Identified pad"),
        ("trace", "Visible trace path point"),
      ]),
      if model.mode == "fit" || model.mode == "check" {
        div([
          pcb_input(emit, "label", "Datum ID (optional)", model.label),
          pcb_input(emit, "datum_x", "Board X, mm", model.datum_x),
          pcb_input(emit, "datum_y", "Board Y, mm", model.datum_y),
          p(
            class="muted",
            "Use measured or source-identified centres spread across the board. Reserve at least one separate point to check the fit.",
          ),
        ])
      } else if model.mode == "unknown" {
        p(
          "Mark the feature now. Calibrate and reconstruct to see nearby source candidates, or assign a label later with Identified pad.",
        )
      } else if model.mode == "pad" {
        div([
          pcb_input(emit, "photo_ref", "Component reference", model.photo_ref),
          pcb_input(emit, "pin", "Physical pin number", model.pin),
          pcb_input(emit, "value", "Observed part/value", model.value),
          p(
            class="muted",
            "Marking a pad confirms your identity claim. Source matching also requires calibrated position and board hash.",
          ),
        ])
      } else if model.mode == "trace" {
        p(
          class="muted",
          "Record a path from the From pad to the To pad. Do not draw across hidden copper or components as visible evidence.",
        )
      } else {
        p(
          class="muted",
          "Choose a tool to add datums, pads or trace evidence. Inspect mode only reports image coordinates.",
        )
      },
      details([
        summary("Enter image coordinates with keyboard"),
        pcb_input(emit, "pixel_x", "Pixel X", model.pixel_x),
        pcb_input(emit, "pixel_y", "Pixel Y", model.pixel_y),
        pcb_button(
          emit,
          "mark-coordinate",
          if model.mode == "inspect" {
            "Inspect coordinate"
          } else {
            "Mark coordinate"
          },
        ),
      ]),
      h3("Connection evidence"),
      pcb_select(emit, "from", "From mark", model.from, choices),
      pcb_select(emit, "to", "To mark", model.to, choices),
      pcb_select(emit, "basis", "Connection basis", model.basis, [
        ("source_copper", "Matched source copper path"),
        ("manual_visible_trace", "Manually inspected visible trace"),
        ("hypothesis", "Unverified hypothesis"),
        ("measurement_note", "Measurement note · excluded from netlist"),
      ]),
      pcb_input(emit, "note", "Evidence note", model.note),
      div(class="pcb-row", [
        pcb_button(emit, "add-trace", "Add connection"),
        pcb_button(emit, "clear-trace", "Clear path"),
      ]),
      pcb_button(
        emit,
        "reconstruct",
        "Reconstruct schematic",
        disabled=model.busy || model.photo_url.is_empty(),
        primary=true,
      ),
      p(
        "\{pa(pg(project,"landmarks")).length()} datums · \{pa(pg(project,"pads")).length()} pads · \{pa(pg(project,"traces")).length()} connection records",
      ),
    ]),
    section(class="pcb-analysis", [
      div(class="pcb-toolbar", [
        div([
          h2("Photo → pin identities → schematic"),
          p(
            class="muted",
            "Calibrated observations and explicit connection evidence",
          ),
        ]),
        pcb_select(emit, "zoom", "Zoom", model.zoom, [
          ("100", "Fit photo"),
          ("150", "150%"),
          ("250", "250%"),
          ("400", "400%"),
        ]),
      ]),
      if model.photo_url.is_empty() {
        pcb_empty(
          "Start with a real board photograph", "Import a PNG/JPEG. Candidate features help find pads; they never become components or nets without review.",
        )
      } else {
        div(id="pcb-photo-stage", [pcb_svg(pcb_photo_svg(model), model.zoom)])
      },
      if !pads.is_empty() {
        div(
          class="pcb-results",
          [
            h3("Observed features"),
            p(
              "Dashed circles approximate local registration error after reconstruction. To label an existing mark, enter the reference and pin in Identified pad.",
            ),
            ..pads.mapi((i, pad) => {
              div(class="pcb-entry", [
                span(
                  "\{choices[i+1].1} · (\{ps(pad,"pixel_x")}, \{ps(pad,"pixel_y")})",
                ),
                if model.mode == "pad" {
                  pcb_button(
                    emit,
                    "identify:\{i}",
                    "Apply label to \{ids[i]}",
                    disabled=model.busy ||
                      model.photo_ref == "" ||
                      model.pin == "",
                  )
                } else {
                  span("")
                },
              ])
            }),
          ],
        )
      } else {
        span("")
      },
      if model.photo_report != "{}" {
        pcb_observations(emit, model, pj(model.photo_report))
      } else {
        span("")
      },
      details(class="pcb-ledger", [
        summary("Edit evidence ledger, accuracy settings and records"),
        p(
          class="muted",
          "Edit or delete datums, pads and traces here. The ledger records image/source hashes, tolerances and provenance. Export it before switching to another case.",
        ),
        textarea(
          value=model.project,
          rows=14,
          attrs=attrs([("aria-label", "Photo evidence project JSON")]),
          on_input=emit.map(v => Field("project", v)),
          "",
        ),
        div(class="pcb-row", [
          pcb_button(emit, "download-project", "Export evidence project"),
          label(class="pcb-field", [
            span("Saved project JSON"),
            input(
              id="pcb-project-file",
              input_type=@html.File,
              accept="application/json,.json",
            ),
          ]),
          pcb_button(
            emit,
            "project-file",
            "Import evidence project",
            disabled=model.busy,
          ),
        ]),
        pcb_button(
          emit,
          "bind-source",
          "Bind current design to case",
          disabled=!model.loaded,
        ),
      ]),
    ]),
  ])
}
