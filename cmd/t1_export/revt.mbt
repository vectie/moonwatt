///|
/// A signal via can only be drilled where a reserved GND barrel is already
/// in reach. Through pads are included using their actual (off-grid) centres.
fn t_cover(
  mask : FixedArray[Bool],
  x : Int32,
  y : Int32,
  radius~ : Int32 = 1500,
) -> Unit {
  for i in ((x - radius) / RS).max(0)..<=((x + radius) / RS).min(RX - 1) {
    for j in ((y - radius) / RS).max(0)..<=((y + radius) / RS).min(RC / RX - 1) {
      let dx = i * RS - x
      let dy = j * RS - y
      if dx * dx + dy * dy <= radius * radius {
        mask[i + j * RX] = true
      }
    }
  }
}

///|
fn t_ground(g : RGrid, old : Geometry) -> FixedArray[Bool] {
  let start = g.r.traces.length()
  let mask = FixedArray::make(RC, false)
  for t in g.r.traces {
    if t.layer == "via" && t.net == "GND" {
      t_cover(mask, t.x, t.y)
    }
  }
  for p in g.r.parts {
    for a in p.pads {
      if a.net == "GND" && a.drill > 0 {
        t_cover(mask, a.x, a.y)
      }
    }
  }
  // Target the fanout channels alongside U407, USB-C and HDMI first.
  // Snap to the nearest drillable point before greedy coverage.
  for
    (cx, cy) in [
      (33840, 61040),
      (34480, 63600),
      (33440, 59040),
      (35200, 58880),
      (11440, 72160),
      (34880, 54000),
      (33920, 51520),
      (33600, 47760),
      (16000, 39520),
      (17760, 42640),
    ] {
    let mut slot = 0
    let mut loss = 200
    for i in -10..<=10 {
      for j in -10..<=10 {
        let k = r_cell(cx, cy, 0) + i + RX * j
        if !g.drill[k] && i * i + j * j < loss {
          slot = k
          loss = i * i + j * j
        }
      }
    }
    if slot > 0 {
      let (x, y) = r_xy(slot)
      g.r.line("GND", "via", (x, y), (x, y), 400)
      g.paint(g.r.traces.last().unwrap())
      t_cover(mask, x, y)
    }
  }
  let remote = old.traces.filter(t => {
    t.layer == "via" && s_monitored(t.net) && !mask[r_cell(t.x, t.y, 0)]
  })
  for t in remote {
    if mask[r_cell(t.x, t.y, 0)] {
      continue
    }
    // Keep the U407 escape lane free of further stitches. The same
    // strict return mask still applies to every signal via in this box.
    if t.x > 31000 && t.x < 35500 && t.y > 58000 && t.y < 65000 {
      continue
    }
    let mut pick = 0
    let mut best = 0
    for i in -18..<=18 {
      for j in -18..<=18 {
        let d = i * i + j * j
        let k = r_cell(t.x, t.y, 0) + i + j * RX
        if d > 351 || k < 0 || k >= RC || g.drill[k] || !s_usable(k) {
          continue
        }
        let (x, y) = r_xy(k)
        let mut score = 0
        for q in remote {
          if mask[r_cell(q.x, q.y, 0)] {
            continue
          }
          let a = (q.x - x).abs()
          let b = (q.y - y).abs()
          if a < 1500 && b < 1500 && a * a + b * b <= 2250000 {
            score += if a * a + b * b >= 270400 { 1200 } else { 700 }
          }
        }
        score -= d
        if score > best {
          best = score
          pick = k
        }
      }
    }
    if pick > 0 {
      let (x, y) = r_xy(pick)
      g.r.line("GND", "via", (x, y), (x, y), 400)
      g.paint(g.r.traces.last().unwrap())
      t_cover(mask, x, y)
    }
  }
  println(
    "Reserved " + (g.r.traces.length() - start).to_string() + " ground sites",
  )
  mask
}

///|
fn t_design(dir : String) -> Router raise {
  let old = i_baseline("public/t1-s/T1-S.")
  let q = i_baseline("public/t1-q/T1-Q.")
  let mobile : Set[String] = Set([])
  for p in old.parts[q.parts.length():] {
    for a in p.pads {
      if a.net != "GND" && a.net != "SOM12" {
        mobile.insert(a.net)
      }
    }
  }
  let r = {
    ..k_router(old),
    width: 122000,
    traces: old.traces.filter(t => !mobile.contains(t.net) && !s_rewire(t.net)),
  }
  let g = RGrid::new(r)
  let nets = s_forest(g, q.parts.length()).filter(n => {
    n.name != "GND" && n.name != "SOM12"
  })
  let returns = t_ground(g, old)
  let engine = SRoute::new(g, returns~)
  engine.solve(nets, dir)
  t_tune(r, dir)
  @fs.write_string_to_file(
    dir + "/T1-T.sites.json",
    @fs.read_file_to_string("public/t1-s/T1-S.sites.json"),
  )
  r
}

///|
/// After congestion converges, reuse its history raster to count the
/// exterior 3W clearance corridors. Rip up one leg at a time. The opposite
/// leg still blocks copper but does not count as an aggressor.
fn SRoute::t_corridors(s : SRoute, nets : Array[SNet]) -> Int32 {
  let disk = s_disk(600)
  let coupled = s_disk(426)
  for i in 0..<(4 * RC) {
    s.history[i] = 0
    s.g.mates[i] = 0
  }
  fn mark(n : SNet, d : Int32) -> Unit {
    for b in n.tree {
      for k in b.path {
        if k / RC >= 2 {
          continue
        }
        for offset in disk {
          s.history[k + offset] += d
        }
      }
    }
  }
  fn score(path : Array[Int32], id : Int32) -> (Int32, Int32, Int32) {
    let (cost, _, vias) = s_cost(path, id, s.g)
    let mut exposure = 0
    let mut inner = 0
    for i, k in path {
      if s.history[k] > 0 {
        exposure += 1
      }
      if i > 0 &&
        k / RC != path[i - 1] / RC &&
        (k / RC >= 2 || path[i - 1] / RC >= 2) {
        inner += 1
      }
    }
    (cost + exposure * 12, vias, inner)
  }
  for n in nets {
    mark(n, 1)
  }
  s.fee = -4
  let mut count = 0
  for n in nets {
    if !(n.name.has_suffix("_P") || n.name.has_suffix("_N")) {
      continue
    }
    let mate = n.name[:n.name.length() - 1].to_owned() +
      (if n.name.has_suffix("_P") { "N" } else { "P" })
    guard nets.iter().find_first(t => t.name == mate) is Some(m) else {
      continue
    }
    mark(n, -1)
    mark(m, -1)
    for b in m.tree {
      for k in b.path {
        for offset in coupled {
          s.g.mates[k + offset] = n.id
        }
      }
    }
    let mut skew = n.tree.fold(init=0.0, fn(x, b) { x + s_span(b.path) }) -
      m.tree.fold(init=0.0, fn(x, b) { x + s_span(b.path) })
    for b in n.tree {
      s.paint(b, -1)
      s.holes(b, 1)
    }
    for b in n.tree {
      if b.path.length() < 12 {
        continue
      }
      s.holes(b, -1)
      let (base, holes, stubs) = score(b.path, n.id)
      let before = s_span(b.path)
      let mut winner = b.path
      let mut best = base + (skew.abs() * 245).to_int()
      for rev in [false, true] {
        let path = s.search(n, b, rev)
        if path.is_empty() {
          continue
        }
        let (cost, hops, inner) = score(path, n.id)
        if hops > holes || inner > stubs {
          continue
        }
        let after = (skew + s_span(path) - before).abs()
        let price = cost + (after * 245).to_int()
        if price < best && after <= skew.abs().max(0.20) {
          best = price
          winner = path
        }
      }
      if winner != b.path {
        skew += s_span(winner) - before
        b.path = winner
        count += 1
      }
      s.holes(b, 1)
    }
    for b in n.tree {
      s.paint(b, 1)
      s.holes(b, -1)
    }
    mark(n, 1)
    mark(m, 1)
  }
  s.fee = -1
  count
}
