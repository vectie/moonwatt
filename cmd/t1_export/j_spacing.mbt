///|
/// Score a translation against both polarities and every parallel neighbour.
/// Move only a continuous bend, never a pad, junction or via. Preserve
/// end-to-end length and require the same or better sampled coupling.
fn j_spacing(
  g : Geometry,
  groups : Array[FGroup],
  direct : Set[String],
  extended~ : Bool = false,
) -> Geometry raise {
  let h = { ..g, traces: g.traces.copy(), }
  for b in groups {
    let old = Map([])
    for k in b.keys {
      old[k] = e_pair(h, k, direct)
    }
    for root in b.roots {
      let names = [root + "_P", root + "_N"]
      let region = f_local(h, h.traces.filter(t => names.contains(t.net)))
      let outside = region.traces.filter(t => !names.contains(t.net))
      let ids = []
      for i, t in h.traces {
        if names.contains(t.net) {
          ids.push(i)
        }
      }
      fn screen() {
        let r = RAudit::new(h.parts, Set([]))
        r.pairs({ ..region, traces: outside + ids.map(k => h.traces[k]), }, sections=[
          root,
        ])
        r.screens[root]
      }
      let mut base = screen()
      if base.spacing == 0 {
        continue
      }
      let start = base.spacing
      for id in ids {
        let t = h.traces[id]
        if t.layer == "via" ||
          (!extended && t.layer != "F.Cu" && t.layer != "B.Cu") {
          continue
        }
        let dx = (t.u - t.x).clamp(min=-1, max=1)
        let dy = (t.v - t.y).clamp(min=-1, max=1)
        let options = []
        let cap = e_limit(h, t, root)
        if cap >= 120 &&
          t.width > cap &&
          (t.layer == "F.Cu" || t.layer == "B.Cu") {
          options.push((id, id, t, t, { ..t, width: cap / 5 * 5, }))
        }
        if extended &&
          t.width >= 130 &&
          (t.layer == "F.Cu" || t.layer == "B.Cu") {
          for delta in [5, 10, 15, 20] {
            if t.width - delta >= 120 {
              options.push((id, id, t, t, { ..t, width: t.width - delta, }))
            }
          }
        }
        for
          n in [
            1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8, -8, 9, -9, 10, -10,
            11, -11, 12, -12,
          ] {
          if !extended && n.abs() > 6 {
            break
          }
          guard e_bend_shift(h, id, dx, dy, (t.x, t.y), n) is Some((i, a, p)) &&
            e_bend_shift(h, id, dx, dy, (t.u, t.v), n) is Some((j, c, q)) &&
            i != j &&
            (q.0 - p.0) * dx + (q.1 - p.1) * dy >= RS else {
            continue
          }
          let mid = { ..t, x: p.0, y: p.1, u: q.0, v: q.1, }
          let gain = k_sum([mid, a, c]) - k_sum([t, h.traces[i], h.traces[j]])
          if gain.abs() > 0.000001 ||
            [a, c, mid].any(v => !e_clear(h, v) || !u_cells(v).all(s_usable)) {
            continue
          }
          options.push((i, j, a, c, mid))
        }
        for (i, j, a, c, mid) in options {
          let x = h.traces[i]
          let z = h.traces[j]
          h.traces[i] = a
          h.traces[j] = c
          h.traces[id] = mid
          let next = screen()
          if next.spacing < base.spacing - 0.001 &&
            next.coupled + 0.0001 >= base.coupled &&
            !next.outside() &&
            next.worst <= base.worst.max(next.target.to_double() * 0.095) &&
            b.keys.all(k => {
              let p = e_pair(h, k, direct) catch { _ => return false }
              p == old[k]
            }) {
            base = next
            break
          }
          h.traces[i] = x
          h.traces[j] = z
          h.traces[id] = t
        }
      }
      if start > base.spacing {
        println(
          "3W " + root + " " + r_fmt(start) + " -> " + r_fmt(base.spacing),
        )
      }
    }
  }
  h
}
