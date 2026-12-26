///|
fn n_join(a : @t1.Track, b : @t1.Track, recover : Bool) -> Bool {
  g_smooth(a, b) ||
  (recover && (a.u - a.x) * (b.u - b.x) + (a.v - a.y) * (b.v - b.y) == 0)
}

///|
/// Keep the bend outside the reference-plane clearance circle. Consider
/// both orders as well as a displaced bend at either end of the launch.
fn n_arms(
  t : @t1.Track,
  a : XY,
  b : XY,
  incoming : Bool,
) -> Array[Array[@t1.Track]] {
  let choices = []
  for first in [true, false] {
    let lines = g_octant(t, a, b, first)
    let launch = if incoming { lines.last().unwrap() } else { lines[0] }
    if @opt.length(launch) >= 0.31 && !choices.contains(lines) {
      choices.push(lines)
    }
  }
  if choices.length() == 0 || choices[0].length() > 1 {
    let (x, y) = a
    for lines in m_shapes({ ..t, x, y, }, b) {
      if lines.length() == 3 &&
        @opt.length(lines[if incoming { 2 } else { 0 }]) >= 0.31 {
        choices.push(lines)
        if choices.length() >= 6 {
          break
        }
      }
    }
  }
  choices
}

///|
/// Search diagnostic only. Reference-plane antipads are not a substitute
/// for independently refilled zone polygons in the final projection.
fn n_preview(base : Geometry, h : Geometry) -> Unit {
  fn gaps(g : Geometry) {
    let holes = g.traces.filter(t => t.layer == "via" && t.net != "GND")
    let results : Map[String, Double] = Map([])
    for t in g.traces {
      if t.layer == "via" || !s_monitored(t.net) {
        continue
      }
      let close = holes.filter(q => {
        to_segment(t, q.x, q.y) < (q.width / 2 + 110).to_double()
      })
      if close.is_empty() {
        continue
      }
      let len = @opt.length(t)
      let steps = (len * 100).ceil().to_int().max(1)
      let mut hit = 0
      for i in 0..<steps {
        let f = (i.to_double() + 0.5) / steps.to_double()
        let x = t.x.to_double() + f * (t.u - t.x).to_double()
        let y = t.y.to_double() + f * (t.v - t.y).to_double()
        if close.any(q => {
            let dx = x - q.x.to_double()
            let dy = y - q.y.to_double()
            let r = (q.width / 2 + 110).to_double()
            dx * dx + dy * dy < r * r
          }) {
          hit += 1
        }
      }
      results[t.net] = results.get(t.net).unwrap_or(0) +
        len * hit.to_double() / steps.to_double()
    }
    results
  }
  let a = gaps(base)
  let b = gaps(h)
  for n, v in b {
    let old = a.get(n).unwrap_or(0)
    if (v - old).abs() > 0.003 {
      println("Shadow " + n + " " + r_fmt(old) + " → " + r_fmt(v))
    }
  }
}

///|
/// Extend the free end of a shared ground lead without releasing its
/// other branches. A via in the middle of the bus is never a free end.
fn n_stitch(g : Geometry, origin : XY, goal : XY) -> Geometry raise {
  let (x, y) = goal
  let (a, b) = origin
  let ends = g.traces.filter(t => {
    t.net == "GND" && t.layer != "via" && to_segment(t, a, b) < 1
  })
  guard ends is [lead] &&
    ((lead.x, lead.y) == origin || (lead.u, lead.v) == origin) else {
    return m_relief(g, origin, goal)
  }
  let tracks = g.traces.copy()
  guard tracks
    .iter()
    .find_first(t => t.layer == "via" && t.net == "GND" && (t.x, t.y) == origin)
    is Some(hole) &&
    @opt.distance(x, y, a, b) <= 0.5 &&
    !g.parts.any(p => {
      p.pads.any(q => q.net == "GND" && i_land_gap(p, q, a, b) <= 0)
    }) else {
    fail("Expected free ground end")
  }
  tracks.retain(t => t != hole)
  let rest = { ..g, traces: tracks, }
  guard h_clear(k_router(rest), "GND", "via", x, y, hole.width / 2 + 2) else {
    fail("Stitch clearance")
  }
  let next = { ..hole, x, y, u: x, v: y, }
  for first in [false, true] {
    let path = g_octant(lead, origin, goal, first)
    if path.all(t => e_clear(rest, t)) {
      return {
        ..g,
        traces: f_canonical(tracks.filter(t => t == lead) + path) +
        tracks.filter(t => t != lead) +
        [next],
      }
    }
  }
  fail("Stitch extension")
}

///|
/// Slide a crossover along the straight leg. Retire the small dogleg on
/// its mate at the same time. Both paths must lose the same length, and
/// the shared USB forks must still have identical endpoint delays.
fn n_crossover(
  g : Geometry,
  group : FGroup,
  direct : Set[String],
) -> Geometry raise {
  let n = "TYPEC0_OTG_N"
  let p = "TYPEC0_OTG_P"
  let old = (10320, 66080)
  let front = [old, (10320, 66720), (10240, 66800), (10240, 66960)]
  let back = [(9920, 65040), (9920, 65680), old]
  let other = [
    (9520, 66160),
    (9520, 65840),
    (9360, 65680),
    (9360, 65360),
    (9440, 65280),
  ]
  guard g.traces
    .iter()
    .find_first(t => t.net == n && t.layer == "via" && (t.x, t.y) == old)
    is Some(v) else {
    fail("Missing USB crossover")
  }
  let fixed = g.traces.filter(t => t != v)
  let r = k_router({ ..g, traces: fixed, })
  let before = group.keys.map(k => e_pair(g, k, direct))
  let audit = RAudit::new(g.parts, Set([]))
  let mut cost = 1.0e9
  let mut result = None
  for y = 66000; y <= 66560; y = y + RS {
    let x = 10240
    let via = { ..v, x, y, u: x, v: y, }
    if !h_clear(r, n, "via", x, y, 205) ||
      @opt.reference_gap(via, g.parts, fixed).unwrap_or(99) > 1.467106 {
      continue
    }
    let t = { ..g, traces: g.traces + [via], }
    let t = m_splice(t, n, "F.Cu", front, [(x, y), (10240, 66960)], 130) catch {
      _ => continue
    }
    let t = m_splice(
      t,
      n,
      "B.Cu",
      back,
      [(9920, 65040), (9920, y - 320), (x, y)],
      165,
    ) catch {
      _ => continue
    }
    let t = { ..t, traces: t.traces.filter(q => q != v), }
    let view = f_local(t, t.traces.filter(q => q.net == p || q.net == n))
    for j in [320, 400, 480] {
      let line = [
        (9520, 66160),
        (9520, 66160 - j),
        (9440, 66080 - j),
        (9440, 65280),
      ]
      let h = m_splice(t, p, "B.Cu", other, line, 165) catch { _ => continue }
      let pair = h.traces.filter(q => q.net == n || q.net == p)
      let region = {
        ..view,
        traces: view.traces.filter(q => q.net != n && q.net != p) + pair,
      }
      audit.pairs(region, sections=["TYPEC0_OTG"])
      let z = audit.screens["TYPEC0_OTG"]
      if z.outside() || z.coupled <= 0 {
        continue
      }
      let score = z.worst +
        z.spacing * 0.1 +
        @opt.distance(x, y, v.x, v.y) * 0.1
      if score >= cost {
        continue
      }
      m_check_forks(h) catch {
        _ => continue
      }
      let paths = group.keys.map(k => e_pair(h, k, direct)) catch {
        _ => continue
      }
      if paths
        .mapi((i, e) => {
          (before[i].delay() - e.delay()).abs() < 0.000001 &&
          before[i].gap() == e.gap()
        })
        .all(v => v) {
        cost = score
        result = Some(h)
      }
    }
  }
  guard result is Some(h) else { fail("Cannot align USB crossover") }
  h
}
