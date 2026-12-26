///|
/// KiCad's filled polygons in the compact MoonWatt drawing dialect.
/// Buckets index non-horizontal edges by mm. Crossings use half-open Y
/// intervals so shared vertices and doubled cut lines cancel correctly.
priv struct Edge {
  x : Double
  y : Double
  v : Double
  slope : Double
}

///|
fn contours(d : String) -> Map[Int32, Array[Edge]] raise {
  let rows : Map[Int32, Array[Edge]] = Map([])
  guard d.has_prefix("M") && d.has_suffix("Z") else {
    fail("Missing closed fill")
  }
  let values = []
  for s in d[1:d.length() - 1].split(" ") {
    values.push(@string.parse_int(s))
  }
  guard values.length() >= 6 && values.length() % 2 == 0 else {
    fail("Malformed fill")
  }
  for i = 0; i < values.length(); i = i + 2 {
    let j = (i + 2) % values.length()
    let (a, b) = if values[i + 1] < values[j + 1] { (i, j) } else { (j, i) }
    if values[a + 1] == values[b + 1] {
      continue
    }
    let e : Edge = {
      x: values[a].to_double(),
      y: values[a + 1].to_double(),
      v: values[b + 1].to_double(),
      slope: (values[b] - values[a]).to_double() /
      (values[b + 1] - values[a + 1]).to_double(),
    }
    for k in (values[a + 1] / 1000)..<=(values[b + 1] / 1000) {
      rows.get_or_init(k, () => []).push(e)
    }
  }
  rows
}

///|
fn covered(rows : Map[Int32, Array[Edge]], x : Double, y : Double) -> Bool {
  let mut inside = false
  if rows.get(y.to_int() / 1000) is Some(edges) {
    for e in edges {
      if y >= e.y && y < e.v && e.x + (y - e.y) * e.slope > x {
        inside = !inside
      }
    }
  }
  inside
}

///|
/// Index a closed KiCad refill once for physical point queries.
pub struct FillIndex {
  priv edges : Map[Int32, Array[Edge]]
}

///|
pub fn FillIndex::new(d : String) -> FillIndex raise {
  { edges: contours(d), }
}

///|
pub fn FillIndex::contains(self : FillIndex, x : Int32, y : Int32) -> Bool {
  covered(self.edges, x.to_double(), y.to_double())
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Coverage {
  signal_mm : Double
  uncovered_mm : Double
  by_net : Map[String, Double]
}

///|
/// Sample the centreline above the adjacent filled reference, including
/// the signal's own antipads. Only an indicator of plane interruptions.
/// No claim about return current density or impedance.
pub fn coverage(
  ts : Array[@t1.Track],
  front : String,
  back : String,
  pitch_um~ : Int32 = 200,
) -> Coverage raise {
  guard pitch_um > 0 else { fail("Nonpositive reference pitch") }
  let scale = 1000.0 / pitch_um.to_double()
  let upper = contours(front)
  let lower = contours(back)
  let mut signal_mm = 0.0
  let mut uncovered_mm = 0.0
  let by_net : Map[String, Double] = Map([])
  for t in ts {
    if !is_signal(t.net) || t.layer == "via" {
      continue
    }
    let plane = match t.layer {
      "F.Cu" => upper
      "B.Cu" => lower
      _ => fail("Missing reference for " + t.layer)
    }
    let l = length(t)
    let steps = (l * scale).ceil().to_int().max(1)
    signal_mm += l
    let mut gaps = 0
    for i in 0..<steps {
      let f = (i.to_double() + 0.5) / steps.to_double()
      if !covered(
          plane,
          t.x.to_double() + f * (t.u - t.x).to_double(),
          t.y.to_double() + f * (t.v - t.y).to_double(),
        ) {
        gaps += 1
      }
    }
    let missing = l * gaps.to_double() / steps.to_double()
    uncovered_mm += missing
    by_net[t.net] = by_net.get(t.net).unwrap_or(0.0) + missing
  }
  { signal_mm, uncovered_mm, by_net, }
}

///|
/// Intersect a segment with a fixed polygon instead of rounding partial
/// gaps to a sampling pitch. Include endpoint heights so horizontal edges
/// (absent from the ray index) still split vertical and diagonal runs.
/// Duplicate crossings at bucket boundaries and tangencies have zero span.
pub fn FillIndex::uncovered(self : FillIndex, t : @t1.Track) -> Double {
  let x = t.x.to_double()
  let y = t.y.to_double()
  let dx = (t.u - t.x).to_double()
  let dy = (t.v - t.y).to_double()
  let cuts = [0.0, 1.0]
  fn add(k : Double) {
    if k > 0 && k < 1 {
      cuts.push(k)
    }
  }
  for row in (t.y.min(t.v) / 1000)..<=(t.y.max(t.v) / 1000) {
    guard self.edges.get(row) is Some(edges) else { continue }
    for e in edges {
      if dy != 0 {
        add((e.y - y) / dy)
        add((e.v - y) / dy)
      }
      let rate = dx - dy * e.slope
      if rate != 0 {
        let k = (e.x - x + (y - e.y) * e.slope) / rate
        let h = y + dy * k
        if h >= e.y && h <= e.v {
          add(k)
        }
      }
    }
  }
  cuts.sort()
  let mut missing = 0.0
  for i in 1..<cuts.length() {
    let mid = (cuts[i - 1] + cuts[i]) / 2
    if cuts[i] > cuts[i - 1] && !covered(self.edges, x + dx * mid, y + dy * mid) {
      missing += cuts[i] - cuts[i - 1]
    }
  }
  length(t) * missing
}
