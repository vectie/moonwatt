///|
/// Apply the same physical clearance as the placement search. A barrel
/// confined to the far half of the laminate has no land on this face.
fn k_fits(g : Geometry, p : @t1.Part, bores : Array[GBore]) -> Bool {
  if !e_fits({ ..g, parts: g.parts.filter(a => a.id != p.id), traces: [], }, p) {
    return false
  }
  for i, t in g.traces {
    if t.layer == "via" &&
      bores.any(v => v.index == i && (v.first == 1) == @opt.rear(p)) &&
      p.pads.all(a => a.drill == 0) {
      continue
    }
    if copper_on_body(p, t, rounded=true, clearance=102) {
      println(p.id + " obstructed by " + @json.to_json(t).stringify())
      return false
    }
  }
  true
}

///|
/// A fan of ground leads can close the only surface escape between a pair
/// of connector lands. Unpick the entire star, including both faces, before
/// relocating either side. A plane connection must survive for every pad.
fn k_release(
  g : Geometry,
  x : Int32,
  y : Int32,
) -> (Geometry, Array[@t1.Track]) raise {
  let ground = g.traces.filter(t => t.net == "GND")
  guard ground.any(t => t.layer == "via" && (t.x, t.y) == (x, y)) else {
    fail("No ground fan")
  }
  let nodes = Set([(x, y)])
  let mut last = 0
  while nodes.length() != last {
    last = nodes.length()
    for t in ground {
      if nodes.contains((t.x, t.y)) || nodes.contains((t.u, t.v)) {
        nodes.insert((t.x, t.y))
        nodes.insert((t.u, t.v))
      }
    }
  }
  let pulled = ground.filter(t => nodes.contains((t.x, t.y)))
  let ends : Array[@t1.Track] = []
  guard pulled.filter(t => t.layer == "via").length() == 1 else {
    fail("Shared ground bus")
  }
  for t in pulled {
    if t.layer == "via" {
      continue
    }
    guard t.layer == "B.Cu" || t.layer == "F.Cu" else { fail("Internal feed") }
    for (u, v) in [(t.x, t.y), (t.u, t.v)] {
      if (u, v) == (x, y) {
        continue
      }
      if g.parts.any(p => {
          @opt.rear(p) == (t.layer == "B.Cu") &&
          p.pads.any(a => {
            a.net == "GND" &&
            i_land_gap(p, a, u, v) <= 0.0 &&
            ((a.x, a.y) == (u, v) || r_xy(r_cell(a.x, a.y, 0)) == (u, v))
          })
        }) {
        if !ends.any(q => q.layer == t.layer && (q.x, q.y) == (u, v)) {
          ends.push({ ..t, x: u, y: v, u, v, })
        }
      } else if pulled
        .filter(q => {
          q.layer == t.layer && ((q.x, q.y) == (u, v) || (q.u, q.v) == (u, v))
        })
        .length() !=
        2 {
        fail("Non-terminal ground spur")
      }
    }
  }
  guard !ends.is_empty() else { fail("No ground lands") }
  ({ ..g, traces: g.traces.filter(t => !pulled.contains(t)), }, ends)
}

///|
fn k_close(g : Geometry, leads : Array[@t1.Track]) -> Geometry raise {
  let live = g.traces.copy()
  for lead in leads {
    let region = e_box({ ..g, traces: live, }, lead.x, lead.y, 4500, 4500)
    let r = k_router(region)
    let mut win = None
    let mut cost = 10.0
    fn consider(x : Int32, y : Int32, drill : Bool) {
      let d = @opt.distance(x, y, lead.x, lead.y)
      let fee = if drill { 0.72 } else { 0.0 }
      if d > 1.62 ||
        d + fee >= cost ||
        (drill && !h_clear(r, "GND", "via", x, y, 205)) {
        return
      }
      for diag in [false, true] {
        let patch = g_octant(lead, (lead.x, lead.y), (x, y), diag)
        let length = k_sum(patch)
        if length <= 1.65 &&
          length + fee < cost &&
          patch.all(t => e_clear(region, t)) {
          if drill {
            patch.push({ ..lead, layer: "via", x, y, u: x, v: y, width: 400, })
          }
          win = Some(patch)
          cost = length + fee
        }
      }
    }
    for t in region.traces {
      if t.net == "GND" && t.layer == "via" {
        consider(t.x, t.y, false)
      }
    }
    for dx in -20..<=20 {
      for dy in -20..<=20 {
        consider(lead.x + dx * RS, lead.y + dy * RS, true)
      }
    }
    guard win is Some(route) else { fail("No return to plane") }
    live.append(route)
  }
  { ..g, traces: live, }
}

///|
/// A shorter lead may land on another ground barrel. Leave both barrels
/// in place for the return pass, and never share a new regulator return.
/// Only touch single-spoke ground drops, never plane feeds or trees.
fn k_ground_trim(g : Geometry) -> Geometry {
  let vias = g.traces.filter(t => t.net == "GND" && t.layer == "via")
  let mut h = g
  for via in vias {
    if via.x > 66500 || via.width != 400 {
      continue
    }
    let at = e_box(h, via.x, via.y, 4700, 4700)
    let (base, pins) = k_release(at, via.x, via.y) catch { _ => continue }
    guard pins is [lead] && lead.width <= 180 else { continue }
    let old = at.traces.filter(t => !base.traces.contains(t) && t.layer != "via")
    if old.length() > 4 || k_sum(old) < 0.78 {
      continue
    }
    let mut best = k_sum(old)
    let mut next = old
    for dest in at.traces {
      if dest.layer != "via" ||
        dest.net != "GND" ||
        dest.width != 400 ||
        @opt.distance(lead.x, lead.y, dest.x, dest.y) > best {
        continue
      }
      for diag in [true, false] {
        let path = g_octant(lead, (lead.x, lead.y), (dest.x, dest.y), diag)
        let d = k_sum(path)
        if d + 0.02 >= best ||
          path.length() > old.length() ||
          path.is_empty() ||
          !path.all(t => e_clear(base, t)) {
          continue
        }
        best = d
        next = path
      }
    }
    if next != old {
      h = { ..h, traces: h.traces.filter(t => !old.contains(t)) + next, }
    }
  }
  println("Ground fan length saved " + r_fmt(k_sum(g.traces) - k_sum(h.traces)))
  h
}

///|
/// With endpoints on opposite surfaces, search for a shared drill site
/// reachable on BOTH foils. The length target includes the other side of
/// each series part. Reserve the return and never insert a dummy transfer.
fn k_cross(
  g : Geometry,
  b : FGroup,
  n : String,
  direct : Set[String],
  pitch : Int32,
) -> Geometry raise {
  guard pitch > 0 &&
    b.nets.contains(n) &&
    b.keys is [key] &&
    g_runs(g, n) is [run] &&
    run.filter(t => t.layer == "via").length() == 1 else {
    fail("One surface crossing required")
  }
  let a = run[0]
  let z = run.last().unwrap()
  let from = t_layer(a.layer)
  let to = t_layer(z.layer)
  guard (from, to) == (0, 1) || (from, to) == (1, 0) else {
    fail("Crossing must be through")
  }
  let fixed = g.traces.filter(t => t.net != n)
  let grid = RGrid::new(
    { ..k_router(g), width: 122000, traces: fixed, },
    split=true,
    bores=g_bores(g),
  )
  let mask = h_mask(g)
  let old = e_pair(g, key, direct)
  let sign = if n.has_suffix("_N") { -1.0 } else { 1.0 }
  let target = k_sum(run) -
    sign * (old.legs[0].ps - old.legs[1].ps) * 0.299792458 / 3.15.sqrt()
  let none = FixedArray::make(0, false)
  let mut best = old.delay()
  let mut winner = run
  let mut count = 0
  let centre = ((a.x + z.u) / 2, (a.y + z.v) / 2)
  let radius = (target * 500).to_int().min(7200) / RS
  let hop = run.filter(t => t.layer == "via")[0]
  for i in 0..<=(2 * radius / pitch) {
    let x = (centre.0 / RS - radius + i * pitch) * RS
    for j in 0..<=(2 * radius / pitch) {
      let y = (centre.1 / RS - radius + j * pitch) * RS
      if x < 720 || y < 720 || x > 121300 || y > 110700 {
        continue
      }
      let site = r_cell(x, y, 0)
      if !mask[site] ||
        grid.drill[site] ||
        @opt.distance(a.x, a.y, x, y) + @opt.distance(z.u, z.v, x, y) >
        target + 0.5 {
        continue
      }
      for seed in [0, 1, 4, 5] {
        let left = h_walk(
          grid,
          n,
          (a.x, a.y),
          (x, y),
          from.to_string(),
          seed,
          none,
          pad=35,
        )
        if left.is_empty() || k_sum(left) > target {
          continue
        }
        let right = h_walk(
          grid,
          n,
          (x, y),
          (z.u, z.v),
          to.to_string(),
          seed,
          none,
          pad=35,
        )
        if right.is_empty() {
          continue
        }
        count += 1
        let error = (k_sum(left) + k_sum(right) - target).abs() * 5.92
        if error + 0.00001 < best {
          winner = left + [{ ..hop, x, y, u: x, v: y, }] + right
          best = error
        }
      }
    }
  }
  println(
    "Through site " +
    n +
    " target " +
    r_fmt(target) +
    " candidates " +
    count.to_string() +
    " residual ps " +
    r_fmt(best),
  )
  { ..g, traces: fixed + winner, }
}
