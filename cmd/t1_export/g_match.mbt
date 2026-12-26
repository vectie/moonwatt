///|
/// Retain every existing sampled adjacency while moving bends. Solve the
/// two widths together, since changing a width changes both edge gaps.
fn g_match(
  g : Geometry,
  root : String,
  group : FGroup,
  direct : Set[String],
  fine~ : Bool = false,
  tune_width~ : Bool = false,
) -> Geometry raise {
  let names = [root + "_P", root + "_N"]
  let ids = []
  for i, t in g.traces {
    if names.contains(t.net) && (t.layer == "F.Cu" || t.layer == "B.Cu") {
      ids.push(i)
    }
  }
  let ts = ids.map(i => g.traces[i])
  let region = f_local(g, ts)
  // A movable line can run into the opposite polarity's fixed via.
  let other = region.traces.filter(t => {
    !names.contains(t.net) || t.layer == "via"
  })
  let goal = t_goal(root).to_double()
  let base = group.keys.map(k => e_pair(g, k, direct))
  fn sample(a : @t1.Track, b : @t1.Track) -> Double? {
    if a.layer != b.layer ||
      a.net == b.net ||
      (a.u - a.x).to_int64() * (b.v - b.y).to_int64() !=
      (a.v - a.y).to_int64() * (b.u - b.x).to_int64() {
      return None
    }
    let gap = to_segment(b, (a.x + a.u) / 2, (a.y + a.v) / 2) -
      (a.width + b.width).to_double() / 2
    if gap <= 0 || gap > 400 {
      None
    } else {
      Some((t_z(a.width, gap) - goal).abs())
    }
  }
  let links = []
  for i, a in ts {
    for j, b in ts {
      if sample(a, b) is Some(_) {
        links.push((i, j))
      }
    }
  }
  fn score(q : Array[@t1.Track], changed : Array[Int32]) -> Double {
    let mut peak = 0.0
    let mut total = 0.0
    for (i, j) in links {
      guard sample(q[i], q[j]) is Some(err) else { return 1.0e9 }
      peak = peak.max(err)
      total += (err - goal / 10).max(0) * 100 + err * 0.1
    }
    // Both directed midpoint samples can change. All untouched pairs
    // were already checked when the incumbent was accepted.
    for i in changed {
      let a = q[i]
      for j, b in q {
        if (
            sample(a, b) is Some(err) &&
            err > goal / 10 &&
            !links.contains((i, j))
          ) ||
          (
            sample(b, a) is Some(reverse) &&
            reverse > goal / 10 &&
            !links.contains((j, i))
          ) {
          return 1.0e9
        }
      }
    }
    total + peak * 10
  }
  fn legal(a : @t1.Track) -> Bool {
    !other.any(t => foreign_touch(a, t, clearance=101)) &&
    !region.parts.any(p => copper_on_body(p, a, rounded=true, clearance=101))
  }
  let mut best = ts
  let mut value = score(ts, [])
  let mut current = g
  let mut initial = 0.0
  for (i, j) in links {
    initial = initial.max(sample(ts[i], ts[j]).unwrap())
  }
  for _ in 0..<3 {
    let previous = value
    for (i, j) in links {
      if sample(best[i], best[j]).unwrap() <=
        (if tune_width { goal * 0.025 } else { goal / 10 }) {
        continue
      }
      let trial = best.copy()
      let nearby = { ..region, traces: best, }
      for id in [i, j] {
        let mates = [if id == i { j } else { i }]
        for (k, l) in links {
          if k == id && !mates.contains(l) {
            mates.push(l)
          }
        }
        for mate in mates {
          let t = best[id]
          let shifts = [id]
          for k, q in best {
            if q.net == t.net &&
              q.layer == t.layer &&
              k != id &&
              [(q.x, q.y), (q.u, q.v)].any(x => {
                x == (t.x, t.y) || x == (t.u, t.v)
              }) {
              shifts.push(k)
            }
          }
          for moved in shifts {
            let line = best[moved]
            let dx = (line.u - line.x).clamp(min=-1, max=1)
            let dy = (line.v - line.y).clamp(min=-1, max=1)
            for slide in [0, -1, 1, -2, 2, -3, 3, -4, 4] {
              if tune_width && slide != 0 {
                continue
              }
              if moved != id && slide == 0 {
                continue
              }
              for p, q in best {
                trial[p] = q
              }
              let changed = [id, mate]
              if slide != 0 {
                guard e_bend_shift(
                    nearby,
                    moved,
                    dx,
                    dy,
                    (line.x, line.y),
                    slide,
                  )
                  is Some((k, b, p)) &&
                  e_bend_shift(nearby, moved, dx, dy, (line.u, line.v), slide)
                  is Some((l, c, q)) &&
                  (q.0 - p.0) * dx + (q.1 - p.1) * dy >= RS else {
                  continue
                }
                trial[k] = b
                trial[l] = c
                trial[moved] = { ..line, x: p.0, y: p.1, u: q.0, v: q.1, }
                changed.push(k)
                changed.push(l)
                changed.push(moved)
                if changed.any(index => {
                    index != id && index != mate && !legal(trial[index])
                  }) {
                  continue
                }
              }
              for w = 120
                  w <= 210
                  w = w + (if slide == 0 && (w < 135 || fine) { 1 } else { 5 }) {
                trial[id] = { ..trial[id], width: w, }
                if !legal(trial[id]) {
                  break
                }
                for v = 120
                    v <= 210
                    v = v +
                      (if slide == 0 && (v < 135 || fine) { 1 } else { 5 }) {
                  trial[mate] = { ..trial[mate], width: v, }
                  let cost = score(trial, changed)
                  if cost >= value - 0.001 {
                    continue
                  }
                  if !legal(trial[mate]) ||
                    changed.any(k => {
                      trial.any(z => foreign_touch(z, trial[k], clearance=101))
                    }) {
                    continue
                  }
                  let next = g.traces.copy()
                  for index, track in ids {
                    next[track] = trial[index]
                  }
                  let h = { ..g, traces: next, }
                  let paths = group.keys.map(k => e_pair(h, k, direct)) catch {
                    _ => continue
                  }
                  let mut ok = true
                  for k, p in paths {
                    if p.skew() > 0.25 || p.delay() > base[k].delay() + 0.6 {
                      ok = false
                    }
                  }
                  if !ok {
                    continue
                  }
                  current = h
                  best = trial.copy()
                  value = cost
                }
              }
            }
          }
        }
      }
    }
    if previous == value {
      break
    }
  }
  let mut final_err = 0.0
  for a in best {
    for b in best {
      if sample(a, b) is Some(x) {
        final_err = final_err.max(x)
      }
    }
  }
  println(root + " peak " + r_fmt(initial) + " → " + r_fmt(final_err))
  if final_err < initial {
    current
  } else {
    g
  }
}
