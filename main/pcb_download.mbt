///|
fn pcb_export(model : PcbInspector, action : String) -> Unit {
  match action {
    "download-handoff" =>
      pcb_download(
        "moonwatt-case.json",
        model.make_record().stringify(indent=2),
        "application/json",
      )
    "download-comparison" =>
      pcb_download(
        "moonwatt-comparison.json",
        model.comparison.stringify(),
        "application/json",
      )
    "download-fabrication" =>
      pcb_download(
        "moonwatt-manufacturing-review.json",
        model.fabrication.stringify(),
        "application/json",
      )
    "download-bom-review" =>
      pcb_download(
        "moonwatt-bom-review.csv",
        ps(pg(model.fabrication, "assembly"), "bom_csv"),
        "text/csv;charset=utf-8",
      )
    "download-cpl-review" =>
      pcb_download(
        "moonwatt-placement-review.csv",
        ps(pg(model.fabrication, "assembly"), "cpl_csv"),
        "text/csv;charset=utf-8",
      )
    "download-project" =>
      pcb_download(
        "moonwatt-photo-project.json",
        model.project,
        "application/json",
      )
    "download-netlist" =>
      pcb_download(
        "moonwatt-reconstruction.net",
        if model.schematic_origin == "photo" {
          ps(pj(model.photo_report), "netlist")
        } else {
          ps(pg(model.schematic, "result"), "netlist")
        },
        "text/plain",
      )
    "download-audit" =>
      pcb_download(
        "moonwatt-whole-board-audit.json",
        model.audit,
        "application/json",
      )
    "download-report" =>
      pcb_download(
        "moonwatt-copper-report.json",
        model.report.stringify(),
        "application/json",
      )
    "download-svg" =>
      pcb_download("moonwatt-copper.svg", model.copper_svg, "image/svg+xml")
    "download-schematic" =>
      pcb_download(
        "moonwatt-schematic.svg",
        if model.schematic_origin == "photo" {
          ps(pj(model.photo_report), "svg")
        } else {
          ps(pg(model.schematic, "result"), "svg")
        },
        "image/svg+xml",
      )
    _ => ()
  }
}
