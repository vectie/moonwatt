///|
/// N's signal graph is quantized at 80 µm, with integer nanometre
/// weights. Keep this integer metric through the two-leg search.
fn o_nm(ts : Array[@t1.Track]) -> Int32 {
  ts.fold(init=0, (sum, t) => {
    let x = (t.x - t.u).abs()
    let y = (t.y - t.v).abs()
    sum + x.max(y) / RS * (if x * y == 0 { 80000 } else { 113137 })
  })
}

///|
fn o_join(a : @t1.Track, b : @t1.Track) -> Bool {
  if a.layer == "via" || b.layer == "via" {
    return true
  }
  let (x, y) = (
    (a.u - a.x).clamp(min=-1, max=1),
    (a.v - a.y).clamp(min=-1, max=1),
  )
  let (u, v) = (
    (b.u - b.x).clamp(min=-1, max=1),
    (b.v - b.y).clamp(min=-1, max=1),
  )
  x * u + y * v >= 0 && (x != u || y != v || a.width != b.width)
}

///|
fn o_arms(
  t : @t1.Track,
  a : XY,
  b : XY,
  incoming : Bool,
) -> Array[Array[@t1.Track]] {
  let (x, y) = a
  let choices = m_shapes({ ..t, x, y, }, b)
  let p = if incoming { b } else { a }
  let q = if incoming { a } else { b }
  for
    (dx, dy) in [
      (0, 1),
      (1, 0),
      (0, -1),
      (-1, 0),
      (1, 1),
      (1, -1),
      (-1, 1),
      (-1, -1),
    ] {
    if dx * (q.0 - p.0) + dy * (q.1 - p.1) <= 0 {
      continue
    }
    for i in 3..<=8 {
      let k = (p.0 + i * RS * dx, p.1 + i * RS * dy)
      if k == q {
        continue
      }
      for first in [true, false] {
        let arm = if incoming {
          g_octant(t, a, k, first) + g_octant(t, k, b, true)
        } else {
          g_octant(t, a, k, true) + g_octant(t, k, b, first)
        }
        if arm.length() > 1 &&
          g_smooth(arm[0], arm[1]) &&
          (arm.length() == 2 || g_smooth(arm[1], arm[2])) &&
          !choices.contains(arm) {
          choices.push(arm)
        }
      }
    }
  }
  choices
}

///|
/// Emit only edits of one connected window, with immutable endpoints.
/// A via changes both launches at once. No pad or fork may be skipped.
fn o_windows(
  g : Geometry,
  n : String,
  reach : Int32,
  max_change : Int32,
  emit : (Array[@t1.Track], Int32) -> Unit,
  growth~ : Int32 = 0,
  flat~ : Bool = false,
  split~ : Bool = false,
  spokes~ : Bool = false,
) -> Unit {
  let runs = g_runs(g, n)
  let lines = runs.flatten()
  let fixed = f_local(g, lines)
  let other = { ..fixed, traces: fixed.traces.filter(t => t.net != n), }
  let grounds = fixed.traces.filter(t => t.layer == "via" && t.net == "GND")
  for ri, path in runs {
    let rest = []
    for r, other in runs {
      if r != ri {
        rest.append(other)
      }
    }
    for i, a in path {
      if a.layer == "via" {
        continue
      }
      let start = (a.x, a.y)
      let mut hole = -1
      for j in (i + 1)..<path.length().min(i + 18) {
        let b = path[j]
        if b.layer == "via" {
          if hole >= 0 {
            break
          }
          hole = j
          continue
        }
        if hole < 0 && !flat {
          continue
        }
        let end = (b.u, b.v)
        let cost = o_nm(path[i:j + 1].to_owned())
        let retain = rest + path[:i].to_owned() + path[j + 1:].to_owned()
        fn valid(t : @t1.Track) -> Bool {
          e_clear(other, t) &&
          !retain.any(q => {
            if q.layer != "via" && q.layer != t.layer && t.layer != "via" {
              return false
            }
            if [(q.x, q.y), (q.u, q.v)].any(p => p == start || p == end) {
              return m_bridge(q, t)
            }
            foreign_touch(t, { ..q, net: "", }, clearance=5)
          })
        }
        fn accept(edit : Array[@t1.Track]) {
          let delta = o_nm(edit) - cost
          if delta > growth ||
            delta < -max_change ||
            (i > 0 && !o_join(path[i - 1], edit[0])) ||
            (
              j + 1 < path.length() &&
              !o_join(edit.last().unwrap(), path[j + 1])
            ) {
            return
          }
          for k, t in edit {
            if k > 0 && !o_join(edit[k - 1], t) {
              return
            }
          }
          if !edit.all(valid) {
            return
          }
          emit(retain + edit, delta)
        }
        if hole < 0 {
          for e in m_shapes(a, end) {
            accept(e)
          }
          continue
        }
        let v = path[hole]
        let router = k_router(other)
        for dx in -reach..<=reach {
          for dy in -reach..<=reach {
            let x = v.x + dx * RS
            let y = v.y + dy * RS
            let p = (x, y)
            if p == start || p == end {
              continue
            }
            let east = g_octant(a, start, p, true)
            let west = g_octant(b, p, end, true)
            let change = o_nm(east) + o_nm(west) - cost
            if change > growth || (!spokes && change < -max_change) {
              continue
            }
            let z = { ..v, x, y, u: x, v: y, }
            if !h_clear(router, n, "via", x, y, z.width / 2 + 5) ||
              @opt.reference_gap(z, fixed.parts, grounds).unwrap_or(99) >
              1.467106 ||
              retain.any(t => {
                t.layer == "via" && @opt.distance(x, y, t.x, t.y) < 0.505
              }) {
              continue
            }
            let incoming = if spokes {
              o_arms(a, start, p, true)
            } else if split {
              m_shapes(a, p)
            } else {
              [east, g_octant(a, start, p, false)]
            }
            let outgoing = if spokes {
              o_arms(b, p, end, false)
            } else if split {
              m_shapes({ ..b, x, y, }, end)
            } else {
              [west, g_octant(b, p, end, false)]
            }
            for l in incoming {
              if (i > 0 && !o_join(path[i - 1], l[0])) || !l.all(valid) {
                continue
              }
              for r in outgoing {
                if @opt.length(l.last().unwrap()) < 0.312 ||
                  @opt.length(r[0]) < 0.312 {
                  continue
                }
                accept(l + [z] + r)
              }
            }
          }
        }
      }
    }
  }
}
