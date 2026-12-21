///|
/// Split the raster at actual branches, terminals and barrels. Preserve
/// these anchors while moving the interior of a chain. A common edge is
/// stored once even when two original routes shared it.
struct USpan {
  path : Array[Int32]
  length : Double
}

///|
/// Independently routed taps can retrace a shared trunk, sometimes in
/// reverse. Emit such nets once per undirected edge. Split at real taps
/// so the CAD editor also sees a junction at the end of each branch.
fn UField::unique_edges(
  u : UField,
  ts : Array[@t1.Track],
  name : String,
) -> Array[@t1.Track] {
  let spans = u.chains(ts, name)
  let mut emitted = 0
  let mut routed = 0
  for s in spans {
    emitted += s.path.length() - 1
  }
  for t in ts {
    if t.layer != "via" {
      routed += u_cells(t).length() - 1
    }
  }
  if emitted == routed {
    return ts
  }
  let out = ts.filter(t => t.layer == "via")
  for s in spans {
    u_emit(s.path, name, out)
  }
  out
}

///|
fn UField::chains(
  u : UField,
  ts : Array[@t1.Track],
  name : String,
) -> Array[USpan] {
  let adj : Map[Int32, Array[Int32]] = Map([])
  let stops : Set[Int32] = Set([])
  for b in u.pins[name].tree {
    for p in [b.pin, b.to.unwrap()] {
      stops.insert(p.cell)
      if p.hole {
        for z in 0..<4 {
          stops.insert(p.cell % RC + z * RC)
        }
      }
    }
  }
  for t in ts {
    if t.layer == "via" {
      for z in 0..<4 {
        stops.insert(r_cell(t.x, t.y, z))
      }
    } else {
      let cells = u_cells(t)
      for i in 1..<cells.length() {
        let a = cells[i - 1]
        let b = cells[i]
        let left = adj.get_or_init(a, () => [])
        if !left.contains(b) {
          left.push(b)
          adj.get_or_init(b, () => []).push(a)
        }
      }
    }
  }
  for a, nb in adj {
    if nb.length() != 2 {
      stops.insert(a)
    }
  }
  let spans = []
  let seen : Set[(Int32, Int32)] = Set([])
  for a, nb in adj {
    if !stops.contains(a) {
      continue
    }
    for b in nb {
      if seen.contains((a, b)) {
        continue
      }
      let path = [a, b]
      let mut prev = a
      let mut cur = b
      while !stops.contains(cur) {
        let pair = adj[cur]
        let next = if pair[0] == prev { pair[1] } else { pair[0] }
        path.push(next)
        prev = cur
        cur = next
      }
      seen.insert((cur, prev))
      spans.push(USpan::{ path, length: s_span(path), })
    }
  }
  spans
}

///|
fn u_emit(path : Array[Int32], name : String, out : Array[@t1.Track]) -> Unit {
  let mut first = path[0]
  for i in 1..<path.length() {
    let k = path[i]
    if i + 1 == path.length() || k - path[i - 1] != path[i + 1] - k {
      let (x, y) = r_xy(first)
      let (u, v) = r_xy(k)
      out.push({ net: name, layer: r_layer(k / RC), x, y, u, v, width: 120, })
      first = k
    }
  }
}

///|
struct UNode {
  prev : Int32
  cost : Int32
  length : Int32
}

///|
fn u_oct(a : Int32, b : Int32) -> Int32 {
  let x = (a % RX - b % RX).abs()
  let y = (a / RX - b / RX).abs()
  80 * x.max(y) + 33 * x.min(y)
}

///|
/// Bounded wavefronts from the opposite ends of a chain. The admissible
/// ellipse is determined by the requested total channel length.
fn UField::wave(
  u : UField,
  start : Int32,
  goal : Int32,
  id : Int32,
  limit : Int32,
  skirt : Int32,
) -> Map[Int32, UNode] {
  let s = u.engine
  let g = s.g
  let q = s.q
  let seen : Map[Int32, UNode] = Map([])
  let steps = [1, -1, RX, -RX, RX + 1, RX - 1, 1 - RX, -1 - RX]
  q.reset()
  q.push(start, 0)
  seen[start] = { prev: -1, cost: 0, length: 0, }
  g.run += 1
  let run = g.run
  while true {
    let k = q.take()
    if k < 0 || seen.length() > 42000 {
      break
    }
    if g.epoch[k] == run {
      continue
    }
    g.epoch[k] = run
    let node = seen[k]
    for i, d in steps {
      let j = k + d
      if g.epoch[j] == run ||
        s.use_count[j] != 0 ||
        !s_usable(j) ||
        (g.mask[j] != 0 && g.mask[j] != id) {
        continue
      }
      let len = if i < 4 { 80 } else { 113 }
      let distance = node.length + len
      if distance + u_oct(j, goal) > limit {
        continue
      }
      let turn = node.prev >= 0 && k - node.prev != d
      let cost = node.cost +
        len +
        (if turn { 95 } else { 0 }) +
        (if s.history[j] > 0 { skirt } else { 0 }) +
        (if g.mates[j] == id { 0 } else { skirt / 2 })
      if seen.get(j) is Some(n) && n.cost <= cost {
        continue
      }
      seen[j] = { prev: k, cost, length: distance, }
      q.push(j, cost)
    }
  }
  seen
}

///|
fn u_smooth(path : Array[Int32]) -> Bool {
  for i in 2..<path.length() {
    let a = path[i - 2]
    let b = path[i - 1]
    let c = path[i]
    if (b % RX - a % RX) * (c % RX - b % RX) +
      (b / RX - a / RX) * (c / RX - b / RX) <=
      0 {
      return false
    }
    for j in (i - 10).max(0)..<(i - 3).max(0) {
      if u_oct(c, path[j]) < 246 {
        return false
      }
    }
  }
  true
}

///|
/// Connect both trees with a straight bridge. A single meeting cell would
/// often introduce a hairpin. Test the two turns and measure the final walk.
fn UField::bridge(
  u : UField,
  span : USpan,
  id : Int32,
  target : Double,
  skirt : Int32,
) -> Array[Int32] {
  let a = span.path[0]
  let b = span.path.last().unwrap()
  let limit = (target * 1000).to_int() + 180
  if limit < u_oct(a, b) || a == b {
    return []
  }
  let left = u.wave(a, b, id, limit, skirt)
  let right = u.wave(b, a, id, limit, skirt)
  let mut best : Array[Int32] = []
  let mut cost = 99999999.0
  let mut error = (target - span.length).abs()
  for k, x in left {
    if x.prev < 0 {
      continue
    }
    for dir, d in [1, -1, RX, -RX, RX + 1, RX - 1, 1 - RX, -1 - RX] {
      let len = if dir < 4 { 80 } else { 113 }
      let mut penalty = 0
      for n in 1..<=22 {
        let j = k + d * n
        let g = u.engine.g
        if u.engine.use_count[j] > 0 ||
          (g.mask[j] != 0 && g.mask[j] != id) ||
          !s_usable(j) {
          break
        }
        if u.engine.history[j] > 0 {
          penalty += skirt
        }
        guard right.get(j) is Some(y) && y.prev >= 0 else { continue }
        let diff = (x.length + y.length + n * len).to_double() - target * 1000
        if diff.abs() > error * 1000 + 50 {
          continue
        }
        let approx = (x.cost + y.cost + n * len + penalty).to_double() +
          diff.abs() * 35
        if approx > cost + 1800 {
          continue
        }
        let path = []
        let mut p = k
        while p >= 0 {
          path.push(p)
          p = left[p].prev
        }
        path.rev_in_place()
        for i in 1..<n {
          path.push(k + i * d)
        }
        p = j
        while p >= 0 {
          path.push(p)
          p = right[p].prev
        }
        if !u_smooth(path) {
          continue
        }
        let actual = (s_span(path) - target).abs()
        if actual > error {
          continue
        }
        let price = (x.cost + y.cost + n * len + penalty).to_double() +
          actual * 35000
        if price < cost && actual < (target - span.length).abs() - 0.005 {
          best = path
          cost = price
          error = actual.max(0.035)
        }
      }
    }
  }
  best
}

///|
/// Preserve exits, side taps and every return site while tuning one net.
/// Re-measure both Type-C orientations before accepting any replacement.
fn UField::refine(
  u : UField,
  bank : Map[String, Array[@t1.Track]],
  name : String,
  da : Double,
  db : Double,
  skirt : Int32,
) -> (Double, Double) {
  let original = bank[name]
  let id = u.pins[name].id
  let sign = if name.has_suffix("_P") { 1.0 } else { -1.0 }
  let spans = u.chains(original, name)
  let holes = original.filter(t => t.layer == "via")
  let (a, b) = u.dist(original, name).unwrap()
  let mut best = original
  let mut first = da
  let mut second = db
  u.stamp(original, -1)
  let mate = bank[name[:name.length() - 1].to_owned() +
    (if sign > 0 { "N" } else { "P" })]
  u.stamp(mate, 1, mate=id)
  for i, span in spans {
    if span.path.length() < 6 {
      continue
    }
    let rest = holes.copy()
    for j, p in spans {
      if i != j {
        u_emit(p.path, name, rest)
      }
    }
    let ends = u.ends[name]
    fn cut(endpoint : (RPin, RPin)) -> Bool {
      try {
        ignore(t_measure(rest, name, endpoint.0, endpoint.1))
        false
      } catch {
        _ => true
      }
    }
    let affects_a = cut(ends[0])
    let affects_b = if ends.length() == 1 { affects_a } else { cut(ends[1]) }
    if !affects_a && !affects_b {
      continue
    }
    let error = if affects_a && affects_b {
      (da + db) / 2
    } else if affects_a {
      da
    } else {
      db
    }
    if error.abs() < 0.04 {
      continue
    }
    let target = span.length - sign * error
    let start = span.path[0]
    let end = span.path.last().unwrap()
    if target * 1000 < u_oct(start, end).to_double() - 120 {
      continue
    }
    // Reserve the rest of this leg except for the two junctions.
    let offsets = u.disk(230)
    let blocked = []
    for t in rest {
      if t.layer != "via" && t_layer(t.layer) != start / RC {
        continue
      }
      for k in u_cells(t) {
        let pos = k % RC + start / RC * RC
        for off in (if t.layer == "via" { u.disk(330) } else { offsets }) {
          let j = pos + off
          if u_oct(j, start) < 350 || u_oct(j, end) < 350 {
            continue
          }
          blocked.push(j)
          u.engine.use_count[j] += 1
        }
      }
    }
    let path = u.bridge(span, id, target, skirt)
    for j in blocked {
      u.engine.use_count[j] -= 1
    }
    if path.is_empty() {
      continue
    }
    u_emit(path, name, rest)
    guard u.dist(rest, name) is Some((x, y)) else { continue }
    let d1 = da + (x - a) * sign
    let d2 = db + (y - b) * sign
    if d1.abs() <= da.abs().max(0.12) &&
      d2.abs() <= db.abs().max(0.12) &&
      d1.abs() + d2.abs() < first.abs() + second.abs() - 0.005 {
      best = rest
      first = d1
      second = d2
      if first.abs().max(second.abs()) < 0.05 {
        break
      }
    }
  }
  u.stamp(mate, -1, mate=id)
  bank[name] = best
  u.stamp(best, 1)
  (first, second)
}
