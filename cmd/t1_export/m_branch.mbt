///|
/// Keep a control IC's existing breakout up to a shared terminal. Pins
/// midway along the old copper are part of the retained sub-tree too.
/// Remaining control leaves still participate in congestion negotiation.
fn m_branch(
  g : Geometry,
  lock : (String, String),
  tap : XY?,
) -> (Array[@t1.Track], Set[String]) raise {
  let pins = Map([])
  for p in g.parts {
    for a in p.pads {
      let z = if @opt.rear(p) { 1 } else { 0 }
      pins[p.id + ":" + a.id] = (a.net, r_xy(r_cell(a.x, a.y, z)), r_layer(z))
    }
  }
  guard pins.get(lock.0) is Some((n, a, layer)) &&
    pins.get(lock.1) is Some((m, target, end)) &&
    m == n &&
    a != target &&
    g_control(n) else {
    fail("Invalid control lock")
  }
  let b = tap.unwrap_or(target)
  let tracks = g.traces.filter(t => t.net == n)
  let held = []
  let seen = Set([(a, layer)])
  let mut changed = true
  while changed {
    changed = false
    for t in tracks {
      if held.contains(t) {
        continue
      }
      let xy = (t.x, t.y)
      let uv = (t.u, t.v)
      let faces = if t.layer == "via" {
        ["F.Cu", "B.Cu", "In2.Cu", "In3.Cu"]
      } else {
        [t.layer]
      }
      if (
          tap is Some(_) &&
          t.layer == "via" &&
          xy == b &&
          seen.contains((b, layer))
        ) ||
        faces.any(l => [xy, uv].any(x => x != b && seen.contains((x, l)))) {
        held.push(t)
        for l in faces {
          seen.insert((xy, l))
          seen.insert((uv, l))
        }
        changed = true
      }
    }
  }
  guard seen.contains((b, end)) &&
    held.length() < tracks.length() &&
    (
      tap is None ||
      (
        held.any(t => t.layer == "via" && (t.x, t.y) == b) &&
        tracks.any(t => {
          t.layer == "In2.Cu" && ((t.x, t.y) == b || (t.u, t.v) == b)
        })
      )
    ) else {
    fail("No separable branch")
  }
  let captured = Set([])
  for id, (net, point, z) in pins {
    if net == n &&
      held.any(t => t.layer == z && to_segment(t, point.0, point.1) < 1) {
      captured.insert(id)
    }
  }
  (held, captured)
}

///|
/// Routes to virtual waypoints may double back on an earlier branch.
/// Trim only the free end up to its first real junction. Retain every
/// terminal and prove that the pin graph and timing are unchanged.
fn m_trim(
  h : Geometry,
  groups : Array[FGroup],
  direct : Set[String],
) -> Geometry raise {
  let traces = h.traces.copy()
  for i, t in traces {
    if t.layer == "via" || !s_monitored(t.net) {
      continue
    }
    let ts = h.traces.filter(q => {
      q.net == t.net && (q.layer == t.layer || q.layer == "via") && q != t
    })
    fn contact(x : Int32, y : Int32) -> Bool {
      ts.any(q => to_segment(q, x, y) < 0.01) ||
      h.parts.any(p => {
        p.pads.any(a => {
          a.net == t.net &&
          (a.drill > 0 || @opt.rear(p) == (t.layer == "B.Cu")) &&
          i_land_gap(p, a, x, y) <= 0
        })
      })
    }
    for flip in [false, true] {
      let s = if flip { { ..t, x: t.u, y: t.v, u: t.x, v: t.y, } } else { t }
      if contact(s.x, s.y) {
        continue
      }
      let dx = (s.u - s.x).clamp(min=-1, max=1) * RS
      let dy = (s.v - s.y).clamp(min=-1, max=1) * RS
      for j in 1..<((s.u - s.x).abs().max((s.v - s.y).abs()) / RS) {
        let x = s.x + dx * j
        let y = s.y + dy * j
        if !contact(x, y) {
          continue
        }
        traces[i] = { ..s, x, y, }
        println("Trim " + t.net + " " + pos(s.x, s.y) + " to " + pos(x, y))
        break
      }
    }
  }
  let trial = { ..h, traces, }
  for b in groups {
    if h.traces.filter(t => b.nets.contains(t.net)) !=
      traces.filter(t => b.nets.contains(t.net)) {
      for k in b.keys {
        guard e_pair(trial, k, direct) == e_pair(h, k, direct) else {
          fail("Branch changed " + k)
        }
      }
    }
  }
  trial
}

///|
/// At an ESD pad, two equal-length routes can form a redundant copper
/// triangle. Keep just one edge between the locked junctions. Only
/// remove edges with the same face, endpoints and no intermediate pad.
fn m_tree(
  g : Geometry,
  n : String,
  group : FGroup,
  direct : Set[String],
) -> Geometry raise {
  let paths = g_runs(g, n)
  let old = group.keys.map(k => e_pair(g, k, direct))
  for i, branch in paths {
    let a = branch[0]
    let b = branch.last().unwrap()
    if branch.any(t => t.layer != a.layer || t.layer == "via") {
      continue
    }
    for j, other in paths {
      if i == j ||
        other.any(t => t.layer != a.layer) ||
        k_sum(other) > k_sum(branch) + 0.00001 {
        continue
      }
      let c = other[0]
      let d = other.last().unwrap()
      if (a.x, a.y, b.u, b.v) != (c.x, c.y, d.u, d.v) &&
        (a.x, a.y, b.u, b.v) != (d.u, d.v, c.x, c.y) {
        continue
      }
      let kept = paths.copy()
      kept[i] = []
      let trial = {
        ..g,
        traces: g.traces.filter(t => t.net != n) + kept.flatten(),
      }
      if group.keys.all(key => {
          let p = e_pair(trial, key, direct) catch { _ => return false }
          old.contains(p)
        }) {
        println("Parallel branch removed " + n + " " + pos(a.x, a.y))
        return trial
      }
    }
  }
  g
}
