///|
fn Router::side(r : Router, a : @t1.Pad) -> Int32 {
  if r.mode >= 3 && r.parts.iter().any(p => @opt.rear(p) && p.pads.contains(a)) {
    1
  } else {
    0
  }
}

///|
/// Direct filled and capped barrel for fine-pitch parts, short escape at
/// tight sites. A 0.2 mm raster leaves two cells per S3 pin.
fn Router::escape_dense(r : Router, p : @t1.Part, a : @t1.Pad) -> Unit raise {
  let net = a.net
  if p.footprint == "QFN56_EP" && a.id == "57" {
    for dx in [-1200, 0, 1200] {
      for dy in [-1200, 0, 1200] {
        r.via(net, (a.x + dx, a.y + dy))
      }
    }
    return
  }
  if p.footprint == "L3030" {
    // Three parallel connections to the solid output plane.
    for dy in [-800, 0, 800] {
      r.via(net, (a.x, a.y + dy))
    }
    return
  }
  let back = @opt.rear(p)
  let layer = if back { "B.Cu" } else { "F.Cu" }
  let w = if p.footprint == "QFN56_EP" || p.footprint == "LQFP64" {
    120
  } else {
    220
  }
  let b = r.block(net, w)
  let offset = if back { CELLS } else { 0 }
  if r.mode >= 4 && r.local_drop(p, a, b, offset, layer) {
    return
  }
  let first = if r.mode == 5 &&
    (
      p.group == "Rear RF bypass" ||
      p.group == "Link" ||
      p.group == "Control" ||
      p.group == "Rear MCU bypass" ||
      p.group == "Rear FPGA bulk" ||
      p.group == "Rear Clock" ||
      p.group == "RT5" ||
      p.group == "Input"
    ) {
    4
  } else if r.mode >= 4 &&
    (
      p.id.has_prefix("R") ||
      p.id.has_prefix("TP") ||
      (p.id.has_prefix("C") && !p.group.contains("bypass") && p.group != "Buck") ||
      p.group.has_prefix("Rear CAN")
    ) {
    3
  } else {
    0
  }
  for attempt in 0..<=12 {
    let d = if attempt < 13 - first {
      attempt + first
    } else {
      attempt - 13 + first
    }
    for
      (dx, dy) in [
        (0, -1),
        (0, 1),
        (-1, 0),
        (1, 0),
        (-1, -1),
        (1, -1),
        (-1, 1),
        (1, 1),
      ] {
      let x = near(a.x)
      let y = near(a.y)
      let u = x + dx * d
      let v = y + dy * d
      if u < 4 || v < 4 || u >= r.width / STEP - 4 || v >= r.height / STEP - 4 {
        continue
      }
      let mut clear = true
      for i in 0..<=d {
        if b.trace[offset + index(x + dx * i, y + dy * i, 0)] {
          clear = false
        }
      }
      if !clear || b.drill[index(u, v, 0)] {
        continue
      }
      r.line(net, layer, (x * STEP, y * STEP), (u * STEP, v * STEP), w)
      r.via(net, (u * STEP, v * STEP))
      return
    }
  }
  fail("No escape \{p.id}.\{a.id} \{a.net}")
}
