///|
/// Choose a physical review focus using the source type. Report text is
/// localized and the hole may be either item in a clearance pair.
fn review_feature(rule : String, obj : Json) -> String? {
  match (rule, string_field(obj, "kind")) {
    ("hole_clearance", "pad") if string_field(obj, "pad_type") == "np_thru_hole" =>
      Some("Non-plated hole")
    ("starved_thermal", "zone") => Some("Copper zone")
    ("solder_mask_bridge", "fp_poly") if obj
      is { "layers": ["B.Mask" | "F.Mask"], .. } => Some("Mask polygon")
    _ => None
  }
}

///|
fn review_features(
  rows : Array[Json],
  objects : Map[String, Json],
) -> Json raise InvestigationError {
  let members : Map[(String, String), Array[Int32]] = Map([])
  let titles : Map[String, String] = Map([])
  let remaining : Array[Int32] = []
  for i, row in rows {
    if string_field(row, "severity") != "error" {
      continue
    }
    let rule = string_field(row, "type")
    let focuses : Map[String, Bool] = Map([])
    for item in array_property(row, "items") {
      let id = string_field(item, "uuid")
      if objects.get(id) is Some(obj) &&
        review_feature(rule, obj) is Some(title) {
        focuses[id] = true
        titles[id] = title
      }
    }
    if focuses.keys().collect() is [id] {
      members.get_or_init((rule, id), () => []).push(i)
    } else {
      remaining.push(i)
    }
  }
  let groups : Array[Json] = []
  for key, indices in members {
    let obj = objects[key.1]
    groups.push({
      "rule": key.0,
      "uuid": key.1,
      "title": titles[key.1],
      "object": obj,
      "indices": indices,
    })
  }
  { "groups": groups, "individual": remaining }
}

///|
/// Project the actual filled footprint polygon in board coordinates. Keep
/// these overlays outside the copper graph and explicitly flag other shapes.
fn SourceObject::mask_outline(
  self : SourceObject,
) -> Array[Point] raise InvestigationError {
  let n = self.node
  guard n.tag() == "fp_poly" &&
    ["B.Mask", "F.Mask"].contains(n.value("layer")) &&
    n.value("fill") == "yes" &&
    self.parent is Some(fp) &&
    fp.tag() == "footprint" else {
    return []
  }
  let at = fp.required("at")
  let center = node_point(at)
  let rotation = angle(at)
  let points = points_of(n)
  if points.length() < 3 {
    return []
  }
  points.map(p => rotate_point(p, center, rotation))
}
