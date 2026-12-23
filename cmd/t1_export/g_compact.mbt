///|
/// Only ordinary control lines are candidates. Never remove a power
/// branch, a differential segment or a tuned clock by prefix guessing.
fn g_control(n : String) -> Bool {
  [
    "I2C2_", "I2C3_", "I2C5_", "TYPEC0_CC", "CAM2_", "HDMI_TX_C", "HDMI_TX_SCL",
    "HDMI_TX_SDA", "HDMI_S", "NetQ10_", "NetQ11_", "NetQ12_", "NetQ13_", "NetP10_A",
    "NetP10_B", "SSD_", "DEBUG_", "DSI_", "GPIO2_", "HDMI_HPD", "USB2_OTG0_VBUSDET",
  ].any(k => n.has_prefix(k)) ||
  [
    "GMAC1_TXD0", "GMAC1_TXCTL", "B_SWDIO", "RK_RX", "SARADC_VIN0_BOOT", "SARADC_VIN1_RECOVERY",
    "B_NetP13_12", "TYPEC0_PWREN", "HDMI_ON", "CAM1_PWDN", "CAM1_RST_L", "RESET_L",
    "CARRIER_EN", "ESP_EN", "HP_DET_L", "HDMI_CEC", "HDMI_eARC+", "HDMI_eARC-", "ETH0_INT_B",
    "ETH1_RESET_B", "GMAC0_INT", "GMAC1_INT", "GMAC0_RESET", "GMAC1_RESET",
  ].contains(n)
}

///|
/// Recover a simple chain using explicit joins. Reject forks, loops and
/// taps. Its first and last copper endpoints must land inside the pads.
fn g_chain(g : Geometry, n : String) -> Array[@t1.Track] {
  let pads = []
  for p in g.parts {
    for a in p.pads {
      if a.net == n {
        pads.push((p, a))
      }
    }
  }
  guard pads is [(p, a), (q, b)] else { return [] }
  let ts = g.traces.filter(t => t.net == n)
  let chain = []
  let mut xy = r_xy(r_cell(a.x, a.y, 0))
  let mut layer = if @opt.rear(p) { "B.Cu" } else { "F.Cu" }
  let mut transfer = a.drill > 0
  while !ts.is_empty() {
    let adj = []
    for i, t in ts {
      if (transfer || t.layer == "via" || t.layer == layer) &&
        ((t.x, t.y) == xy || (t.u, t.v) == xy) {
        adj.push(i)
      }
    }
    guard adj is [index] else { return [] }
    let t = ts.remove(index)
    if t.layer == "via" {
      if transfer {
        return []
      }
      transfer = true
    } else {
      if transfer && !chain.is_empty() && t.layer == layer {
        return []
      }
      transfer = false
      layer = t.layer
    }
    let next = if (t.x, t.y) == xy {
      t
    } else {
      { ..t, x: t.u, y: t.v, u: t.x, v: t.y, }
    }
    xy = (next.u, next.v)
    chain.push(next)
  }
  if !transfer &&
    (b.drill > 0 || layer == (if @opt.rear(q) { "B.Cu" } else { "F.Cu" })) &&
    xy == r_xy(r_cell(b.x, b.y, 0)) {
    chain
  } else {
    []
  }
}

///|
/// Dynamic programming on ordered physical contacts. Compare two
/// possible 45° elbows between any exposed points on the same foil.
/// A shortcut can remove two transitions but cannot introduce a new one.
fn g_shortcut(g : Geometry, ts : Array[@t1.Track]) -> Array[@t1.Track] {
  let k = ts.length()
  let score = Array::make(k + 1, 1.0e10)
  let prev = Array::make(k + 1, 0)
  let edges : Array[Array[@t1.Track]] = Array::make(k + 1, [])
  score[0] = 0.0
  for i, t in ts {
    let price = score[i] +
      (if t.layer == "via" { 3.0 } else { @opt.length(t) + 0.04 })
    if price < score[i + 1] {
      score[i + 1] = price
      prev[i + 1] = i
      edges[i + 1] = [t]
    }
    if t.layer == "via" {
      continue
    }
    let mut width = t.width
    for j in (i + 1)..<k {
      let z = ts[j]
      if z.layer == "via" {
        continue
      }
      width = width.max(z.width)
      if t.layer != z.layer {
        continue
      }
      let dx = z.u - t.x
      let dy = z.v - t.y
      let d = dx.abs().min(dy.abs())
      let du = d * dx.clamp(min=-1, max=1)
      let dv = d * dy.clamp(min=-1, max=1)
      for (x, y) in [(t.x + du, t.y + dv), (z.u - du, z.v - dv)] {
        let links = [
          { ..t, u: x, v: y, width, },
          { ..t, x, y, u: z.u, v: z.v, width, },
        ].filter(a => a.x != a.u || a.y != a.v)
        let cost = score[i] + k_sum(links) + links.length().to_double() * 0.04
        if links.is_empty() || cost >= score[j + 1] - 0.00001 {
          continue
        }
        if links.all(a => {
            e_clear(g, a) &&
            !g.parts.any(p => {
              p.pads.any(land => {
                land.drill > 0 &&
                land.net != a.net &&
                to_segment(a, land.x, land.y) <
                (land.drill + a.width).to_double() / 2 + 201
              })
            })
          }) {
          score[j + 1] = cost
          prev[j + 1] = i
          edges[j + 1] = links
        }
      }
    }
  }
  let mut j = k
  let mut result = []
  while j > 0 {
    result = edges[j] + result
    j = prev[j]
  }
  if k_sum(result) <= k_sum(ts) + 0.00001 && result.length() < k {
    result
  } else {
    ts
  }
}

///|
fn g_compact(g : Geometry, matched~ : Bool = false) -> Geometry {
  let mut h = g
  let seen = Set([])
  for t in g.traces {
    if (matched && t.net == "GMAC1_TXCTL") ||
      !g_control(t.net) ||
      seen.contains(t.net) {
      continue
    }
    seen.insert(t.net)
    let path = g_chain(h, t.net)
    if path.length() < 3 {
      continue
    }
    let next = g_shortcut(f_local(h, path), path)
    if next.length() < path.length() {
      h = { ..h, traces: h.traces.filter(q => q.net != t.net) + next, }
    }
  }
  h
}

///|
/// Selected point-to-point debug / strap nets predate the 80 µm grid.
/// Rebuild from the two real pin centres instead of snapping old traces.
fn g_direct(g : Geometry, n : String, saving~ : Bool = false) -> Geometry {
  let pins = []
  for p in g.parts {
    for a in p.pads {
      if a.net == n {
        pins.push(RPin::{
          address: p.id + ":" + a.id,
          cell: r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 }),
          hole: a.drill > 0,
        })
      }
    }
  }
  guard g_control(n) && pins is [pin, other] else { return g }
  let old = g.traces.filter(t => t.net == n)
  if old.is_empty() || old.any(t => t.layer != "via" && t.width != 120) {
    return g
  }
  let fixed = g.traces.filter(t => t.net != n)
  let r = { ..k_router(g), traces: fixed, width: 122000, }
  let grid = RGrid::new(r)
  let mac = n == "GMAC1_TXD0" || n == "GMAC1_TXCTL"
  let monitor = mac || s_monitored(n)
  let mask = FixedArray::make(if monitor { RC } else { 0 }, false)
  if monitor {
    for t in fixed {
      if t.net == "GND" && t.layer == "via" {
        t_cover(mask, t.x, t.y, radius=1470)
      }
    }
  }
  let engine = SRoute::new(grid, returns=mask)
  let b : SBranch = { pin, to: Some(other), dirty: true, path: [], }
  let net : SNet = { id: grid.owners[n], name: n, tree: [b], }
  let head = fixed.length()
  let reference = k_sum(
      g.traces.filter(t => t.net == "GMAC1_TXCLK" || t.net == "B_NetR57_2"),
    ) -
    k_sum(
      g.traces.filter(t => {
        t.net == (if n == "GMAC1_TXD0" { "B_NetR53_2" } else { "B_NetR55_2" })
      }),
    )
  let mut best = old
  fn price(ts : Array[@t1.Track]) -> Double {
    k_sum(ts) +
    ts.length().to_double() * 0.08 +
    ts.filter(t => t.layer == "via").length().to_double() * 2.6
  }
  for fee in (if saving { [-1, -3] } else { [-1, -2, -3] }) {
    engine.fee = fee
    for reverse in [true, false] {
      b.path = engine.search(
        net,
        b,
        reverse,
        transfer=if saving { 650 } else { 0 },
      )
      if b.path.is_empty() {
        continue
      }
      engine.emit(net, b)
      let draft = fixed[head:].to_owned()
      while fixed.length() > head {
        ignore(fixed.pop())
      }
      if (
          !saving ||
          draft.filter(t => t.layer == "via").length() <=
          best.filter(t => t.layer == "via").length()
        ) &&
        (
          !mac ||
          (
            (k_sum(draft) - reference).abs() < (k_sum(old) - reference).abs() &&
            draft.filter(t => t.layer == "via").length() <=
            old.filter(t => t.layer == "via").length()
          )
        ) &&
        price(draft) < price(best) - 0.01 &&
        k_sum(draft) < k_sum(old) &&
        !draft.any(f_rt5) {
        best = draft
      }
    }
  }
  if best == old {
    return g
  }
  println(
    n +
    " " +
    r_fmt(k_sum(old)) +
    " -> " +
    r_fmt(k_sum(best)) +
    " vias " +
    best.filter(t => t.layer == "via").length().to_string(),
  )
  { ..g, traces: fixed + best, }
}
