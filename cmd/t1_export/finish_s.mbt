///|
/// Paths from the negotiated pass are feasible but the history penalties
/// can leave large detours. Spend a final pass on length, turns, vias and
/// coupling with all foreign resources locked.
fn s_cost(
  path : Array[Int32],
  mate : Int32,
  g : RGrid,
) -> (Int32, Int32, Int32) {
  let mut vias = 0
  let mut span = 0
  let mut cost = 0
  for i, k in path {
    if i == 0 {
      continue
    }
    let delta = k - path[i - 1]
    if k / RC != path[i - 1] / RC {
      vias += 1
      continue
    }
    let len = if delta.abs() == 1 || delta.abs() == RX { 10 } else { 14 }
    span += len
    cost += len + (if k / RC > 1 { 3 } else { 0 })
    if i >= 2 && delta != path[i - 1] - path[i - 2] {
      cost += 14
    }
    if mate != 0 && g.mates[k] != mate {
      cost += 5
    }
  }
  (cost + vias * 505, span, vias)
}

///|
fn SRoute::polish(s : SRoute, nets : Array[SNet]) -> Int32 {
  s.fee = -1
  let mut changed = 0
  for n in nets {
    if n.name == "GND" {
      continue
    }
    let paired = n.name.has_suffix("_P") || n.name.has_suffix("_N")
    if paired {
      let other = n.name[:n.name.length() - 1].to_owned() +
        (if n.name.has_suffix("_P") { "N" } else { "P" })
      if nets.iter().find_first(t => t.name == other) is Some(m) {
        for b in m.tree {
          for k in b.path {
            for i in -5..<=5 {
              for j in -5..<=5 {
                if i * i + j * j >= 9 && i * i + j * j <= 26 {
                  s.g.mates[k + i + j * RX] = n.id
                }
              }
            }
          }
        }
      }
    }
    for b in n.tree {
      s.paint(b, -1)
      s.holes(b, 1)
    }
    for b in n.tree {
      if b.path.length() < 15 {
        continue
      }
      s.holes(b, -1)
      let (base, length, vias) = s_cost(
        b.path,
        if paired {
          n.id
        } else {
          0
        },
        s.g,
      )
      let mut best = base
      for reverse in [false, true] {
        let next = s.search(n, b, reverse)
        if next.is_empty() {
          continue
        }
        let (cost, span, hops) = s_cost(
          next,
          if paired {
            n.id
          } else {
            0
          },
          s.g,
        )
        if cost < best && span * 100 <= length * 104 && hops <= vias {
          best = cost
          b.path = next
        }
      }
      if best < base {
        changed += 1
      }
      s.holes(b, 1)
    }
    for b in n.tree {
      s.paint(b, 1)
      s.holes(b, -1)
    }
  }
  changed
}

///|
fn s_supply(n : String) -> Bool {
  [
    "LOGIC33", "IO33", "IO5", "IO18", "SOM12", "VBUS", "VBUS_TYPEC0", "VBUS_A2",
    "VCC5V_HDMI_TX0", "VCC1V8_CAM", "VCC2V8_CAM", "ETH0_VDDIO_1.8V", "ETH0_DVDDL",
    "ETH1_DVDDL", "ETH0_AVDDL", "ETH1_AVDDL", "NetC8_1", "NetL2_1",
  ].contains(n)
}

///|
/// Check actual segment corridors on every side, including the plated
/// barrel through the other face. A 32 µm sample interval and an extra
/// 18 µm radial margin bound the error in the distance to any obstacle.
fn s_widen(r : Router, base : Int32) -> Unit {
  for i in base..<r.traces.length() {
    let t = r.traces[i]
    if t.layer == "via" {
      continue
    }
    let rail = s_supply(t.net)
    if !rail &&
      (
        (t.layer != "F.Cu" && t.layer != "B.Cu") ||
        r_priority(t.net) > 2 ||
        t.net == "GND"
      ) {
      continue
    }
    let cap = if rail {
      if t.layer.has_prefix("In") {
        320
      } else {
        620
      }
    } else {
      160
    }
    let x0 = t.x.min(t.u) - 1000
    let x1 = t.x.max(t.u) + 1000
    let y0 = t.y.min(t.v) - 1000
    let y1 = t.y.max(t.v) + 1000
    let steps = (@opt.length(t) * 1000 / 32).to_int() + 1
    let mut space = cap / 2 + 118
    for u in r.traces {
      if t.net == u.net ||
        (t.layer != u.layer && u.layer != "via") ||
        u.x.max(u.u) < x0 ||
        u.x.min(u.u) > x1 ||
        u.y.max(u.v) < y0 ||
        u.y.min(u.v) > y1 {
        continue
      }
      for j in 0..<=steps {
        let d = to_segment(
          u,
          t.x + (t.u - t.x) * j / steps,
          t.y + (t.v - t.y) * j / steps,
        )
        space = space.min(d.to_int() - u.width / 2)
      }
      if space < 198 {
        break
      }
    }
    if space < 198 {
      continue
    }
    for p in r.parts {
      if p.x + p.w / 2 < x0 ||
        p.x - p.w / 2 > x1 ||
        p.y + p.h / 2 < y0 ||
        p.y - p.h / 2 > y1 {
        continue
      }
      for a in p.pads {
        if a.net == t.net ||
          (
            a.drill == 0 &&
            t.layer != (if @opt.rear(p) { "B.Cu" } else { "F.Cu" })
          ) {
          continue
        }
        for j in 0..<=steps {
          let d = i_land_gap(
            p,
            a,
            t.x + (t.u - t.x) * j / steps,
            t.y + (t.v - t.y) * j / steps,
          )
          space = space.min(d.to_int() - (if a.drill == 0 { 0 } else { 100 }))
        }
      }
    }
    for width in [620, 500, 400, 320, 250, 200, 160] {
      if width / 2 + 118 <= space {
        r.traces[i] = { ..t, width, }
        break
      }
    }
  }
}

///|
fn s_stitch(g : RGrid, base : Int32) -> Int32 {
  let r = g.r
  for i in base..<r.traces.length() {
    g.paint(r.traces[i])
  }
  let transitions = []
  for t in r.traces {
    if t.layer == "via" &&
      s_monitored(t.net) &&
      @opt.reference_gap(t, r.parts, r.traces).unwrap_or(100.0) > 1.45 {
      transitions.push(t)
    }
  }
  let mut count = 0
  for t in transitions {
    if @opt.reference_gap(t, r.parts, r.traces).unwrap_or(100.0) <= 1.45 {
      continue
    }
    let k = r_cell(t.x, t.y, 0)
    let mut best = 0
    let mut pick = 0
    for i in -17..<=17 {
      for j in -17..<=17 {
        let d = i * i + j * j
        if d > 300 {
          continue
        }
        let cell = k + i + j * RX
        if cell <= 0 || cell >= RC || g.drill[cell] || !s_usable(cell) {
          continue
        }
        let (x, y) = r_xy(cell)
        let mut score = 400 - d
        for q in transitions {
          let dx = (x - q.x).abs()
          let dy = (y - q.y).abs()
          if dx < 1400 && dy < 1400 && dx * dx + dy * dy <= 1960000 {
            score += 360
          }
        }
        if score > best {
          best = score
          pick = cell
        }
      }
    }
    if pick != 0 {
      r.line("GND", "via", r_xy(pick), r_xy(pick), 400)
      g.paint(r.traces.last().unwrap())
      count += 1
    }
  }
  count
}

///|
/// The relocated audio jack crosses the old radio escape. Re-escape it
/// against the finished routes and reinforce the LOGIC33 split near U3
/// and CYB with explicit copper independent of polygon fill decisions.
fn s_spans(r : Router) -> Unit raise {
  let kept = r.traces.filter(t => t.net != "RADIO_RX")
  r.traces.clear()
  for t in kept {
    if t.net == "GND" && t.u == 115400 && t.v == 25600 {
      r.traces.push({
        ..t,
        y: if t.layer == "via" {
          25170
        } else {
          t.y
        },
        v: 25170,
      })
    } else {
      r.traces.push(t)
    }
  }
  let g = RGrid::new(r)
  let s = SRoute::new(g)
  s.fee = -1
  let base = r.traces.length()
  for
    (name, x, y, u, v) in [
      ("LOGIC33", 68400, 68800, 71200, 68900),
      ("LOGIC33", 71200, 68900, 72600, 66600),
      ("LOGIC33", 72600, 66600, 74600, 66250),
      ("RADIO_RX", 109600, 25100, 109200, 38100),
    ] {
    let hole = name == "LOGIC33"
    if hole {
      for (a, b) in [(x, y), (u, v)] {
        guard r.traces.any(t => {
          t.layer == "via" && t.net == name && t.x == a && t.y == b
        }) else {
          fail("Missing power tap")
        }
      }
    }
    let pin = RPin::{ address: name, cell: r_cell(x, y, 0), hole, }
    let goal = RPin::{ address: name, cell: r_cell(u, v, 0), hole, }
    let branch = SBranch::{ pin, to: Some(goal), dirty: true, path: [], }
    let n = SNet::{ name, id: g.owners[name], tree: [branch], }
    branch.path = s.search(n, branch, false)
    if branch.path.is_empty() {
      branch.path = s.search(n, branch, true)
    }
    guard !branch.path.is_empty() else {
      fail("Cannot bridge " + name + " " + x.to_string())
    }
    let first = r.traces.length()
    s.emit(n, branch)
    for i in first..<r.traces.length() {
      g.paint(r.traces[i])
    }
  }
  s_widen(r, base)
}

///|
fn s_monitored(n : String) -> Bool {
  n != "GND" &&
  (
    r_priority(n) <= 3 ||
    [
      "TX_N", "TX_P", "RX_N", "RX_P", "D_N", "D_P", "SSTX_N", "SSTX_P", "SSRX_N",
      "SSRX_P", "DP_TX_AUX_P", "DP_TX_AUX_N",
    ].contains(n)
  )
}

///|
fn s_span(path : Array[Int32]) -> Double {
  let mut length = 0.0
  for i in 1..<path.length() {
    if path[i] / RC == path[i - 1] / RC {
      let d = (path[i] - path[i - 1]).abs()
      length += if d == 1 || d == RX { 0.08 } else { 0.08 * 2.0.sqrt() }
    }
  }
  length
}

///|
/// Try lower-detour routes on the long leg only. On a multidrop network
/// this minimizes aggregate branch length, not propagation delay.
fn SRoute::trim_pairs(s : SRoute, nets : Array[SNet]) -> Array[Json] {
  let edits : Array[Json] = []
  for n in nets {
    if !n.name.has_suffix("_P") {
      continue
    }
    let root = n.name[:n.name.length() - 1].to_owned()
    guard nets.iter().find_first(x => x.name == root + "N") is Some(other) else {
      continue
    }
    let lp = n.tree.fold(init=0.0, fn(x, b) { x + s_span(b.path) })
    let ln = other.tree.fold(init=0.0, fn(x, b) { x + s_span(b.path) })
    let mut skew = (lp - ln).abs()
    if skew <= 0.25 {
      continue
    }
    let long = if lp > ln { n } else { other }
    for b in long.tree {
      s.paint(b, -1)
      s.holes(b, 1)
    }
    for b in long.tree {
      if skew <= 0.25 || b.path.length() < 10 {
        continue
      }
      s.holes(b, -1)
      let before = s_span(b.path)
      let (cost, _, hops) = s_cost(b.path, long.id, s.g)
      let mut best = skew
      let mut winner = b.path
      for fee in [-2, -3] {
        s.fee = fee
        for rev in [false, true] {
          let path = s.search(long, b, rev)
          if path.is_empty() {
            continue
          }
          let (score, _, vias) = s_cost(path, long.id, s.g)
          let delta = before - s_span(path)
          if vias <= hops &&
            score <= cost + 50 &&
            delta > 0 &&
            delta <= skew + 0.1 &&
            (skew - delta).abs() < best {
            winner = path
            best = (skew - delta).abs()
          }
        }
      }
      if best < skew {
        edits.push({
          "net": long.name,
          "pin": b.pin.address,
          "before_mm": skew,
          "after_mm": best,
        })
        b.path = winner
        skew = best
      }
      s.holes(b, 1)
    }
    for b in long.tree {
      s.paint(b, 1)
      s.holes(b, -1)
    }
  }
  s.fee = -1
  edits
}
