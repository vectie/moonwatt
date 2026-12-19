///|
/// Exact point-to-capsule centreline distance in µm. No raster inflation
/// at an oblique trace. Used on both sides of the board for each barrel.
fn to_segment(t : @t1.Track, x : Int32, y : Int32) -> Double {
  let dx = (t.u - t.x).to_double()
  let dy = (t.v - t.y).to_double()
  let u = (x - t.x).to_double()
  let v = (y - t.y).to_double()
  let len = dx * dx + dy * dy
  let k = if len == 0.0 {
    0.0
  } else {
    ((u * dx + v * dy) / len).min(1.0).max(0.0)
  }
  let a = u - k * dx
  let b = v - k * dy
  (a * a + b * b).sqrt()
}

///|
/// Check a proposed circle against all lands, including NC balls, plated
/// contacts and rear passives. The annulus, not just the hole, must clear
/// even the same-net land. A lead may touch its own net on its own face.
fn h_clear(
  r : Router,
  net : String,
  layer : String,
  x : Int32,
  y : Int32,
  radius : Int32,
  same~ : Int32 = 0,
) -> Bool {
  let drill = layer == "via"
  for p in r.parts {
    if (p.x - x).abs() > p.w / 2 + 2000 || (p.y - y).abs() > p.h / 2 + 2000 {
      continue
    }
    for a in p.pads {
      if !drill &&
        (a.net == net || (a.drill == 0 && @opt.rear(p) != (layer == "B.Cu"))) {
        continue
      }
      let circle = p.footprint == "FTG256"
      let dx = ((a.x - x).abs() - (if circle { 0 } else { a.w / 2 })).max(0)
      let dy = ((a.y - y).abs() - (if circle { 0 } else { a.h / 2 })).max(0)
      let limit = (if drill && same > 0 && a.net == net {
          same
        } else {
          radius + 100
        }) +
        (if circle { a.w / 2 } else { 0 })
      if dx < limit && dy < limit && dx * dx + dy * dy < limit * limit {
        return false
      }
    }
  }
  for t in r.traces {
    if t.layer != "via" && !drill && t.layer != layer {
      continue
    }
    if t.net == net && !(t.layer == "via" && drill) {
      continue
    }
    let margin = radius + t.width / 2 + 100
    if x < t.x.min(t.u) - margin ||
      x > t.x.max(t.u) + margin ||
      y < t.y.min(t.v) - margin ||
      y > t.y.max(t.v) + margin {
      continue
    }
    if to_segment(t, x, y) + 0.0001 < margin.to_double() {
      return false
    }
  }
  true
}

///|
/// Reject a candidate near a signal where a new power antipad could
/// remove reference copper. Sample new, short leads with extra margin
/// covering half the largest sample spacing. KiCad rechecks all segments.
fn h_lead_clear(
  r : Router,
  net : String,
  layer : String,
  start : XY,
  end : XY,
  width : Int32,
) -> Bool {
  let n = 1 + ((start.0 - end.0).abs() + (start.1 - end.1).abs()) / 40
  for i in 0..<=n {
    let x = start.0 + (end.0 - start.0) * i / n
    let y = start.1 + (end.1 - start.1) * i / n
    if !h_clear(r, net, layer, x, y, width / 2 + 22) {
      return false
    }
  }
  true
}
