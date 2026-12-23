///|
/// Keep the two sides of each series resistor in the timing budget.
/// A short fresh point-to-point solution can be much worse than the
/// archived clock match. Search shortcuts between the original launches.
fn j_clock_error(g : Geometry) -> Double {
  let clock = k_sum(
    g.traces.filter(t => t.net == "GMAC1_TXCLK" || t.net == "B_NetR57_2"),
  )
  let control = k_sum(
    g.traces.filter(t => t.net == "GMAC1_TXCTL" || t.net == "B_NetR55_2"),
  )
  (clock - control).abs()
}

///|
fn j_clock(h : Geometry, parent : Geometry) -> Geometry raise {
  let name = "GMAC1_TXCTL"
  guard g_runs(parent, name) is [run] else {
    fail("Expected a single TX control path")
  }
  let fixed = h.traces.filter(t => t.net != name)
  let r = { ..k_router(h), traces: fixed, width: 122000, }
  let grid = RGrid::new(r, split=true, bores=g_bores(h))
  let s = SRoute::new(grid)
  let old = k_sum(run)
  let bound = j_clock_error(parent)
  let mut best = 1.0e9
  let mut winner = None
  let points = [0]
  for i, t in run {
    if t.layer == "via" {
      points.push(i + 1)
    }
  }
  points.push(run.length() + 1)
  for lo in points {
    for hi in points {
      if hi <= lo + 1 || (lo == 0 && hi == run.length() + 1) {
        continue
      }
      let start = run[lo]
      let last = run[hi - 2]
      let keep = run[:lo].to_owned() + run[hi - 1:].to_owned()
      if keep.filter(t => t.layer == "via").length() > 4 ||
        keep.any(t => fixed.any(q => foreign_touch(t, q, clearance=100))) {
        continue
      }
      let pin : RPin = {
        address: name,
        cell: r_cell(start.x, start.y, t_layer(start.layer)),
        hole: false,
      }
      let branch = u_branch(pin, {
        ..pin,
        cell: r_cell(last.u, last.v, t_layer(last.layer)),
      })
      let net : SNet = { id: grid.owners[name], name, tree: [branch], }
      let offset = fixed.length()
      for amount in [960, 250, 0] {
        for rev in [true, false] {
          s.fee = if rev { -1 } else { -3 }
          branch.path = s.search(
            net,
            branch,
            rev,
            transfer=amount,
            limit=360000,
          )
          if branch.path.is_empty() {
            continue
          }
          s.emit(net, branch)
          let add = fixed[offset:].to_owned()
          while fixed.length() > offset {
            ignore(fixed.pop())
          }
          if add.any(x => {
              keep.any(y => {
                x.layer == "via" &&
                y.layer == "via" &&
                @opt.distance(x.x, x.y, y.x, y.y) < 0.55
              })
            }) {
            continue
          }
          let path = keep + add
          let count = path.filter(t => t.layer == "via").length()
          let mm = k_sum(path)
          if count > 5 || mm > old || path.any(f_rt5) {
            continue
          }
          let candidate = { ..h, traces: fixed + path, }
          let error = j_clock_error(candidate)
          let price = mm +
            count.to_double() * 4 +
            error * 0.45 +
            path.length().to_double() * 0.025
          if error <= bound &&
            price < best &&
            g_runs(candidate, name).length() == 1 {
            println("TXCTL \{count} visits \{mm} mm, difference \{error}")
            best = price
            winner = Some(candidate)
          }
        }
      }
    }
  }
  // A fixed via can force an unnecessarily long approach. Reopen both
  // sides of an old bend together and retain just the planar waypoint.
  let a = run[0]
  let z = run.last().unwrap()
  let src : RPin = {
    address: name,
    cell: r_cell(a.x, a.y, t_layer(a.layer)),
    hole: false,
  }
  let dst : RPin = {
    address: name,
    cell: r_cell(z.u, z.v, t_layer(z.layer)),
    hole: false,
  }
  let floor = fixed.length()
  let tried = Set([])
  let probes = run.copy()
  for row in 0..<18 {
    probes.push({
      ..a,
      x: 62400,
      u: 76800,
      y: 59040 + row * 1200,
      v: 59040 + row * 1200,
    })
  }
  for row in 0..<8 {
    probes.push({
      ..a,
      x: 33600,
      u: 53760,
      y: 52800 + row * 3200,
      v: 52800 + row * 3200,
    })
  }
  for seg in probes {
    if seg.layer == "via" || @opt.length(seg) < 0.4 {
      continue
    }
    for k in [0, 1, 2, 3, 4, 5] {
      let x = seg.x + (seg.u - seg.x) * k / 6
      let y = seg.y + (seg.v - seg.y) * k / 6
      let len = @opt.distance(a.x, a.y, x, y) + @opt.distance(z.u, z.v, x, y)
      if len < 27 || len > 52 {
        continue
      }
      for layer in [3, 1, 0, 2] {
        let at = r_cell(x, y, layer)
        if tried.contains(at) || grid.mask[at] != 0 || !s_usable(at) {
          continue
        }
        tried.insert(at)
        let via = { ..src, cell: at, }
        let p = u_branch(src, via)
        let q = u_branch(via, dst)
        let net : SNet = { id: grid.owners[name], name, tree: [p, q], }
        for rev in [true, false] {
          s.fee = if rev { -1 } else { -3 }
          p.path = s.search(net, p, rev, transfer=480, limit=230000)
          if p.path.is_empty() {
            continue
          }
          // Reserve the outbound run so the return leg cannot fold back on it.
          let marked = []
          for u in p.path {
            let (px, py) = r_xy(u)
            if (x - px).abs().max((y - py).abs()) <= 240 {
              continue
            }
            for i in -2..<=2 {
              for j in -2..<=2 {
                let v = r_cell(px + i * RS, py + j * RS, u / RC)
                if grid.mask[v] == 0 {
                  grid.mask[v] = -1
                  marked.push(v)
                }
              }
            }
          }
          q.path = s.search(net, q, rev, transfer=480, limit=230000)
          for v in marked {
            grid.mask[v] = 0
          }
          if q.path.is_empty() {
            continue
          }
          s.emit(net, p)
          s.emit(net, q)
          let path = fixed[floor:].to_owned()
          while fixed.length() > floor {
            ignore(fixed.pop())
          }
          let holes = path.filter(t => t.layer == "via")
          let count = holes.length()
          let mm = k_sum(path)

          if count > 3 ||
            mm > old ||
            path.any(f_rt5) ||
            holes.any(x => {
              holes.any(y => x != y && @opt.distance(x.x, x.y, y.x, y.y) < 0.55)
            }) {
            continue
          }
          let candidate = { ..h, traces: fixed + path, }
          let error = j_clock_error(candidate)
          let price = mm +
            count.to_double() * 4 +
            error * 0.45 +
            path.length().to_double() * 0.025
          if error <= bound &&
            price < best &&
            g_runs(candidate, name) is [check] &&
            (k_sum(check) - mm).abs() < 0.0001 {
            if !j_clean_turns(check) {
              continue
            }
            println(
              "Launch \{x},\{y} L\{layer} / TXCTL \{count} vias \{mm} mm, difference \{error}",
            )
            best = price
            winner = Some(candidate)
            if mm < 45.0 {
              return candidate
            }
          }
        }
      }
    }
  }
  guard winner is Some(result) else {
    fail("No shorter clock-matched transfer pattern")
  }
  result
}

///|
fn j_clean_turns(path : Array[@t1.Track]) -> Bool {
  for i, t in path {
    if i == 0 || t.layer == "via" {
      continue
    }
    let prev = path[i - 1]
    if prev.layer == t.layer &&
      (prev.u - prev.x) * (t.u - t.x) + (prev.v - prev.y) * (t.v - t.y) < 0 {
      return false
    }
  }
  true
}
