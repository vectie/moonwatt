///|
/// Width and gap interact. When changing a segment, evaluate the impedance
/// estimate in both directions, including the effect on the opposite leg.
/// Actual copper clearance is recomputed before each edit.
fn u_widths(r : Router, roots : Array[String]) -> Int32 {
  let mut edits = 0
  for root in roots {
    let names = [root + "_P", root + "_N"]
    let target = t_goal(root).to_double()
    let indices = []
    for i, t in r.traces {
      if names.contains(t.net) && (t.layer == "F.Cu" || t.layer == "B.Cu") {
        indices.push(i)
      }
    }
    for pass in 0..<3 {
      if pass > 0 {
        indices.rev_in_place()
      }
      for i in indices {
        let t = r.traces[i]
        let mate = if t.net == names[0] { names[1] } else { names[0] }
        let (limit, parallel) = t_limit(r, t, mate)
        let couples = []
        let joined = []
        for j in indices {
          let q = r.traces[j]
          if j == i || t.layer != q.layer {
            continue
          }
          if q.net == t.net {
            if (t.x, t.y) == (q.u, q.v) ||
              (t.u, t.v) == (q.x, q.y) ||
              (t.x, t.y) == (q.x, q.y) ||
              (t.u, t.v) == (q.u, q.v) {
              joined.push(q.width)
            }
          } else if (q.u - q.x).to_int64() * (t.v - t.y).to_int64() ==
            (t.u - t.x).to_int64() * (q.v - q.y).to_int64() {
            let d = to_segment(q, (t.u + t.x) / 2, (t.v + t.y) / 2)
            let e = to_segment(t, (q.u + q.x) / 2, (q.v + q.y) / 2)
            if d <= 600 || e <= 600 {
              couples.push((q.width, d, e))
            }
          }
        }
        let mut best = 1.0e8
        let mut width = t.width
        for w = 120; w <= limit.min(200); w = w + 5 {
          let mut peak = 0.0
          let mut own = false
          let mut lost = false
          for (other, d, e) in couples {
            let hw = (w + other).to_double() / 2
            let old = (t.width + other).to_double() / 2
            if (d - old <= 400 && d - hw > 400) ||
              (e - old <= 400 && e - hw > 400) {
              lost = true
            }
            if d - hw <= 400 {
              peak = peak.max((t_z(w, d - hw) - target).abs())
              own = true
            }
            if e - hw <= 400 {
              peak = peak.max((t_z(other, e - hw) - target).abs())
            }
          }
          if lost {
            continue
          }
          let mut jump = 0
          for neighbor in joined {
            jump = jump.max((neighbor - w).abs())
          }
          let uncoupled = if own { 0.0 } else { (t_z(w, 1000) - target).abs() }
          let cost = peak +
            uncoupled * 0.6 +
            jump.to_double() * 0.08 +
            (if peak > target * 0.10 { 48.0 } else { 0.0 }) +
            (if parallel < 3.5 * w.to_double() { 18.0 } else { 0.0 })
          if cost < best {
            best = cost
            width = w
          }
        }
        if width != t.width {
          r.traces[i] = { ..t, width, }
          edits += 1
        }
      }
    }
  }
  edits
}

///|
/// A narrow launch or a nearby drill at one end must not force a long
/// coupled run to use the neck width for its entire length. Try shorter
/// windows, then coalesce equal adjacent widths on the original segment.
fn u_necks(r : Router, roots : Array[String]) -> Int32 {
  let mut edits = 0
  for root in roots {
    let base = u_sample(r.traces, root)
    if base.outside < 0.2 {
      continue
    }
    let work : Array[@t1.Track] = []
    let indices = []
    for t in r.traces {
      let start = work.length()
      if (t.net == root + "_P" || t.net == root + "_N") &&
        (t.layer == "F.Cu" || t.layer == "B.Cu") {
        let n = (t.x - t.u).abs().max((t.y - t.v).abs()) / RS
        let pieces = (n / 5).max(1)
        let mut x = t.x
        let mut y = t.y
        for j in 1..<=pieces {
          let u = t.x + (t.u - t.x) / n * (n * j / pieces)
          let v = t.y + (t.v - t.y) / n * (n * j / pieces)
          work.push({ ..t, x, y, u, v, })
          x = u
          y = v
        }
      } else {
        work.push(t)
      }
      indices.push(start)
    }
    let count = u_widths({ ..r, traces: work, }, [root])
    let trial = []
    for i, start in indices {
      let stop = if i + 1 == indices.length() {
        work.length()
      } else {
        indices[i + 1]
      }
      let mut cur = work[start]
      for j in (start + 1)..<stop {
        let t = work[j]
        if cur.width == t.width {
          cur = { ..cur, u: t.u, v: t.v, }
        } else {
          trial.push(cur)
          cur = t
        }
      }
      trial.push(cur)
    }
    let next = u_sample(trial, root)
    if next.outside < base.outside - 0.04 &&
      next.matched >= base.matched - 0.001 &&
      next.close <= base.close + 0.5 {
      r.traces.clear()
      for t in trial {
        r.traces.push(t)
      }
      edits += count
    }
  }
  edits
}
