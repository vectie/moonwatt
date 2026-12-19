///|
/// Replace two adjacent segments with a clear chord only at a free
/// degree-two bend. Never bypass a land, a tee or a layer change.
fn Router::tidy_j(r : Router) -> Unit {
  let nets = [
    "A_TX", "A_RX", "RK_TX", "RK_RX", "AB", "BA", "IMU_CS", "IMU_SCK", "IMU_MISO",
    "IMU_MOSI", "A_EVENT", "B_EVENT", "MON_TX", "OBS_CS", "TICK", "OBS_A", "OBS_B",
    "OBS_TICK", "PROGRAM_B", "TMS", "TCK", "TDO", "TDI", "DONE", "INIT_B", "A_RST",
    "B_RST", "STB1", "STB0", "STB2", "STB3", "STB4", "STB5",
  ]
  for _ in 0..<4 {
    let mut changed = false
    for a in r.traces {
      if !nets.contains(a.net) || a.layer == "via" {
        continue
      }
      for (x, y, u, v) in [(a.x, a.y, a.u, a.v), (a.u, a.v, a.x, a.y)] {
        let adjacent = r.traces.filter(s => {
          s.net == a.net &&
          (s.layer == a.layer || s.layer == "via") &&
          to_segment(s, x, y) < 1.0
        })
        if adjacent.length() != 2 {
          continue
        }
        let b = if adjacent[0] == a { adjacent[1] } else { adjacent[0] }
        if b.layer != a.layer || a.width != b.width {
          continue
        }
        let at = if (b.x, b.y) == (x, y) {
          (b.u, b.v)
        } else if (b.u, b.v) == (x, y) {
          (b.x, b.y)
        } else {
          continue
        }
        if at == (u, v) ||
          @opt.distance(u, v, at.0, at.1) + 0.01 >=
          @opt.length(a) + @opt.length(b) {
          continue
        }
        if r.parts.any(p => {
            p.pads.any(pad => {
              pad.net == a.net && i_land_gap(p, pad, x, y) < 75.0
            })
          }) {
          continue
        }
        let window = {
          ..r,
          traces: r.traces.filter(t => {
            (t.layer == "via" || t.layer == a.layer) &&
            t.x.min(t.u) < u.max(at.0) + 700 &&
            t.x.max(t.u) > u.min(at.0) - 700 &&
            t.y.min(t.v) < v.max(at.1) + 700 &&
            t.y.max(t.v) > v.min(at.1) - 700
          }),
        }
        if h_lead_clear(window, a.net, a.layer, (u, v), at, a.width) {
          r.traces[r.traces.search(a).unwrap()] = {
            ..a,
            x: u,
            y: v,
            u: at.0,
            v: at.1,
          }
          r.traces[r.traces.search(b).unwrap()] = { ..b, layer: "retired", }
          changed = true
          break
        }
      }
    }
    r.traces.retain(s => s.layer != "retired")
    if !changed {
      break
    }
  }
  // Terminate a dead end in its SMD copper, with >=105 µm overlap.
  // Never change width, a switching node, a ball, or a through contact.
  for i, t in r.traces {
    if t.layer == "via" ||
      t.net.has_prefix("SW") ||
      (@opt.is_signal(t.net) && !nets.contains(t.net)) {
      continue
    }
    fn clip(x : Int32, y : Int32, u : Int32, v : Int32) -> XY {
      if r.traces.any(s => s.net == t.net && s != t && to_segment(s, x, y) < 1.0) {
        return (x, y)
      }
      for p in r.parts {
        if j_layer(p) != t.layer || p.footprint == "FTG256" {
          continue
        }
        for a in p.pads {
          if a.net != t.net ||
            a.drill != 0 ||
            i_land_gap(p, a, x, y) > 0.0 ||
            i_land_gap(p, a, u, v) < 110.0 {
            continue
          }
          let dx = u - x
          let dy = v - y
          let n = dx.abs().max(dy.abs())
          let mut step = 0
          while step + 10 < n &&
                (x + dx * (step + 10) / n - a.x).abs() <= a.w / 2 - 105 &&
                (y + dy * (step + 10) / n - a.y).abs() <= a.h / 2 - 105 {
            step += 10
          }
          return (x + dx * step / n, y + dy * step / n)
        }
      }
      (x, y)
    }
    let (x, y) = clip(t.x, t.y, t.u, t.v)
    let (u, v) = clip(t.u, t.v, t.x, t.y)
    r.traces[i] = { ..t, x, y, u, v, }
  }
}
