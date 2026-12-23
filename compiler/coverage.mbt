///|
/// Length of the union of routed centrelines, without editing the copper
/// or changing the historical search cost in Metrics. Unit is mm.
pub(all) struct RouteCoverage {
  unique_mm : Double
  overlap_mm : Double
  duplicate_records : Int32
  by_net : Map[String, Double]
}

///|
fn line_divisor(a : Int32, b : Int32) -> Int32 {
  if b == 0 {
    a
  } else {
    line_divisor(b, a % b)
  }
}

///|
/// Group by net, layer and exact line equation. Project onto the dominant
/// axis so even oblique traces have integral endpoints. Changes in width
/// do not create extra centreline length, but prevent exact duplicate hits.
pub fn route_coverage(traces : Array[@t1.Track]) -> RouteCoverage {
  let lines : Map[
    (String, String, Int32, Int32, Int64),
    Array[(Int32, Int32, Int32)],
  ] = Map([])
  for t in traces {
    if t.layer == "via" || (t.x == t.u && t.y == t.v) {
      continue
    }
    let dx = t.u - t.x
    let dy = t.v - t.y
    let magnitude = line_divisor(dx.abs(), dy.abs())
    let scale = if dx < 0 || (dx == 0 && dy < 0) {
      -magnitude
    } else {
      magnitude
    }
    let a = dx / scale
    let b = dy / scale
    let c = a.to_int64() * t.y.to_int64() - b.to_int64() * t.x.to_int64()
    let (u, v) = if a.abs() >= b.abs() { (t.x, t.u) } else { (t.y, t.v) }
    lines
    .get_or_init((t.net, t.layer, a, b, c), () => [])
    .push((u.min(v), u.max(v), t.width))
  }
  let by_net = Map([])
  let mut unique_mm = 0.0
  let mut overlap_mm = 0.0
  let mut duplicate_records = 0
  for key, ranges in lines {
    let (net, _, a, b, _) = key
    let x = a.to_double()
    let y = b.to_double()
    let mm = (x * x + y * y).sqrt() / a.abs().max(b.abs()).to_double() / 1000.0
    ranges.sort()
    let mut end = ranges[0].0
    let mut distinct = 0
    let mut repeated = 0
    for i, r in ranges {
      let (lo, hi, _) = r
      if i > 0 && r == ranges[i - 1] {
        duplicate_records += 1
      }
      let overlap = (end.min(hi) - lo).max(0)
      repeated += overlap
      distinct += hi - lo - overlap
      end = end.max(hi)
    }
    let increment = distinct.to_double() * mm
    unique_mm += increment
    overlap_mm += repeated.to_double() * mm
    by_net[net] = by_net.get(net).unwrap_or(0.0) + increment
  }
  { unique_mm, overlap_mm, duplicate_records, by_net, }
}
