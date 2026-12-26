///|
/// Reuse a free return only if it has no surface lead and every existing
/// barrel keeps its nearest ground distance, including supply vias.
fn o_spare(
  h : Geometry,
  base : Geometry,
  around? : (Int32, Int32),
) -> Geometry raise {
  let all = h.traces.filter(t => t.layer == "via")
  let grounds = all.filter(t => t.net == "GND")
  let signals = all.filter(t => t.net != "GND")
  if all.length() <= base.traces.filter(q => q.layer == "via").length() {
    return h
  }
  let removed = base.traces.filter(t => {
    t.net == "GND" && t.layer == "via" && !grounds.contains(t)
  })
  let reserved = Set([])
  for t in signals {
    if @opt.nearest_ground(t, h.parts, grounds) is Some((x, y, _)) {
      reserved.insert((x, y))
    }
  }
  let mut best = 1.0e9
  let mut win = None
  for t in grounds {
    if (t.width != 400 && !(around is Some(_) && t.width == 450)) ||
      reserved.contains((t.x, t.y)) ||
      h.traces.any(q => {
        q.net == "GND" &&
        q.layer != "via" &&
        to_segment(q, t.x, t.y) < (q.width / 2 + 240).to_double()
      }) ||
      h.parts.any(p => {
        p.pads.any(a => a.net == "GND" && i_land_gap(p, a, t.x, t.y) < 240)
      }) {
      continue
    }
    let gap = @opt.reference_gap(t, h.parts, grounds.filter(q => q != t)).unwrap_or(
      99,
    )
    let d = if around is Some((x, y)) {
      @opt.distance(t.x, t.y, x, y)
    } else {
      removed.fold(init=1.0e6, (m, q) => {
        m.min(@opt.distance(t.x, t.y, q.x, q.y))
      })
    }
    if (around is None || (d < 25 && gap < 1)) &&
      gap < 1.5 &&
      d + gap * 4 < best {
      best = d + gap * 4
      win = Some(t)
    }
  }
  guard win is Some(t) else { fail("No free local stitch") }
  { ..h, traces: h.traces.filter(q => q != t), }
}
