///|
/// A soft corridor around the other polarity. Never paint a hole or
/// classify a remote half-stack as copper on the current foil.
fn h_guide(grid : RGrid, n : String) -> Unit {
  let mate = n[:n.length() - 1].to_owned() +
    (if n.has_suffix("N") { "P" } else { "N" })
  for t in grid.r.traces {
    if t.net != mate || t.layer == "via" {
      continue
    }
    for cell in u_cells(t) {
      for x in -7..<=7 {
        for y in -7..<=7 {
          let k = cell + x + y * RX
          if k < 0 || k >= RC * 4 {
            continue
          }
          let r = x * x + y * y
          if r <= 30 {
            grid.mates[k] = 1
          } else if r <= 52 && grid.mates[k] == 0 {
            grid.mates[k] = 2
          }
        }
      }
    }
  }
}

///|
/// Rip up every selected branch before reserving new corridors. Retain
/// both landing points, including any fork shared with a second port.
fn h_group(
  g : Geometry,
  b : FGroup,
  batch : Array[Json],
  step : Json,
) -> Geometry raise {
  let removed = []
  let jobs = []
  let paths = Map([])
  let skip = Set([])
  let selected = Set([])
  for cut in batch {
    guard cut
      is [String(n), Number(idx, ..), String(order), Number(seed, ..), ..] &&
      b.nets.contains(n) else {
      fail("Invalid ordered branch")
    }
    let runs = paths.get_or_init(n, () => g_runs(g, n))
    let i = idx.to_int()
    guard i >= 0 && i < runs.length() && !selected.contains((n, i)) else {
      fail("Invalid path " + n)
    }
    selected.insert((n, i))
    skip.insert((n, i))
    let branch = runs[i]
    let mut run = branch
    if cut is [_, _, _, _, _, _, Number(start, ..), Number(end, ..), ..] {
      let lo = start.to_int()
      let hi = branch.length() - end.to_int()
      guard lo >= 0 && hi <= branch.length() && lo < hi else {
        fail("Invalid branch range")
      }
      run = branch[lo:hi].to_owned()
      runs[i] = branch[:lo].to_owned() + branch[hi:].to_owned()
      skip.remove((n, i))
    }
    let a = run[0]
    let z = run.last().unwrap()
    fn barrel(x : Int32, y : Int32) {
      g.parts.any(p => {
        p.pads.any(pin => {
          pin.drill > 0 &&
          pin.net == n &&
          r_xy(r_cell(pin.x, pin.y, 0)) == (x, y)
        })
      })
    }
    guard order != "" &&
      a.layer != "via" &&
      z.layer != "via" &&
      (order.has_prefix(t_layer(a.layer).to_string()) || barrel(a.x, a.y)) &&
      (order.has_suffix(t_layer(z.layer).to_string()) || barrel(z.u, z.v)) else {
      fail("Layer endpoint " + n)
    }
    removed.append(run)
    jobs.push(
      (
        n,
        (a.x, a.y),
        (z.u, z.v),
        order,
        seed.to_int(),
        cut is [_, _, _, _, true, ..],
        cut is [_, _, _, _, _, true, ..],
      ),
    )
  }
  let fixed = g.traces.filter(t => !paths.contains(t.net))
  for n, runs in paths {
    for i, run in runs {
      if !skip.contains((n, i)) {
        fixed.append(run)
      }
    }
  }
  let replacements : Map[XY, XY] = Map([])
  let parts = g.parts.copy()
  if step is { "bank": raw, .. } {
    let designs : Array[GSite] = @json.from_json(raw)
    guard designs.all(d => {
      (d.id.has_prefix("C") || d.id.has_prefix("R")) &&
      g.parts.any(p => {
        p.id == d.id &&
        p.pads.length() == 2 &&
        p.pads.all(a => {
          a.drill == 0 && (b.nets.contains(a.net) || g_control(a.net))
        })
      })
    }) else {
      fail("Ineligible escape bank")
    }
    let (placed, _) = g_place(g, designs, fixed)
    for i, p in placed.parts {
      if p == parts[i] {
        continue
      }
      for j, pin in parts[i].pads {
        let src = r_xy(r_cell(pin.x, pin.y, 0))
        let dst = p.pads[j]
        guard !fixed.any(t => {
            t.net == pin.net && ((t.x, t.y) == src || (t.u, t.v) == src)
          }) &&
          (
            !b.nets.contains(pin.net) ||
            jobs.any(job => job.0 == pin.net && (job.1 == src || job.2 == src))
          ) else {
          fail("Bank left an anchored branch " + pin.net)
        }
        replacements[src] = r_xy(r_cell(dst.x, dst.y, 0))
      }
      parts[i] = p
    }
  }
  if step
    is {
      "shift": [String(id), Number(x, ..), Number(y, ..), Number(rot, ..)],
      ..
    } {
    guard ["C286", "C287"].contains(id) else { fail("Unrecognized capacitor") }
    for i, p in parts {
      if p.id != id {
        continue
      }
      let q = @opt.place(p, x.to_int(), y.to_int(), turns=rot.to_int())
      for j, pin in p.pads {
        let dst = q.pads[j]
        replacements[r_xy(r_cell(pin.x, pin.y, 0))] = r_xy(
          r_cell(dst.x, dst.y, 0),
        )
      }
      parts[i] = q
    }
  }
  let board = { ..g, parts, traces: fixed, }
  let opened = if jobs.any(j => j.5) {
    h_unstitch(board, removed)
  } else {
    board
  }
  let grid = RGrid::new(
    { ..k_router(opened), traces: opened.traces.copy(), width: 122000, },
    split=true,
    bores=g_bores(g),
  )
  if step is { "avoid": Array(holes), .. } {
    for entry in holes {
      guard entry is [Number(x, ..), Number(y, ..), Number(r, ..)] else {
        fail("Invalid blocked return site")
      }
      for dx in -20..<=20 {
        for dy in -20..<=20 {
          if dx * dx + dy * dy > r.to_int() * r.to_int() {
            continue
          }
          let k = r_cell(x.to_int() + dx * RS, y.to_int() + dy * RS, 0)
          grid.halves[k] = 3
          grid.drill[k] = true
        }
      }
    }
  }
  let mask = h_mask(g)
  let ts = []
  for (n, a, z, order, seed, _, relax) in jobs {
    if seed >= 12 {
      grid.mates.fill(0)
    }
    let q = h_walk(
      grid,
      n,
      replacements.get(a).unwrap_or(a),
      replacements.get(z).unwrap_or(z),
      order,
      seed,
      if relax {
        FixedArray::make(0, false)
      } else {
        mask
      },
    )
    guard !q.is_empty() else { fail("No corridor " + n + " " + order) }
    for i, t in q {
      let faces = if t.layer == "via" && i > 0 && i + 1 < q.length() {
        let x = t_layer(q[i - 1].layer) % 2
        let y = t_layer(q[i + 1].layer) % 2
        (1 << x) | (1 << y)
      } else {
        3
      }
      grid.paint(t, faces~)
      grid.r.traces.push(t)
    }
    ts.append(q)
  }
  let keep = board.traces.filter(t => {
    t.net != "GND" ||
    t.layer != "via" ||
    opened.traces.contains(t) ||
    !ts.any(q => foreign_touch(q, t, clearance=105))
  })
  let routed = { ..g, parts, traces: keep + ts, }
  if step is { "shift": [String(id), ..], .. } &&
    !e_fits(
      { ..routed, parts: parts.filter(p => p.id != id), },
      e_part(routed, id),
    ) {
    fail("Conflicting escape")
  }
  routed
}

///|
/// Short connector escapes with a common, parallel outer trunk. Enter
/// and leave at 45 degrees. Search the legal corridor between both pads.
fn h_escape(g : Geometry, b : FGroup, direct : Set[String]) -> Geometry raise {
  let root = b.roots.iter().find_first(k => k == "SSTX" || k == "SSRX").unwrap()
  let legs = [root + "_N", root + "_P"]
  let ends = legs.map(n => {
    let run = g_runs(g, n)[0]
    (run[0], run.last().unwrap())
  })
  let fixed = g.traces.filter(t => !legs.contains(t.net))
  let open = { ..g, traces: fixed, }
  let region = f_local(open, g.traces.filter(t => legs.contains(t.net)))
  let mut best = 1.0e9
  let mut result = None
  for gap in [5, 6, 4] {
    for offset in 8..<=12 {
      let ts = []
      let mut good = true
      for i, (a, z) in ends {
        let x = ends[0].0.x + RS * (offset + i * gap)
        let start = a.y + 480
        let stop = z.v - 480
        let points = [
          (a.x, a.y),
          (a.x, start),
          (x, start + (x - a.x).abs()),
          (x, stop - (x - z.u).abs()),
          (z.u, stop),
          (z.u, z.v),
        ]
        if points[3].1 - points[2].1 < 480 {
          good = false
          break
        }
        for j in 1..<points.length() {
          let (x, y) = points[j - 1]
          let (u, v) = points[j]
          let t = { ..a, x, y, u, v, width: 175, }
          if !e_clear(region, t) ||
            ts.any(q => foreign_touch(q, t, clearance=105)) {
            good = false
            break
          }
          ts.push(t)
        }
      }
      if !good {
        continue
      }
      let h = e_impedance(
        { ..open, traces: fixed + ts, },
        sections=[root],
        strict=true,
      )
      let pair = e_pair(h, b.keys[0], direct)
      let audit = RAudit::new(g.parts, Set([]))
      audit.pairs(h, sections=[root])
      let k = audit.screens[root]
      let cost = pair.delay() * 6 + k.worst - k.coupled
      if !k.outside() && k.coupled > 0 && pair.skew() < 0.25 && cost < best {
        best = cost
        result = Some(h)
      }
    }
  }
  guard result is Some(h) else { fail("No parallel escape") }
  h
}
