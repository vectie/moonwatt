///|
/// Sample each distinct outer grid edge at its midpoint. Require actual
/// longitudinal overlap, which a distance-to-endpoint test can miss.
/// Both legs contribute, including branches. Lengths in mm.
struct USamples {
  mut outer : Double
  mut matched : Double
  mut outside : Double
  mut close : Double
}

///|
fn USamples::empty() -> USamples {
  { outer: 0, matched: 0, outside: 0, close: 0, }
}

///|
fn USamples::accumulate(s : USamples, other : USamples) -> Unit {
  s.outer += other.outer
  s.matched += other.matched
  s.outside += other.outside
  s.close += other.close
}

///|
fn u_sample(ts : Array[@t1.Track], root : String) -> USamples {
  let out = USamples::empty()
  let goal = t_goal(root).to_double()
  let names = [root + "_P", root + "_N"]
  let visited = Set([])
  for t in ts {
    if !names.contains(t.net) || (t.layer != "F.Cu" && t.layer != "B.Cu") {
      continue
    }
    let dx = t.u - t.x
    let dy = t.v - t.y
    let cells = u_cells(t)
    let count = cells.length() - 1
    let unit = @opt.length(t) / count.to_double()
    let danger = FixedArray::make(count, false)
    let paired = FixedArray::make(count, false)
    let outside = FixedArray::make(count, false)
    for q in ts {
      let reach = (t.width + q.width + 1) / 2 + (3 * t.width).max(400)
      if q.layer != t.layer ||
        q.net == t.net ||
        q.net == "GND" ||
        t.x.max(t.u) + reach < q.x.min(q.u) ||
        t.x.min(t.u) - reach > q.x.max(q.u) ||
        t.y.max(t.v) + reach < q.y.min(q.v) ||
        t.y.min(t.v) - reach > q.y.max(q.v) {
        continue
      }
      if dx.to_int64() * (q.v - q.y).to_int64() !=
        dy.to_int64() * (q.u - q.x).to_int64() {
        continue
      }
      let distance = ((q.x - t.x).to_double() * dy.to_double() -
        (q.y - t.y).to_double() * dx.to_double()).abs() /
        (unit * count.to_double() * 1000)
      let gap = distance - (t.width + q.width).to_double() / 2
      let mate = names.contains(q.net)
      if mate {
        if gap <= 0 || gap > 400 {
          continue
        }
      } else if gap >= 3 * t.width.to_double() {
        continue
      }
      let bad = mate && (t_z(t.width, gap) - goal).abs() > goal * 0.10
      let (a, b, c, d) = if dx == 0 {
        (t.y, dy, q.y, q.v)
      } else {
        (t.x, dx, q.x, q.u)
      }
      for i in 0..<count {
        let at = a + b / count * (2 * i + 1) / 2
        if at < c.min(d) || at >= c.max(d) {
          continue
        }
        if mate {
          paired[i] = true
          if bad {
            outside[i] = true
          }
        } else {
          danger[i] = true
        }
      }
    }
    for i in 0..<count {
      let a = cells[i]
      let b = cells[i + 1]
      let edge = (a.min(b), a.max(b))
      if visited.contains(edge) {
        continue
      }
      visited.insert(edge)
      out.outer += unit
      if paired[i] {
        out.matched += unit
      }
      if outside[i] {
        out.outside += unit
      }
      if danger[i] {
        out.close += unit
      }
    }
  }
  out
}

///|
fn u_coverage(a : USamples, b : USamples) -> String {
  fn delta(x : Double, y : Double) -> String {
    r_fmt(x) + " → " + r_fmt(y) + " mm"
  }
  "Sampled " +
  delta(a.matched, b.matched) +
  " · no estimate " +
  delta(a.outer - a.matched, b.outer - b.matched) +
  " · ΔZ >10% " +
  delta(a.outside, b.outside) +
  " · 3W " +
  delta(a.close, b.close)
}

///|
fn RAudit::coupling(r : RAudit, prev : Geometry, g : Geometry) -> Unit {
  let before = USamples::empty()
  let after = USamples::empty()
  for root in t_pairs(g.parts) {
    let a = u_sample(prev.traces, root)
    let b = u_sample(g.traces, root)
    before.accumulate(a)
    after.accumulate(b)
    let n = root + "_P"
    let state = if b.matched == 0 {
      "Unknown"
    } else if b.outside > 0 || b.close > 0 {
      "Risk"
    } else {
      "Review"
    }
    r.add("Coupling", root, u_coverage(a, b), state, r.first(n), n)
  }
  r.add(
    "History",
    "Outer grid samples",
    u_coverage(before, after),
    "Review",
    "",
    "",
  )
}
