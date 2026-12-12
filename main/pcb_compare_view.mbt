///|
fn pcb_files(id : String, caption : String) -> Html {
  label(class="pcb-field", [
    span(caption),
    input(id~, input_type=@html.File, attrs=attrs([("multiple", "")])),
  ])
}

///|
fn pcb_compare_view(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  include_cases~ : Bool = true,
) -> Html {
  div(class="pcb-results", [
    div(class="pcb-detail", [
      section(class="pcb-analysis pcb-results", [
        h2("Compare a design revision"),
        p(
          if m.loaded {
            "Baseline · " + ps(pg(m.catalog, "source"), "path")
          } else {
            "Import the baseline using Copper & continuity."
          },
        ),
        label(class="pcb-field", [
          span("Second KiCad board"),
          input(
            id="pcb-revision-file",
            input_type=@html.File,
            accept=".kicad_pcb",
          ),
        ]),
        pcb_button(
          emit,
          "revision",
          "Compare boards",
          disabled=m.busy || !m.loaded,
        ),
      ]),
      section(class="pcb-analysis pcb-results", [
        h2("Compare fabrication files"),
        p(
          "Choose the Gerbers and drills together. Leave the first set empty to compare the second set against the loaded ELF design.",
        ),
        pcb_files("pcb-cam-baseline", "First CAM set · optional"),
        pcb_files("pcb-cam-candidate", "Second CAM set · Gerber and .drl only"),
        pcb_button(
          emit,
          "plots",
          "Compare artwork",
          disabled=m.busy,
          primary=true,
        ),
      ]),
    ]),
    if m.comparison != @json.null {
      pcb_delta(emit, m)
    } else {
      span("")
    },
    if include_cases {
      pcb_handoff_view(emit, m)
    } else {
      span("")
    },
  ])
}

///|
fn pcb_delta(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let source = pcb_digest(m.comparison)
  let result = pg(m.comparison, "result")
  let diff = pg(result, "comparison")
  let holes = pg(result, "drill_and_structure")
  let linked = m.loaded && source != "" && source == pcb_digest(m.catalog)
  section(id="pcb-delta", class="pcb-analysis pcb-results", [
    h2("Comparison · \{ps(result,"kind")}"),
    p(
      if source == "" {
        "Two independent output sets. No design binding."
      } else if linked {
        "Baseline matches imported design."
      } else {
        "Historical baseline. Import the matching design to investigate."
      },
    ),
    code(source),
    if ps(result, "kind") == "revision" {
      div(class="pcb-results", [
        pcb_impact(emit, m, linked),
        p(
          "\{ps(result,"unchanged_single_lands")} single lands agree · \{ps(result,"ambiguous_terminals")} repeated terminals · \{pa(pg(result,"differences")).length()} records to review.",
        ),
        p(ps(result, "scope")),
        pcb_delta_lands(emit, m, pa(pg(result, "differences")), linked),
        code(pg(result, "layer_order").stringify()),
        p(
          "Recheck · " +
          pa(pg(result, "recheck"))
          .filter_map(x => {
            match x {
              String(s) => Some(s)
              _ => None
            }
          })
          .join(" · "),
        ),
        details([
          summary("Changed and ambiguous terminals · both source spans"),
          pre(class="pcb-json", pg(result, "differences").stringify(indent=2)),
        ]),
        details([
          summary("Candidate source and stackup records"),
          pre(class="pcb-json", pg(result, "candidate").stringify(indent=2)),
          pre(
            class="pcb-json",
            pg(result, "stackup_text_sha256").stringify(indent=2),
          ),
        ]),
      ])
    } else if holes != @json.null {
      p(
        "\{ps(holes,"matched_drills")} of \{ps(holes,"expected_drills")} drills and slots match within \{ps(holes,"drill_tolerance_mm")} mm · \{ps(holes,"unexpected_drills")} unexpected. \{ps(holes,"within_half_micron_per_axis")} are within half a micron per axis and diameter. \{ps(result,"assumptions")}",
      )
    } else {
      span("")
    },
    p(ps(diff, "scope")),
    p(
      "Unmatched events can reflect unsupported plotting methods. They require review before drawing a conclusion.",
    ),
    div(class="pcb-component-pads", [
      table([
        thead([
          tr([
            th("Layer / examples"),
            th("Matched"),
            th("Fills"),
            th("Missing"),
            th("Extra"),
            th("Order or layer changed"),
          ]),
        ]),
        tbody(
          pa(pg(diff, "layers")).map(row => {
            tr([
              td(
                details([
                  summary(ps(row, "function")),
                  pre(class="pcb-json", row.stringify(indent=2)),
                ]),
              ),
              td(ps(row, "matched")),
              td(ps(row, "matched_fills")),
              td(ps(row, "missing")),
              td(ps(row, "extra")),
              td(
                if pg(row, "ordered_exposures_changed") == Json::boolean(true) ||
                  pg(row, "layer_presence_changed") == Json::boolean(true) {
                  "Review"
                } else {
                  "—"
                },
              ),
            ])
          }),
        ),
      ]),
    ]),
    h3("Coverage limits · engineering hold"),
    pre(
      class="pcb-json",
      pg(diff, "expected_limits").stringify(indent=2) +
      "\n" +
      pg(diff, "actual_limits").stringify(indent=2),
    ),
    pcb_button(emit, "download-comparison", "Export full comparison"),
  ])
}
