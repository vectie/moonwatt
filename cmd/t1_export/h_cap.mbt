///|
/// Reachable copper for each visit before length matching. The final walk
/// checks spacing between barrels and against the newly placed component.
fn h_front(grid : RGrid, n : String, src : XY, order : String) -> Set[Int32] {
  let id = grid.owners[n]
  let mut points = Set([r_cell(src.0, src.1, 0)])
  let mut prev = -1
  for c in order {
    let z = c.to_int() - 48
    let queue = []
    let seen = Set([])
    fn enter(site : Int32) {
      if seen.contains(site) {
        return
      }
      let k = site + RC * z
      let (x, y) = r_xy(k)
      if x < 1500 || x > 22000 || y < 55000 || y > 80000 || !s_usable(k) {
        return
      }
      if grid.mask[k] == 0 || grid.mask[k] == id {
        seen.insert(site)
        queue.push(site)
      }
    }
    for t in points {
      if prev < 0 ||
        !grid.drill[t] ||
        (prev % 2 == z % 2 && (grid.halves[t] & (1 << (z % 2))) == 0) {
        enter(t)
      }
    }
    let steps = [1, -1, RX, -RX, 1 + RX, 1 - RX, RX - 1, -1 - RX]
    while queue.pop() is Some(k) {
      for dir in steps {
        enter(k + dir)
      }
    }
    prev = z
    points = seen
  }
  points
}

///|
fn h_positions(g : Geometry, id : String) -> Unit raise {
  let cap = e_part(g, id)
  let a = cap.pads[0].net
  let b = cap.pads[1].net
  let aa = g_runs(g, a)
  let bb = g_runs(g, b)
  let path = aa.remove(0)
  let leg = bb.remove(1)
  let q = leg.last().unwrap()
  let view = h_unstitch(
    {
      ..g,
      parts: g.parts.filter(p => p.id != id),
      traces: g.traces.filter(t => t.net != a && t.net != b) +
      aa.flatten() +
      bb.flatten(),
    },
    path + leg,
  )
  let grid = RGrid::new(
    { ..k_router(view), width: 122000, },
    split=true,
    bores=g_bores(g),
  )
  let region = f_local(view, path + leg)
  for
    (one, two) in (if id == "C287" {
      [("0101", "1"), ("01", "101")]
    } else {
      [("0201", "1")]
    }) {
    let from = h_front(grid, a, (path[0].x, path[0].y), one)
    let to = h_front(grid, b, (q.u, q.v), two)
    let sites = []
    for x in 60..<230 {
      for y in 728..<948 {
        for r in 0..<4 {
          let p = @opt.place(cap, x * RS, y * RS, turns=r)
          if !from.contains(r_cell(p.pads[0].x, p.pads[0].y, 0)) ||
            !to.contains(r_cell(p.pads[1].x, p.pads[1].y, 0)) ||
            !e_fits(region, p) {
            continue
          }
          let dist = (x * RS - cap.x).abs() + (y * RS - cap.y).abs()
          sites.push((dist, x * RS, y * RS, r))
        }
      }
    }
    sites.sort()
    println(
      "\{id} \{one} \{two} fields \{from.length()} \{to.length()} sites \{sites.length()}",
    )
    for (_, x, y, r) in sites {
      println("\{id} \{one} \{two} \{x} \{y} \{r}")
    }
  }
}
