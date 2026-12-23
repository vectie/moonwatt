///|
/// 80 µm raster, five samples per SOM pitch. Ground planes are never
/// routing layers. Exclude the FPGA pours and keep power corridors
/// across the control domain on L3 and L4. Recheck islands after fill.
const RS = 80

///|
const RX = 1525

///|
const RC = 2154825

///|
fn r_cell(x : Int32, y : Int32, z : Int32) -> Int32 {
  (x + 40) / RS + (y + 40) / RS * RX + z * RC
}

///|
fn r_xy(k : Int32) -> XY {
  (k % RX * RS, k % RC / RX * RS)
}

///|
fn r_layer(z : Int32) -> String {
  match z {
    0 => "F.Cu"
    1 => "B.Cu"
    2 => "In2.Cu"
    _ => "In3.Cu"
  }
}

///|
struct RGrid {
  r : Router
  mask : FixedArray[Int32]
  drill : FixedArray[Bool]
  // For split laminates track fixed copper exclusions independently.
  halves : FixedArray[Int32]
  cost : FixedArray[Int32]
  parent : FixedArray[Int32]
  epoch : FixedArray[Int32]
  mut run : Int32
  owners : Map[String, Int32]
  gaps : Array[Json]
  mates : FixedArray[Int32]
  escape : FixedArray[Int32]
}

///|
fn RGrid::block(g : RGrid, k : Int32, n : Int32) -> Unit {
  let old = g.mask[k]
  g.mask[k] = if old == 0 || old == n { n } else { -1 }
}

///|
fn RGrid::paint(g : RGrid, t : @t1.Track, faces~ : Int32 = 3) -> Unit {
  let n = g.owners[t.net]
  let via = t.layer == "via"
  let layer = match t.layer {
    "F.Cu" => 0
    "B.Cu" => 1
    "In2.Cu" => 2
    "In3.Cu" => 3
    _ => -1
  }
  let w = t.width / 2
  let span = (t.x - t.u).abs().max((t.y - t.v).abs()) / 400 + 1
  for i in 0..<span {
    let x = t.x + (t.u - t.x) * i / span
    let y = t.y + (t.v - t.y) * i / span
    let reach = w + 770
    for a in ((x - reach) / RS).max(0)..<=((x + reach) / RS).min(RX - 1) {
      for b in ((y - reach) / RS).max(0)..<=((y + reach) / RS).min(RC / RX - 1) {
        let gap = to_segment(t, a * RS, b * RS) - w.to_double()
        if gap > 340 {
          continue
        }
        let k = a + b * RX
        if gap < 328 {
          g.drill[k] = true
          if g.halves.length() > 0 {
            g.halves[k] = g.halves[k] |
              (if via || layer < 0 { 3 } else { 1 << (layer % 2) })
          }
        }
        if gap < 168 {
          if via {
            for z in 0..<4 {
              if (faces & (1 << (z % 2))) != 0 {
                g.block(k + RC * z, n)
              }
            }
          } else if layer >= 0 {
            g.block(k + RC * layer, n)
          }
        }
      }
    }
  }
}

///|
fn RGrid::new(
  r : Router,
  split~ : Bool = false,
  bores~ : Array[GBore] = [],
) -> RGrid {
  let g : RGrid = {
    r,
    mask: FixedArray::make(RC * 4, 0),
    drill: FixedArray::make(RC, false),
    halves: FixedArray::make(if split { RC } else { 0 }, 0),
    cost: FixedArray::make(RC * 4, 0),
    parent: FixedArray::make(RC * 4, 0),
    epoch: FixedArray::make(RC * 4, 0),
    run: 0,
    owners: net_ids(r.parts),
    escape: FixedArray::make(RC * 4, 0),
    gaps: [],
    mates: FixedArray::make(RC * 4, 0),
  }
  for p in r.parts {
    let face = if @opt.rear(p) { 1 } else { 0 }
    for a in p.pads {
      let owner = g.owners.get(a.net).unwrap_or(-1)
      for
        i in ((a.x - a.w / 2 - 480) / RS).max(0)..<=((a.x + a.w / 2 + 480) / RS).min(
          RX - 1,
        ) {
        for
          j in ((a.y - a.h / 2 - 480) / RS).max(0)..<=((a.y + a.h / 2 + 480) /
          RS).min(RC / RX - 1) {
          let k = i + j * RX
          let d = i_land_gap(p, a, i * RS, j * RS)
          if d < (if a.drill > 0 { 434.0 } else { 338.0 }) {
            g.drill[k] = true
            if g.halves.length() > 0 {
              g.halves[k] = g.halves[k] |
                (if a.drill > 0 { 3 } else { 1 << face })
            }
          }
          if d < (if a.drill > 0 { 269.0 } else { 168.0 }) {
            if a.drill > 0 {
              for z in 0..<4 {
                g.block(k + RC * z, owner)
              }
            } else {
              g.block(k + RC * face, owner)
            }
          }
        }
      }
    }
  }
  // Drill spacing remains reserved through both subassemblies. Only
  // the actual pad faces obstruct foil on the far side of a blind bore.
  let faces = Map([])
  for b in bores {
    faces[(b.x, b.y)] = if b.first == 1 { 1 } else { 2 }
  }
  for t in r.traces {
    g.paint(
      t,
      faces=if t.layer == "via" {
        faces.get((t.x, t.y)).unwrap_or(3)
      } else {
        3
      },
    )
  }
  for p in r.parts {
    if p.pads.length() < 10 {
      continue
    }
    for a in p.pads {
      if a.net == "" || a.net == "GND" || a.drill > 0 || a.w.min(a.h) > 350 {
        continue
      }
      let dx = if a.w < a.h { 0 } else if a.x < p.x { -1 } else { 1 }
      let dy = if dx != 0 { 0 } else if a.y < p.y { -1 } else { 1 }
      let side = if @opt.rear(p) { 1 } else { 0 }
      for j in 0..<(a.w.max(a.h) / 160 + 15) {
        let k = r_cell(a.x + dx * j * RS, a.y + dy * j * RS, side)
        if k >= 0 && k < 2 * RC {
          for off in -2..<=2 {
            g.escape[k + off * (if dx == 0 { 1 } else { RX })] = g.owners[a.net]
          }
        }
      }
    }
  }
  g
}

///|
struct RPin {
  address : String
  cell : Int32
  hole : Bool
}

///|
fn r_spare(x : Int32, y : Int32) -> Bool {
  (x < 35500 && y < 70500) ||
  (x >= 22200 && x < 43000 && y > 42500 && y < 83500)
}

///|
fn RGrid::emit_path(
  g : RGrid,
  k : Int32,
  n : String,
  hint : Int32,
  reserve~ : Bool = true,
) -> Unit {
  let r = g.r
  let start = r.traces.length()
  let mut end = k
  for j = k; g.parent[j] >= 0; {
    let prev = g.parent[j]
    if prev / RC != j / RC {
      let (x, y) = r_xy(j)
      r.line(n, "via", (x, y), (x, y), 450)
      end = prev
    } else if g.parent[prev] < 0 || j - prev != prev - g.parent[prev] {
      r.line(n, r_layer(j / RC), r_xy(prev), r_xy(end), 120)
      end = prev
    }
    if hint > 0 {
      for a in -6..<=6 {
        for b in -6..<=6 {
          let d = a * a + b * b
          if d >= 9 && d <= 30 {
            g.mates[j + a + b * RX] = hint
          }
        }
      }
    }
    continue prev
  }
  if reserve {
    for i in start..<r.traces.length() {
      g.paint(r.traces[i])
    }
  }
  // A* sees existing holes, but a path can revisit a spot on another
  // layer before its own holes have been painted. Collapse short hops
  // between through vias inside this branch. Both old lands remain
  // reserved, so later branches cannot invade the replacement segment.
  let mut i = start + 1
  while i + 2 < r.traces.length() {
    let a = r.traces[i - 1]
    let bridge = r.traces[i]
    let b = r.traces[i + 1]
    let tail = r.traces[i + 2]
    if a.layer == "via" &&
      b.layer == "via" &&
      bridge.layer != "via" &&
      tail.layer != "via" &&
      (a.x, a.y) == (bridge.u, bridge.v) &&
      (b.x, b.y) == (bridge.x, bridge.y) &&
      (tail.u, tail.v) == (b.x, b.y) &&
      @opt.length(bridge) < 0.4 {
      r.traces[i] = { ..bridge, layer: tail.layer, }
      ignore(r.traces.remove(i + 1))
    }
    i += 1
  }
}

///|
fn RGrid::connect(
  g : RGrid,
  net : String,
  a : RPin,
  b : RPin?,
  mate : Int32,
  hint : Int32,
  fast : Bool,
  reserve~ : Bool = true,
) -> Bool {
  let n = g.owners[net]
  let goal = b.map(p => p.cell).unwrap_or(a.cell)
  let (u, v) = r_xy(goal)
  let q : @pq.PriorityQueue[Step] = @pq.PriorityQueue([])
  g.run += 1
  let run = g.run
  for z in 0..<4 {
    if z != a.cell / RC && !a.hole {
      continue
    }
    let cell = a.cell % RC + z * RC
    g.cost[cell] = 0
    g.epoch[cell] = run
    g.parent[cell] = -1
    q.push({ cell, cost: 0, score: 0, })
  }
  let mut visits = 0
  while q.pop() is Some(s) {
    let k = s.cell
    if g.cost[k] != s.cost {
      continue
    }
    let (x, y) = r_xy(k)
    let z = k / RC
    if b is Some(p) && k % RC == goal % RC && (p.hole || z == goal / RC) {
      g.emit_path(k, net, hint, reserve~)
      return true
    }
    if b is None && !g.drill[k % RC] {
      g.emit_path(k, net, 0)
      g.r.line(net, "via", (x, y), (x, y), 450)
      g.paint(g.r.traces.last().unwrap())
      return true
    }
    visits += 1
    if visits > (if b is None { 4500 } else { 120000 }) {
      break
    }
    for dir in 0..<12 {
      let via = dir >= 8
      if via && (g.drill[k % RC] || z == dir - 8 || b is None) {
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
        _ => k % RC + (dir - 8) * RC
      }
      if g.mask[j] != 0 && g.mask[j] != n {
        continue
      }
      let (xx, yy) = r_xy(j)
      if j / RC == 2 &&
        ((xx > 59000 && xx < 73000 && yy > 64500) || (xx > 75400 && yy > 42000)) {
        continue
      }
      if j / RC == 3 && xx > 40000 && yy > 59200 {
        continue
      }
      if xx < 640 ||
        yy < 640 ||
        xx > 121360 ||
        yy > 112360 ||
        (
          j / RC >= 2 &&
          !r_spare(xx, yy) &&
          ((xx > 54000 && yy < 41500) || (xx > 71500 && yy > 80000))
        ) {
        continue
      }
      let dx = (xx - u).abs() / RS
      let dy = (yy - v).abs() / RS
      let bend = g.parent[k] != -1 &&
        k - g.parent[k] != j - k &&
        g.parent[k] / RC == z
      let penalty = if via {
        if fast {
          400
        } else {
          295
        }
      } else {
        (if dir >= 4 { 14 } else { 10 }) +
        (if bend { if fast { 28 } else { 12 } } else { 0 }) +
        (if z >= 2 { 3 } else { 0 }) +
        (if mate != 0 && g.mates[j] != mate { 6 } else { 0 })
      }
      let cost = s.cost +
        penalty +
        (if g.escape[j] != 0 && g.escape[j] != n { 135 } else { 0 }) +
        (if via && (g.escape[j % RC] != 0 || g.escape[j % RC + RC] != 0) {
          590
        } else {
          0
        })
      if g.epoch[j] == run && g.cost[j] <= cost {
        continue
      }
      g.epoch[j] = run
      g.cost[j] = cost
      g.parent[j] = k
      let heuristic = if b is None {
        0
      } else {
        17 * dx.max(dy) +
        7 * dx.min(dy) +
        (if j / RC == goal / RC || b.unwrap().hole { 0 } else { 310 })
      }
      q.push({ cell: j, cost, score: -cost - heuristic, })
    }
  }
  false
}

///|
fn r_priority(n : String) -> Int32 {
  if n == "GND" {
    return 0
  }
  if n.has_prefix("MIPI") {
    return 1
  }
  if n.has_prefix("PCIE") || n.has_prefix("S_PCIE") {
    return 1
  }
  if (n.has_suffix("_N") || n.has_suffix("_P")) &&
    (
      n.has_prefix("MIPI") ||
      n.has_prefix("HDMI_TX") ||
      n.has_prefix("USB") ||
      n.has_prefix("TYPEC0_") ||
      n.has_prefix("ETH") ||
      n.has_prefix("HOST0") ||
      n.has_prefix("SERVICE")
    ) {
    return 2
  }
  if n.has_prefix("GMAC") ||
    n.has_prefix("B_NetR") ||
    n.has_prefix("NetR5") ||
    n.has_prefix("NetR6") {
    return 3
  }
  if n == "IO5" || n == "IO33" || n == "IO18" {
    return 6
  }
  4
}

///|
fn r_route(r : Router, base : Int32) -> Array[Json] {
  let g = RGrid::new(r)
  let by : Map[String, Array[RPin]] = Map([])
  let live : Set[String] = Set([])
  for i, p in r.parts {
    for a in p.pads {
      if a.net == "" {
        continue
      }
      if i >= base {
        live.insert(a.net)
      } else if a.net == "GND" || (a.net == "SOM12" && p.id != "J1") {
        continue
      }
      let cell = r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 })
      by
      .get_or_init(a.net, () => [])
      .push({ address: p.id + ":" + a.id, cell, hole: a.drill > 0, })
    }
  }
  let names = live.to_array()
  names.sort_by((a, b) => {
    let k = r_priority(a) - r_priority(b)
    if k == 0 {
      if r_priority(a) < 3 {
        a.compare(b)
      } else {
        b.compare(a)
      }
    } else {
      k
    }
  })
  for n in names {
    let pins = by[n]
    let islands : Map[String, Int32] = Map([])
    for i, p in pins {
      islands[p.address] = i
    }
    let pending : Array[(RPin, RPin)] = []
    let fast = r_priority(n) <= 2 && n != "GND"
    let mate = if n.has_suffix("_P") {
      g.owners.get(n[:n.length() - 1].to_owned() + "N").unwrap_or(0)
    } else {
      0
    }
    let hint = if n.has_suffix("_N") { g.owners[n] } else { 0 }
    let joined : Array[RPin] = []
    if n != "GND" {
      joined.push(pins.remove(0))
    }
    while pins.length() > 0 {
      let mut ix = 0
      let mut target = None
      let mut best = 200000000
      for i, p in pins {
        let (x, y) = r_xy(p.cell)
        for t in joined {
          let (u, v) = r_xy(t.cell)
          let cost = (x - u).abs() +
            (y - v).abs() +
            (if t.cell / RC != p.cell / RC { 2000 } else { 0 })
          if cost < best {
            ix = i
            target = Some(t)
            best = cost
          }
        }
      }
      let p = pins.remove(ix)
      if n == "GND" && p.hole {
        continue
      }
      if !g.connect(n, p, target, mate, hint, fast) &&
        !(target is Some(t) && g.connect(n, t, Some(p), 0, hint, fast)) {
        if target is Some(t) {
          pending.push((p, t))
        } else {
          g.gaps.push({ "net": n, "pin": p.address, "to": "GND plane" })
        }
      } else if target is Some(t) {
        islands[p.address] = islands[t.address]
      }
      if n != "GND" {
        joined.push(p)
      }
    }
    // A blocked pin does not mean both islands are unreachable. Only
    // try alternate terminals on the very same logical net.
    for (p, t) in pending {
      let a = islands[p.address]
      let b = islands[t.address]
      if a == b {
        continue
      }
      let choices : Array[(Int32, RPin, RPin)] = []
      for start in joined {
        if islands[start.address] != a {
          continue
        }
        for end in joined {
          if islands[end.address] != b ||
            (start.address == p.address && end.address == t.address) {
            continue
          }
          let (x, y) = r_xy(start.cell)
          let (u, v) = r_xy(end.cell)
          choices.push(((x - u).abs() + (y - v).abs(), start, end))
        }
      }
      choices.sort_by((a, b) => a.0 - b.0)
      for (_, start, end) in choices[:choices.length().min(3)] {
        if g.connect(n, start, Some(end), 0, hint, fast) {
          for z in joined {
            if islands[z.address] == a {
              islands[z.address] = b
            }
          }
          break
        }
      }
      if islands[p.address] != islands[t.address] {
        g.gaps.push({ "net": n, "pin": p.address, "to": t.address })
      }
    }
  }
  println("Unrouted branches: " + g.gaps.length().to_string())
  g.gaps
}
