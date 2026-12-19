///|
/// Inspect one-leg plane connections. A branch or a parallel bank is never
/// detached. Guard both sides when moving a through barrel.
fn Router::shorten_drops(r : Router) -> Unit {
  let count = r.traces.length()
  let changes = r.traces.filter(t => t.layer == "via" && @opt.is_signal(t.net))
  for i in 0..<count {
    let v = r.traces[i]
    if v.layer != "via" ||
      @opt.is_signal(v.net) ||
      !["GND", "LOGIC33", "FP33", "FP10", "FP18", "AUX5", "RT5"].contains(v.net) {
      continue
    }
    if v.net == "GND" &&
      changes.any(t => @opt.distance(t.x, t.y, v.x, v.y) <= 1.86) {
      continue
    }
    let mut stub = -1
    let mut occupied = false
    for j, t in r.traces {
      if t.net != v.net || t.layer == "via" || !near_track(t, v.x, v.y, 200) {
        continue
      }
      if t.u == v.x && t.v == v.y && stub < 0 {
        stub = j
      } else {
        occupied = true
        break
      }
    }
    if occupied {
      continue
    }
    let lead = if stub < 0 { v } else { r.traces[stub] }
    if stub >= 0 && @opt.length(lead) < 0.5 && v.net != "GND" {
      continue
    }
    let mut source : (@t1.Part, @t1.Pad)? = None
    for p in r.parts {
      for a in p.pads {
        if a.net != v.net {
          continue
        }
        if (a.x - lead.x).abs() <= a.w / 2 &&
          (a.y - lead.y).abs() <= a.h / 2 &&
          (stub < 0 || @opt.rear(p) == (lead.layer == "B.Cu")) {
          if source is Some(_) {
            occupied = true
          }
          source = Some((p, a))
        } else if (a.x - v.x).abs() < a.w / 2 + 200 &&
          (a.y - v.y).abs() < a.h / 2 + 200 {
          occupied = true
        }
      }
    }
    guard !occupied && source is Some((p, a)) else { continue }
    if a.drill > 0 ||
      p.footprint == "ELF_100" ||
      p.footprint == "L3030" ||
      p.footprint == "QFN56_EP" ||
      p.group == "Buck" ||
      (p.group.has_prefix("Rear CAN") && p.id.has_prefix("C")) {
      continue
    }
    if stub < 0 && v.net != "GND" {
      continue
    }
    if stub >= 0 &&
      r.traces.any(t => {
        t.net == v.net &&
        t.layer == lead.layer &&
        t != lead &&
        (near_track(lead, t.x, t.y, 100) || near_track(lead, t.u, t.v, 100))
      }) {
      continue
    }
    let w = if stub >= 0 {
      lead.width
    } else if p.footprint == "LQFP64" {
      120
    } else {
      220
    }
    let layer = if @opt.rear(p) { "B.Cu" } else { "F.Cu" }
    let detached = { ..r, traces: r.traces.filter(t => t != v), }
    let mask = detached.block(v.net, w, stitch=true)
    let l = if layer == "B.Cu" { 1 } else { 0 }
    let mut best = if @opt.crosses_land(v, p) && v.net == "GND" {
      1.24
    } else if stub >= 0 {
      @opt.length(lead)
    } else {
      continue
    }
    let mut site = None
    for
      (dx, dy) in [
        (1, 0),
        (-1, 0),
        (0, -1),
        (0, 1),
        (1, 1),
        (-1, -1),
        (-1, 1),
        (1, -1),
      ] {
      for k in 0..<=6 {
        let x = near(a.x) + k * dx
        let y = near(a.y) + k * dy
        if mask.trace[index(x, y, l)] ||
          (
            k > 0 &&
            (mask.trace[index(x - dx, y, l)] || mask.trace[index(x, y - dy, l)])
          ) {
          break
        }
        let d = @opt.distance(lead.x, lead.y, x * STEP, y * STEP)
        if d >= best {
          break
        }
        if mask.drill[index(x, y, 0)] {
          continue
        }
        if v.net != "GND" &&
          changes.any(t => @opt.distance(t.x, t.y, x * STEP, y * STEP) < 0.80) {
          continue
        }
        best = d
        site = Some((x * STEP, y * STEP))
      }
    }
    if site is Some((x, y)) {
      r.traces[i] = { ..v, x, y, u: x, v: y, }
      if stub < 0 {
        r.line(v.net, layer, (lead.x, lead.y), (x, y), w)
      } else {
        r.traces[stub] = { ..lead, u: x, v: y, }
      }
    }
  }
}

///|
fn near_track(t : @t1.Track, x : Int32, y : Int32, extra : Int32) -> Bool {
  let margin = t.width / 2 + extra
  x >= t.x.min(t.u) - margin &&
  x <= t.x.max(t.u) + margin &&
  y >= t.y.min(t.v) - margin &&
  y <= t.y.max(t.v) + margin
}
