///|
/// Surface centreline plus the used vertical span of each via. Grid edges
/// are shared at branch junctions, so common trunks are counted only once.
struct TLeg {
  first : String
  last : String
  length : Double
}

///|
fn t_terminals(g : Geometry, net : String, side : String) -> (RPin, RPin) raise {
  let pins : Array[RPin] = []
  for p in g.parts {
    for a in p.pads {
      if a.net != net {
        continue
      }
      // Pick the connector and the series component or PHY. Do not terminate
      // a channel on ESD clamps, bias resistors or the other USB orientation.
      if p.id.has_prefix("DT") ||
        (
          (net.has_prefix("HDMI_TX") || net.has_prefix("TYPEC0_AUX")) &&
          p.id.has_prefix("R")
        ) ||
        (net.has_prefix("HDMI_TX") && p.id.has_prefix("U")) ||
        (
          net.has_prefix("ETH") &&
          p.id.has_prefix("U") &&
          p.id != "U207" &&
          p.id != "U407"
        ) ||
        (side != "" && p.id.has_prefix("J") && !a.id.has_prefix(side)) {
        continue
      }
      pins.push({
        address: p.id + ":" + a.id,
        cell: r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 }),
        hole: a.drill > 0,
      })
    }
  }
  guard pins is [start, dest] else {
    fail("Ambiguous channel " + net + " " + pins.map(p => p.address).join(", "))
  }
  (start, dest)
}

///|
fn t_leg(g : Geometry, net : String, side : String) -> TLeg raise {
  let (start, dest) = t_terminals(g, net, side)
  t_measure(g.traces, net, start, dest)
}

///|
/// Grid keys are addresses only. A rigid translation of a diagonal can
/// shorten one axial edge and lengthen the next by a fraction of a cell.
/// Keep the measured location and reject different points at the same key.
fn t_step_nm(a : XY, b : XY) -> Int32 {
  let x = (a.0 - b.0).abs()
  let y = (a.1 - b.1).abs()
  if x == 0 || y == 0 {
    x.max(y) * 1000
  } else {
    113137
  }
}

///|
fn t_measure(
  traces : Array[@t1.Track],
  net : String,
  start : RPin,
  dest : RPin,
  witness? : Array[Int32],
  positions~ : Map[Int32, XY] = Map([]),
) -> TLeg raise {
  let edges : Map[Int32, Array[(Int32, Int32)]] = Map([])
  fn join(a : Int32, b : Int32, cost : Int32) -> Unit {
    edges.get_or_init(a, () => []).push((b, cost))
    edges.get_or_init(b, () => []).push((a, cost))
  }
  fn remember(k : Int32, point : XY) -> Unit raise {
    guard positions.get(k).unwrap_or(point) == point else {
      fail("Disconnected points share a routing cell on " + net)
    }
    positions[k] = point
  }
  remember(start.cell, r_xy(start.cell))
  remember(dest.cell, r_xy(dest.cell))
  for t in traces {
    if t.net != net {
      continue
    }
    if t.layer == "via" {
      // L1, L6, L3, L4 are the router's internal layer indices.
      let depth = [0, 1600000, 730000, 870000]
      let k = r_cell(t.x, t.y, 0)
      for z in 0..<4 {
        remember(k + z * RC, (t.x, t.y))
      }
      for (a, b) in [(0, 2), (2, 3), (3, 1)] {
        join(k + a * RC, k + b * RC, depth[b] - depth[a])
      }
      continue
    }
    let x = (t.u - t.x).abs()
    let y = (t.v - t.y).abs()
    let z = t_layer(t.layer)
    let first = r_cell(t.x, t.y, z)
    let last = r_cell(t.u, t.v, z)
    let (sx, sy) = r_xy(first)
    let (ex, ey) = r_xy(last)
    let n = (ex - sx).abs().max((ey - sy).abs()) / RS
    guard n > 0 &&
      z >= 0 &&
      (
        x == 0 ||
        y == 0 ||
        (x == y && x == n * RS && t.x - sx == t.u - ex && t.y - sy == t.v - ey)
      ) else {
      fail("Off-grid channel " + net)
    }
    let stride = (last - first) / n
    let mut prev = (t.x, t.y)
    remember(first, prev)
    for j in 1..<=n {
      let k = first + j * stride
      let (u, v) = r_xy(k)
      let pt = if j == n {
        (t.u, t.v)
      } else if x == 0 {
        (t.x, v)
      } else if y == 0 {
        (u, t.y)
      } else {
        (u + t.x - sx, v + t.y - sy)
      }
      remember(k, pt)
      join(k - stride, k, t_step_nm(prev, pt))
      prev = pt
    }
  }
  let q : @pq.PriorityQueue[Step] = @pq.PriorityQueue([])
  let best : Map[Int32, Int32] = Map([])
  let parent : Map[Int32, Int32] = Map([])
  fn visit(cell : Int32, cost : Int32, prev : Int32) -> Unit {
    if cost < best.get(cell).unwrap_or(2147483647) {
      best[cell] = cost
      if witness is Some(_) {
        parent[cell] = prev
      }
      q.push({ cell, cost, score: -cost, })
    }
  }
  for z in 0..<4 {
    if start.hole || z == start.cell / RC {
      visit(start.cell % RC + z * RC, 0, -1)
    }
  }
  while q.pop() is Some(step) {
    if best[step.cell] != step.cost {
      continue
    }
    if step.cell == dest.cell || (dest.hole && step.cell % RC == dest.cell % RC) {
      if witness is Some(path) {
        let mut k = step.cell
        while k >= 0 {
          path.push(k)
          k = parent[k]
        }
        path.rev_in_place()
      }
      return {
        first: start.address,
        last: dest.address,
        length: step.cost.to_double() / 1000000.0,
      }
    }
    for (other, cost) in edges.get(step.cell).unwrap_or([]) {
      visit(other, step.cost + cost, step.cell)
    }
  }
  fail("Missing centreline " + net + " " + start.address + " " + dest.address)
}

///|
/// Join two sections only where the positive and negative legs each share a
/// real series component. Refuse to estimate package or connector delay.
fn t_channels(
  g : Geometry,
  direct~ : Set[String] = Set([]),
) -> Map[String, Array[TLeg]] raise {
  let bridges = {
    "RX": "SSRX",
    "TX": "SSTX",
    "DP_TX_AUX": "TYPEC0_AUX",
    "HDMI_TX_D0": "HDMI_TX0",
    "HDMI_TX_D1": "HDMI_TX1",
    "HDMI_TX_D2": "HDMI_TX2",
    "HDMI_TX_D3": "HDMI_TX3",
    "PCIE20_1_TX": "S_PCIE_TX",
    "PCIE20_1_RX": "S_PCIE_RX",
    "PCIE20_1_REFCLK": "S_PCIE_CLK",
    "USB2_OTG0_D": "TYPEC0_OTG",
    "USB3_OTG0_SSRX1": "TYPEC0_RX1",
    "USB3_OTG0_SSRX2": "TYPEC0_RX2",
    "USB3_OTG0_SSTX1": "TYPEC0_TX1",
    "USB3_OTG0_SSTX2": "TYPEC0_TX2",
  }
  let out = Map([])
  for root in t_pairs(g.parts) {
    if bridges.values().any(n => n == root) {
      continue
    }
    for
      side in (if root == "SERVICE" || root == "USB2_OTG0_D" {
        ["A", "B"]
      } else {
        [""]
      }) {
      let legs = []
      for suffix in ["_P", "_N"] {
        let a = t_leg(g, root + suffix, side)
        if bridges.get(root) is Some(mate) && !direct.contains(mate + suffix) {
          let b = t_leg(g, mate + suffix, side)
          fn refdes(s : String) -> String {
            s.split(":").collect()[0].to_owned()
          }
          let shared = [refdes(a.first), refdes(a.last)].filter(id => {
            id == refdes(b.first) || id == refdes(b.last)
          })
          guard shared is [id] && (id.has_prefix("C") || id.has_prefix("R")) else {
            fail("Missing bridge " + root)
          }
          let first = if refdes(a.first) == id { a.last } else { a.first }
          let last = if refdes(b.first) == id { b.last } else { b.first }
          legs.push({ first, last, length: a.length + b.length, })
        } else {
          legs.push(a)
        }
      }
      let key = root +
        (if bridges.get(root) is Some(x) { " + " + x } else { "" }) +
        (if side == "" { "" } else { " · " + side })
      out[key] = legs
    }
  }
  out
}

///|
fn RAudit::channels(
  r : RAudit,
  s : Geometry,
  g : Geometry,
  tag~ : String = "T",
) -> Unit raise {
  let old = t_channels(s)
  let new = t_channels(g)
  let keys = new.keys().collect()
  keys.sort()
  let mut sum_s = 0.0
  let mut sum_t = 0.0
  let mut worse = 0
  let mut risk_s = 0
  let mut risk_t = 0
  for key in keys {
    let p = new[key][0]
    let n = new[key][1]
    let before = (old[key][0].length - old[key][1].length).abs()
    let now = (p.length - n.length).abs()
    sum_s += before
    sum_t += now
    if before > 0.25 {
      risk_s += 1
    }
    if now > 0.25 {
      risk_t += 1
    }
    if now > before + 0.005 {
      worse += 1
    }
    r.add(
      "Channels",
      key,
      "P " +
      p.first +
      " → " +
      p.last +
      " · " +
      r_fmt(p.length) +
      " mm · N " +
      n.first +
      " → " +
      n.last +
      " · " +
      r_fmt(n.length) +
      " mm · Δ " +
      (if tag == "U" { "T" } else { "S" }) +
      " " +
      r_fmt(before) +
      " → " +
      tag +
      " " +
      r_fmt(now) +
      " mm",
      if now > 0.25 {
        "Risk"
      } else {
        "Review"
      },
      p.first,
      r.pins[p.first],
    )
  }
  r.add(
    "History",
    "Pin-to-pin channels",
    "Total Δ " +
    r_fmt(sum_s) +
    " → " +
    r_fmt(sum_t) +
    " mm · over 0.25 mm " +
    risk_s.to_string() +
    " → " +
    risk_t.to_string() +
    " of " +
    keys.length().to_string() +
    " · worse " +
    worse.to_string(),
    if risk_t > 0 {
      "Risk"
    } else {
      "Review"
    },
    "",
    "",
  )
}
