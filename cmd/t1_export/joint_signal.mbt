///|
#derive(ToJson, FromJson, Eq)
struct EPath {
  mm : Double
  vias : Int32
  ps : Double
}

///|
#derive(ToJson, FromJson, Eq)
struct EPair {
  name : String
  legs : Array[EPath]
}

///|
/// Follow the same endpoint graph used by the readback. Count one
/// transition per barrel, including partial spans. No package delay.
fn e_leg(g : Geometry, nets : Array[String], side : String) -> EPath raise {
  let mut mm = 0.0
  let mut outside = 0.0
  let mut vias = 0
  for net in nets {
    let (a, b) = t_terminals(g, net, side)
    let path = []
    mm += t_measure(g.traces, net, a, b, witness=path).length
    for i in 1..<path.length() {
      let u = path[i - 1]
      let v = path[i]
      if u / RC != v / RC {
        if i == 1 || path[i - 2] % RC != v % RC {
          vias += 1
        }
      } else if u / RC <= 1 {
        let (x, y) = r_xy(u)
        let (xx, yy) = r_xy(v)
        outside += if x == xx || y == yy { 0.08 } else { 0.113137 }
      }
    }
  }
  {
    mm,
    vias,
    ps: (outside * 3.15.sqrt() + (mm - outside) * 4.1.sqrt()) / 0.299792458,
  }
}

///|
fn e_nets(
  key : String,
  direct : Set[String],
) -> (Array[String], Array[String], String) {
  let words = key.split(" · ").collect()
  fn leg(suffix : String) {
    words[0]
    .split(" + ")
    .map(n => n.to_owned() + suffix)
    .filter(n => !direct.contains(n))
    .collect()
  }
  (
    leg("_P"),
    leg("_N"),
    if words.length() > 1 {
      words[1].to_owned()
    } else {
      ""
    },
  )
}

///|
fn e_pair(g : Geometry, name : String, direct : Set[String]) -> EPair raise {
  let (p, n, side) = e_nets(name, direct)
  { name, legs: [e_leg(g, p, side), e_leg(g, n, side)], }
}

///|
fn EPair::gap(p : EPair) -> Int32 {
  (p.legs[0].vias - p.legs[1].vias).abs()
}

///|
fn EPair::delay(p : EPair) -> Double {
  (p.legs[0].ps - p.legs[1].ps).abs()
}

///|
fn EPair::skew(p : EPair) -> Double {
  (p.legs[0].mm - p.legs[1].mm).abs()
}

///|
/// Extract an unbranched excursion bounded by two transitions. Do not
/// rip up pad landings, branches or the shared Type-C A/B trunks.
fn e_excursions(
  g : Geometry,
  net : String,
) -> Array[(Array[@t1.Track], String, String)] {
  let ts = g.traces.filter(t => t.net == net)
  let holes = ts.filter(t => t.layer == "via")
  let pads = Map([])
  for p in g.parts {
    for a in p.pads {
      if a.net == net {
        pads[r_cell(a.x, a.y, 0)] = if a.drill > 0 {
          "*"
        } else if @opt.rear(p) {
          "B.Cu"
        } else {
          "F.Cu"
        }
      }
    }
  }
  fn at(x : Int32, y : Int32) {
    ts.filter(t => {
      t.layer != "via" && ((t.x, t.y) == (x, y) || (t.u, t.v) == (x, y))
    })
  }
  let out = []
  for h in holes {
    let ends = at(h.x, h.y)
    if ends.length() != 2 {
      continue
    }
    for j, t in ends {
      let cut = [h]
      let mut line = t
      let mut here = (h.x, h.y)
      for _ in 0..<ts.length() {
        cut.push(line)
        here = if (line.x, line.y) == here {
          (line.u, line.v)
        } else {
          (line.x, line.y)
        }
        let (x, y) = here
        if pads.get(r_cell(x, y, 0)) is Some(l) {
          out.push((cut + [e_track(net, x, y, x, y, 0)], ends[1 - j].layer, l))
          break
        }
        let adj = at(x, y)
        if adj.length() != 2 {
          break
        }
        let next = if adj[0] == line { adj[1] } else { adj[0] }
        if next.layer != line.layer {
          guard holes.iter().find_first(v => v.x == x && v.y == y) is Some(v) else {
            break
          }
          cut.push(v)
          if x > h.x || (x == h.x && y > h.y) {
            out.push((cut.copy(), ends[1 - j].layer, next.layer))
          }
        }
        if cut.contains(next) {
          break
        }
        line = next
      }
    }
  }
  out
}

///|
fn e_balance(
  g : Geometry,
  key : String,
  direct : Set[String],
  grid : RGrid,
) -> Geometry raise {
  let (p, n, side) = e_nets(key, direct)
  if side != "" {
    return g
  }
  let prior = e_pair(g, key, direct)
  if prior.gap() == 0 {
    return g
  }
  let heavy = if prior.legs[0].vias > prior.legs[1].vias { p } else { n }
  let mut best = g
  let mut score = prior.gap().to_double() * 24.0 + prior.delay()
  for net in heavy {
    for (cut, a, b) in e_excursions(g, net) {
      let first = cut[0]
      let last = cut.last().unwrap()
      for layer in ["F.Cu", "B.Cu", "In2.Cu", "In3.Cu"] {
        if last.width == 0 && b != "*" && b != layer {
          continue
        }
        let removed = cut.filter(t => {
          t.width > 0 && (t != first || layer == a) && (t != last || layer == b)
        })
        let count = removed.filter(t => t.layer == "via").length()
        if count == 0 || count > prior.gap() {
          continue
        }
        let ts = g.traces.filter(t => !removed.contains(t))
        let h = { ..g, traces: ts, }
        let start = grid.r.traces.length()
        let ca : RPin = {
          address: net,
          cell: r_cell(first.x, first.y, t_layer(layer)),
          hole: false,
        }
        let cb : RPin = { ..ca, cell: r_cell(last.x, last.y, t_layer(layer)), }
        if !grid.connect(net, ca, Some(cb), 0, 0, true, reserve=false) {
          continue
        }
        let lines = grid.r.traces[start:].to_owned()
        while grid.r.traces.length() > start {
          ignore(grid.r.traces.pop())
        }
        if lines.any(t => t.layer == "via" || !e_clear(h, t)) {
          continue
        }
        ts.append(lines)
        let mid = e_pair(h, key, direct)
        if mid.gap() >= prior.gap() || mid.skew() > 6.0 {
          continue
        }
        if mid.skew() > 0.18 {
          let candidates = if mid.legs[0].mm < mid.legs[1].mm { p } else { n }
          let r = k_router(h)
          let mut left = mid.skew()
          for name in candidates {
            left -= t_compensate(r, name, left)
            if left > 0.18 {
              left -= t_fine(r, name, left)
            }
          }
        }
        let end = e_pair(h, key, direct)

        if end.skew() > 0.25 || end.delay() > prior.delay() + 1.0 {
          continue
        }
        let cost = end.gap().to_double() * 24.0 +
          end.delay() +
          end.skew() +
          0.02 * (h.traces.length() - g.traces.length()).to_double()
        if cost < score {
          score = cost
          best = h
        }
      }
    }
  }
  best
}

///|
/// Trim the faster leg only if the resulting measured skew stays inside
/// the endpoint limit. Wide caps keep the two bends apart. Never add holes.
fn e_delay(g : Geometry, key : String, direct : Set[String]) -> Geometry raise {
  let (p, n, side) = e_nets(key, direct)
  let pair = e_pair(g, key, direct)
  if side != "" || pair.delay() < 0.5 {
    return g
  }
  let i = if pair.legs[0].ps < pair.legs[1].ps { 0 } else { 1 }
  let fast = if i == 0 { p } else { n }
  let r = k_router(g)
  let mut best = g
  let mut loss = pair.delay()
  let mut tried = 0
  for idx, t in g.traces {
    if !fast.contains(t.net) || t.layer == "via" {
      continue
    }
    let len = (t.u - t.x).abs().max((t.v - t.y).abs()) / RS
    if len < 18 {
      continue
    }
    for depth in [1, 2] {
      let cap = 8
      let span = 4 * depth + cap
      if len < span + 6 {
        continue
      }
      for offset in [(len - span) / 2, 3, len - span - 3] {
        for side in [1, -1] {
          let trial = t_lobe(t, offset, side, depth, cap)
          let more = k_sum(trial) - @opt.length(t)
          if (pair.legs[i].mm + more - pair.legs[1 - i].mm).abs() > 0.249 ||
            !t_room(r, idx, trial) ||
            trial.any(q => !e_clear(g, q)) {
            continue
          }
          let ts = g.traces.copy()
          ts[idx] = trial[0]
          ts.append(trial[1:].to_owned())
          let h = { ..g, traces: ts, }
          let next = e_pair(h, key, direct)
          if next.skew() <= 0.25 && next.delay() + 0.05 < loss {
            best = h
            loss = next.delay()
          }
          tried += 1
          if tried >= 8 {
            return best
          }
        }
      }
    }
  }
  best
}

///|
/// Solve edge gap >= 3W for the maximum width at each sampled midpoint.
fn e_limit(g : Geometry, t : @t1.Track, root : String) -> Int32 {
  let p = root + "_P"
  let n = root + "_N"
  let mut limit = 240
  for q in g.traces {
    if q.layer != t.layer ||
      q.net == "GND" ||
      q.net == p ||
      q.net == n ||
      (t.u - t.x).to_int64() * (q.v - q.y).to_int64() !=
      (t.v - t.y).to_int64() * (q.u - q.x).to_int64() {
      continue
    }
    let dist = to_segment(q, (t.x + t.u) / 2, (t.y + t.v) / 2)
    if q.net.has_suffix("_P") || q.net.has_suffix("_N") {
      let dst = to_segment(t, (q.x + q.u) / 2, (q.y + q.v) / 2)
      let reverse = (2.0 * dst - 7.0 * q.width.to_double()).to_int()
      if reverse >= t.width {
        limit = limit.min(reverse)
      }
    }
    limit = limit.min(((2.0 * dist - q.width.to_double()) / 7.0).to_int())
  }
  limit
}

///|
/// Fit both widths without removing an existing coupling sample.
fn e_impedance(
  g : Geometry,
  sections? : Array[String],
  strict~ : Bool = false,
) -> Geometry {
  let ts = g.traces.copy()
  let h = { ..g, traces: ts, }
  for root in sections.unwrap_or_else(() => t_pairs(g.parts)) {
    let ids = []
    for i, t in ts {
      if (t.net == root + "_P" || t.net == root + "_N") &&
        (t.layer == "F.Cu" || t.layer == "B.Cu") {
        ids.push(i)
      }
    }
    let goal = t_goal(root).to_double()
    let links : Map[Int32, Array[(Int32, Int32, Double)]] = Map([])
    for i in ids {
      let a = ts[i]
      for j in ids {
        let b = ts[j]
        if a.layer != b.layer ||
          a.net == b.net ||
          (b.u - b.x).to_int64() * (a.v - a.y).to_int64() !=
          (b.v - b.y).to_int64() * (a.u - a.x).to_int64() {
          continue
        }
        let d = to_segment(b, (a.x + a.u) / 2, (a.y + a.v) / 2)
        let space = d - (a.width + b.width).to_double() / 2.0
        if space > 0 && d <= 625 {
          for k in [i, j] {
            links.get_or_init(k, () => []).push((i, j, d))
          }
        }
      }
    }
    for _ in 0..<3 {
      for i, edges in links {
        let old = ts[i]
        let limit = e_limit(h, old, root)
        let mut best = old
        let mut loss = 100000.0
        for w = 120; w <= 240; w = w + 5 {
          let prop = { ..old, width: w, }
          let mut peak = 0.0
          let mut total = 0.0
          for (j, k, d) in edges {
            let a = if j == i { w } else { ts[j].width }
            let b = if k == i { w } else { ts[k].width }
            let gap = d - (a + b).to_double() / 2.0
            if gap > 400 {
              if d - (ts[j].width + ts[k].width).to_double() / 2.0 <= 400 {
                peak = 1000.0
                break
              }
              continue
            }
            if gap < 100 {
              peak = 1000.0
              break
            }
            let error = (t_z(a, gap) - goal).abs()
            peak = peak.max(error)
            total += error * error
          }
          let cost = peak * peak +
            (if w > limit && limit >= 120 {
              if strict {
                20.0
              } else {
                160.0
              }
            } else {
              0.0
            }) +
            (if strict && peak > goal * 0.10 { 1200.0 } else { 0.0 }) +
            0.15 * total +
            0.005 * (w - old.width).abs().to_double()
          if cost < loss &&
            (
              w <= old.width ||
              (if strict {
                !h.traces.any(t => foreign_touch(t, prop, clearance=101)) &&
                !h.parts.any(p => {
                  copper_on_body(p, prop, rounded=true, clearance=101)
                })
              } else {
                e_clear(h, prop)
              })
            ) {
            best = prop
            loss = cost
          }
        }
        ts[i] = best
      }
    }
  }
  h
}

///|
/// Shift a whole straight segment by one routing pitch. Endpoints
/// must slide along the existing flanks, with no pads or vias moved.
fn e_slide(g : Geometry, key : String, direct : Set[String]) -> Geometry raise {
  let (p, n, side) = e_nets(key, direct)
  if side != "" {
    return g
  }
  let prior = e_pair(g, key, direct)
  let mut result = g
  for a in p {
    let root = a[:a.length() - 2].to_owned()
    let neg = root + "_N"
    if !n.contains(neg) {
      continue
    }
    let ids = []
    for i, t in result.traces {
      if t.net == a || t.net == neg {
        ids.push(i)
      }
    }
    let goal = t_goal(root).to_double()
    let loc = { ..result, traces: ids.map(i => result.traces[i]), }
    fn assess(ts : Array[@t1.Track]) {
      let mut peak = 0.0
      let mut samples = 0
      let mut worst = 0
      let mut other = 0
      for i, t in ts {
        if t.layer != "F.Cu" && t.layer != "B.Cu" {
          continue
        }
        for j, q in ts {
          if t.layer != q.layer ||
            t.net == q.net ||
            (t.u - t.x).to_int64() * (q.v - q.y).to_int64() !=
            (t.v - t.y).to_int64() * (q.u - q.x).to_int64() {
            continue
          }
          let gap = to_segment(q, (t.x + t.u) / 2, (t.y + t.v) / 2) -
            (t.width + q.width).to_double() / 2.0
          if gap <= 0 || gap > 400 {
            continue
          }
          samples += 1
          let err = (t_z(t.width, gap) - goal).abs()
          if err > peak {
            peak = err
            worst = i
            other = j
          }
        }
      }
      (peak, samples, worst, other)
    }
    let (peak, samples, x, y) = assess(loc.traces)
    if peak <= goal / 10 {
      continue
    }
    let mut best = peak
    let mut selected = None
    for id in [x, y] {
      let t = loc.traces[id]
      let dx = (t.u - t.x).clamp(min=-1, max=1)
      let dy = (t.v - t.y).clamp(min=-1, max=1)
      for s in [-2, -1, 1, 2] {
        guard e_bend_shift(loc, id, dx, dy, (t.x, t.y), s) is Some((j, b, pt)) &&
          e_bend_shift(loc, id, dx, dy, (t.u, t.v), s) is Some((k, c, qt)) else {
          continue
        }
        if (qt.0 - pt.0) * dx + (qt.1 - pt.1) * dy < RS {
          continue
        }
        let trial = loc.traces.copy()
        trial[j] = b
        trial[k] = c
        if !e_clear(result, b) || !e_clear(result, c) {
          continue
        }
        for w = 120; w <= 240; w = w + 5 {
          let q = { ..t, x: pt.0, y: pt.1, u: qt.0, v: qt.1, width: w, }
          if !e_clear(result, q) {
            break
          }
          trial[id] = q
          let (score, num, _, _) = assess(trial)
          if num < samples ||
            score >= best ||
            trial.any(f => {
              foreign_touch(f, q) || foreign_touch(f, b) || foreign_touch(f, c)
            }) {
            continue
          }
          let ts = result.traces.copy()
          for i, idx in ids {
            ts[idx] = trial[i]
          }
          let next = { ..result, traces: ts, }
          let probe = e_pair(next, key, direct)
          if probe.skew() > 0.25 || probe.delay() > prior.delay() + 0.25 {
            continue
          }
          selected = Some(next)
          best = score
        }
      }
    }
    if selected is Some(next) {
      result = next
    }
  }
  result
}

///|
fn e_bend_shift(
  loc : Geometry,
  id : Int32,
  dx : Int32,
  dy : Int32,
  z : XY,
  s : Int32,
) -> (Int32, @t1.Track, XY)? {
  let t = loc.traces[id]
  let adj = []
  for i, q in loc.traces {
    if id != i &&
      q.net == t.net &&
      (z == (q.x, q.y) || z == (q.u, q.v)) &&
      (q.layer == t.layer || q.layer == "via") {
      adj.push(i)
    }
  }
  guard adj is [j] else { return None }
  let q = loc.traces[j]
  if q.layer == "via" {
    return None
  }
  for part in loc.parts {
    if part.pads.any(b => {
        b.net == t.net && r_cell(b.x, b.y, 0) == r_cell(z.0, z.1, 0)
      }) {
      return None
    }
  }
  let rev = z == (q.x, q.y)
  let (bx, by) = if rev { (q.u, q.v) } else { (q.x, q.y) }
  let ax = (z.0 - bx).clamp(min=-1, max=1)
  let ay = (z.1 - by).clamp(min=-1, max=1)
  let det = dx * ay - dy * ax
  if det == 0 || s % det != 0 {
    return None
  }
  let u = z.0 + RS * ax * (s / det)
  let v = z.1 + RS * ay * (s / det)
  if (u - bx) * ax + (v - by) * ay < RS {
    return None
  }
  Some((j, if rev { { ..q, x: u, y: v, } } else { { ..q, u, v, } }, (u, v)))
}
