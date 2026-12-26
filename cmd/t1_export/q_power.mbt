///|
/// The P inner branches share a diagonal and the two U216 fanouts
/// overlap at the pad. Keep a single conductor for each intersection.
/// Feed the contact bank from the switch via, leaving the PD monitor
/// attached to the same seven barrels.
fn q_power(h : Geometry) -> Geometry raise {
  let u = "VBUS_TYPEC0"
  let t = h.traces.filter(q => q.net == u)
  let trunk = p_branch(t, "In3.Cu", (11760, 67840), (4320, 69920))
  let duplicate = p_branch(t, "B.Cu", (12000, 67280), (12000, 66720))
  guard trunk.length() == 3 &&
    duplicate.length() == 1 &&
    t.contains(o_via(u, 10000, 70480)) &&
    t.any(v => {
      v.layer == "In3.Cu" &&
      v.u == 10000 &&
      v.v == 69600 &&
      to_segment(v, 11760, 67840) < 0.001
    }) &&
    t.any(v => {
      v.layer == "B.Cu" &&
      v.x == 12000 &&
      v.y == 67280 &&
      v.v == 66560 &&
      v.u == 12000
    }) else {
    fail("Expected shared monitor tap")
  }
  let core = e_box(h, 8100, 69440, 6700, 9200)
  let mut best = 1.0e9
  let mut win = None
  let widths = [
    620, 560, 500, 440, 400, 360, 320, 280, 250, 220, 200, 180, 160, 140, 120,
  ]
  fn widen(q : @t1.Track) {
    for w in widths {
      let a = { ..q, width: w, }
      if w > q.width && e_clear(core, a) {
        return a
      }
    }
    q
  }
  for j in 1..<=6 {
    let y = 69920 + j * RS
    let feed = o_chain(
      u,
      "In3.Cu",
      [
        (10000, 70480),
        (10000 - 70480 + y, y),
        (4320 + y - 69920, y),
        (4320, 69920),
      ],
      120,
    ).map(widen)
    if !feed.all(z => e_clear(core, z)) {
      continue
    }
    let cost = feed.fold(init=0.0, (d, s) => {
      d + @opt.length(s) / s.width.to_double()
    })
    if cost < best {
      best = cost
      win = Some(feed)
    }
  }
  guard win is Some(feed) else { fail("No VBUS spine") }
  let wires = h.traces
    .filter(z => !duplicate.contains(z) && !trunk.contains(z))
    .map(z => {
      if z.net != u || z.layer == "via" {
        return z
      }
      if z.layer == "B.Cu" && z.y >= 70480 && z.y <= 73520 {
        return widen(z)
      }
      if z.layer == "In3.Cu" && (z.x == 4320 || z.x == 10000) {
        return widen(z)
      }
      if z.layer == "F.Cu" ||
        (z.layer == "B.Cu" && z.x <= 4720 && z.y >= 67440 && z.y <= 69280) {
        return widen(z)
      }
      z
    })
  { ..h, traces: wires + feed, }
}
