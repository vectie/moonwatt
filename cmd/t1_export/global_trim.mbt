///|
/// A contraction is legal only for a degree-two join. Do not touch a
/// length-tuned path, switch node or RF match. Reject chords crossing any
/// pad, third branch or unrelated copper. A collinear merge adds no copper.
fn global_trim(r : Router, reach~ : Int32 = 4200, only~ : String = "") -> Unit {
  for _ in 0..<6 {
    let ends : Map[(String, Int32, Int32), Array[Int32]] = Map([])
    let nets : Map[String, Array[Int32]] = Map([])
    for i, t in r.traces {
      if !nets.contains(t.net) {
        nets[t.net] = []
      }
      nets[t.net].push(i)
      if t.layer == "via" ||
        (only != "" && t.net != only) ||
        s_monitored(t.net) ||
        t.net.has_prefix("FP") ||
        t.net.has_prefix("RF") ||
        t.net.has_prefix("SW") ||
        t.net.has_prefix("FB") ||
        ["XN", "XP"].contains(t.net) {
        continue
      }
      for k in [(t.layer, t.x, t.y), (t.layer, t.u, t.v)] {
        if !ends.contains(k) {
          ends[k] = []
        }
        ends[k].push(i)
      }
    }
    let mut changed = false
    for i, a in r.traces {
      if a.layer == "retired" {
        continue
      }
      for (x, y, u, v) in [(a.x, a.y, a.u, a.v), (a.u, a.v, a.x, a.y)] {
        guard ends.get((a.layer, x, y)) is Some([first, last]) && i == first else {
          continue
        }
        let b = r.traces[last]
        if a.net != b.net || a.width != b.width || a.layer != b.layer {
          continue
        }
        let (cx, cy) = if b.x == x && b.y == y {
          (b.u, b.v)
        } else if b.u == x && b.v == y {
          (b.x, b.y)
        } else {
          continue
        }
        if (cx, cy) == (u, v) {
          continue
        }
        let line = { ..a, x: u, y: v, u: cx, v: cy, }
        let straight = to_segment(line, x, y) < 0.00001
        if !straight {
          if (u - cx).abs().max((v - cy).abs()) > reach ||
            @opt.length(line) + 0.02 >= @opt.length(a) + @opt.length(b) ||
            nets[a.net].any(k => {
              k != i &&
              k != last &&
              (r.traces[k].layer == a.layer || r.traces[k].layer == "via") &&
              to_segment(r.traces[k], x, y) <
              (a.width + r.traces[k].width).to_double() / 2 + 10
            }) ||
            r.parts.any(p => {
              p.pads.any(q => {
                q.net == a.net &&
                i_land_gap(p, q, x, y) < (a.width / 2 + 50).to_double()
              })
            }) ||
            r.traces.any(t => foreign_touch(line, t)) ||
            r.parts.any(p => copper_on_body(p, line)) {
            continue
          }
        }
        r.traces[i] = line
        r.traces[last] = { ..b, layer: "retired", }
        changed = true
        break
      }
    }
    r.traces.retain(t => t.layer != "retired")
    if !changed {
      break
    }
  }
}

///|
fn global_returns(
  r : Router,
  spec : @compiler.Spec,
  additional~ : Set[String] = Set([]),
) -> Unit {
  let vias = r.traces.filter(t => {
    t.layer == "via" &&
    (
      spec.signals.contains(t.net) ||
      @opt.can_control(t.net) ||
      additional.contains(t.net)
    )
  })
  for t in vias {
    if @opt.reference_gap(t, r.parts, r.traces).unwrap_or(999.0) <= 1.5 {
      continue
    }
    let mut done = false
    for radius in 6..<=18 {
      for dx in -radius..<=radius {
        for dy in [-radius, radius] {
          for (i, j) in [(dx, dy), (dy, dx)] {
            let x = t.x + i * 80
            let y = t.y + j * 80
            if i * i + j * j > 350 ||
              done ||
              !h_clear(r, "GND", "via", x, y, 230) {
              continue
            }
            r.traces.push({ ..t, x, y, u: x, v: y, net: "GND", width: 400, })
            done = true
          }
        }
      }
      if done {
        break
      }
    }
    if !done {
      println("No free return slot \{t.net} at \{t.x},\{t.y}")
    }
  }
}
