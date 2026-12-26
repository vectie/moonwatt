///|
/// Jointly cover changed transitions. A power via keeps its original
/// nearest-ground distance as an upper bound, even if its previous
/// neighbourhood was opened for an unrelated connector escape.
fn fan_ground(
  board : Geometry,
  parent : Geometry,
  radius~ : Double = 1.47,
) -> Geometry raise {
  let vias = board.traces.filter(t => t.layer == "via")
  let grounds = vias.filter(t => t.net == "GND")
  let prior = parent.traces.filter(t => t.layer == "via" && t.net == "GND")
  let live = board.traces.copy()
  let need = []
  for t in vias {
    if t.net == "GND" {
      continue
    }
    let limit = if !@opt.is_signal(t.net) {
      @opt.reference_gap(t, parent.parts, prior).unwrap_or(99.0) + 0.000001
    } else if s_monitored(t.net) {
      radius
    } else {
      continue
    }
    if @opt.reference_gap(t, board.parts, grounds).unwrap_or(100.0) > limit {
      need.push((t, limit))
    }
  }
  // Place constrained power returns before the general signal set.
  need.sort_by((a, b) => a.1.compare(b.1))
  let mut added = 0
  for (t, limit) in need {
    if @opt.reference_gap(t, board.parts, grounds).unwrap_or(99) <= limit {
      continue
    }
    let region = e_box({ ..board, traces: live, }, t.x, t.y, 5200, 5200)
    let r = k_router(region)
    let neighbours = need.filter(p => {
      @opt.distance(t.x, t.y, p.0.x, p.0.y) <= 3.0 &&
      @opt.reference_gap(p.0, board.parts, grounds).unwrap_or(99) > p.1
    })
    let mut best = 999.0
    let mut win = None
    fn inspect(x : Int32, y : Int32) {
      let d = @opt.distance(t.x, t.y, x, y)
      if d > limit ||
        d < 0.5 ||
        !h_clear(r, "GND", "via", x, y, 205) ||
        region.parts.any(p => {
          p.pads.any(a => a.drill > 0 && i_land_gap(p, a, x, y) < 401)
        }) {
        return
      }
      let mut score = d
      for (q, cap) in neighbours {
        let m = @opt.distance(q.x, q.y, x, y)
        if m <= cap {
          score += m - 8.0
        }
      }
      if score < best {
        best = score
        win = Some({ ..t, net: "GND", width: 400, x, y, u: x, v: y, })
      }
    }
    for p in prior {
      if (p.x - t.x).abs() < 3200 && (p.y - t.y).abs() < 3200 {
        inspect(p.x, p.y)
      }
    }
    for dx in -147..<=147 {
      for dy in -147..<=147 {
        inspect(t.x + dx * 10, t.y + dy * 10)
      }
    }
    if win is Some(q) {
      live.push(q)
      grounds.push(q)
      added += 1
    } else if !@opt.is_signal(t.net) {
      fail("Power return displaced \{t.net} \{t.x},\{t.y} \{limit}")
    }
  }
  println("Shared returns \{need.length()} demands / \{added} grounds")
  { ..board, traces: live, }
}

///|
/// Only discard an isolated stitch in the reworked connector region
/// when all users keep a close neighbour. Never remove a power return.
fn fan_reduce(g : Geometry, parent : Geometry) -> Geometry raise {
  let all = g.traces.filter(t => t.layer == "via")
  let original = parent.traces.filter(t => t.net == "GND" && t.layer == "via")
  let mut grounds = all.filter(t => t.net == "GND")
  let signals = all.filter(t => t.net != "GND")
  let changed = signals.filter(t => !parent.traces.contains(t))
  for t in grounds {
    if t.width != 400 ||
      !changed.any(q => @opt.distance(t.x, t.y, q.x, q.y) < 3.5) ||
      g.traces.any(q => {
        q.net == "GND" &&
        q.layer != "via" &&
        to_segment(q, t.x, t.y) < (q.width / 2 + 240).to_double()
      }) ||
      g.parts.any(p => {
        p.pads.any(a => a.net == "GND" && i_land_gap(p, a, t.x, t.y) < 240)
      }) {
      continue
    }
    let rest = grounds.filter(q => q != t)
    if @opt.reference_gap(t, g.parts, rest).unwrap_or(99) > 1.55 {
      continue
    }
    if signals.all(q => {
        if @opt.distance(q.x, q.y, t.x, t.y) > 1.6 {
          return true
        }
        let here = @opt.reference_gap(q, g.parts, grounds).unwrap_or(99)
        let next = @opt.reference_gap(q, g.parts, rest).unwrap_or(99)
        next <= here + 0.000001 ||
        (@opt.is_signal(q.net) && next <= 1.32 && next - here <= 0.32)
      }) {
      grounds = rest
    }
  }
  for t in signals {
    if !@opt.is_signal(t.net) &&
      @opt.reference_gap(t, g.parts, grounds).unwrap_or(99) >
      @opt.reference_gap(t, g.parts, original).unwrap_or(99) + 0.000001 {
      fail("Regressed power via " + t.net)
    }
  }
  {
    ..g,
    traces: g.traces.filter(t => {
      t.layer != "via" || t.net != "GND" || grounds.contains(t)
    }),
  }
}
