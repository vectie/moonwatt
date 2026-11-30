///|
priv struct Point {
  x : Double
  y : Double
}

///|
priv struct Box {
  left : Double
  top : Double
  right : Double
  bottom : Double
}

///|
priv struct Region {
  owner : String
  kind : String
  layer : String
  net : String?
  reference : String
  pin : String
  polygon : Array[Point]
  holes : Array[Array[Point]]
  bounds : Box
  span : Span
  barrel : String
  error : Double
  edges : Array[(Point, Point)]
  outer_rows : Map[Int32, Array[(Point, Point)]]
  edge_cells : Map[(Int32, Int32), Array[Int32]]
}

///|
fn box(points : Array[Point]) -> Box {
  let mut left = 1.0e15
  let mut top = 1.0e15
  let mut right = -1.0e15
  let mut bottom = -1.0e15
  for p in points {
    left = left.min(p.x)
    right = right.max(p.x)
    top = top.min(p.y)
    bottom = bottom.max(p.y)
  }
  { left, top, right, bottom, }
}

///|
fn overlaps(a : Box, b : Box, margin : Double) -> Bool {
  a.left <= b.right + margin &&
  b.left <= a.right + margin &&
  a.top <= b.bottom + margin &&
  b.top <= a.bottom + margin
}

///|
fn cross(a : Point, b : Point, c : Point) -> Double {
  (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
}

///|
fn squared(a : Point, b : Point) -> Double {
  (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)
}

///|
fn on_segment(p : Point, a : Point, b : Point) -> Bool {
  if p.x < a.x.min(b.x) - 1.0e-9 ||
    p.x > a.x.max(b.x) + 1.0e-9 ||
    p.y < a.y.min(b.y) - 1.0e-9 ||
    p.y > a.y.max(b.y) + 1.0e-9 {
    return false
  }
  cross(a, b, p).abs() <= 1.0e-9 * (1.0 + (b.x - a.x).abs() + (b.y - a.y).abs())
}

///|
fn inside(p : Point, poly : Array[Point]) -> Bool {
  let mut result = false
  for i in 0..<poly.length() {
    let a = poly[i]
    let b = poly[(i + 1) % poly.length()]
    if on_segment(p, a, b) {
      // KiCad links filled-polygon holes by doubled, reversed bridges. Those
      // zero-area links are serialization cuts, never conductive traces.
      let mut bridge = false
      for j in 0..<poly.length() {
        let c = poly[j]
        let d = poly[(j + 1) % poly.length()]
        if squared(a, d) < 1.0e-18 && squared(b, c) < 1.0e-18 && j != i {
          bridge = true
          break
        }
      }
      if !bridge {
        return true
      }
    }
    if (a.y > p.y) != (b.y > p.y) &&
      p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x {
      result = !result
    }
  }
  result
}

///|
fn Region::contains(self : Region, p : Point) -> Bool {
  if p.x < self.bounds.left - 1.0e-9 ||
    p.x > self.bounds.right + 1.0e-9 ||
    p.y < self.bounds.top - 1.0e-9 ||
    p.y > self.bounds.bottom + 1.0e-9 {
    return false
  }
  let mut contained = false
  for (a, b) in self.outer_rows.get((p.y / 2.0).floor().to_int()).unwrap_or([]) {
    if on_segment(p, a, b) {
      contained = true
      break
    }
    if (a.y > p.y) != (b.y > p.y) &&
      p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x {
      contained = !contained
    }
  }
  contained && !self.holes.any(h => inside(p, h))
}

///|
fn contour_edges(poly : Array[Point]) -> Array[(Point, Point)] {
  let directed : Map[(Double, Double, Double, Double), Bool] = Map([])
  for i in 0..<poly.length() {
    let a = poly[i]
    let b = poly[(i + 1) % poly.length()]
    directed[(a.x, a.y, b.x, b.y)] = true
  }
  let result = []
  for i in 0..<poly.length() {
    let a = poly[i]
    let b = poly[(i + 1) % poly.length()]
    if !directed.contains((b.x, b.y, a.x, a.y)) && squared(a, b) > 1.0e-24 {
      result.push((a, b))
    }
  }
  result
}

///|
fn prepare_edges(
  polygon : Array[Point],
  holes : Array[Array[Point]],
) -> (
  Array[(Point, Point)],
  Map[Int32, Array[(Point, Point)]],
  Map[(Int32, Int32), Array[Int32]],
) {
  let edges = contour_edges(polygon)
  let rows : Map[Int32, Array[(Point, Point)]] = Map([])
  for (a, b) in edges {
    for
      y in (a.y.min(b.y) / 2.0).floor().to_int()..<=(a.y.max(b.y) / 2.0)
      .floor()
      .to_int() {
      if !rows.contains(y) {
        rows[y] = []
      }
      rows[y].push((a, b))
    }
  }
  for h in holes {
    edges.append(contour_edges(h))
  }
  let cells : Map[(Int32, Int32), Array[Int32]] = Map([])
  if edges.length() > 128 {
    for i in 0..<edges.length() {
      let (a, b) = edges[i]
      for
        x in (a.x.min(b.x) / 2.0).floor().to_int()..<=(a.x.max(b.x) / 2.0)
        .floor()
        .to_int() {
        for
          y in (a.y.min(b.y) / 2.0).floor().to_int()..<=(a.y.max(b.y) / 2.0)
          .floor()
          .to_int() {
          if !cells.contains((x, y)) {
            cells[(x, y)] = []
          }
          cells[(x, y)].push(i)
        }
      }
    }
  }
  (edges, rows, cells)
}

///|
fn Region::near_edges(
  self : Region,
  a : Point,
  b : Point,
  margin : Double,
) -> Array[Int32] {
  if self.edge_cells.is_empty() {
    return Array::makei(self.edges.length(), i => i)
  }
  let found : Map[Int32, Bool] = Map([])
  for
    x in ((a.x.min(b.x) - margin) / 2.0).floor().to_int()..<=((
      a.x.max(b.x) + margin
    ) /
    2.0)
    .floor()
    .to_int() {
    for
      y in ((a.y.min(b.y) - margin) / 2.0).floor().to_int()..<=((
        a.y.max(b.y) + margin
      ) /
      2.0)
      .floor()
      .to_int() {
      for i in self.edge_cells.get((x, y)).unwrap_or([]) {
        found[i] = true
      }
    }
  }
  found.keys().collect()
}

///|
fn intersection(a : Point, b : Point, c : Point, d : Point) -> Point? {
  if !edge_boxes(a, b, c, d, 1.0e-9) {
    return None
  }
  let denominator = (b.x - a.x) * (d.y - c.y) - (b.y - a.y) * (d.x - c.x)
  if denominator.abs() < 1.0e-16 {
    for p in [a, b, c, d] {
      if on_segment(p, a, b) && on_segment(p, c, d) {
        return Some(p)
      }
    }
    return None
  }
  let t = ((c.x - a.x) * (d.y - c.y) - (c.y - a.y) * (d.x - c.x)) / denominator
  let u = ((c.x - a.x) * (b.y - a.y) - (c.y - a.y) * (b.x - a.x)) / denominator
  if t >= -1.0e-10 && t <= 1.0 + 1.0e-10 && u >= -1.0e-10 && u <= 1.0 + 1.0e-10 {
    Some({ x: a.x + t * (b.x - a.x), y: a.y + t * (b.y - a.y), })
  } else {
    None
  }
}

///|
fn edge_boxes(
  a : Point,
  b : Point,
  c : Point,
  d : Point,
  margin : Double,
) -> Bool {
  a.x.min(b.x) <= c.x.max(d.x) + margin &&
  c.x.min(d.x) <= a.x.max(b.x) + margin &&
  a.y.min(b.y) <= c.y.max(d.y) + margin &&
  c.y.min(d.y) <= a.y.max(b.y) + margin
}

///|
priv struct Work {
  mut operations : Int32
}

///|
fn Work::tick(self : Work) -> Unit raise InvestigationError {
  self.operations += 1
  if self.operations > 20000000 {
    raise Invalid(
      "Continuity query exceeds 20 million geometry comparisons; narrow the net or simplify source",
    )
  }
}

///|
fn contact(
  a : Region,
  b : Region,
  work : Work,
) -> Point? raise InvestigationError {
  if !overlaps(a.bounds, b.bounds, 0.0) {
    return None
  }
  for p in [a.polygon[0], b.polygon[0]] {
    if a.contains(p) && b.contains(p) {
      return Some(p)
    }
  }
  let (small, large) = if a.edges.length() <= b.edges.length() {
    (a, b)
  } else {
    (b, a)
  }
  for (p, q) in small.edges {
    for j in large.near_edges(p, q, 1.0e-9) {
      let (u, v) = large.edges[j]
      if !edge_boxes(p, q, u, v, 1.0e-9) {
        continue
      }
      work.tick()
      if intersection(p, q, u, v) is Some(w) && a.contains(w) && b.contains(w) {
        return Some(w)
      }
    }
  }
  None
}

///|
fn rotate_point(p : Point, center : Point, degrees : Double) -> Point {
  let radians = degrees * @math.PI / 180.0
  {
    x: center.x + p.x * @math.cos(radians) + p.y * @math.sin(radians),
    y: center.y + p.y * @math.cos(radians) - p.x * @math.sin(radians),
  }
}

///|
fn node_point(n : Node) -> Point raise InvestigationError {
  let (x, y) = point(n)
  { x: mm(x), y: mm(y), }
}

///|
fn length_field(n : Node, tag : String) -> Double raise InvestigationError {
  mm(millimetres_to_nm(n.value(tag)))
}

///|
fn circle(
  center : Point,
  radius : Double,
  outer~ : Bool = false,
) -> Array[Point] {
  let radius = radius.max(0.0000005)
  let count = (@math.PI / @math.acos((1.0 - 0.0005 / radius).max(-1.0)))
    .ceil()
    .to_int()
    .clamp(min=16, max=2048)
  let r = if outer {
    radius / @math.cos(@math.PI / count.to_double())
  } else {
    radius
  }
  Array::makei(count, i => {
    let a = 2.0 * @math.PI * i.to_double() / count.to_double()
    { x: center.x + r * @math.cos(a), y: center.y + r * @math.sin(a), }
  })
}

///|
fn capsule(a : Point, b : Point, radius : Double) -> Array[Point] {
  if squared(a, b) < 1.0e-20 {
    return circle(a, radius)
  }
  let angle = @math.atan2(b.y - a.y, b.x - a.x)
  let count = circle(a, radius).length() / 2
  let result = []
  for
    (center, base) in [(b, angle - @math.PI / 2.0), (a, angle + @math.PI / 2.0)] {
    for i in 0..<=count {
      let t = base + @math.PI * i.to_double() / count.to_double()
      result.push({
        x: center.x + radius * @math.cos(t),
        y: center.y + radius * @math.sin(t),
      })
    }
  }
  result
}

///|
fn rectangle(w : Double, h : Double) -> Array[Point] {
  [
    { x: -w / 2.0, y: -h / 2.0, },
    { x: w / 2.0, y: -h / 2.0, },
    { x: w / 2.0, y: h / 2.0, },
    { x: -w / 2.0, y: h / 2.0, },
  ]
}

///|
fn round_rectangle(
  w : Double,
  h : Double,
  r : Double,
  chamfers~ : Array[String] = [],
  chamfer~ : Double = 0.0,
) -> Array[Point] {
  let r = r.min(w / 2.0).min(h / 2.0)
  let count = circle({ x: 0.0, y: 0.0, }, r).length() / 4
  let result = []
  for
    (cx, cy, start) in [
      (w / 2.0 - r, h / 2.0 - r, 0.0),
      (-w / 2.0 + r, h / 2.0 - r, 90.0),
      (-w / 2.0 + r, -h / 2.0 + r, 180.0),
      (w / 2.0 - r, -h / 2.0 + r, 270.0),
    ] {
    let corner = if start == 0.0 {
      "bottom_right"
    } else if start == 90.0 {
      "bottom_left"
    } else if start == 180.0 {
      "top_left"
    } else {
      "top_right"
    }
    if chamfers.contains(corner) {
      let angle = start * @math.PI / 180.0
      let sx = if cx >= 0.0 { 1.0 } else { -1.0 }
      let sy = if cy >= 0.0 { 1.0 } else { -1.0 }
      let corner = Point::{ x: sx * w / 2.0, y: sy * h / 2.0, }
      result.push({
        x: corner.x + chamfer * @math.sin(angle),
        y: corner.y - chamfer * @math.cos(angle),
      })
      result.push({
        x: corner.x - chamfer * @math.cos(angle),
        y: corner.y - chamfer * @math.sin(angle),
      })
      continue
    }
    for i in 0..<=count {
      let a = (start + 90.0 * i.to_double() / count.to_double()) *
        @math.PI /
        180.0
      result.push({ x: cx + r * @math.cos(a), y: cy + r * @math.sin(a), })
    }
  }
  result
}
