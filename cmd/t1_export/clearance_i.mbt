///|
/// Both outside faces and plated holes. Coordinates in µm, clearance
/// measured to the copper (including unused lands), not the drill.
fn i_land_gap(p : @t1.Part, a : @t1.Pad, x : Int32, y : Int32) -> Double {
  let circle = p.footprint == "FTG256"
  let dx = ((a.x - x).abs() - (if circle { 0 } else { a.w / 2 }))
    .max(0)
    .to_double()
  let dy = ((a.y - y).abs() - (if circle { 0 } else { a.h / 2 }))
    .max(0)
    .to_double()
  (dx * dx + dy * dy).sqrt() - (if circle { a.w / 2 } else { 0 }).to_double()
}

///|
fn i_conflicts(
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
) -> Array[@opt.WidthConflict] {
  let out : Array[@opt.WidthConflict] = []
  for i, t in ts {
    if t.layer != "via" {
      continue
    }
    fn check(pad : String, distance : Double) -> Unit {
      let gap = (distance + 0.00001).floor().to_int() - 225
      if gap < 100 {
        out.push({ net: t.net, x: t.x, y: t.y, pad, gap_um: gap, })
      }
    }
    for p in ps {
      for a in p.pads {
        if a.net != t.net &&
          (a.x - t.x).abs() < a.w / 2 + 325 &&
          (a.y - t.y).abs() < a.h / 2 + 325 {
          check(p.id + ":" + a.id, i_land_gap(p, a, t.x, t.y))
        }
      }
    }
    for j, s in ts {
      if s.net == t.net || (s.layer == "via" && j <= i) {
        continue
      }
      let gap = to_segment(s, t.x, t.y) -
        (if s.layer == "via" { 225 } else { s.width / 2 }).to_double()
      if gap < 325.0 {
        check("\{s.net} \{s.layer} \{s.x},\{s.y}→\{s.u},\{s.v}", gap)
      }
    }
  }
  out
}

///|
/// Search the solder-free corridors between the BGA lands. Clear the
/// annulus on both faces, even on the same net. Recheck the moved leads
/// and the whole assembly independently after refill.
fn Router::legalize_bga(r : Router) -> Unit {
  for c in i_conflicts(r.parts, r.traces) {
    if !c.pad.has_prefix("U22:") {
      continue
    }
    let old = (c.x, c.y)
    let other = {
      ..r,
      traces: r.traces.filter(t => t.layer != "via" || (t.x, t.y) != old),
    }
    if other.traces.length() == r.traces.length() {
      continue
    }
    let mut best = None
    let mut d = 1000000
    for dx in -10..<=10 {
      for dy in -10..<=10 {
        let m = dx * dx + dy * dy
        if m >= d {
          continue
        }
        let x = c.x + dx * 25
        let y = c.y + dy * 25
        if h_clear(other, c.net, "via", x, y, 225) {
          best = Some((x, y))
          d = m
        }
      }
    }
    if best is Some(at) {
      r.shift_i(old, at)
    }
  }
}
