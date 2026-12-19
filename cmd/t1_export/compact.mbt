///|
/// A square keepout would reject legal interstitial drops between
/// four circular BGA lands. Track masks remain conservative rectangles.
fn Block::circle_keepout(
  b : Block,
  x : Int32,
  y : Int32,
  radius : Int32,
) -> Unit {
  for i in ((x - radius) / STEP).max(0)..<=((x + radius) / STEP).min(NX - 1) {
    for j in ((y - radius) / STEP).max(0)..<=((y + radius) / STEP).min(NY - 1) {
      let dx = x - i * STEP
      let dy = y - j * STEP
      if dx * dx + dy * dy < radius * radius {
        b.drill[index(i, j, 0)] = true
      }
    }
  }
}

///|
/// Connect the PHY directly to each bypass. C30/32/... terminate the
/// VCC/GND pair. The odd capacitor gets its own separate ground return.
fn Router::phy_bypass(r : Router, p : @t1.Part, a : @t1.Pad) -> Bool {
  if p.footprint != "SOIC8" || !p.group.has_prefix("Rear CAN") {
    return false
  }
  let rail = if a.net == "LOGIC33" { "LOGIC33" } else { "RT5" }
  let c = r.parts
    .iter()
    .find_first(q => {
      q.group == p.group && q.id.has_prefix("C") && q.pads[0].net == rail
    })
    .unwrap()
  let b = c.pads[if a.net == "GND" { 1 } else { 0 }]
  r.line(a.net, "B.Cu", (a.x, a.y), (b.x, b.y), 300)
  true
}

///|
/// Only connect a local auxiliary pad to a pre-existing same-net barrel.
/// Power pins retain their drops. F also permits short bypass ground
/// connections into existing drops in the BGA or RF cell.
fn Router::local_drop(
  r : Router,
  p : @t1.Part,
  a : @t1.Pad,
  block : Block,
  offset : Int32,
  layer : String,
) -> Bool {
  let limit = if r.mode == 5 && p.group == "Rear FPGA bypass" {
    5
  } else if r.mode == 5 && p.group == "Rear RF bypass" && a.net == "GND" {
    6
  } else if r.mode == 5 &&
    (p.group == "Rear RF bypass" || p.group == "RF bypass") &&
    a.net != "GND" {
    7
  } else if r.mode == 5 && p.id.has_prefix("R") {
    21
  } else if p.id.has_prefix("TP") || p.id.has_prefix("R") {
    16
  } else if ["Link", "Compute", "RT5", "AUX5"].contains(p.group) &&
    p.id.has_prefix("C") {
    12
  } else if p.group == "Rear FPGA bypass" && a.net != "GND" {
    5
  } else if p.group == "Rear MCU bypass" || p.group == "Rear VDDA" {
    10
  } else {
    return false
  }
  let x = near(a.x)
  let y = near(a.y)
  let mut best = limit * 10 + 1
  let mut closest = None
  fn consider(u : Int32, v : Int32) {
    let dx = near(u) - x
    let dy = near(v) - y
    let n = dx.abs().max(dy.abs())
    let m = dx.abs().min(dy.abs())
    let cost = 10 * n + 4 * m
    if cost >= best {
      return
    }
    let sx = if dx < 0 { -1 } else { 1 }
    let sy = if dy < 0 { -1 } else { 1 }
    for i in 0..<=n {
      let xx = x + sx * i.min(dx.abs())
      let yy = y + sy * i.min(dy.abs())
      if block.trace[index(xx, yy, 0) + offset] {
        return
      }
      if i > 0 &&
        i <= m &&
        (
          block.trace[index(xx - sx, yy, 0) + offset] ||
          block.trace[index(xx, yy - sy, 0) + offset]
        ) {
        return
      }
    }
    best = cost
    closest = Some(
      ((x + sx * m) * STEP, (y + sy * m) * STEP, near(u) * STEP, near(v) * STEP),
    )
  }
  for t in r.traces {
    if t.net == a.net && t.layer == "via" {
      consider(t.x, t.y)
    }
  }
  for q in r.parts {
    for b in q.pads {
      if b.net == a.net && b.drill > 0 {
        consider(b.x, b.y)
      }
    }
  }
  guard closest is Some((u, v, i, j)) else { return false }
  r.path(a.net, layer, [(x * STEP, y * STEP), (u, v), (i, j)], w=220)
  true
}
