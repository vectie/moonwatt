///|
/// Layer-resolved drawing data for the board viewer. The net field is a
/// source assignment. No continuity or as-built assertion is made here.
/// Coordinates are absolute mm, contours are rounded to integer micrometres.
///
/// ```mbt check
/// test {
///   let board = @pcb.Board::parse("(kicad_pcb (version 20260206))", path="empty")
///   assert_true(
///     @pcb.Copper::new(board).inspection_sheet() is { "regions": [], .. },
///   )
/// }
/// ```
pub fn Copper::inspection_sheet(self : Copper) -> Json raise InvestigationError {
  let (_, outline) = self.drawing_frame()
  let regions : Array[Json] = []
  for r in self.regions {
    let net = r.net.unwrap_or("")
    if r.kind == "segment" &&
      self.objects.by_offset.get(r.span.start) is Some(obj) &&
      obj.parent is None {
      let a = node_point(obj.node.required("start"))
      let b = node_point(obj.node.required("end"))
      regions.push({
        "kind": "segment",
        "line": r.span.line,
        "net": net,
        "layer": r.layer,
        "x": a.x,
        "y": a.y,
        "u": b.x,
        "v": b.y,
        "width": length_field(obj.node, "width"),
      })
    } else if r.path_contour(net) is Object(fields) {
      if r.kind == "pad" {
        fields["ref"] = @json.to_json(r.reference)
        fields["pin"] = @json.to_json(r.pin)
        fields["offset"] = @json.to_json(r.span.start)
      }
      regions.push(Json::object(fields))
    }
  }
  {
    "sha256": self.board.sha256,
    "layers": self.layers,
    "outline": outline,
    "regions": regions,
    "omissions": self.issues.length(),
  }
}
