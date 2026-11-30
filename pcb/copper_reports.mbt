///|
/// Compact board catalog for the app. Original source stays in the local worker.
pub fn Copper::catalog(self : Copper) -> Json raise InvestigationError {
  let components : Array[Json] = []
  for fp in self.board.footprints {
    let at = fp.required("at")
    let origin = node_point(at)
    components.push({
      "reference": refdes(fp),
      "value": value(fp),
      "footprint": fp.word(1),
      "x": origin.x,
      "y": origin.y,
      "layer": fp.value("layer"),
      "evidence": fp.span.json(),
      "pads": fp.fields("pad").length(),
    })
  }
  self.board.envelope({
    "kind": "catalog",
    "components": components,
    "nets": self.board.all_nets(),
    "layers": self.layers,
    "regions": self.regions.length(),
    "issues": self.issues.map(GeometryIssue::json),
  })
}

///|
/// Coverage is independent of the selected net and exposes every omitted item.
pub fn Copper::coverage(self : Copper) -> Json {
  let counts : Map[String, Int32] = Map([])
  for r in self.regions {
    counts[r.kind] = counts.get(r.kind).unwrap_or(0) + 1
  }
  self.board.envelope({
    "kind": "copper_coverage",
    "regions": self.regions.length(),
    "layers": self.layers,
    "region_counts": counts,
    "issues": self.issues.map(GeometryIssue::json),
  })
}

///|
/// Audit each named net against the same prepared geometry. A bounded query that
/// cannot finish is reported as not_evaluated, never as an open or a pass.
pub fn Copper::audit(
  self : Copper,
  progress~ : (String, Int32, Int32) -> Unit = fn(_, _, _) { () },
) -> Json raise InvestigationError {
  let names = self.board.all_nets()
  if names.length() > 2000 {
    raise Invalid(
      "Whole-board audit is limited to 2000 nets; inspect individual nets",
    )
  }
  let records : Array[Json] = []
  let counts : Map[String, Int32] = Map([])
  for i in 0..<names.length() {
    let name = names[i]
    progress(name, i, names.length())
    let record : Json = try {
      let report = property(self.continuity(name), "result")
      let status = text_property(report, "status")
      counts[status] = counts.get(status).unwrap_or(0) + 1
      {
        "net": name,
        "status": status,
        "islands": property(report, "island_count"),
        "regions": property(report, "selected_regions"),
        "shorts": array_property(report, "shorts").length(),
        "ambiguous_contacts": array_property(report, "ambiguous_contacts").length(),
        "unsupported": array_property(report, "unsupported").length(),
      }
    } catch {
      Invalid(message) => {
        counts["not_evaluated"] = counts.get("not_evaluated").unwrap_or(0) + 1
        { "net": name, "status": "not_evaluated", "reason": message }
      }
    }
    records.push(record)
  }
  progress("complete", names.length(), names.length())
  self.board.envelope({
    "kind": "whole_board_continuity",
    "total_nets": names.length(),
    "counts": counts,
    "nets": records,
    "geometry_issues": self.issues.map(GeometryIssue::json),
    "scope": "saved source copper; not a fresh refill, manufacturing qualification or continuity-meter result",
  })
}
