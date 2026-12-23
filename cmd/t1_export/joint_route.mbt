///|
/// Local maze for single-ended nets. The two endpoints are physical pad
/// or branch coordinates. Signal pairs instead use the exact 80 µm graph.
fn e_link(
  g : Geometry,
  net : String,
  a : XY,
  b : XY,
  width : Int32,
  start~ : String = "B.Cu",
  finish~ : String = "B.Cu",
  step~ : Int32 = 160,
  jump~ : Bool = false,
  margin~ : Int32 = 2300,
) -> Bool {
  let (ax, ay) = a
  let (bx, by) = b
  let layers = [start]
  if finish != start {
    layers.push(finish)
  }
  if jump {
    for l in ["B.Cu", "F.Cu", "In2.Cu", "In3.Cu"] {
      if !layers.contains(l) {
        layers.push(l)
      }
    }
  }
  let area = e_box(
    g,
    (ax + bx) / 2,
    (ay + by) / 2,
    (ax - bx).abs() / 2 + margin + 1000,
    (ay - by).abs() / 2 + margin + 1000,
  )
  fn track(p : XY, q : XY, l : String) {
    e_track(net, p.0, p.1, q.0, q.1, if p == q { 400 } else { width }, layer=l)
  }
  if start == finish && a != b && e_clear(area, track(a, b, start)) {
    g.traces.push(track(a, b, start))
    return true
  }
  let stride = 2048
  let size = stride * stride
  let q : @pq.PriorityQueue[Step] = @pq.PriorityQueue([])
  let cost : Map[Int32, Int32] = Map([])
  let parent : Map[Int32, Int32] = Map([])
  fn cell(x : Int32, y : Int32, z : Int32) {
    z * size + y / step * stride + x / step
  }
  fn point(k : Int32) {
    (k % stride * step, k % size / stride * step)
  }
  fn visit(k : Int32, c : Int32, prev : Int32) {
    if c >= cost.get(k).unwrap_or(100000000) {
      return
    }
    let p = point(k)
    let dx = (p.0 - bx).abs()
    let dy = (p.1 - by).abs()
    cost[k] = c
    parent[k] = prev
    q.push({
      cell: k,
      cost: c,
      score: -(c +
      dx.max(dy) +
      dx.min(dy) * 4 / 10 +
      (if layers[k / size] != finish { 3600 } else { 0 })),
    })
  }
  for dx in [-1, 0, 1, 2] {
    for dy in [-1, 0, 1, 2] {
      let k = cell(ax + step * dx, ay + step * dy, 0)
      let p = point(k)
      if p == a || e_clear(area, track(a, p, start)) {
        visit(k, (p.0 - ax).abs() + (p.1 - ay).abs(), -1)
      }
    }
  }
  let blocked = Set([])
  while q.pop() is Some(top) {
    let k = top.cell
    if cost[k] != top.cost {
      continue
    }
    let p = point(k)
    let z = k / size
    let l = layers[z]
    if l == finish &&
      (p.0 - bx).abs().max((p.1 - by).abs()) <= 2 * step &&
      (p == b || e_clear(area, track(p, b, l))) {
      let result = []
      if p != b {
        result.push(track(p, b, l))
      }
      let mut j = k
      while parent[j] >= 0 {
        let i = parent[j]
        let mut h = i
        while parent[h] >= 0 && j - i == h - parent[h] && j / size == i / size {
          h = parent[h]
        }
        let t = track(point(h), point(j), layers[h / size])
        if t.layer == "via" && result.any(s => foreign_touch(s, t)) {
          return false
        }
        result.push(t)
        j = h
      }
      if point(j) != a {
        result.push(track(a, point(j), start))
      }
      g.traces.append(result.rev())
      return true
    }
    for
      dir in [
        1,
        -1,
        stride,
        -stride,
        stride + 1,
        stride - 1,
        -stride + 1,
        -stride - 1,
      ] {
      let i = k + dir
      let u = point(i)
      if u.0 < ax.min(bx) - margin ||
        u.0 > ax.max(bx) + margin ||
        u.1 < ay.min(by) - margin ||
        u.1 > ay.max(by) + margin ||
        u.0 < 650 ||
        u.1 < 650 ||
        u.0 > 121350 ||
        u.1 > 112350 {
        continue
      }
      let c = top.cost +
        (if dir.abs() == 1 || dir.abs() == stride {
          step
        } else {
          step * 141 / 100
        }) +
        (if parent[k] != -1 && k - parent[k] != dir { 125 } else { 0 })
      if c >= cost.get(i).unwrap_or(100000000) || blocked.contains(i) {
        continue
      }
      if e_clear(area, track(p, u, l)) {
        visit(i, c, k)
      } else {
        let v = track(p, u, l)
        if !e_clear(area, { ..v, x: u.0, y: u.1, }) {
          blocked.insert(i)
        }
      }
    }
    if layers.length() > 1 && e_clear(area, track(p, p, l)) {
      for j, _ in layers {
        if j != z {
          visit(k % size + j * size, top.cost + 5200, k)
        }
      }
    }
  }
  false
}

///|
fn e_ground(g : Geometry, p : @t1.Pad, diam~ : Int32 = 400) -> Bool {
  for radius in [550, 650, 800, 950, 1100, 1250, 1400, 1550, 1750] {
    for
      (dx, dy) in [
        (1, 0),
        (0, 1),
        (-1, 0),
        (0, -1),
        (1, 1),
        (-1, 1),
        (1, -1),
        (-1, -1),
      ] {
      let x = p.x + dx * radius
      let y = p.y + dy * radius
      let v = e_track(p.net, x, y, x, y, diam)
      let t = e_track(p.net, x, y, p.x, p.y, 300)
      if e_clear(g, v) && e_clear(g, t) {
        g.traces.append([t, v])
        return true
      }
    }
  }
  false
}

///|
fn e_pad(p : @t1.Part, i : Int32) -> XY {
  (p.pads[i].x, p.pads[i].y)
}
