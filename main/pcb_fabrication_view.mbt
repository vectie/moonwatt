///|
using @html {ul, li, strong}

///|
fn pcb_fab_number(value : Json, key : String) -> String {
  let text = ps(value, key)
  let n = @string.parse_double(text) catch { _ => return text }
  ((n * 1000000.0 + 0.5).floor() / 1000000.0).to_string()
}

///|
fn pcb_fabrication_view(
  emit : @rabbita.Emit[PcbMsg],
  model : PcbInspector,
) -> Html {
  let report = pj(model.fabrication)
  let assembly = pg(report, "assembly")
  let comparison = pg(report, "comparison")
  let primitive = pg(comparison, "primitive_comparison")
  let source = pg(report, "source")
  let loaded = ps(pg(pj(model.catalog), "source"), "sha256")
  let parts = pa(pg(assembly, "parts")).filter(p => {
    ps(p, "reference").contains(model.fabrication_query) ||
    ps(p, "value").contains(model.fabrication_query) ||
    ps(p, "specification").contains(model.fabrication_query)
  })
  div(class="pcb-results", [
    section(class="pcb-analysis", [
      h2("ELF carrier manufacturing review"),
      p(
        "Inspect the native export's source comparison, assembly specifications, stackup, CAM checks and remaining release issues. Files stay on this device.",
      ),
      label(class="pcb-field", [
        span("Manufacturing review JSON"),
        input(id="pcb-fabrication-file", input_type=@html.File, accept=".json"),
      ]),
      pcb_button(
        emit,
        "fabrication-file",
        "Import manufacturing review",
        disabled=model.busy,
        primary=true,
      ),
      details([
        summary("Generate the review package locally"),
        p(
          "From the MoonWatt checkout, run the MoonBit workflow with the original Altium source directory and an installed KiCad CLI. Gerbers and drills use KiCad's plotting engine; source extraction, comparisons, checks, BOM/CPL and packaging use MoonBit.",
        ),
        pre(
          class="pcb-json",
          "moon run scripts/export-elf-jlc.mbtx ORIGINAL_SOURCE_DIRECTORY KICAD_CLI",
        ),
        p(
          "Import _build/elf-replica/manufacturing-review.json here. The local engineering-review ZIP includes Gerbers, drills and the explicit NOT_FOR_ORDER notice.",
        ),
      ]),
    ]),
    if model.fabrication == "{}" {
      pcb_empty(
        "Open a manufacturing review", "The copper connectivity report alone does not establish fabrication readiness. Import the native manufacturing review to inspect the additional evidence.",
      )
    } else {
      div(class="pcb-results", [
        section(class="pcb-analysis pcb-results", [
          div(class="pcb-status indeterminate", [
            h3("Manufacturing hold — engineering review"),
            p(ps(report, "scope")),
          ]),
          div(class="pcb-source-card", [
            p(ps(report, "board")),
            code(ps(source, "sha256")),
            p(
              if loaded.is_empty() {
                "No PCB is loaded for source-hash comparison."
              } else if loaded == ps(source, "sha256") {
                "Matches the currently imported derived PCB."
              } else {
                "Different source hash from the currently imported PCB. Import the report's elf-carrier-review.kicad_pcb to inspect its geometry."
              },
            ),
          ]),
          h3("Unresolved release items"),
          ul(
            pa(pg(report, "blockers")).map(b => {
              li([strong(ps(b, "id") + ": "), span(ps(b, "detail"))])
            }),
          ),
          div(class="pcb-row", [
            pcb_button(
              emit, "download-fabrication", "Export manufacturing review",
            ),
            pcb_button(emit, "download-bom-review", "Export BOM review CSV"),
            pcb_button(
              emit, "download-cpl-review", "Export placement review CSV",
            ),
          ]),
        ]),
        section(class="pcb-analysis pcb-results", [
          h3("Original design comparison"),
          p(
            "\{ps(comparison,"original_components")} original footprints · \{pa(pg(comparison,"footprint_mismatches")).length()} footprint discrepancies",
          ),
          p(
            "Tracks \{ps(primitive,"matched_tracks")} / \{ps(primitive,"original_copper_tracks")} · vias \{ps(primitive,"matched_vias")} / \{ps(primitive,"original_vias")} · pad anchors/drills \{ps(primitive,"matched_pads")} / \{ps(primitive,"original_pads")}",
          ),
          p(
            "\{ps(primitive,"component_vias_as_pads")} component-owned source vias are represented by imported footprint pads.",
          ),
          p(class="muted", ps(primitive, "scope")),
          details([
            summary("Comparison details"),
            pre(class="pcb-json", comparison.stringify(indent=2)),
          ]),
        ]),
        section(class="pcb-analysis pcb-results", [
          h3("Source stackup"),
          p(
            "Original total: \{pcb_fab_number(comparison,"original_total_thickness_mm")} mm · imported total: \{ps(comparison,"imported_total_thickness_mm")} mm. A matching JLCPCB build has not been approved.",
          ),
          div(class="pcb-component-pads", [
            table([
              thead([
                tr([
                  th("Layer / material"),
                  th("Thickness, mm"),
                  th("Permittivity"),
                ]),
              ]),
              tbody(
                pa(pg(comparison, "original_stackup"))
                .filter(l => ps(l, "thickness_mm") != "0")
                .map(l => {
                  tr([
                    td([strong(ps(l, "name")), p(ps(l, "material"))]),
                    td(pcb_fab_number(l, "thickness_mm")),
                    td(ps(l, "epsilon_r")),
                  ])
                }),
              ),
            ]),
          ]),
        ]),
        section(class="pcb-analysis pcb-results", [
          h3("Fabrication output checks"),
          p(
            "Drills/slots: \{ps(pg(report,"cam"),"matched_drills")} / \{ps(pg(report,"cam"),"expected_drills")} matched · \{pa(pg(pg(report,"cam"),"missing_layer_functions")).length()} missing Gerber layer functions.",
          ),
          p(
            "Placement export: \{ps(pg(report,"placement"),"exported_rows")} rows, \{pa(pg(pg(report,"placement"),"mismatches")).length()} source-transform discrepancies. JLC part-library centroids and rotations still require verification.",
          ),
          p(
            "DRC: \{ps(pg(report,"drc"),"reported_errors")} reported errors. Zero unconnected items would not waive these errors.",
          ),
          details([
            summary("DRC categories and evidence"),
            pre(class="pcb-json", pg(report, "drc").stringify(indent=2)),
          ]),
          details([
            summary("Gerber/drill checks and artifact hashes"),
            pre(class="pcb-json", pg(report, "cam").stringify(indent=2)),
            pre(class="pcb-json", pg(report, "artifacts").stringify(indent=2)),
          ]),
        ]),
        section(class="pcb-analysis pcb-results", [
          h3("Assembly inventory"),
          p(
            "\{ps(assembly,"assemble")} assembly positions · \{ps(assembly,"dnp")} DNP · \{ps(assembly,"mechanical")} mechanical footprints · \{ps(assembly,"missing_schematic")} missing schematic matches.",
          ),
          pcb_input(
            emit,
            "fabrication_query",
            "Filter assembly inventory",
            model.fabrication_query,
          ),
          p(
            "Showing the first \{parts.length().min(100)} of \{parts.length()} matches. CSV exports contain the complete inventory.",
          ),
          div(class="pcb-component-pads", [
            table([
              thead([
                tr([
                  th("Reference"),
                  th("Value / source specification"),
                  th("Populate"),
                  th("Purchasing"),
                ]),
              ]),
              tbody(
                parts[:parts.length().min(100)].map(part => {
                  tr([
                    td(ps(part, "reference")),
                    td([
                      strong(ps(part, "value")),
                      p(ps(part, "specification")),
                      p(class="muted", ps(part, "footprint")),
                    ]),
                    td(ps(part, "populate")),
                    td(
                      if ps(part, "mpn").is_empty() {
                        ps(part, "procurement_status")
                      } else {
                        ps(part, "mpn")
                      },
                    ),
                  ])
                }),
              ),
            ]),
          ]),
        ]),
      ])
    },
  ])
}
