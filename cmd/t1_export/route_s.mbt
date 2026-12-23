///|
/// Negotiated congestion on the same six-layer board as R. The extra
/// raster after the four track rasters accounts for *all* via barrels.
/// Fixed copper never participates in congestion trading.
struct SRoute {
  carrier : Bool
  q : SFrontier
  g : RGrid
  use_count : FixedArray[Int32]
  history : FixedArray[Int32]
  own_holes : FixedArray[Int32]
  lines : Array[Int32]
  barrels : Array[Int32]
  rings : Array[Int32]
  mut bundle : Bool
  mut fee : Int32
  mut extra_via : Int32
  mut follow : Int32
  returns : FixedArray[Bool]
}

///|
fn s_disk(radius : Int32) -> Array[Int32] {
  let offsets = []
  for a in -8..<=8 {
    for b in -8..<=8 {
      if (a * a + b * b) * RS * RS < radius * radius {
        offsets.push(a + b * RX)
      }
    }
  }
  offsets
}

///|
fn SRoute::new(
  g : RGrid,
  carrier~ : Bool = false,
  returns~ : FixedArray[Bool] = FixedArray::make(0, false),
) -> SRoute {
  {
    g,
    carrier,
    returns,
    q: SFrontier::new(),
    use_count: FixedArray::make(5 * RC, 0),
    history: FixedArray::make(5 * RC, 0),
    own_holes: FixedArray::make(RC, 0),
    lines: s_disk(225),
    barrels: s_disk(365),
    rings: s_disk(503),
    bundle: false,
    fee: 0,
    extra_via: 0,
    follow: 0,
  }
}

///|
fn SRoute::paint(s : SRoute, a : SBranch, delta : Int32) -> Unit {
  let demand = s.use_count
  for i, k in a.path {
    for off in s.lines {
      demand[k + off] += delta
    }
    let xy = k % RC
    for off in s.barrels {
      demand[4 * RC + xy + off] += delta
    }
    if (i == 0 && a.to is None) || (i > 0 && a.path[i - 1] / RC != k / RC) {
      for off in s.barrels {
        for z in 0..<4 {
          demand[z * RC + xy + off] += delta
        }
      }
      for off in s.rings {
        demand[4 * RC + xy + off] += delta
      }
    }
  }
}

///|
fn SRoute::holes(s : SRoute, a : SBranch, delta : Int32) -> Unit {
  for i, k in a.path {
    if (i == 0 && a.to is None) || (i > 0 && a.path[i - 1] / RC != k / RC) {
      for off in s.rings {
        s.own_holes[k % RC + off] += delta
      }
    }
  }
}

///|
fn SRoute::penalty(s : SRoute, k : Int32) -> Int32 {
  if s.fee < 0 {
    return 0
  }
  s.history[k] + (if s.use_count[k] > 0 { s.fee } else { 0 })
}

///|
fn s_usable(k : Int32) -> Bool {
  let z = k / RC
  let (x, y) = r_xy(k)
  if x < 640 || y < 640 || x > 121360 || y > 112360 {
    return false
  }
  if z < 2 {
    return true
  }
  if x > 53000 && y < 41800 {
    return false
  }
  if z == 2 &&
    ((x > 59000 && x < 73000 && y > 64500) || (x > 75400 && y > 42000)) {
    return false
  }
  if z == 3 &&
    ((x > 72000 && y > 68500) || (x > 38000 && x < 58450 && y > 60300)) {
    return false
  }
  true
}

///|
fn SRoute::search(
  s : SRoute,
  n : SNet,
  a : SBranch,
  reverse : Bool,
  style? : UStyle,
  single_layer~ : Bool = false,
  market? : SRoute,
  external~ : Bool = false,
  transfer~ : Int32 = 0,
  limit~ : Int32 = 0,
  laminate~ : Bool = false,
) -> Array[Int32] {
  let g = s.g
  let source = if reverse { a.to.unwrap() } else { a.pin }
  let target = if reverse { Some(a.pin) } else { a.to }
  let ground = target is None
  let constrained = s.returns.length() > 0 && s_monitored(n.name)
  let fast = (constrained || r_priority(n.name) <= 3) && !ground
  let pair = constrained && (n.name.has_suffix("_P") || n.name.has_suffix("_N"))
  let goal = target.unwrap_or(source)
  let (u, v) = r_xy(goal.cell)
  let heap = s.q
  heap.reset()
  let trim = s.fee < -1
  let plus = !trim &&
    (n.name.has_suffix("_P") || (s.fee < 0 && n.name.has_suffix("_N")))
  g.run += 1
  let epoch = g.run
  for z in 0..<(if s.carrier { 3 } else { 4 }) {
    if (external && z > 1 && (source.hole || !laminate)) ||
      (!source.hole && z != source.cell / RC) {
      continue
    }
    let cell = source.cell % RC + z * RC
    if g.mask[cell] != 0 && g.mask[cell] != n.id {
      continue
    }
    g.cost[cell] = 0
    g.parent[cell] = -1
    g.epoch[cell] = epoch
    heap.push(cell, 0)
  }
  let mut count = 0
  let mut finish = -1
  let mut best = 999999999
  while true {
    let k = heap.take()
    if k < 0 {
      break
    }
    if g.epoch[k] != epoch {
      continue
    }
    g.epoch[k] = -epoch
    let here = g.cost[k]
    if ground && here >= best {
      break
    }
    let z = k / RC
    let xy = k % RC
    let hole = (
        !g.drill[xy] ||
        (external && laminate && g.halves.length() > 0 && g.halves[xy] != 3)
      ) &&
      (!constrained || s.returns[xy]) &&
      s.own_holes[xy] == 0 &&
      (s.fee >= 0 || s.use_count[4 * RC + xy] == 0)
    if !ground && xy == goal.cell % RC && (goal.hole || z == goal.cell / RC) {
      finish = k
      break
    }
    if ground && hole {
      let cost = here + s.penalty(4 * RC + xy) * 4
      if cost < best {
        best = cost
        finish = k
      }
    }
    count += 1
    if count >
      (if ground {
        11000
      } else if s.carrier && s.fee >= 0 {
        65000
      } else if limit > 0 {
        limit
      } else if s.bundle {
        if single_layer {
          8500
        } else {
          125000
        }
      } else if s.fee < 0 {
        45000
      } else if reverse {
        800000
      } else {
        270000
      }) {
      break
    }
    for dir in 0..<(if ground || !hole { 8 } else { 12 }) {
      let via = dir >= 8
      if via &&
        (
          (s.bundle && single_layer) ||
          (external && (single_layer || (!laminate && dir > 9)))
        ) {
        continue
      }
      let j = match dir {
        0 => k + 1
        1 => k - 1
        2 => k + RX
        3 => k - RX
        4 => k + RX + 1
        5 => k + RX - 1
        6 => k - RX + 1
        7 => k - RX - 1
        _ => xy + (dir - 8) * RC
      }
      if external && via && laminate && dir - 8 > 1 && z > 1 {
        continue
      }
      if g.epoch[j] == -epoch || (g.epoch[j] == epoch && g.cost[j] <= here + 10) {
        continue
      }
      if (g.mask[j] != 0 && g.mask[j] != n.id) ||
        !(if s.carrier { elf_cell(j) } else { s_usable(j) }) {
        continue
      }
      if s.fee < 0 && s.use_count[j] > 0 {
        continue
      }
      let (x, y) = r_xy(j)
      let dz = j / RC
      let bend = g.parent[k] != -1 &&
        k - g.parent[k] != j - k &&
        g.parent[k] / RC == z
      let mut price = s.penalty(j)
      if via {
        if dz == z {
          continue
        }
        if pair && (z > 1 || dz > 1) {
          price += 290
        }
        // A new through hole must clear earlier transitions on this walk.
        let mut valid = true
        let mut p = k
        for _ in 0..<9 {
          if g.parent[p] < 0 {
            break
          }
          let prev = g.parent[p]
          if prev / RC != p / RC {
            let (vx, vy) = r_xy(p)
            if (vx - x).abs() < 500 &&
              (vy - y).abs() < 500 &&
              (vx - x) * (vx - x) + (vy - y) * (vy - y) < 250000 {
              valid = false
            }
            break
          }
          p = prev
        }
        if !valid {
          continue
        }
        price += s.extra_via +
          s.penalty(4 * RC + xy) * 4 +
          (if trim {
            if s.fee == -2 {
              160
            } else {
              390
            }
          } else if fast {
            370
          } else {
            285
          })
        if g.escape[xy] != 0 || g.escape[xy + RC] != 0 {
          price += 320
        }
      } else {
        price += (if dir >= 4 { 14 } else { 10 }) +
          (if bend { if trim { 9 } else if fast { 27 } else { 16 } } else { 0 })
        if z >= 2 && (!trim || pair) {
          price += if pair { 8 } else { 3 }
        }
        if g.escape[j] != 0 && g.escape[j] != n.id {
          price += 47
        }
        if external && s.follow > 0 && g.mates[j] != n.id {
          price += s.follow
        }
        if plus && g.mates[j] != n.id {
          price += if pair { 7 } else if s.fee < 0 { 5 } else { 3 }
        }
        if s.fee == -4 {
          if s.history[j] > 0 {
            price += 12
          }
          if g.mates[j] != n.id {
            price += 5
          }
        }
      }
      if style is Some(u) {
        if via {
          price = u.via + (if z > 1 || dz > 1 { u.stub } else { 0 })
          if g.escape[xy] != 0 || g.escape[xy + RC] != 0 {
            price += 180
          }
        } else {
          price = (if dir >= 4 { 14 } else { 10 }) +
            (if bend { u.bend } else { 0 })
          if z >= 2 {
            price += u.inner
          }
          if g.escape[j] != 0 && g.escape[j] != n.id {
            price += 33
          }
          if s.history[j] > 0 {
            price += u.parallel
          }
          if g.mates[j] != n.id {
            price += u.split
          }
        }
      }
      if market is Some(m) {
        if dz > 1 || (via && z == goal.cell / RC) {
          continue
        }
        let pos = if via { 4 * RC + xy } else { j }
        price += m.history[pos] + (if m.use_count[pos] > 0 { m.fee } else { 0 })
      }
      if via {
        if external &&
          laminate &&
          g.drill[xy] &&
          ((z <= 1 && dz <= 1) || (g.halves[xy] & (1 << (z % 2))) != 0) {
          continue
        }
        if laminate && external && (z > 1 || dz > 1) && (z - dz).abs() != 2 {
          continue
        }
        price += transfer
        if external && laminate && (z > 1 || dz > 1) {
          price -= 245
        }
      }
      let cost = here + price
      if g.epoch[j] == epoch && g.cost[j] <= cost {
        continue
      }
      g.epoch[j] = epoch
      g.cost[j] = cost
      g.parent[j] = k
      let dx = (x - u).abs() / RS
      let dy = (y - v).abs() / RS
      let guess = if ground {
        0
      } else if s.bundle {
        17 * dx.max(dy) +
        7 * dx.min(dy) +
        (if goal.hole || dz == goal.cell / RC { 0 } else { 400 })
      } else if trim {
        10 * dx.max(dy) +
        4 * dx.min(dy) +
        (if goal.hole || dz == goal.cell / RC { 0 } else { 160 })
      } else {
        14 * dx.max(dy) +
        6 * dx.min(dy) +
        (if goal.hole || dz == goal.cell / RC { 0 } else { 285 })
      }
      heap.push(j, cost + guess)
    }
  }
  let path = []
  while finish >= 0 {
    path.push(finish)
    finish = g.parent[finish]
  }
  path
}

///|
fn SRoute::conflict(s : SRoute, b : SBranch, heat : Int32) -> Int32 {
  let mut bad = 0
  for i, k in b.path {
    let via = (i == 0 && b.to is None) ||
      (i > 0 && b.path[i - 1] / RC != k / RC)
    if s.use_count[k] > 0 {
      bad += 1
      s.history[k] += heat
    }
    let hole = 4 * RC + k % RC
    if via && s.use_count[hole] > 0 {
      bad += 5
      s.history[hole] += heat * 2
    }
  }
  bad
}

///|
fn SRoute::mark_mate(s : SRoute, n : SNet) -> Unit {
  if !n.name.has_suffix("_N") {
    return
  }
  let p = s.g.owners
    .get(n.name[:n.name.length() - 1].to_owned() + "P")
    .unwrap_or(0)
  if p == 0 {
    return
  }
  for a in n.tree {
    for k in a.path {
      for i in -5..<=5 {
        for j in -5..<=5 {
          if i * i + j * j >= 9 && i * i + j * j <= 26 {
            s.g.mates[k + i + j * RX] = p
          }
        }
      }
    }
  }
}

///|
fn SRoute::emit(s : SRoute, n : SNet, b : SBranch) -> Unit {
  let r = s.g.r
  let path = b.path
  if path.is_empty() {
    return
  }
  if b.to is None {
    r.line(n.name, "via", r_xy(path[0]), r_xy(path[0]), 400)
  }
  let mut start = path[0]
  for i in 1..<path.length() {
    let k = path[i]
    if path[i - 1] / RC != k / RC {
      r.line(n.name, "via", r_xy(k), r_xy(k), 400)
    } else if i == path.length() - 1 || k - path[i - 1] != path[i + 1] - k {
      r.line(n.name, r_layer(k / RC), r_xy(start), r_xy(k), 120)
    } else {
      continue
    }
    start = k
  }
}

///|
fn SRoute::solve(s : SRoute, nets : Array[SNet], dir : String) -> Unit raise {
  let t = s.returns.length() > 0
  let prefix = dir + (if t { "/T1-T." } else { "/T1-S." })
  let stats = []
  let mut solved = false
  for pass in 0..<(if t { 400 } else { 225 }) {
    s.fee = if t && pass > 48 {
      if pass % 12 < 4 {
        240
      } else {
        950
      }
    } else {
      75 + pass * 17
    }
    let mut dirty = 0
    let mut missed = 0
    let mut conflicts = 0
    for n in nets {
      for a in n.tree {
        s.paint(a, -1)
        s.holes(a, 1)
      }
      for a in n.tree {
        if !a.dirty && s.conflict(a, 0) == 0 {
          continue
        }
        s.holes(a, -1)
        let mut path = s.search(
          n,
          a,
          t && a.to is Some(_) && pass > 48 && pass % 2 == 0,
        )
        if path.is_empty() && a.to is Some(_) {
          path = s.search(n, a, true)
        }
        if !path.is_empty() {
          a.path = path
        }
        s.holes(a, 1)
      }
      for a in n.tree {
        s.paint(a, 1)
        s.holes(a, -1)
      }
      s.mark_mate(n)
    }
    let failures : Array[Json] = []
    for n in nets {
      for a in n.tree {
        s.paint(a, -1)
      }
      for a in n.tree {
        let bad = s.conflict(
          a,
          if t && pass > 48 {
            125
          } else {
            22 + pass / 2
          },
        )
        a.dirty = bad > 0 || a.path.is_empty()
        if a.path.is_empty() {
          missed += 1
        }
        if a.dirty {
          dirty += 1
          failures.push({
            "net": n.name,
            "pin": a.pin.address,
            "to": a.to.map(t => t.address).unwrap_or("GND plane"),
            "conflicts": bad,
          })
        }
        conflicts += bad
      }
      for a in n.tree {
        s.paint(a, 1)
      }
    }
    let row : Json = {
      "pass": pass,
      "dirty": dirty,
      "missing": missed,
      "cost": conflicts,
    }
    stats.push(row)
    println(row.stringify())
    @fs.write_string_to_file(
      prefix + "gaps.json",
      @json.to_json(failures).stringify(),
    )
    @fs.write_string_to_file(
      prefix + "search.json",
      @json.to_json(stats).stringify(),
    )
    if dirty == 0 {
      solved = true
      break
    }
  }
  if !solved {
    fail("Negotiation left unresolved branches")
  }
  let base = s.g.r.traces.length()
  let edits = s.polish(nets)
  let trimmed = s.trim_pairs(nets)
  let separated = if t { s.t_corridors(nets) } else { 0 }
  for n in nets {
    for b in n.tree {
      s.paint(b, -1)
    }
    for b in n.tree {
      guard s.conflict(b, 0) == 0 else {
        fail("Post-route conflict in " + n.name)
      }
    }
    for b in n.tree {
      s.paint(b, 1)
    }
  }
  for n in nets {
    for a in n.tree {
      s.emit(n, a)
    }
  }
  s_widen(s.g.r, base)
  let returns = s_stitch(s.g, base)
  let finish_data : Json = {
    "polished": edits,
    "stitches": returns,
    "trimmed": trimmed,
  }
  if t && finish_data is Object(fields) {
    fields["separated"] = @json.to_json(separated)
  }
  @fs.write_string_to_file(prefix + "finish.json", finish_data.stringify())
}
