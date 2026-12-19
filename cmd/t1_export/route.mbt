///|
type XY = (Int32, Int32)

///|
struct Router {
  width : Int32
  height : Int32
  mode : Int32
  parts : Array[@t1.Part]
  traces : Array[@t1.Track]
  pads : Map[String, Array[@t1.Pad]]
}

///|
fn Router::line(
  r : Router,
  n : String,
  l : String,
  a : XY,
  b : XY,
  width : Int32,
) -> Unit {
  if a != b || l == "via" {
    r.traces.push({ net: n, layer: l, x: a.0, y: a.1, u: b.0, v: b.1, width, })
  }
}

///|
fn Router::via(r : Router, n : String, a : XY) -> Unit {
  r.line(
    n,
    "via",
    a,
    a,
    if r.mode >= 4 {
      400
    } else if r.mode >= 3 {
      350
    } else {
      500
    },
  )
}

///|
fn Router::path(
  r : Router,
  n : String,
  l : String,
  points : Array[XY],
  w~ : Int32 = 160,
) -> Unit {
  for i in 1..<points.length() {
    r.line(n, l, points[i - 1], points[i], w)
  }
}

///|
/// Preserve polarity and ordering from the ELF mating view. Equal 45 degree
/// launches, a small skew compensation on the shorter lane, then a fan to
/// the series parts. Never put autorouted control signals on these pairs.
fn Router::usb(r : Router) -> Unit {
  for i, net in ["RX_N", "RX_P", "TX_N", "TX_P"] {
    let y = [55400, 55000, 54200, 53800][i]
    let x = [31000, 33000, 37000, 39000][i]
    let outer = i % 2 == 0
    let lane = x + (if outer { 800 } else { -800 })
    let start = if outer { 45200 } else { 45366 }
    let taper = if outer { 0 } else { 800 }
    let mid = if i < 2 { 33000 } else { 38000 }
    let dx = if outer { 0 } else { taper }
    r.path(net, "F.Cu", [
      (56450, y),
      (start, y),
      (lane, y - start + lane),
      (lane, mid + 1500),
      (lane + dx, mid + 1500 - dx),
      (lane + dx, mid),
      (lane, mid - dx),
      (lane, 23000),
      (x, 22200),
      (x, 21300),
    ])
    r.path("SS" + net, "F.Cu", [(x, 19700), (x, 11140)])
  }
  for i, n in ["D_P", "D_N"] {
    let y = 54200 + i * 400
    let x = 20700 + i * 800
    let v = (x, 54000 + 800 * i)
    r.path(n, "F.Cu", [(16550, y), (18300, y), (18500, v.1), v])
    r.via(n, v)
    let lane = 34800 + i * 400
    let toe = 34000 + 2000 * i
    let start = 27900 + i * 166
    let dx = if i == 0 { 800 } else { 0 }
    r.path(n, "B.Cu", [
      v,
      (23600, v.1),
      (23800, y),
      (start, y),
      (lane, y - lane + start),
      (lane, 32000),
      (lane - dx, 32000 - dx),
      (lane - dx, 30000),
      (lane, 30000 - dx),
      (lane, 15800),
      (toe, 15000),
      (toe, 9640),
    ])
  }
  for pt in [(20600, 53000), (21600, 55800)] {
    r.via("GND", pt)
  }
}

///|
const STEP : Int32 = 200

///|
const NX : Int32 = 860

///|
const NY : Int32 = 630

///|
const CELLS : Int32 = 541800

///|
fn index(x : Int32, y : Int32, l : Int32) -> Int32 {
  x + y * NX + l * CELLS
}

///|
fn xy(id : Int32) -> XY {
  (id % NX * STEP, id / NX % NY * STEP)
}

///|
fn near(n : Int32) -> Int32 {
  (n + STEP / 2) / STEP
}

///|
struct Block {
  trace : FixedArray[Bool]
  drill : FixedArray[Bool]
}

///|
fn Block::mark(
  b : Block,
  x : Int32,
  y : Int32,
  u : Int32,
  v : Int32,
  w : Int32,
  h : Int32,
  layer : Int32,
  margin : Int32,
  via : Int32,
) -> Unit {
  let pad = margin.max(via)
  let x0 = x.min(u) - w / 2
  let x1 = x.max(u) + w / 2
  let y0 = y.min(v) - h / 2
  let y1 = y.max(v) + h / 2
  for j in ((y0 - pad) / STEP).max(0)..<=((y1 + pad) / STEP).min(NY - 1) {
    for i in ((x0 - pad) / STEP).max(0)..<=((x1 + pad) / STEP).min(NX - 1) {
      let d = (x0 - i * STEP)
        .max(i * STEP - x1)
        .max(y0 - j * STEP)
        .max(j * STEP - y1)
      let id = index(i, j, 0)
      if d < via {
        b.drill[id] = true
      }
      if d < margin {
        if layer != 1 {
          b.trace[id] = true
        }
        if layer != 0 {
          b.trace[id + CELLS] = true
        }
      }
    }
  }
}

///|
fn Router::block(
  r : Router,
  n : String,
  width : Int32,
  stitch~ : Bool = false,
) -> Block {
  let b = {
    trace: FixedArray::make(CELLS * 2, false),
    drill: FixedArray::make(CELLS, false),
  }
  let dense = r.mode >= 3
  let drill_clearance = if r.mode >= 4 { 300 } else { 285 }
  let clearance = (if dense { 105 } else { 168 }) + width / 2
  for p in r.parts {
    for a in p.pads {
      let smd = a.drill == 0
      let extra = if p.footprint == "NPTH" { (p.w - a.drill) / 2 } else { 0 }
      b.mark(
        a.x,
        a.y,
        a.x,
        a.y,
        a.w,
        a.h,
        if smd {
          if @opt.rear(p) {
            1
          } else {
            0
          }
        } else {
          2
        },
        if a.net == n {
          -5000
        } else {
          clearance + extra
        },
        if r.mode >= 4 && p.footprint == "FTG256" {
          -5000
        } else if dense && smd && n == a.net && !stitch {
          -5000
        } else if dense {
          drill_clearance + extra
        } else {
          410 + extra
        },
      )
    }
  }
  if r.mode >= 4 {
    for p in r.parts {
      if p.footprint != "FTG256" {
        continue
      }
      for a in p.pads {
        if n == a.net && !stitch {
          continue
        }
        b.circle_keepout(a.x, a.y, a.w / 2 + drill_clearance)
      }
    }
  }
  for t in r.traces {
    let layer = match t.layer {
      "F.Cu" => 0
      "B.Cu" => 1
      _ => 2
    }
    if t.net == n && layer != 2 {
      continue
    }
    if r.mode >= 4 && layer == 2 {
      b.circle_keepout(t.x, t.y, t.width / 2 + drill_clearance)
    }
    let span = (t.x - t.u).abs().min((t.y - t.v).abs())
    let count = 1 + span / 150
    for i in 0..<count {
      b.mark(
        t.x + (t.u - t.x) * i / count,
        t.y + (t.v - t.y) * i / count,
        t.x + (t.u - t.x) * (i + 1) / count,
        t.y + (t.v - t.y) * (i + 1) / count,
        t.width,
        t.width,
        layer,
        if t.net == n {
          -5000
        } else {
          clearance
        },
        if r.mode >= 4 && layer == 2 {
          -5000
        } else if dense {
          drill_clearance
        } else {
          420
        },
      )
    }
  }
  b
}

///|
#derive(Compare, Eq)
struct Step {
  score : Int32
  cell : Int32
  cost : Int32
}

///|
fn Router::join(
  r : Router,
  a : @t1.Pad,
  b : @t1.Pad,
  w : Int32,
  transfer : FixedArray[Int32],
) -> Unit raise {
  let net = a.net
  let prefer_return = r.mode == 5 &&
    @opt.is_signal(net) &&
    !net.has_prefix("CAN") &&
    !net.has_prefix("STB") &&
    !net.has_prefix("PG") &&
    !net.has_prefix("ESP") &&
    !net.has_prefix("T")
  let direct = r.mode == 5 && @opt.can_control(net) && !net.has_prefix("STB")
  let block = r.block(net, w)
  let queue : @pq.PriorityQueue[Step] = @pq.PriorityQueue([])
  let cost = FixedArray::make(2 * CELLS, 10000000)
  let from = FixedArray::make(2 * CELLS, -1)
  fn barrel(q : @t1.Pad) -> Bool {
    return q.drill > 0 ||
      (
        r.mode >= 3 &&
        r.traces
        .iter()
        .any(t => {
          t.net == net &&
          t.layer == "via" &&
          t.x == near(q.x) * STEP &&
          t.y == near(q.y) * STEP
        })
      )
  }
  let through_a = barrel(a)
  let through_b = barrel(b)
  let face_a = r.side(a)
  let face_b = r.side(b)
  let tx = near(b.x)
  let ty = near(b.y)
  for l in 0..<2 {
    let cell = index(near(a.x), near(a.y), l)
    if (l == face_a || through_a) && !block.trace[cell] {
      cost[cell] = 0
      queue.push({ cell, cost: 0, score: 0, })
    }
  }
  // Every previous branch in this net belongs to the same tree.
  // Allow the next branch to start on either side of a routed barrel.
  if r.mode == 5 && !net.has_prefix("CAN") && !@opt.can_control(net) {
    for t in r.traces {
      if t.layer != "via" || t.net != net {
        continue
      }
      for l in 0..<2 {
        let cell = index(near(t.x), near(t.y), l)
        if !block.trace[cell] && cost[cell] != 0 {
          cost[cell] = 0
          queue.push({ cell, cost: 0, score: 0, })
        }
      }
    }
  }
  while queue.pop() is Some(s) {
    let k = s.cell
    if cost[k] != s.cost {
      continue
    }
    let x = k % NX
    let y = k / NX % NY
    let l = k / CELLS
    if x == tx && y == ty && (through_b || l == face_b) {
      let mut end = k
      for j = k; from[j] >= 0; {
        let prev = from[j]
        if prev / CELLS != j / CELLS {
          r.via(net, xy(j))
          end = prev
        } else if from[prev] < 0 || j - prev != prev - from[prev] {
          r.line(
            net,
            if j < CELLS {
              "F.Cu"
            } else {
              "B.Cu"
            },
            xy(prev),
            xy(end),
            w,
          )
          end = prev
        }
        continue prev
      }
      return
    }
    for
      delta in [
        1,
        -1,
        NX,
        -NX,
        NX + 1,
        NX - 1,
        -NX + 1,
        -NX - 1,
        if l == 0 {
          CELLS
        } else {
          -CELLS
        },
      ] {
      let id = k + delta
      let nx = id % NX
      let ny = id / NX % NY
      if nx < 6 ||
        nx >= r.width / STEP - 6 ||
        ny < 6 ||
        ny >= r.height / STEP - 6 ||
        block.trace[id] {
        continue
      }
      let drill = delta.abs() == CELLS
      if drill && (direct || block.drill[k % CELLS]) {
        continue
      }
      let diag = nx != x && ny != y
      if diag && (block.trace[index(nx, y, l)] || block.trace[index(x, ny, l)]) {
        continue
      }
      let turn = if from[k] < 0 || k - from[k] == delta { 0 } else { 18 }
      let next = s.cost +
        turn +
        (if drill {
          if prefer_return {
            730 + transfer[k % CELLS]
          } else if r.mode >= 4 {
            730
          } else if r.mode == 0 {
            330
          } else {
            480
          }
        } else if diag {
          14
        } else {
          10
        })
      if cost[id] <= next {
        continue
      }
      cost[id] = next
      from[id] = k
      let dx = (tx - nx).abs()
      let dy = (ty - ny).abs()
      queue.push({
        cell: id,
        cost: next,
        score: -next - 10 * dx.max(dy) - 4 * dx.min(dy),
      })
    }
  }
  fail("Unrouted \{net} (\{a.x},\{a.y}) to (\{b.x},\{b.y})")
}

///|
fn Router::fanout(r : Router, p : @t1.Part, a : @t1.Pad) -> Unit raise {
  if p.footprint == "ELF_100" {
    let dir = if a.x < p.x { -1 } else { 1 }
    // Stagger two rows of barrels at the dense 0.4 mm escape.
    let x = a.x +
      dir * (if (a.y - p.y + 9800) / 400 % 2 == 0 { 950 } else { 1800 })
    let y = a.y
    if ["P3.85", "P3.89", "P3.96", "P2.87", "P2.93", "P2.99", "P1.96", "P1.90"].contains(
        p.id + "." + a.id,
      ) {
      let inner = a.x - dir * 950
      r.path(a.net, "F.Cu", [(a.x, y), (inner, y)])
      r.via(a.net, (inner, y))
    } else {
      r.path(
        a.net,
        "F.Cu",
        [(a.x, y), (x, y)],
        w=if a.net == "SOM12" { 200 } else { 160 },
      )
      r.via(a.net, (x, y))
    }
    return
  }
  let w = if a.net == "GND" {
    220
  } else if a.net == "CTRL12" {
    500
  } else {
    340
  }
  let b = r.block(a.net, w)
  let x = near(a.x)
  let y = near(a.y)
  // A through pad already has a full barrel. Reuse it within the same
  // local cell if the direct 0/45/90 degree escape clears all obstacles.
  if r.mode > 0 && (p.id.has_prefix("TP") || p.id.has_prefix("C")) {
    for q in r.parts {
      for pad in q.pads {
        if pad.net != a.net || pad.drill == 0 {
          continue
        }
        let dx = near(pad.x) - x
        let dy = near(pad.y) - y
        let n = dx.abs().max(dy.abs())
        if n == 0 || n > 16 {
          continue
        }
        let mut clear = true
        let sx = if dx < 0 { -1 } else { 1 }
        let sy = if dy < 0 { -1 } else { 1 }
        for i in 0..<=n {
          if b.trace[index(
              x + sx * i.min(dx.abs()),
              y + sy * i.min(dy.abs()),
              0,
            )] {
            clear = false
          }
        }
        if clear {
          let m = dx.abs().min(dy.abs())
          r.path(
            a.net,
            "F.Cu",
            [
              (x * STEP, y * STEP),
              ((x + sx * m) * STEP, (y + sy * m) * STEP),
              ((x + dx) * STEP, (y + dy) * STEP),
            ],
            w~,
          )
          return
        }
      }
    }
  }
  for k in 4..<18 {
    for (dx, dy) in [(0, -1), (0, 1), (1, 0), (-1, 0)] {
      let u = x + dx * k
      let v = y + dy * k
      if u < 4 || v < 4 || u > r.width / STEP - 4 || v > r.height / STEP - 4 {
        continue
      }
      if b.drill[index(u, v, 0)] {
        continue
      }
      let mut clear = true
      for i in 0..<=k {
        if b.trace[index(x + dx * i, y + dy * i, 0)] {
          clear = false
        }
      }
      if clear {
        r.line(a.net, "F.Cu", (x * STEP, y * STEP), (u * STEP, v * STEP), w)
        r.via(a.net, (u * STEP, v * STEP))
        return
      }
    }
  }
  fail("No plane via at \{p.id}.\{a.id}")
}

///|
fn route(
  parts : Array[@t1.Part],
  width~ : Int32 = @t1.WIDTH,
  height~ : Int32 = @t1.HEIGHT,
  mode~ : Int32 = 0,
) -> Array[@t1.Track] raise {
  if mode == 9 {
    return j_trial(
      parts,
      route(@opt.rev_g(), width~, height~, mode=8),
      50,
      false,
    )
  }
  if mode == 8 {
    return refine_i(parts, route(parts, width~, height~, mode=7))
  }
  if mode == 7 {
    return refine_h(parts, route(@opt.rev_g(), width~, height~, mode=6))
  }
  if mode == 6 {
    let seed = route(@opt.rev_f(), width~, height~, mode=5)
    return refine_g(parts, seed, @opt.G_SELECTED)
  }
  let r : Router = { parts, traces: [], pads: Map([]), width, height, mode, }
  r.usb()
  // J2 -> switch -> switched plane. Keep the inrush path on top, with
  // two output barrels. Avoid one long thin escape or a via in the pad.
  r.path(
    "CTRL_IN",
    "F.Cu",
    [(94020, 82700), (93770, 82450), (93770, 73400), (95000, 73400)],
    w=600,
  )
  r.path(
    "CTRL_IN",
    "F.Cu",
    [
      (93770, 73400),
      (93520, 73150),
      (parts.iter().find_first(p => p.id == "C25").unwrap().x, 73150),
    ],
    w=600,
  )
  for x in [96900, 98700] {
    r.path("CTRL12", "F.Cu", [(97800, 73400), (x, 72500)], w=520)
    r.via("CTRL12", (x, 72500))
  }
  let planes = (if mode >= 3 { @opt.d_planes() } else { @t1.planes() }).map(p => {
    p.net
  })
  for p in parts {
    for a in p.pads {
      if a.net == "" ||
        a.net == "CTRL_IN" ||
        (p.id == "U6" && a.net == "CTRL12") {
        continue
      }
      if planes.contains(a.net) {
        if a.drill == 0 {
          // Short direct VCC/GND bypass on the CAN cell. Use the two
          // capacitor-end plane barrels, one per rail, without a stub.
          if mode >= 4 && r.phy_bypass(p, a) {
            continue
          }
          if mode >= 3 && p.footprint != "ELF_100" {
            r.escape_dense(p, a)
            continue
          }
          if mode > 0 && p.group.has_prefix("CAN") && p.footprint == "SOIC8" {
            let c = parts
              .iter()
              .find_first(q => {
                q.group == p.group &&
                q.id.has_prefix("C") &&
                q.pads[0].net == "RT5"
              })
              .unwrap()
            let pad = c.pads[if a.net == "GND" { 1 } else { 0 }]
            r.path(a.net, "F.Cu", [(a.x, a.y), (pad.x, pad.y)], w=300)
            continue
          }
          r.fanout(p, a)
        }
      } else if ![
          "RX_N", "RX_P", "TX_N", "TX_P", "SSRX_N", "SSRX_P", "SSTX_N", "SSTX_P",
          "D_N", "D_P",
        ].contains(a.net) {
        if !r.pads.contains(a.net) {
          r.pads[a.net] = []
        }
        r.pads[a.net].push(a)
      }
    }
  }
  let transfer = r.transfer_cost()
  for priority in -2..<4 {
    for n, pads in r.pads {
      let group = if mode >= 3 &&
        (
          n.has_suffix("_HSE") ||
          n == "FP_CLK" ||
          n.has_prefix("SW") ||
          n.has_prefix("FB") ||
          n.has_prefix("RF_") ||
          n == "XP" ||
          n == "XN" ||
          n == "VDD_SPI" ||
          n == "VBUS"
        ) {
        -2
      } else if mode == 5 && n.has_prefix("CAN") {
        -1
      } else if mode >= 4 && @opt.can_control(n) {
        0
      } else if mode > 0 && n == "SLEW" {
        -1
      } else if mode == 2 && (n.has_prefix("IMU") || n.has_prefix("STB")) {
        0
      } else if n.has_prefix("RK_") ||
        n.has_prefix("SARADC") ||
        n == "CARRIER_EN" ||
        n == "RESET_L" ||
        n.has_prefix("DEBUG") {
        0
      } else if n.has_prefix("CAN") ||
        n == "VBUS" ||
        n == "RADIO5" ||
        n == "FPGA5" ||
        n == "FPGA_FEED" {
        1
      } else if n.has_suffix("33") {
        3
      } else {
        2
      }
      if priority != group {
        continue
      }
      let w = if mode >= 3 {
        match n {
          "VBUS" => 450
          "SW0" | "SW1" | "SW2" | "SW3" => 400
          "VIO" | "HOST33" => 240
          _ => 120
        }
      } else {
        match n {
          "VBUS" | "FPGA5" | "FPGA_FEED" | "RADIO5" => 450
          "A33" | "B33" | "VIO" | "HOST33" => 280
          _ => 160
        }
      }
      let tree = [pads[0]]
      let pending = pads[1:].to_owned()
      while pending.length() > 0 {
        let mut best = 999999
        let mut start = 0
        let mut target = 0
        for i, a in tree {
          for j, b in pending {
            let d = (a.x - b.x).abs() + (a.y - b.y).abs()
            if d < best {
              best = d
              start = i
              target = j
            }
          }
        }
        let a = tree[start]
        let b = pending[target]
        r.join(a, b, w, transfer)
        tree.push(b)
        ignore(pending.remove(target))
      }
    }
  }
  if mode == 5 {
    r.relieve_lands()
  }
  if mode > 0 {
    r.stitch()
  }
  r.traces
}
