///|
/// Independent meshes in a common mounting-hole frame. No photograph is
/// painted onto the board. Scene units are for display only.
const PP_SCALE : Double = 0.0036

///|
fn pp_at(back : Bool, pt : (Int32, Int32)) -> (Double, Double) {
  let (x, z) = @pp.board_point(back, pt.0, pt.1)
  (x * PP_SCALE, z * PP_SCALE)
}

///|
fn pp_strip(
  parent : V,
  back : Bool,
  line : Array[(Int32, Int32)],
  width : Double,
  rise : Double,
  mat : V,
) -> Unit {
  let (x, z) = pp_at(back, line[0])
  let mut a = x
  let mut b = z
  for i in 1..<line.length() {
    let (u, w) = pp_at(back, line[i])
    let dx = u - a
    let dz = w - b
    let length = (dx * dx + dz * dz).sqrt()
    let wall = box(
      parent,
      length + width * 0.3,
      rise,
      width,
      (a + u) / 2,
      (if back { -1.0 } else { 1.0 }) * (0.03 + rise / 2),
      (b + w) / 2,
      mat,
      radius=0,
    )
    rotate(wall, "y", -@math.atan2(dz, dx))
    a = u
    b = w
  }
}

///|
fn pp_base(parent : V) -> Unit {
  let shape = blank("Shape")
  for i, point in @pp.outline(false) {
    let (x, z) = pp_at(false, point)
    run(shape, if i == 0 { "moveTo" } else { "lineTo" }, [v(x), v(-z)])
  }
  run(shape, "closePath", [])
  for (front, _) in @pp.mounts {
    let (x, z) = pp_at(false, front)
    let hole = blank("Path")
    run(hole, "absarc", [v(x), v(-z), v(0.052), v(0), v(pi * 2), v(true)])
    run(p(shape, "holes"), "push", [hole])
    for y in [0.031, -0.031] {
      ring(parent, 0.067, 0.014, 6, 26, x, y, z, gold)
    }
  }
  let (ox, oz) = pp_at(false, @pp.opening(false))
  let opening = blank("Path")
  run(opening, "absarc", [v(ox), v(-oz), v(0.05), v(0), v(pi * 2), v(true)])
  run(p(shape, "holes"), "push", [opening])
  let body = mesh(
    make("ExtrudeGeometry", [
      shape,
      obj({ "depth": v(0.06), "bevelEnabled": v(false), "curveSegments": v(20) }),
    ]),
    material(0x24222c, roughness=0.69),
  )
  rotate(body, "x", -pi / 2)
  place(body, 0, -0.03, 0)
  add(parent, body)
  for back in [false, true] {
    pp_strip(parent, back, @pp.shield(back), 0.045, 0.083, silver)
  }
  let trace = material(0x574944, metalness=0.38)
  for lane in @pp.fragments {
    if @pp.part(lane.near) is Some(part) {
      pp_strip(parent, part.back, lane.points, 0.007, 0.002, trace)
    }
  }
  let (x, z) = pp_at(false, (340, 878))
  if present(g("document")) {
    caption(parent, "PP002111.02", x, 0.033, z, 0.26)
  }
}

///|
fn pp_body(o : V, part : @pp.Part, w : Double, d : Double, h : Double) -> Unit {
  fn body(mat : V) {
    block(o, w, h, d, 0, h / 2, 0, mat, radius=0.007)
  }
  fn cap(text : String, y : Double, z : Double, size : Double) {
    if text != "" && present(g("document")) {
      // Transparent margins on the label plane participate in bounds and
      // picking. Keep the plane inside the physical body.
      let mark = label(o, text, 0, y, z, size, color="#d1d6d9")
      put(p(mark, "scale"), "x", (w / (2.8 * size)).min(1.0))
    }
  }
  match part.kind {
    "fpga" => {
      block(o, w, h * 0.27, d, 0, h * 0.135, 0, material(0x1d4137), radius=0.01)
      block(
        o,
        w * 0.92,
        h * 0.76,
        d * 0.92,
        0,
        h * 0.62,
        0,
        material(0x3a424a),
        radius=0.046,
      )
      post(o, 0.024, 0.002, -w * 0.386, h + 0.002, -d * 0.378, silver)
      cap("XILINX", h + 0.004, -d * 0.26, w * 0.26)
      cap("ARTIX 7", h + 0.005, -d * 0.12, w * 0.47)
      cap("XC7A75T", h + 0.004, d * 0.025, w * 0.32)
      cap("FGG676", h + 0.004, d * 0.14, w * 0.22)
    }
    "processor" => {
      body(dark)
      block(
        o,
        w * 0.56,
        0.018,
        d * 0.54,
        0,
        h + 0.009,
        0,
        material(0x827569, metalness=0.57, roughness=0.22),
        radius=0,
      )
      cap("H6", h + 0.005, -d * 0.36, w * 0.45)
      cap("V100", h + 0.005, d * 0.39, w * 0.19)
    }
    "qfn" | "chip" | "memory" => {
      body(dark)
      if part.kind != "memory" {
        let count = if part.id == "U4" {
          12
        } else if part.id == "U5" {
          14
        } else {
          5
        }
        for i in 0..<count {
          let fraction = (i.to_double() + 0.5) / count.to_double() - 0.5
          for sign in [-1.0, 1.0] {
            block(
              o,
              0.023,
              0.012,
              d * 0.54 / count.to_double(),
              sign * w / 2,
              0.007,
              fraction * d * 0.89,
              silver,
              radius=0,
            )
            if part.kind == "qfn" {
              block(
                o,
                w * 0.54 / count.to_double(),
                0.012,
                0.023,
                fraction * w * 0.89,
                0.007,
                sign * d / 2,
                silver,
                radius=0,
              )
            }
          }
        }
      }
      if part.kind == "memory" {
        post(o, 0.008, 0.002, -w * 0.4, h + 0.001, d * 0.4, metal)
      }
      cap(
        part.label,
        h + 0.003,
        if part.kind == "memory" {
          -d * 0.11
        } else {
          0.0
        },
        w * 0.39,
      )
      if part.kind == "memory" {
        cap(
          match part.id {
            "U3" => "H9HCNNN8KUML"
            "U6" => "KLMAG1JETD"
            _ => "D9WR…"
          },
          h + 0.003,
          d * 0.14,
          w * 0.29,
        )
      }
    }
    "socket" | "header" | "edge" => {
      let finish = if part.kind == "header" { plastic } else { dark }
      block(o, w, h * 0.22, d, 0, h * 0.11, 0, finish, radius=0)
      for sign in [-1.0, 1.0] {
        block(
          o,
          w,
          h,
          d * 0.12,
          0,
          h / 2,
          d * 0.44 * sign,
          finish,
          radius=0.004,
        )
        block(
          o,
          w * 0.05,
          h,
          d,
          w * 0.475 * sign,
          h / 2,
          0,
          if part.kind == "socket" {
            silver
          } else {
            finish
          },
          radius=0.004,
        )
      }
      if part.kind == "socket" {
        block(
          o,
          w * 0.84,
          h * 0.74,
          d * 0.32,
          0,
          h * 0.37,
          0,
          resistor,
          radius=0.005,
        )
        // The ridge represents the contact zone without invented pin IDs.
        for sign in [-1.0, 1.0] {
          block(
            o,
            w * 0.78,
            0.01,
            d * 0.09,
            0,
            h * 0.49,
            sign * d * 0.24,
            metal,
            radius=0,
          )
          // Unnumbered relief approximates the comb visible in the sockets.
          for i in 0..<30 {
            let slot = w * 0.74 * ((i.to_double() + 0.5) / 30.0 - 0.5)
            block(
              o,
              w * 0.012,
              h * 0.16,
              d * 0.12,
              slot,
              h * 0.6,
              sign * d * 0.22,
              silver,
              radius=0,
            )
          }
        }
      }
    }
    "lands" | "empty" =>
      for sign in [-1.0, 1.0] {
        block(o, w, 0.002, 0.006, 0, 0.002, d * 0.5 * sign, silk, radius=0)
        block(o, 0.006, 0.002, d, w * 0.5 * sign, 0.002, 0, silk, radius=0)
      }
    "dot" => post(o, w / 2, h, 0, h / 2, 0, gold)
    "coil" | "can" | "block" => {
      body(metal)
      block(
        o,
        w * 0.85,
        h * 0.11,
        d * 0.84,
        0,
        h,
        0,
        if part.kind == "coil" {
          resistor
        } else {
          silver
        },
        radius=0.017,
      )
      cap(part.label, h * 1.08 + 0.002, 0, w * 0.69)
    }
    _ => {
      let mat = if part.kind == "ceramic" { ceramic } else { resistor }
      block(o, w, h, d, 0, h / 2, 0, mat, radius=0)
      for sign in [-1.0, 1.0] {
        if w > d {
          block(
            o,
            w * 0.22,
            h * 1.04,
            d * 1.02,
            sign * w * 0.39,
            h / 2,
            0,
            silver,
            radius=0,
          )
        } else {
          block(
            o,
            w * 1.02,
            h * 1.04,
            d * 0.22,
            0,
            h / 2,
            sign * d * 0.39,
            silver,
            radius=0,
          )
        }
      }
    }
  }
}

///|
fn photo_reference() -> V {
  let root = blank("Group")
  let registry = registry()
  let layers = parts(root, count=2)
  put(data(root), "components", registry)
  let substrate = group(root)
  put(registry, "PCB", substrate)
  pp_base(substrate)
  let pads : Map[String, V] = Map([])
  for part in @pp.parts {
    let (x, z) = pp_at(part.back, (part.x, part.y))
    let (left, _) = pp_at(part.back, (part.x - part.w / 2, part.y))
    let (right, _) = pp_at(part.back, (part.x + (part.w + 1) / 2, part.y))
    let (_, top) = pp_at(part.back, (part.x, part.y - part.h / 2))
    let (_, bottom) = pp_at(part.back, (part.x, part.y + (part.h + 1) / 2))
    let o = group(layers[if part.back { 1 } else { 0 }])
    register(registry, part.id, o)
    let sign = if part.back { -1.0 } else { 1.0 }
    place(o, x, sign * 0.031, z)
    if part.back {
      rotate(o, "z", pi)
    }
    let h = part.rise.to_double() * PP_SCALE
    pp_body(o, part, (right - left).abs(), (bottom - top).abs(), h)
    for pad in @pp.pads(part) {
      let (u, w) = pp_at(part.back, (pad.x, pad.y))
      let height = if part.kind == "header" { h * 0.85 } else { 0.008 }
      let item = box(
        o,
        pad.w.to_double() * PP_SCALE,
        height,
        pad.h.to_double() * PP_SCALE,
        sign * (u - x),
        height / 2,
        w - z,
        if part.kind == "header" {
          gold
        } else {
          silver
        },
        radius=0,
      )
      let key = part.id + ":" + pad.id
      put(data(item), "land", key)
      pads[key] = item
    }
  }
  put(data(root), "padPosition", (endpoint : String) => {
    if pads.get(endpoint) is Some(item) {
      c(item, "getWorldPosition", [blank("Vector3")])
    } else {
      g("undefined")
    }
  })
  put(data(root), "netPads", (_ : String) => list([]))
  root
}
