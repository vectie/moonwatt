///|
/// Only cross the whole stack or drill inside one of the two existing
/// subassemblies. Adjacent visits must include real foil, not two bores
/// on a single site. Codes follow r_layer, not physical layer numbers.
fn h_legal(order : String) -> Bool {
  let mut prev = -1
  if order.length() == 0 || order.length() > 7 {
    return false
  }
  for c in order {
    let z = c.to_int() - 48
    if z < 0 ||
      z > 3 ||
      z == prev ||
      (prev >= 0 && prev % 2 != z % 2 && (prev >= 2 || z >= 2)) {
      return false
    }
    prev = z
  }
  true
}

///|
/// A state includes the visit number, not just the copper layer. In
/// L1→L6→L1 the second L1 visit must not overwrite the first visit.
fn h_walk(
  grid : RGrid,
  n : String,
  a : XY,
  b : XY,
  order : String,
  seed : Int32,
  mask : FixedArray[Bool],
  pad~ : Int32 = 100,
  market? : SRoute,
  cells? : Array[Int32],
) -> Array[@t1.Track] {
  if seed < 0 || !h_legal(order) {
    return []
  }
  let stack : Array[Int32] = []
  for c in order {
    stack.push(c.to_int() - 48)
  }
  let rev = seed % 2 == 1
  if rev {
    stack.rev_in_place()
  }
  let s = if rev { b } else { a }
  let d = if rev { a } else { b }
  let owner = grid.owners[n]
  let x0 = (a.0.min(b.0) / RS - pad).max(0)
  let y0 = (a.1.min(b.1) / RS - pad).max(0)
  let w = (a.0.max(b.0) / RS + pad).min(RX - 1) + 1 - x0
  let size = w * ((a.1.max(b.1) / RS + pad).min(RC / RX - 1) + 1 - y0)
  let start = s.0 / RS - x0 + (s.1 / RS - y0) * w
  let finish = d.0 / RS - x0 + (d.1 / RS - y0) * w + (stack.length() - 1) * size
  let q = SFrontier::new()
  q.reset()
  let prev = FixedArray::make(size * stack.length(), -1)
  let cost = FixedArray::make(size * stack.length(), 2147483647)
  cost[start] = 0
  q.push(start, 0)
  if seed >= 12 {
    h_guide(grid, n)
  }
  let steps = [1, -1, w, -w, 1 + w, 1 - w, w - 1, -1 - w, size]
  let factor = [11, 16, 10, 13, 18, 10][seed / 2 % 6]
  let bend = [12, 7, 24, 4, 16, 1][seed / 2 % 6]
  let mut pops = 0
  while q.take() is k && k >= 0 {
    let c = cost[k]
    if c < 0 {
      continue
    }
    if k == finish {
      let line = []
      let mut i = k
      while i >= 0 {
        let sub = i % size
        line.push(sub % w + x0 + (sub / w + y0) * RX + stack[i / size] * RC)
        i = prev[i]
      }
      if !rev {
        line.rev_in_place()
      }
      if cells is Some(out) {
        out.append(line)
        return []
      }
      let result = []
      let mut begin = line[0]
      for j in 1..<line.length() {
        let p = line[j]
        let (x, y) = r_xy(begin)
        let (u, v) = r_xy(p)
        if line[j - 1] / RC != p / RC {
          result.push(@t1.Track::{
            net: n,
            x: u,
            y: v,
            u,
            v,
            width: 400,
            layer: "via",
          })
        } else if j == line.length() - 1 || p - line[j - 1] != line[j + 1] - p {
          result.push(@t1.Track::{
            net: n,
            x,
            y,
            u,
            v,
            width: 120,
            layer: r_layer(p / RC),
          })
        } else {
          continue
        }
        begin = p
      }
      return result
    }
    pops += 1
    if pops > 500000 {
      break
    }
    cost[k] = -1
    let z = k / size
    let offset = k % size
    let xy = offset % w + x0 + (offset / w + y0) * RX
    let free = z + 1 < stack.length() &&
      (if stack[z] % 2 == stack[z + 1] % 2 {
        (grid.halves[xy] & (1 << (stack[z] % 2))) == 0
      } else {
        !grid.drill[xy]
      }) &&
      (mask.length() == 0 || mask[xy]) &&
      k != start &&
      xy != r_cell(d.0, d.1, 0)
    for dir in 0..<(if free { 9 } else { 8 }) {
      let j = k + steps[dir]
      let via = dir == 8
      if !via && (j < 0 || j / size != z || (offset % w - j % w).abs() > 1) {
        continue
      }
      if cost[j] <= c + 9 {
        continue
      }
      let pos = j % size
      let site = pos % w + x0 + (pos / w + y0) * RX
      let id = site + stack[j / size] * RC
      if site / RX * RS > 110860 ||
        (grid.mask[id] != 0 && grid.mask[id] != owner) ||
        !s_usable(id) {
        continue
      }
      if via {
        let mut p = k
        let mut ok = true
        for _ in 0..<12 {
          if prev[p] < 0 {
            break
          }
          if prev[p] / size != p / size {
            let dx = offset % w - p % w
            let dy = offset / w - p % size / w
            if dx * dx + dy * dy < 44 {
              ok = false
            }
            break
          }
          p = prev[p]
        }
        if !ok {
          continue
        }
      }
      let mut next = c + (if via { 80 } else if dir >= 4 { 14 } else { 10 })
      if market is Some(s) {
        if via && s.own_holes[site] != 0 {
          continue
        }
        let at = if via { 4 * RC + site } else { id }
        if s.fee < 0 && s.use_count[at] > 0 {
          continue
        }
        next += s.penalty(at) * (if via { 4 } else { 1 })
      }
      if !via && prev[k] >= 0 && prev[k] / size == z && j - k != k - prev[k] {
        next += bend
      }
      if !via && stack[z] >= 2 {
        next += [0, 2, 0, 7, 0, 0][seed / 2 % 6]
      }
      if !via && seed >= 12 {
        let rank = grid.mates[id]
        let weight = [3, 9, 25, 14][seed / 12 % 4]
        if rank == 0 {
          next += weight
        } else if rank != 1 {
          next += weight / 2
        }
      }
      if next >= cost[j] {
        continue
      }
      cost[j] = next
      prev[j] = k
      let dx = (site % RX - d.0 / RS).abs()
      let dy = (site / RX - d.1 / RS).abs()
      q.push(
        j,
        next +
        factor * dx.max(dy) +
        factor * 4 / 10 * dx.min(dy) +
        (stack.length() - 1 - j / size) * 80,
      )
    }
  }
  []
}

///|
fn h_mask(g : Geometry) -> FixedArray[Bool] {
  let mask = FixedArray::make(RC, false)
  for t in g.traces {
    if t.net == "GND" && t.layer == "via" {
      t_cover(mask, t.x, t.y, radius=1470)
    }
  }
  mask
}

///|
fn h_board(
  g : Geometry,
  n : String,
  path : Int32,
  clear~ : Bool = false,
) -> (Geometry, Array[@t1.Track], RGrid) raise {
  let runs = g_runs(g, n)
  guard path >= 0 && path < runs.length() else { fail("No branch " + n) }
  let route = runs.remove(path)
  let fixed = g.traces.filter(t => t.net != n) + runs.flatten()
  let h = if clear {
    h_unstitch({ ..g, traces: fixed, }, route)
  } else {
    { ..g, traces: fixed, }
  }
  let grid = RGrid::new(
    { ..k_router(h), width: 122000, },
    split=true,
    bores=g_bores(g),
  )
  (h, route, grid)
}

///|
fn h_matrix(g : Geometry) -> Unit raise {
  let mask = h_mask(g)
  let none = FixedArray::make(0, false)
  for root in t_pairs(g.parts) {
    let ts = g.traces.filter(t => t.net == root + "_P" || t.net == root + "_N")
    if !ts.any(t => t.layer.has_prefix("In")) && root != "USB2_OTG0_D" {
      continue
    }
    for suffix in ["_P", "_N"] {
      let n = root + suffix
      for i, run in g_runs(g, n) {
        let prev = h_order(run)
        if prev.length() <= 1 ||
          run[0].layer == "via" ||
          run.last().unwrap().layer == "via" {
          continue
        }
        let (_, _, grid) = h_board(g, n, i, clear=true)
        let a = (run[0].x, run[0].y)
        let b = (run.last().unwrap().u, run.last().unwrap().v)
        let rows = []
        for
          option in [
            "0", "1", "01", "10", "010", "101", "020", "131", "0101", "1010", "0201",
            "0131", "1020", "1310", "01010", "10101", "01310", "10201", "13101",
            "10131", "02010", "01020",
          ] {
          if !prev.has_prefix(option[:1]) ||
            !prev.has_suffix(option[option.length() - 1:]) ||
            option.length() > prev.length() + 2 {
            continue
          }
          for tight in [true, false] {
            let q = h_walk(
              grid,
              n,
              a,
              b,
              option,
              0,
              if tight {
                mask
              } else {
                none
              },
            )
            if q.is_empty() {
              continue
            }
            rows.push(
              option + (if tight { "=" } else { "+" }) + r_fmt(k_sum(q)),
            )
            break
          }
        }
        println(
          n +
          "#" +
          i.to_string() +
          " " +
          prev +
          " ~" +
          r_fmt(k_sum(run)) +
          " " +
          rows.join(" "),
        )
      }
    }
  }
}
