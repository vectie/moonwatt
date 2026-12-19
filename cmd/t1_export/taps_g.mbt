///|
/// Replace long pull resistor branches by nearby plane drops. Only
/// disconnect a branch from a retained same-net barrel, never the load.
fn Router::split_long_taps(r : Router) -> Unit {
  for p in r.parts {
    if !p.id.has_prefix("R") {
      continue
    }
    for a in p.pads {
      if !["LOGIC33", "FP33"].contains(a.net) {
        continue
      }
      let layer = if @opt.rear(p) { "B.Cu" } else { "F.Cu" }
      let x = near(a.x)
      let y = near(a.y)
      let slot = r.traces.search_by(t => {
        t.layer == layer &&
        t.net == a.net &&
        t.x == x * STEP &&
        t.y == y * STEP &&
        @opt.length(t) > 1.9
      })
      guard slot is Some(i) else { continue }
      let old = r.traces[i]
      if !r.traces.any(t => {
          t.layer == "via" && t.net == a.net && t.x == old.u && t.y == old.v
        }) {
        continue
      }
      let b = r.block(a.net, old.width, stitch=true)
      let side = if @opt.rear(p) { 1 } else { 0 }
      for (dx, dy) in [(0, -1), (1, 0), (-1, 0), (0, 1)] {
        let u = x + dx * 4
        let v = y + dy * 4
        if b.drill[index(u, v, 0)] ||
          [0, 1, 2, 3, 4].any(j => b.trace[index(x + j * dx, y + j * dy, side)]) {
          continue
        }
        if r.traces.any(t => {
            @opt.is_signal(t.net) &&
            t.layer == "via" &&
            @opt.distance(t.x, t.y, u * STEP, v * STEP) < 0.8
          }) {
          continue
        }
        r.traces[i] = { ..old, u: u * STEP, v: v * STEP, }
        r.via(a.net, (u * STEP, v * STEP))
        break
      }
    }
  }
}
