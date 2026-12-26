///|
/// Enumerate fixed-plane compensations in integral grid units. Only a
/// waypoint giving exactly the requested signed length proceeds to DRC.
fn o_trim(
  g : Geometry,
  n : String,
  delta : Int32,
  emit : (Array[@t1.Track]) -> Unit,
) -> Unit {
  let runs = g_runs(g, n)
  let base = runs.flatten()
  let area = f_local(g, base)
  let mut count = 0
  for path in runs {
    for i, t in path {
      if t.layer == "via" || (i > 0 && path[i - 1].layer == "via") {
        continue
      }
      for j in i..<path.length().min(i + 10) {
        let last = path[j]
        if last.layer != t.layer {
          break
        }
        if j + 1 < path.length() && path[j + 1].layer == "via" {
          continue
        }
        let a = (t.x, t.y)
        let b = (last.u, last.v)
        let cut = path[i:j + 1].to_owned()
        let length = o_nm(cut) + delta
        if length < 320000 || length > 5900000 {
          continue
        }
        let keep = base.filter(q => !cut.contains(q))
        let mut diag = -1
        let mut axial = -1
        for k in 0..<=(length / 113137) {
          if (length - k * 113137) % 80000 == 0 {
            diag = k
            axial = (length - k * 113137) / 80000
            break
          }
        }
        if diag < 0 {
          continue
        }
        let reach = diag + axial
        let x0 = a.0 / RS
        let x1 = b.0 / RS
        let y0 = a.1 / RS
        let y1 = b.1 / RS
        if (x0 - x1).abs().max((y0 - y1).abs()) > reach {
          continue
        }
        for x in (x0.max(x1) - reach)..<=(x0.min(x1) + reach) {
          let dx = (x - x0).abs()
          let ex = (x - x1).abs()
          for y in (y0.max(y1) - reach)..<=(y0.min(y1) + reach) {
            let dy = (y - y0).abs()
            let ey = (y - y1).abs()
            if dx.max(dy) + ex.max(ey) != reach ||
              dx.min(dy) + ex.min(ey) != diag {
              continue
            }
            let p = (x * RS, y * RS)
            if p == a || p == b {
              continue
            }
            for l in [false, true] {
              for r in [false, true] {
                let ts = g_octant(t, a, p, l) + g_octant(t, p, b, r)
                if (i > 0 && !o_join(path[i - 1], ts[0])) ||
                  (
                    j + 1 < path.length() &&
                    !o_join(ts.last().unwrap(), path[j + 1])
                  ) {
                  continue
                }
                let mut ok = true
                for k, z in ts {
                  if (
                      k > 0 &&
                      (!g_smooth(ts[k - 1], z) || !o_join(ts[k - 1], z))
                    ) ||
                    !e_clear(area, z) ||
                    keep.any(q => {
                      if q.layer != t.layer && q.layer != "via" {
                        return false
                      }
                      if [(q.x, q.y), (q.u, q.v)].any(w => w == a || w == b) {
                        return false
                      }
                      foreign_touch(z, { ..q, net: "", }, clearance=5)
                    }) {
                    ok = false
                    break
                  }
                }
                if ok {
                  emit(keep + ts)
                  count += 1
                  if count >= 150 {
                    return
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
