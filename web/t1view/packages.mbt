///|
/// The projected Z axis is vertical on screen. Transform that displacement
/// back into the board plane to draw the visible walls in the same basis
/// as the package lid. Coordinates and heights remain in micrometres.
fn Brush::solid(
  b : Brush,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  base : Double,
  top : Double,
  lid : String,
  wall : String,
) -> Unit {
  b.plane(top)
  let q = b.lens
  let k = (top - base) * q.rise / (q.a * q.d - q.b * q.c)
  let dx = -q.c * k
  let dy = q.a * k
  let x0 = (x - w / 2).to_double()
  let y0 = (y - h / 2).to_double()
  let x1 = x0 + w.to_double()
  let y1 = y0 + h.to_double()
  let u = if dx > 0 { x1 } else { x0 }
  let t = if dy > 0 { y1 } else { y0 }
  if dy.abs() * q.scale > 0.18 {
    b.polygon([(x0, t), (x0 + dx, t + dy), (x1 + dx, t + dy), (x1, t)], wall)
  }
  if dx.abs() * q.scale > 0.18 {
    let side = [(u, y0), (u + dx, y0 + dy), (u + dx, y1 + dy), (u, y1)]
    b.polygon(side, wall)
    b.polygon(side, "#00000038")
  }
  b.box(x, y, w, h, lid)
  if w.to_double() * q.scale > 7 {
    b.box(x, y - h / 2 + 35, w, 70, "#ffffff55")
    b.box(x, y + h / 2 - 35, w, 70, "#0000004a")
  }
}

///|
/// Shapes are parametric, with individual contacts at actual pad locations.
/// FIT and HOLD are shown for review. DNP and test features remain bare.
pub fn family(part : @t1.Part) -> String {
  let name = part.id
  if !mounted(part) {
    return if part.fit == "DNP" { "Unfitted" } else { "Bare feature" }
  }
  match name {
    "J30" | "J31" => "RJ45"
    "J3" | "J32" => "USB-A"
    "J33" | "J34" => "USB-C"
    "J35" => "HDMI"
    "J39" => "M.2"
    "J36" | "J37" | "J38" => "FPC"
    "J40" => "Audio jack"
    "J6" => "Coax"
    "MK1" => "Microphone"
    _ if name.has_prefix("J") => "Power / header"
    _ if part.footprint == "ELF_100" => "Board socket"
    _ if part.footprint == "FTG256" => "BGA"
    _ if part.footprint == "LQFP64" => "LQFP"
    _ if part.footprint == "Radial_6.3" => "Radial"
    _ if part.footprint == "SIP3" => "SIP"
    _ if name.has_prefix("L") => "Inductor"
    _ if name.has_prefix("Y") || name.has_prefix("X") => "Crystal"
    _ if name.has_prefix("FB") => "Ferrite bead"
    _ if part.pads.length() == 2 && name.has_prefix("F") => "Fuse"
    _ if part.pads.length() == 2 && name.has_prefix("D") => "Diode"
    _ if part.pads.length() == 2 =>
      if name.has_prefix("C") {
        "Capacitor"
      } else {
        "Resistor"
      }
    _ => "IC"
  }
}

///|
fn Brush::metal(
  b : Brush,
  part : @t1.Part,
  z : Double,
  t : Double,
  kind : String,
) -> Unit {
  let x = part.x
  let y = part.y
  let w = part.w
  let h = part.h
  let lan = kind == "RJ45"
  let vertical = part.id == "J3" || part.id == "J32" || part.id == "J31"
  let side = if part.id == "J30" { 1 } else { -1 }
  let tongue = if part.id == "J3" { "#2478bb" } else { "#243045" }
  b.solid(x, y, w, h, z, t, "#c9d3d9", "#778695")
  let gradient = c(b.ctx, "createLinearGradient", [
    v(x - w / 2),
    v(y),
    v(x + w / 2),
    v(y + h / 3),
  ])
  for
    (stop, color) in [
      (0.0, "#a4b2bb"),
      (0.16, "#e1eaed"),
      (0.5, "#b1bfc8"),
      (0.85, "#d5dfe5"),
      (1.0, "#8998a5"),
    ] {
    run(gradient, "addColorStop", [v(stop), v(color)])
  }
  put(b.ctx, "fillStyle", gradient)
  run(b.ctx, "fillRect", [v(x - w / 2), v(y - h / 2), v(w), v(h)])
  let across = if vertical { w } else { h }
  let along = if vertical { h } else { w }
  fn slot(a : Int32, d : Int32, span : Int32, depth : Int32, ink : String) {
    if vertical {
      b.box(x + a, y - d, span, depth, ink, r=80)
    } else {
      b.box(x + side * d, y + a, depth, span, ink, r=80)
    }
  }
  slot(0, along / 2 - 430, across - 700, 820, tongue)
  slot(0, along / 2 - 110, across - 280, 160, "#e9eef3")
  slot(0, -along / 2 + 400, across - 500, 630, "#3c4853")
  for sign in [-1, 1] {
    slot(sign * (across / 2 - 300), 0, 210, along - 600, "#8695a1")
    slot(sign * across / 4, along / 6, across / 7, along / 8, "#576675")
    slot(sign * across / 4, along / 6 + 160, across / 8, along / 10, "#97a6b2")
    if lan {
      slot(
        sign * (across / 2 - 1750),
        along / 2 - 1100,
        1450,
        1080,
        if sign < 0 {
          "#d9c448"
        } else {
          "#59b778"
        },
      )
      slot(sign * across / 4, -along / 4, across / 5, 210, "#677582")
    }
  }
  if lan || kind == "USB-A" {
    let count = if lan { 8 } else { 4 }
    for i in 0..<count {
      slot(
        (2 * i + 1 - count) * across / (count * 4),
        along / 2 - 550,
        240,
        460,
        "#d3ae60",
      )
    }
  }
  // Port openings are drawn on the vertical face when it faces the camera.
  let q = b.lens
  if (if vertical { -q.d } else { q.b * side.to_double() }) > 0 && q.rise > 0 {
    let lo = (t - z) * 0.13
    let hi = (t - z) * 0.87
    let edge = along / 2
    let sx = if vertical { x } else { x + side * edge }
    let sy = if vertical { y - edge } else { y }
    let dx = if vertical { across * 4 / 10 } else { 0 }
    let dy = if vertical { 0 } else { across * 4 / 10 }
    fn at_z(sign : Int32, h : Double) {
      let (u, v) = q.point(
        (sx + sign * dx).to_double(),
        (sy + sign * dy).to_double(),
        z + h,
      )
      q.unproject(u, v, t)
    }
    b.polygon([at_z(-1, lo), at_z(1, lo), at_z(1, hi), at_z(-1, hi)], "#111b24")
    if !lan {
      b.polygon(
        [
          at_z(-1, hi * 0.56),
          at_z(1, hi * 0.56),
          at_z(1, hi * 0.78),
          at_z(-1, hi * 0.78),
        ],
        tongue,
      )
    }
  }
}

///|
fn Brush::package_body(b : Brush, part : @t1.Part, z : Double) -> Unit {
  let kind = family(part)
  let x = part.x
  let y = part.y
  let w = part.w
  let h = part.h
  let t = z + part.height.to_double()
  let small = b.lens.scale * w.min(h).to_double() < 4
  let cap = kind == "Capacitor"
  let black = "#282f37"
  let wall = "#121920"
  let tin = "#bdccd2"
  let gold = "#ecbb63"
  b.plane(z)
  if !small {
    for a in part.pads {
      if a.drill == 0 && !custom(part, a) {
        if kind == "BGA" {
          b.dot(a.x, a.y, 180, tin)
        } else {
          b.box(a.x, a.y, a.w * 8 / 10, a.h * 8 / 10, tin, r=40)
        }
      }
    }
  }
  match kind {
    "Resistor" | "Capacitor" | "Diode" | "Ferrite bead" | "Fuse" => {
      let u = w * 78 / 100
      let v = h * 85 / 100
      b.solid(
        x,
        y,
        u,
        v,
        z,
        t,
        if cap {
          "#c8a273"
        } else if kind == "Fuse" {
          "#c5cda3"
        } else {
          black
        },
        if cap {
          "#906949"
        } else {
          wall
        },
      )
      for sign in [-1, 1] {
        if w > h {
          b.box(x + sign * u * 4 / 10, y, u / 5, v, tin)
        } else {
          b.box(x, y + sign * v * 4 / 10, u, v / 5, tin)
        }
      }
    }
    "Microphone" | "Coax" | "Radial" => {
      let radius = if kind == "Coax" { 1260 } else { 3150 }
      for j in 0..<=14 {
        b.plane(z + (t - z) * j.to_double() / 14)
        b.dot(
          x,
          y,
          radius,
          if kind == "Radial" {
            "#263340"
          } else {
            "#808e94"
          },
        )
      }
      if kind == "Microphone" {
        b.dot(x, y, radius, tin)
        b.dot(x, y, 800, wall)
        return
      }
      if kind == "Coax" {
        b.dot(x, y, radius, gold)
        b.dot(x, y, 1010, "#e1e1d8")
        b.dot(x, y, 420, black)
        b.dot(x, y, 225, gold)
        return
      }
      b.dot(x, y, 2940, tin)
      b.wire(x - 1200, y, x + 1200, y, 125, "#79888f")
      b.wire(x, y - 1200, x, y + 1200, 125, "#79888f")
    }
    "RJ45" | "USB-A" | "USB-C" | "HDMI" => b.metal(part, z, t, kind)
    "Power / header" => {
      b.solid(x, y, w, h, z, t, "#f3f0df", "#b1ac98")
      b.box(x, y, w - 1100, h - 1150, "#999480", r=300)
      b.box(x, y, w - 1500, h - 1750, "#d5ccb2")
      b.box(x, y - h / 2 + 370, w / 3, 980, "#fffef6")
      for a in part.pads {
        let size = if a.drill > 1200 { 1350 } else { 800 }
        b.box(a.x, a.y, size, size, "#756b5a")
        b.box(a.x, a.y, size * 6 / 10, size * 6 / 10, tin)
      }
    }
    "FPC" | "M.2" | "Board socket" => {
      let light = kind != "M.2"
      b.solid(
        x,
        y,
        w * 9 / 10,
        h * 94 / 100,
        z,
        t,
        if light {
          "#deded2"
        } else {
          "#33393e"
        },
        "#737676",
      )
      let vertical = h > w
      b.box(
        x,
        y,
        if vertical {
          w / 2
        } else {
          w - 950
        },
        if vertical {
          h - 950
        } else {
          h / 2
        },
        "#202930",
        r=200,
      )
      for a in part.pads {
        if a.drill > 0 || a.w.min(a.h) > 750 {
          continue
        }
        if vertical {
          b.box(
            x + (if a.x > x { w / 5 } else { -w / 5 }),
            a.y,
            w / 6,
            a.h.min(260),
            gold,
          )
        } else {
          b.box(a.x, y, a.w.min(290), h / 3, gold)
        }
      }
      if kind == "FPC" {
        if vertical {
          b.box(x - w / 3, y, w / 3, h - 300, "#494c50")
        } else {
          b.box(x, y + h / 3, w - 300, h / 3, "#494c50")
        }
      }
    }
    "Crystal" | "Inductor" => {
      b.solid(
        x,
        y,
        w * 82 / 100,
        h * 82 / 100,
        z,
        t,
        if kind == "Crystal" {
          tin
        } else {
          "#59636a"
        },
        "#37414b",
      )
      b.box(
        x,
        y,
        w * 7 / 10,
        h * 7 / 10,
        if kind == "Crystal" {
          "#e0ddcb"
        } else {
          "#72787a"
        },
        r=w / 6,
      )
      if !small {
        b.word(x, y, 510, part.id, "#40474a", w * 6 / 10)
      }
    }
    "Audio jack" | "SIP" => {
      b.solid(x, y, w, h, z, t, black, wall)
      if kind == "Audio jack" {
        b.box(x + w / 3, y, w / 3, h * 7 / 10, "#47535c", r=900)
      }
      b.word(x, y, 1100, part.id, "#cbd3db", w * 7 / 10)
    }
    _ => {
      let bga = kind == "BGA"
      let inset = if bga {
        520
      } else if kind == "LQFP" {
        3100
      } else {
        w.min(h) / 4
      }
      if bga {
        b.solid(x, y, w, h, z, z + 550, "#25564f", "#162a2a")
      } else if !small {
        for a in part.pads {
          if custom(part, a) {
            continue
          }
          let u = a.x.clamp(min=x - (w - inset) / 2, max=x + (w - inset) / 2)
          let v = a.y.clamp(min=y - (h - inset) / 2, max=y + (h - inset) / 2)
          b.wire(a.x, a.y, u, v, a.w.min(a.h) * 7 / 10, "#d4dce0")
        }
      }
      b.solid(
        x,
        y,
        w - inset,
        h - inset,
        z + (if bga { 550.0 } else { 0.0 }),
        t,
        black,
        wall,
      )
      let r = w.min(h) / 14
      let sign = if part.pads[0].x < x { -1 } else { 1 }
      let side = if part.pads[0].y < y { -1 } else { 1 }
      b.dot(
        x + sign * ((w - inset) / 2 - 2 * r),
        y + side * ((h - inset) / 2 - 2 * r),
        r / 2,
        "#616b73",
      )
      if w > 5000 {
        let label = match part.id {
          "U22" => "ARTIX-7"
          "U23" => "ESP32-S3"
          "U20" | "U21" => "STM32G4"
          "U207" | "U407" => "RTL8211"
          _ => part.id
        }
        b.word(x, y - h / 16, h / 9, label, "#ccd4d6", w * 6 / 10)
        b.word(x, y + h / 9, h / 15, part.id, "#91a1a7", w * 5 / 10)
      }
    }
  }
}
