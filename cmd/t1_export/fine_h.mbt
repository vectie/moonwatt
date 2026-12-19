///|
/// Extend the original via contact to an unused site under the package.
/// The MCU-to-capacitor connection stays intact even when shared. Leave
/// the ESP exposed pad and the three inductor output barrels in place.
fn Router::fine_drops(r : Router, budget : Double, reverse : Bool) -> Unit {
  let mut left = budget
  let count = r.traces.length()
  for pass in [0, 1] {
    for j in 0..<count {
      let i = if reverse { count - 1 - j } else { j }
      let v = r.traces[i]
      if v.layer != "via" || @opt.is_signal(v.net) || v.net == "GND" {
        continue
      }
      let owners = r.parts.filter(p => @opt.crosses_land(v, p))
      guard owners is [p] else { continue }
      let mcu = p.footprint == "LQFP64"
      if pass == 0 && !mcu {
        continue
      }
      if pass == 1 &&
        !["Test", "1206", "0805", "0402", "QFN56_EP"].contains(p.footprint) {
        continue
      }
      if p.group == "Buck" ||
        p.group == "Rear FPGA bypass" ||
        p.group == "RF feed" {
        continue
      }
      let layer = if @opt.rear(p) { "B.Cu" } else { "F.Cu" }
      let mut stub = None
      let mut shared = false
      for k, t in r.traces {
        if t.net != v.net || t.layer == "via" || to_segment(t, v.x, v.y) > 310.0 {
          continue
        }
        if t.layer != layer {
          shared = true
          break
        }
        if (t.u, t.v) == (v.x, v.y) && @opt.length(t) <= 0.95 && stub is None {
          stub = Some(k)
        }
      }
      if shared {
        continue
      }
      let start = match stub {
        Some(k) => (r.traces[k].x, r.traces[k].y)
        None => (v.x, v.y)
      }
      let old = match stub {
        Some(k) => @opt.length(r.traces[k])
        None => 0.0
      }
      let width = match stub {
        Some(k) => r.traces[k].width
        None => if mcu { 180 } else { 220 }
      }
      let other = { ..r, traces: r.traces.filter(t => t != v), }
      for
        d in [
          600, 700, 750, 800, 850, 900, 950, 1000, 1050, 1100, 1150, 1200, 1250,
        ] {
        if d.to_double() / 1000 > left + old {
          break
        }
        let mut found = false
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
          let x = start.0 + d * dx
          let y = start.1 + d * dy
          if !h_clear(other, v.net, "via", x, y, 200) ||
            other.traces.any(t => {
              @opt.is_signal(t.net) && to_segment(t, x, y) < 480.0
            }) ||
            !h_lead_clear(other, v.net, layer, start, (x, y), width) {
            continue
          }
          let lead : @t1.Track = {
            net: v.net,
            layer,
            x: start.0,
            y: start.1,
            u: x,
            v: y,
            width,
          }
          if stub is Some(k) {
            r.traces[k] = lead
          } else {
            r.traces.push(lead)
          }
          r.traces[i] = { ..v, x, y, u: x, v: y, }
          found = true
          left -= @opt.length(lead) - old
          break
        }
        if found {
          break
        }
      }
    }
  }
}

///|
/// Shorten the outer row of staggered socket escapes only when a single
/// straight lead terminates at the barrel. Do not move a signal return.
fn Router::stagger_h(r : Router) -> Unit {
  for i, t in r.traces {
    if t.net != "GND" ||
      t.layer != "F.Cu" ||
      t.y != t.v ||
      (t.x - t.u).abs() != 1800 ||
      ![13450, 16550, 56450, 59550, 12950, 16050].contains(t.x) {
      continue
    }
    guard r.traces.search_by(v => {
        v.layer == "via" && v.net == "GND" && v.x == t.u && v.y == t.v
      })
      is Some(j) else {
      continue
    }
    let v = r.traces[j]
    if r.traces.any(s => {
        (s != t && s != v && s.net == "GND" && to_segment(s, v.x, v.y) < 400.0) ||
        (@opt.is_signal(s.net) && to_segment(s, v.x, v.y) < 1900.0)
      }) {
      continue
    }
    let x = if t.u > t.x { t.x + 1400 } else { t.x - 1400 }
    let other = { ..r, traces: r.traces.filter(s => s != v), }
    if h_clear(other, "GND", "via", x, v.y, 200) {
      r.traces[i] = { ..t, u: x, }
      r.traces[j] = { ..v, x, u: x, }
    }
  }
}
