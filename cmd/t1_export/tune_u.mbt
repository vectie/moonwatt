///|
/// Length correction is constrained to the actual shortest channel. Reject
/// any addition bypassed by a common trunk or an unchanged branch.
fn UField::dist(
  u : UField,
  copper : Array[@t1.Track],
  name : String,
) -> (Double, Double)? {
  let ends = u.ends[name]
  let a = t_measure(copper, name, ends[0].0, ends[0].1) catch {
    _ => return None
  }
  if ends.length() == 1 {
    return Some((a.length, a.length))
  }
  let b = t_measure(copper, name, ends[1].0, ends[1].1) catch {
    _ => return None
  }
  Some((a.length, b.length))
}

///|
fn u_add(
  r : Router,
  u : UField,
  root : String,
  da : Double,
  db : Double,
) -> (Double, Double) {
  let worst = da.abs().max(db.abs())
  let error = if da.abs() >= db.abs() { da } else { db }
  let name = root + (if error > 0 { "_N" } else { "_P" })
  let sign = if error > 0 { -1.0 } else { 1.0 }
  let snapshot = r.traces.copy()
  let before = u.dist(snapshot, name).unwrap()
  let extra = t_compensate(r, name, worst)
  ignore(t_fine(r, name, worst - extra))
  if u.dist(r.traces, name) is Some((a, b)) {
    let next_a = da + sign * (a - before.0)
    let next_b = db + sign * (b - before.1)
    if next_a.abs().max(next_b.abs()) < worst - 0.01 &&
      next_a.abs() <= da.abs().max(0.20) &&
      next_b.abs() <= db.abs().max(0.20) {
      return (next_a, next_b)
    }
  }
  r.traces.clear()
  for t in snapshot {
    r.traces.push(t)
  }
  (da, db)
}

///|
fn UField::balance(
  u : UField,
  roots : Array[String],
  trial : UChoice,
  fixed : Array[@t1.Track],
) -> UChoice {
  if trial.error() <= 0.17 {
    return trial
  }
  let r = { ..u.engine.g.r, traces: fixed + trial.copper, }
  let mut a = trial.da
  let mut b = trial.db
  for _ in 0..<3 {
    let before = a.abs().max(b.abs())
    for root in roots {
      if a.abs().max(b.abs()) <= 0.17 {
        break
      }
      let (da, db) = u_add(r, u, root, a, b)
      a = da
      b = db
    }
    if before - a.abs().max(b.abs()) < 0.001 {
      break
    }
  }
  let copper = r.traces[fixed.length():].to_owned()
  let mut price = 0.0
  for root in roots {
    let section = copper.filter(t => {
      t.net == root + "_P" || t.net == root + "_N"
    })
    guard u.choice(root, section) is Some(c) else { return trial }
    price += c.price
  }
  { ..trial, copper, da: a, db: b, price, }
}

///|
/// Fine offsets can fit between congested launches where the trunk
/// search has no spare corridor. Do not tune inside the pad or via.
fn UField::micro(
  u : UField,
  bank : Map[String, Array[@t1.Track]],
  name : String,
  delta : Double,
) -> Double {
  let s = u.engine
  let src = bank[name]
  let before = u.dist(src, name).unwrap()
  let mut best = src
  let mut gain = 0.0
  u.stamp(src, -1)
  for i, t in src {
    if t.layer == "via" {
      continue
    }
    let cells = u_cells(t)
    let size = cells.length() - 1
    if size < 10 {
      continue
    }
    let step = cells[1] - cells[0]
    let rot = (cells[1] % RX - cells[0] % RX) * RX -
      (cells[1] / RX - cells[0] / RX)
    for h in [4, 3, 2, 1] {
      let extra = h.to_double() *
        0.16 *
        (2.0.sqrt() - 1) *
        (if step.abs() == 1 || step.abs() == RX { 1.0 } else { 2.0.sqrt() })
      if extra > delta + 0.035 || extra <= gain {
        continue
      }
      for k in 3..<(size - 2 * h - 5) {
        for sign in [-1, 1] {
          let cap = 3
          let path = cells[:k + 1].to_owned()
          for j in 1..<=(2 * h + cap) {
            path.push(cells[k + j] + sign * rot * j.min(h).min(2 * h + cap - j))
          }
          for j in (k + 2 * h + cap + 1)..<cells.length() {
            path.push(cells[j])
          }
          let changed = path[k:k + 2 * h + cap + 1]
          if changed
            .iter()
            .any(j => !s_usable(j) || s.use_count[j] != 0 || s.g.mask[j] != 0) {
            continue
          }
          let mut close = false
          for l, q in src {
            if i == l || (t.layer != q.layer && q.layer != "via") {
              continue
            }
            for point in changed {
              let (x, y) = r_xy(point)
              if to_segment(q, x, y) < (q.width / 2 + 164).to_double() {
                close = true
                break
              }
            }
            if close {
              break
            }
          }
          if close {
            continue
          }
          let next = src.copy()
          ignore(next.remove(i))
          u_emit(path, name, next)
          guard u.dist(next, name) is Some((a, b)) else { continue }
          if (a - before.0 - extra).abs() < 0.001 &&
            (b - before.1 - extra).abs() < 0.001 {
            gain = extra
            best = next
          }
        }
      }
    }
  }
  u.stamp(best, 1)
  bank[name] = best
  let after = u.dist(best, name).unwrap()
  after.0 - before.0
}
