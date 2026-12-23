///|
/// Move an existing bend before adding any compensation. Only two-terminal
/// joins are eligible. Check both P/N endpoints including both Type C forks.
fn g_timing(g : Geometry, b : FGroup, direct : Set[String]) -> Geometry raise {
  let mut current = g
  fn difference(h : Geometry) -> Double raise {
    let mut worst = 0.0
    for k in b.keys {
      let p = e_pair(h, k, direct)
      let delta = p.legs[0].mm - p.legs[1].mm
      if delta.abs() > worst.abs() {
        worst = delta
      }
    }
    worst
  }
  let mut delta = difference(g)
  for _ in 0..<12 {
    if delta.abs() <= 0.085 {
      break
    }
    let mut improve = 0.02
    let mut best = None
    for id, t in current.traces {
      if !b.nets.contains(t.net) || t.layer == "via" {
        continue
      }
      let dx = (t.u - t.x).clamp(min=-1, max=1)
      let dy = (t.v - t.y).clamp(min=-1, max=1)
      for sign in [-1, 1] {
        for step in 1..<=24 {
          let d = step * sign
          guard e_bend_shift(current, id, dx, dy, (t.x, t.y), d)
            is Some((i, a, p)) &&
            e_bend_shift(current, id, dx, dy, (t.u, t.v), d) is Some((j, c, q)) else {
            if step > 1 {
              break
            }
            continue
          }
          if (q.0 - p.0) * dx + (q.1 - p.1) * dy < RS {
            break
          }
          let mid = { ..t, x: p.0, y: p.1, u: q.0, v: q.1, }
          let old = @opt.length(t) +
            @opt.length(current.traces[i]) +
            @opt.length(current.traces[j])
          let gain = @opt.length(mid) + @opt.length(a) + @opt.length(c) - old
          if delta.abs() -
            (delta + (if t.net.has_suffix("_P") { gain } else { -gain })).abs() <=
            improve {
            continue
          }
          if !e_clear(current, mid) ||
            !e_clear(current, a) ||
            !e_clear(current, c) {
            continue
          }
          let next = current.traces.copy()
          next[i] = a
          next[j] = c
          next[id] = mid
          let h = { ..current, traces: next, }
          let n = difference(h) catch { _ => continue }
          if delta.abs() - n.abs() > improve {
            improve = delta.abs() - n.abs()
            best = Some((h, n))
          }
        }
      }
    }
    guard best is Some((newboard, n)) else { break }
    current = newboard
    delta = n
  }
  current
}
