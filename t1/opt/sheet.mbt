///|
/// Off-diagonal conductances of a unit-resistance sheet reduced to
/// equipotential ports. The caller supplies copper contours and via centres.
#derive(Eq, ToJson, FromJson)
pub(all) struct Sheet {
  step_um : Int32
  area_mm2 : Double
  links : Array[(Int32, Int32, Double)]
}

///|
/// Centre-sampled square cells, insulated perimeter and cutouts.
/// For each driven port solve Laplace on free cells by conjugate gradients.
/// Summing current into each grounded port gives one column of the
/// terminal admittance. The same reduction applies to uniform sheet L.
pub fn reduce_sheet(
  path : String,
  bounds : (Int32, Int32, Int32, Int32),
  ports : Array[Array[(Int32, Int32)]],
  radius : Int32,
  step : Int32,
) -> Sheet raise {
  guard step > 0 && step <= radius && ports.length() >= 2 else {
    fail("Invalid copper mesh")
  }
  let rows = contours(path)
  let (x0, y0, x1, y1) = bounds
  let w = (x1 - x0 + step - 1) / step + 2
  let h = (y1 - y0 + step - 1) / step + 2
  let grid = Array::make(w * h, -1)
  let terminals = Array::makei(ports.length(), _ => [])
  let cells = []
  let mut area = 0
  for j in 1..<(h - 1) {
    let y = y0 + j * step - step / 2
    for i in 1..<(w - 1) {
      let x = x0 + i * step - step / 2
      if covered(rows, x.to_double(), y.to_double()) {
        area += 1
        grid[j * w + i] = cells.length()
        cells.push(j * w + i)
      }
    }
  }
  for id, group in ports {
    guard !group.is_empty() else { fail("Empty contact group") }
    for xy in group {
      let mut found = false
      for
        j in ((xy.1 - y0 - radius) / step).max(1)..<=(2 +
        (xy.1 - y0 + radius) / step).min(h - 2) {
        for
          i in ((xy.0 - x0 - radius) / step).max(1)..<=(2 +
          (xy.0 - x0 + radius) / step).min(w - 2) {
          let dx = x0 + i * step - step / 2 - xy.0
          let dy = y0 + j * step - step / 2 - xy.1
          let k = j * w + i
          if grid[k] != -1 && dx * dx + dy * dy <= radius * radius {
            guard grid[k] >= 0 || grid[k] == -id - 2 else {
              fail("Port overlap")
            }
            grid[k] = -id - 2
            found = true
          }
        }
      }
      guard found else { fail("Port outside copper") }
    }
  }
  let direct = Array::makei(ports.length(), _ => {
    Array::make(ports.length(), 0.0)
  })
  for k in cells {
    if grid[k] < -1 {
      for offset in [-1, 1, -w, w] {
        if grid[k + offset] < -1 && grid[k + offset] != grid[k] {
          direct[-grid[k] - 2][-grid[k + offset] - 2] += 1
        }
      }
    }
  }
  let free = cells.filter(k => grid[k] >= 0)
  for i, k in free {
    grid[k] = i
  }
  let n = free.length()
  let neighbours = Array::make(n * 4, 0)
  let degree = Array::make(n, 0.0)
  for i, k in free {
    for j, offset in [-1, 1, -w, w] {
      let other = grid[k + offset]
      neighbours[i * 4 + j] = if other >= 0 { other } else { n }
      if other != -1 {
        degree[i] += 1
      }
      if other < -1 {
        terminals[-other - 2].push(i)
      }
    }
  }
  let links = []
  for src in 0..<(ports.length() - 1) {
    let r = Array::make(n, 0.0)
    for i in terminals[src] {
      r[i] += 1
    }
    let x = Array::make(n, 0.0)
    let d = r.copy()
    d.push(0)
    let q = Array::make(n, 0.0)
    let mut rr = r.fold(init=0.0, fn(s, v) { s + v * v })
    for iter in 0..<5000 {
      if rr < 1.0e-15 {
        break
      }
      let mut den = 0.0
      for i in 0..<n {
        let k = i * 4
        q[i] = degree[i] * d[i] -
          d[neighbours[k]] -
          d[neighbours[k + 1]] -
          d[neighbours[k + 2]] -
          d[neighbours[k + 3]]
        den += d[i] * q[i]
      }
      let alpha = rr / den
      let mut next = 0.0
      for i in 0..<n {
        x[i] += alpha * d[i]
        r[i] -= alpha * q[i]
        next += r[i] * r[i]
      }
      let beta = next / rr
      for i in 0..<n {
        d[i] = r[i] + beta * d[i]
      }
      rr = next
      if iter == 4999 {
        fail("Sheet did not converge")
      }
    }
    for dst in (src + 1)..<ports.length() {
      let g = terminals[dst].fold(init=direct[src][dst], fn(s, i) { s + x[i] })
      if g > 1.0e-7 {
        links.push((src, dst, g))
      }
    }
  }
  let reached : Set[Int32] = Set([0])
  for _ in 0..<ports.length() {
    for link in links {
      if reached.contains(link.0) || reached.contains(link.1) {
        reached.insert(link.0)
        reached.insert(link.1)
      }
    }
  }
  guard reached.length() == ports.length() else { fail("Disconnected ports") }
  {
    step_um: step,
    area_mm2: area.to_double() * step.to_double() * step.to_double() / 1.0e6,
    links,
  }
}
