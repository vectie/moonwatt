///|
/// Slide a whole sequence of axial/diagonal steps inside its monotone
/// corridor. The two orders and the split distance are independent.
/// Copper length, endpoints, width class, face and barrel count are fixed.
fn m_shapes(t : @t1.Track, end : XY) -> Array[Array[@t1.Track]] {
  let dx = end.0 - t.x
  let dy = end.1 - t.y
  let d = dx.abs().min(dy.abs())
  let ax = dx.abs().max(dy.abs()) - d
  let u = dx.clamp(min=-1, max=1)
  let v = dy.clamp(min=-1, max=1)
  let out = []
  for
    (n, x, y) in [
      (ax, if dx.abs() > d { u } else { 0 }, if dy.abs() > d { v } else { 0 }),
      (d, u, v),
    ] {
    for i = 0; i < n; i = i + RS {
      let a = (t.x + i * x, t.y + i * y)
      let b = (end.0 - (n - i) * x, end.1 - (n - i) * y)
      let path = []
      for (p, q) in [((t.x, t.y), a), (a, b), (b, end)] {
        if p != q {
          path.push({ ..t, x: p.0, y: p.1, u: q.0, v: q.1, })
        }
      }
      out.push(path)
    }
  }
  out
}

///|
/// Alongside the historical midpoint test, measure projected overlap
/// with other parallel nets. Prevent a bend from simply hiding a long
/// parallel run from the midpoint sampler.
fn m_parallel(
  q : @t1.Track,
  nearby : Array[@t1.Track],
  mate : String,
) -> (Double, Double) {
  let dx = (q.u - q.x).clamp(min=-1, max=1)
  let dy = (q.v - q.y).clamp(min=-1, max=1)
  let scale = (dx * dx + dy * dy).to_double().sqrt()
  let len = @opt.length(q)
  let mut risk = 0.0
  let mut mid = false
  for t in nearby {
    if t.layer != q.layer ||
      t.net == q.net ||
      t.net == mate ||
      t.net == "GND" ||
      (t.u - t.x) * dy != (t.v - t.y) * dx {
      continue
    }
    let lim = (q.width * 7 + t.width).to_double() / 2
    if ((t.x - q.x) * dy - (t.y - q.y) * dx).abs().to_double() >= lim * scale {
      continue
    }
    let a = ((t.x - q.x) * dx + (t.y - q.y) * dy).to_double() / scale / 1000
    let b = ((t.u - q.x) * dx + (t.v - q.y) * dy).to_double() / scale / 1000
    risk += (a.max(b).min(len) - a.min(b).max(0)).max(0)
    if to_segment(t, (q.x + q.u) / 2, (q.y + q.v) / 2) < lim {
      mid = true
    }
  }
  (if mid { len } else { 0.0 }, risk)
}

///|
/// Search the maximal monotone windows of each pad-to-fork run. No
/// candidate may cross a locked pad or introduce an unobserved pair.
fn m_corridor(
  board : Geometry,
  groups : Array[FGroup],
  direct : Set[String],
) -> Geometry raise {
  let mut h = board
  for b in groups {
    let original = b.keys.map(k => e_pair(h, k, direct))
    for root in b.roots {
      let names = [root + "_P", root + "_N"]
      let base = h.traces.filter(t => names.contains(t.net))
      let view = f_local(h, base)
      let fixed = view.traces.filter(t => !names.contains(t.net))
      let audit = RAudit::new(view.parts, Set([]))
      fn inspect(lines : Array[@t1.Track]) {
        audit.pairs({ ..view, traces: fixed + lines, }, sections=[root])
        audit.screens[root]
      }
      let mut active = base
      let mut check = inspect(active)
      let start = check.spacing
      let mut edits = 0
      for i, n in names {
        let runs = g_runs({ ..view, traces: active, }, n)
        if runs.is_empty() ||
          runs.flatten().length() > active.filter(t => t.net == n).length() {
          continue
        }
        let mate = names[1 - i]
        let others = active.filter(t => t.net == mate)
        let frame = { ..view, traces: fixed + others, }
        for rid, path in runs {
          let mut end = path.length()
          while end >= 2 {
            let z = path[end - 1]
            let target = (z.u, z.v)
            if z.layer != "F.Cu" && z.layer != "B.Cu" {
              end -= 1
              continue
            }
            let mut begin = end - 1
            let mut len = @opt.length(z)
            while begin > 0 {
              let t = path[begin - 1]
              if t.layer != z.layer || len > 9 {
                break
              }
              let next = len + @opt.length(t)
              if (k_sum(g_octant(t, (t.x, t.y), target, true)) - next).abs() >
                0.000001 {
                break
              }
              len = next
              begin -= 1
            }
            if begin + 1 == end {
              end -= 1
              continue
            }
            let head = path[:begin].to_owned()
            let tail = path[end:].to_owned()
            let old = path[begin:end].to_owned()
            let t = old[0]
            let near = e_box(
              frame,
              (t.x + z.u) / 2,
              (t.y + z.v) / 2,
              (t.x - z.u).abs() / 2 + 1300,
              (t.y - z.v).abs() / 2 + 1300,
            )
            let launch = head.last() is Some({ layer: "via", .. })
            let land = tail is [{ layer: "via", .. }, ..]
            fn price(lines : Array[@t1.Track]) {
              let mut spot = 0.0
              let mut overlap = 0.0
              for q in lines {
                let (m, r) = m_parallel(q, near.traces, mate)
                spot += m
                overlap += r
              }
              let escape = (if launch {
                  (0.36 - @opt.length(lines[0])).max(0)
                } else {
                  0.0
                }) +
                (if land {
                  (0.36 - @opt.length(lines.last().unwrap())).max(0)
                } else {
                  0.0
                })
              (spot, overlap, escape)
            }
            let (initial, parallel, lead) = price(old)
            let mut best = initial +
              parallel +
              lead * 8 +
              0.07 * old.length().to_double()
            let mut win = None
            let width = old.fold(init=240, (w, q) => w.min(q.width))
            for lines in m_shapes({ ..t, width, }, target) {
              if lines.length() > old.length() ||
                (
                  head.last() is Some(q) &&
                  q.layer == t.layer &&
                  !g_smooth(q, lines[0])
                ) ||
                (
                  tail is [q, ..] &&
                  q.layer == t.layer &&
                  !g_smooth(lines.last().unwrap(), q)
                ) {
                continue
              }
              let (spot, overlap, escape) = price(lines)
              let score = spot +
                overlap +
                escape * 8 +
                0.07 * lines.length().to_double()
              if score >= best - 0.001 ||
                spot > initial + 0.0001 ||
                overlap > parallel + 0.0001 ||
                escape > lead + 0.001 ||
                lines.any(q => !e_clear(near, q)) {
                continue
              }
              let replacement = head + lines + tail
              let saved = runs[rid]
              runs[rid] = replacement
              let next = others + runs.flatten()
              runs[rid] = saved
              let result = inspect(next)
              if result.coupled <= 0 ||
                result.worst > check.worst + 0.00001 ||
                result.spacing > check.spacing + 0.00001 ||
                result.coupled < check.coupled - 0.00001 ||
                !b.keys.all(k => {
                  let p = e_pair(
                    {
                      ..h,
                      traces: h.traces.filter(q => !names.contains(q.net)) +
                      next,
                    },
                    k,
                    direct,
                  ) catch {
                    _ => return false
                  }
                  original.contains(p)
                }) {
                continue
              }
              win = Some((replacement, next, result))
              best = score
            }
            if win is Some((replacement, next, result)) {
              runs[rid] = replacement
              active = next
              check = result
              edits += 1
              break
            }
            end = begin
          }
        }
      }
      if edits > 0 {
        println(
          "corridor " +
          root +
          " " +
          r_fmt(start) +
          " → " +
          r_fmt(check.spacing) +
          " edits " +
          edits.to_string(),
        )
        h = {
          ..h,
          traces: h.traces.filter(t => !names.contains(t.net)) + active,
        }
      }
    }
  }
  h
}
