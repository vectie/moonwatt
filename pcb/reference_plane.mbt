///|
/// Intersect a centreline with saved fill contours. Split at every boundary,
/// including collinear endpoints. Midpoint membership then handles overlapping
/// fills, holes and doubled polygon cuts without relying on a sample pitch.
fn projected_gaps(
  a : Point,
  b : Point,
  fills : Array[Region],
) -> Array[(Point, Point)] {
  let cuts = [0.0, 1.0]
  let dx = b.x - a.x
  let dy = b.y - a.y
  let length2 = squared(a, b)
  if length2 < 1.0e-18 {
    return []
  }
  fn at(t : Double) -> Point {
    { x: a.x + t * dx, y: a.y + t * dy, }
  }
  for fill in fills {
    if !overlaps(fill.bounds, box([a, b]), 1.0e-9) {
      continue
    }
    for (p, q) in fill.edges {
      let first = cross(a, b, p)
      let last = cross(a, b, q)
      if first.abs() < 1.0e-12 && last.abs() < 1.0e-12 {
        for pt in [p, q] {
          let t = ((pt.x - a.x) * dx + (pt.y - a.y) * dy) / length2
          if t > 0 && t < 1 {
            cuts.push(t)
          }
        }
      } else if (first <= 0 && last >= 0) || (first >= 0 && last <= 0) {
        let t = cross(p, q, a) / (last - first)
        if t > 0 && t < 1 {
          cuts.push(t)
        }
      }
    }
  }
  cuts.sort()
  let gaps : Array[(Point, Point)] = []
  let mut start = -1.0
  for i in 1..<cuts.length() {
    let lo = cuts[i - 1]
    let hi = cuts[i]
    if hi - lo < 1.0e-12 {
      continue
    }
    let mid = at((lo + hi) / 2)
    if fills.any(r => r.contains(mid)) {
      if start >= 0 {
        gaps.push((at(start), at(lo)))
        start = -1
      }
    } else if start < 0 {
      start = lo
    }
  }
  if start >= 0 {
    gaps.push((at(start), b))
  }
  gaps
}

///|
fn Region::fill_area(r : Region) -> Double {
  let mut twice = 0.0
  for (a, b) in r.edges {
    twice += a.x * b.y - a.y * b.x
  }
  twice.abs() / 2.0
}

///|
/// Review a specific reference plane, not every item on a ground net.
/// Areas are sums of stored fill contours before drilling. Distances are
/// in mm and do not represent impedance or current paths.
fn Copper::plane_review(
  self : Copper,
  reference : String,
  layer : String,
  nets : Array[String],
  geometry : Map[String, Json],
) -> Json raise InvestigationError {
  let fills : Array[Region] = []
  let barrels : Array[(Point, Int32)] = []
  let layers : Array[Json] = []
  let ids : Array[Int32] = []
  for name in self.layers {
    let mut area = 0.0
    let mut count = 0
    for i, r in self.regions {
      if r.layer != name || r.net != Some(reference) {
        continue
      }
      if r.kind == "filled_polygon" {
        area += r.fill_area()
        count += 1
        if name == layer {
          fills.push(r)
          ids.push(i)
          if !geometry.contains(i.to_string()) {
            geometry[i.to_string()] = r.path_contour(reference)
          }
        }
      } else if name == layer &&
        r.barrel != "" &&
        self.objects.by_offset.get(r.span.start) is Some(obj) &&
        obj.anchor() is Some(at) {
        barrels.push((at, r.span.line))
      }
    }
    layers.push({ "layer": name, "fills": count, "area": area })
  }
  guard !fills.is_empty() else {
    raise Invalid("Missing reference fill on " + layer)
  }
  let tracks : Map[String, Json] = Map([])
  let nearby : Map[String, Json] = Map([])
  for i, r in self.regions {
    guard r.net is Some(net) && nets.contains(net) else { continue }
    if r.kind == "segment" &&
      net != reference &&
      self.objects.by_offset.get(r.span.start) is Some(obj) &&
      obj.parent is None {
      let a = node_point(obj.node.required("start"))
      let b = node_point(obj.node.required("end"))
      let width = length_field(obj.node, "width")
      let gaps = projected_gaps(a, b, fills)
      let marks : Array[Json] = []
      let mut missing = 0.0
      for (p, q) in gaps {
        missing += squared(p, q).sqrt()
        marks.push({ "x": p.x, "y": p.y, "u": q.x, "v": q.y })
      }
      tracks[i.to_string()] = {
        "line": r.span.line,
        "layer": r.layer,
        "net": net,
        "width": width,
        "length": squared(a, b).sqrt(),
        "missing": missing,
        "gaps": marks,
        "x": a.x,
        "y": a.y,
        "u": b.x,
        "v": b.y,
      }
    }
    if r.layer == layer &&
      r.barrel != "" &&
      net != reference &&
      self.objects.by_offset.get(r.span.start) is Some(obj) &&
      obj.anchor() is Some(at) {
      let mut best = 1.0e20
      for (point, line) in barrels {
        let distance = squared(at, point)
        if distance < best {
          best = distance
          nearby[r.span.line.to_string()] = {
            "x": point.x,
            "y": point.y,
            "line": line,
            "distance": best.sqrt(),
          }
        }
      }
    }
  }
  {
    "net": reference,
    "layer": layer,
    "layers": layers,
    "fills": ids,
    "barrels": barrels.length(),
    "nearby": @json.to_json(nearby),
    "tracks": @json.to_json(tracks),
  }
}

///|
fn Region::path_contour(region : Region, net : String) -> Json {
  let d = StringBuilder()
  for contour in [region.polygon] + region.holes {
    for i, point in contour {
      let x = (point.x * 1000).round().to_int()
      let y = (point.y * 1000).round().to_int()
      d.write_string("\{if i==0 {"M"} else {" "}}\{x} \{y}")
    }
    d.write_string("Z")
  }
  {
    "net": net,
    "layer": region.layer,
    "line": region.span.line,
    "kind": region.kind,
    "d": d.to_string(),
  }
}
