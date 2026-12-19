///|
/// Move only a single-ended plane drop. No barrel can be moved out from
/// under a track, another pad, an output bank or the QFN thermal grid.
/// Preserve local return barrels next to a signal transition.
fn Router::relieve_lands(r : Router) -> Unit {
  let changes = r.traces.filter(t => t.layer == "via" && @opt.is_signal(t.net))
  let count = r.traces.length()
  for i in 0..<count {
    let v = r.traces[i]
    if v.layer != "via" || @opt.is_signal(v.net) {
      continue
    }
    if v.net == "GND" &&
      changes.any(t => @opt.distance(t.x, t.y, v.x, v.y) <= 1.9) {
      continue
    }
    let mut lands = 0
    let mut face = None
    for p in r.parts {
      for a in p.pads {
        if a.net != v.net ||
          (v.x - a.x).abs() >= a.w / 2 + 200 ||
          (v.y - a.y).abs() >= a.h / 2 + 200 {
          continue
        }
        lands += 1
        if a.drill == 0 &&
          (v.x - a.x).abs() < a.w / 2 &&
          (v.y - a.y).abs() < a.h / 2 &&
          !["L3030", "QFN56_EP", "ELF_100"].contains(p.footprint) &&
          p.group != "Buck" {
          face = Some(@opt.rear(p))
        }
      }
    }
    guard lands == 1 && face is Some(back) else { continue }
    if r.traces.any(t => {
        t.layer != "via" &&
        t.net == v.net &&
        v.x >= t.x.min(t.u) - 500 &&
        v.x <= t.x.max(t.u) + 500 &&
        v.y >= t.y.min(t.v) - 500 &&
        v.y <= t.y.max(t.v) + 500
      }) {
      continue
    }
    r.offset_drop(i, v, back)
  }
}

///|
fn Router::offset_drop(
  r : Router,
  i : Int32,
  v : @t1.Track,
  back : Bool,
) -> Unit {
  let b = r.block(v.net, 220, stitch=true)
  let x = near(v.x)
  let y = near(v.y)
  if v.x != x * STEP || v.y != y * STEP {
    return
  }
  let l = if back { 1 } else { 0 }
  for
    (dx, dy) in [
      (1, 0),
      (-1, 0),
      (0, 1),
      (0, -1),
      (1, 1),
      (-1, -1),
      (1, -1),
      (-1, 1),
    ] {
    let n = if dx == 0 || dy == 0 { 4 } else { 3 }
    for k in (if n == 3 { 2 } else { 3 })..<=n {
      let u = x + dx * k
      let z = y + dy * k
      if u < 4 ||
        z < 4 ||
        u >= r.width / STEP - 4 ||
        z >= r.height / STEP - 4 ||
        b.drill[index(u, z, 0)] {
        continue
      }
      let mut clear = true
      for j in 0..<=k {
        let a = x + dx * j
        let c = y + dy * j
        if b.trace[index(a, c, l)] ||
          (
            j > 0 &&
            (b.trace[index(a - dx, c, l)] || b.trace[index(a, c - dy, l)])
          ) {
          clear = false
          break
        }
      }
      if !clear {
        continue
      }
      let p = (u * STEP, z * STEP)
      r.traces[i] = { ..v, x: p.0, y: p.1, u: p.0, v: p.1, }
      r.line(v.net, if back { "B.Cu" } else { "F.Cu" }, (v.x, v.y), p, 220)
      return
    }
  }
}

///|
/// Precompute a preference field once per board. A transfer near an
/// existing return costs less than a via requiring a new ground stitch.
fn Router::transfer_cost(r : Router) -> FixedArray[Int32] {
  if r.mode != 5 {
    return FixedArray::make(0, 0)
  }
  let cost = FixedArray::make(CELLS, 200)
  fn paint(x : Int32, y : Int32) {
    for j in (near(y) - 9).max(0)..<=(near(y) + 9).min(NY - 1) {
      for i in (near(x) - 9).max(0)..<=(near(x) + 9).min(NX - 1) {
        let dx = i * STEP - x
        let dy = j * STEP - y
        let d = dx * dx + dy * dy
        if d <= 1800 * 1800 {
          let k = index(i, j, 0)
          cost[k] = cost[k].min(d / 96000)
        }
      }
    }
  }
  for t in r.traces {
    if t.net == "GND" && t.layer == "via" {
      paint(t.x, t.y)
    }
  }
  for p in r.parts {
    for a in p.pads {
      if a.net == "GND" && a.drill > 0 {
        paint(a.x, a.y)
      }
    }
  }
  cost
}
