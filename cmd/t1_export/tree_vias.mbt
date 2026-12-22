///|
/// Move a signal barrel together with both incident legs. Only two-terminal
/// nets with an unbranched transition are eligible. Never move a return,
/// a plane connection, a via in pad, or the endpoint of a tuned channel.
fn tree_vias(r : Router, active : Array[String], cfg : TreeSpec) -> Int32 {
  let mut moved = 0
  for i, t in r.traces {
    if t.layer != "via" || !active.contains(t.net) {
      continue
    }
    let pins : Array[@t1.Pad] = []
    for p in r.parts {
      pins.append(p.pads.filter(a => a.net == t.net))
    }
    let keep = t.width / 2 + 10
    if pins.length() != 2 ||
      pins.any(a => {
        (a.x - t.x).abs() < a.w / 2 + keep && (a.y - t.y).abs() < a.h / 2 + keep
      }) {
      continue
    }
    let ends = []
    let mut branch = false
    for j, b in r.traces {
      if i == j || b.net != t.net {
        continue
      }
      if (b.x, b.y) == (t.x, t.y) || (b.u, b.v) == (t.x, t.y) {
        ends.push(j)
      } else if to_segment(b, t.x, t.y) <
        ((b.width + t.width) / 2 + 10).to_double() {
        branch = true
      }
    }
    guard !branch && ends is [first, second] else { continue }
    let a = r.traces[first]
    let b = r.traces[second]
    if a.layer == b.layer || a.layer == "via" || b.layer == "via" {
      continue
    }
    fn leg(l : @t1.Track, x : Int32, y : Int32) -> @t1.Track {
      if (l.x, l.y) == (t.x, t.y) {
        { ..l, x, y, }
      } else {
        { ..l, u: x, v: y, }
      }
    }
    let limit = cfg.return_um.to_double() / 1000
    let prior = @opt.reference_gap(t, r.parts, r.traces).unwrap_or(999.0)
    let mut best = @opt.length(a) + @opt.length(b)
    let mut best_gap = prior
    let sites = []
    for dx in -4..<=4 {
      for dy in -4..<=4 {
        if dx != 0 || dy != 0 {
          sites.push((t.x + dx * 80, t.y + dy * 80, t.width))
        }
      }
    }
    // Also try the cardinal points of the closest ground's allowed
    // radius. The 400 and 450 µm options share the same 200 µm drill.
    if prior > limit &&
      @opt.nearest_ground(t, r.parts, r.traces) is Some((u, v, _)) {
      for (dx, dy) in [(1, 0), (0, 1), (-1, 0), (0, -1)] {
        let x = u + dx * cfg.return_um
        let y = v + dy * cfg.return_um
        if (x - t.x).abs().max((y - t.y).abs()) <= 320 {
          sites.push((x, y, t.width))
          sites.push((x, y, 400))
        }
      }
    }
    for (x, y, width) in sites {
      let a1 = leg(a, x, y)
      let b1 = leg(b, x, y)
      let cost = @opt.length(a1) + @opt.length(b1)
      if cost + 0.001 >= best ||
        @opt.length(a1) < 0.16 ||
        @opt.length(b1) < 0.16 ||
        x < 700 ||
        x > r.width - 700 ||
        y < 700 ||
        y > r.height - 700 {
        continue
      }
      let hole = { ..t, x, y, u: x, v: y, width, }
      let gap = @opt.reference_gap(hole, r.parts, r.traces).unwrap_or(999.0)
      if gap > limit ||
        gap > best_gap ||
        r.parts.any(p => {
          copper_on_body(
            p,
            hole,
            clearance=if width < t.width { 100 } else { 110 },
          ) ||
          copper_on_body(p, a1, rounded=true) ||
          copper_on_body(p, b1, rounded=true)
        }) ||
        r.traces.any(z => {
          z != r.traces[i] &&
          (
            foreign_touch(hole, z) ||
            foreign_touch(a1, z) ||
            foreign_touch(b1, z)
          )
        }) {
        continue
      }
      r.traces[i] = hole
      r.traces[first] = a1
      r.traces[second] = b1
      best = cost
      best_gap = gap
    }
    if r.traces[i] != t {
      moved += 1
    }
  }
  moved
}
