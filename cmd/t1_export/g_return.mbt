///|
/// A straight approach on both faces of a barrel can often slide along
/// the trace. Preserve the length, layer order and via count.
fn g_slide(h : Geometry) -> Geometry raise {
  let targets = high_repairs(h)
  let bores = g_bores(h)
  let mut g = h
  for i, t in h.traces {
    if t.layer != "via" ||
      !targets.contains(t.net) ||
      @opt.reference_gap(t, g.parts, g.traces).unwrap_or(999.0) <= 1.5 {
      continue
    }
    let legs = []
    for j, q in g.traces {
      if q.net == t.net &&
        q.layer != "via" &&
        ((q.x, q.y) == (t.x, t.y) || (q.u, q.v) == (t.x, t.y)) {
        legs.push(j)
      }
    }
    guard legs is [a, b] else { continue }
    let span = bores.iter().find_first(z => z.index == i)
    let layers = match span {
      Some(b) if b.first == 1 => ["F.Cu", "In2.Cu"]
      Some(_) => ["B.Cu", "In3.Cu"]
      _ => ["F.Cu", "B.Cu", "In2.Cu", "In3.Cu"]
    }
    let fixed = g.traces.filter(q => {
      q != t && (q.layer == "via" || layers.contains(q.layer))
    })
    let parts = g.parts.filter(p => {
      layers.contains(if @opt.rear(p) { "B.Cu" } else { "F.Cu" }) ||
      p.pads.any(l => l.drill > 0)
    })
    fn slide_end(q : @t1.Track, x : Int32, y : Int32) -> @t1.Track {
      if (q.x, q.y) == (t.x, t.y) {
        { ..q, x, y, }
      } else {
        { ..q, u: x, v: y, }
      }
    }
    let one = g.traces[a]
    let two = g.traces[b]
    let mut best = 1.48
    let mut result = None
    for dx in -12..<=12 {
      for dy in -12..<=12 {
        let x = t.x + dx * RS
        let y = t.y + dy * RS
        let c = slide_end(one, x, y)
        let d = slide_end(two, x, y)
        if (k_sum([c, d]) - k_sum([one, two])).abs() > 0.00001 ||
          [c, d].any(q => {
            let u = (q.x - q.u).abs()
            let v = (q.y - q.v).abs()
            u.max(v) < RS || (u * v != 0 && u != v)
          }) {
          continue
        }
        let via = { ..t, x, y, u: x, v: y, }
        let gap = @opt.reference_gap(via, g.parts, g.traces).unwrap_or(999.0)
        if gap > best ||
          fixed.any(q => foreign_touch(via, q, clearance=101)) ||
          parts.any(p => copper_on_body(p, via, rounded=true, clearance=105)) ||
          !e_clear(g, c) ||
          !e_clear(g, d) {
          continue
        }
        best = gap
        result = Some((via, c, d))
      }
    }
    if result is Some((v, c, d)) {
      let trace = g.traces.copy()
      trace[i] = v
      trace[a] = c
      trace[b] = d
      g = { ..g, traces: trace, }
      println("shift " + t.net + " to " + pos(v.x, v.y) + " gap " + r_fmt(best))
    }
  }
  g
}

///|
/// Use finer spacing for a local reference stitch, preserving the
/// 400 µm land, plated drill and copper separation on all six foils.
fn g_stitch(g : Geometry) -> Geometry {
  let targets = high_repairs(g)
  let mut board = g
  for t in g.traces {
    if t.layer != "via" ||
      !targets.contains(t.net) ||
      @opt.reference_gap(t, board.parts, board.traces).unwrap_or(999.0) <= 1.5 {
      continue
    }
    let region = e_box(board, t.x, t.y, 4800, 4800)
    let r = k_router(region)
    let mut best = 1475 * 1475
    let mut found = None
    for dx in -147..<=147 {
      for dy in -147..<=147 {
        let d = (dx * dx + dy * dy) * 100
        if d > best || d < 500 * 500 {
          continue
        }
        let x = t.x + dx * 10
        let y = t.y + dy * 10
        if h_clear(r, "GND", "via", x, y, 205) &&
          !region.parts.any(p => {
            p.pads.any(land => land.drill > 0 && i_land_gap(p, land, x, y) < 401)
          }) {
          found = Some({ ..t, x, y, u: x, v: y, width: 400, net: "GND", })
          best = d
        }
      }
    }
    if found is Some(v) {
      println("fine ground " + t.net + " " + pos(v.x, v.y))
      board = { ..board, traces: board.traces + [v], }
    }
  }
  board
}
