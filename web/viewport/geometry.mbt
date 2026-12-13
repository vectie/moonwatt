///|
let pi : Double = @math.PI

///|
fn material(
  color : Int32,
  metalness~ : Double = 0,
  roughness~ : Double = 0.48,
) -> V {
  make("MeshStandardMaterial", [
    obj({
      "color": v(color),
      "metalness": v(metalness),
      "roughness": v(roughness),
    }),
  ])
}

///|
let pcb_blue : V = material(0x08689e, metalness=0.08, roughness=0.56)

///|
let edge : V = material(0x294b53, roughness=0.85)

///|
let dark : V = material(0x20272d, metalness=0.06, roughness=0.66)

///|
let resistor : V = material(0x30343a, metalness=0.04, roughness=0.6)

///|
let ceramic : V = material(0xaa9270, metalness=0.05, roughness=0.65)

///|
let metal : V = material(0xa5afb8, metalness=0.62, roughness=0.35)

///|
let silver : V = material(0xc2c6c9, metalness=0.68, roughness=0.35)

///|
let gold : V = material(0xb7974e, metalness=0.65, roughness=0.38)

///|
let plastic : V = material(0xd1d0c0, metalness=0.02, roughness=0.6)

///|
let silk : V = material(0xe2e9e5, roughness=0.85)

///|
let green_led : V = material(0x48ad78, metalness=0.05, roughness=0.45)

///|
let body_mat : V = material(0xf1f3f3, metalness=0.25, roughness=0.4)

///|
let accent : V = material(0x365fd6, metalness=0.45)

///|
fn box(
  parent : V,
  w : Double,
  h : Double,
  d : Double,
  x : Double,
  y : Double,
  z : Double,
  mat : V,
  radius~ : Double = 0.04,
) -> V {
  let geometry = if radius == 0 {
    make("BoxGeometry", [v(w), v(h), v(d)])
  } else {
    make("RoundedBoxGeometry", [
      v(w),
      v(h),
      v(d),
      v(2),
      v(radius.min(w / 4).min(h / 4).min(d / 4)),
    ])
  }
  let item = mesh(geometry, mat)
  place(item, x, y, z)
  put(item, "castShadow", true)
  put(item, "receiveShadow", true)
  add(parent, item)
  item
}

///|
fn block(
  parent : V,
  w : Double,
  h : Double,
  d : Double,
  x : Double,
  y : Double,
  z : Double,
  mat : V,
  radius~ : Double = 0.04,
) -> Unit {
  ignore(box(parent, w, h, d, x, y, z, mat, radius~))
}

///|
fn cylinder(
  parent : V,
  r : Double,
  h : Double,
  x : Double,
  y : Double,
  z : Double,
  mat : V,
  bottom? : Double,
) -> V {
  let item = mesh(
    make("CylinderGeometry", [v(r), v(bottom.unwrap_or(r)), v(h), v(20)]),
    mat,
  )
  place(item, x, y, z)
  put(item, "castShadow", true)
  add(parent, item)
  item
}

///|
fn post(
  parent : V,
  r : Double,
  h : Double,
  x : Double,
  y : Double,
  z : Double,
  mat : V,
) -> Unit {
  ignore(cylinder(parent, r, h, x, y, z, mat))
}

///|
fn label(
  parent : V,
  text : String,
  x : Double,
  y : Double,
  z : Double,
  scale : Double,
  color~ : String = "#e7faf3",
  horizontal~ : Bool = true,
) -> V {
  let canvas = c(g("document"), "createElement", [v("canvas")])
  put(canvas, "width", 512)
  put(canvas, "height", 96)
  let ctx = c(canvas, "getContext", [v("2d")])
  put(ctx, "font", "600 36px system-ui")
  put(ctx, "fillStyle", color)
  put(ctx, "textAlign", "center")
  run(ctx, "fillText", [v(text), v(256), v(63)])
  let texture = make("CanvasTexture", [canvas])
  let mat = make("MeshBasicMaterial", [
    obj({
      "map": texture,
      "transparent": v(true),
      "depthWrite": v(false),
      "side": p(engine, "DoubleSide"),
    }),
  ])
  let item = mesh(
    make("PlaneGeometry", [v(2.8 * scale), v(0.525 * scale)]),
    mat,
  )
  if horizontal {
    rotate(item, "x", -pi / 2)
  }
  place(item, x, y, z)
  add(parent, item)
  item
}

///|
fn caption(
  parent : V,
  text : String,
  x : Double,
  y : Double,
  z : Double,
  scale : Double,
  color~ : String = "#e7faf3",
  horizontal~ : Bool = true,
) -> Unit {
  ignore(label(parent, text, x, y, z, scale, color~, horizontal~))
}

///|
fn group(parent : V) -> V {
  let group = blank("Group")
  add(parent, group)
  group
}

///|
fn parts(root : V, count~ : Int32 = 8) -> Array[V] {
  let layers = Array::makei(count, i => {
    let item = group(root)
    put(data(item), "part", i)
    item
  })
  put(data(root), "parts", list(layers))
  layers
}

///|
fn register(registry : V, id : String, component : V) -> Unit {
  put(data(component), "component", id)
  put(registry, id, component)
}

///|
fn tube(
  parent : V,
  points : Array[V],
  steps : Int32,
  radius : Double,
  segments : Int32,
  mat : V,
) -> V {
  let curve = make("CatmullRomCurve3", [list(points)])
  let item = mesh(
    make("TubeGeometry", [curve, v(steps), v(radius), v(segments), v(false)]),
    mat,
  )
  add(parent, item)
  item
}

///|
fn ring(
  parent : V,
  r : Double,
  thickness : Double,
  rows : Int32,
  cols : Int32,
  x : Double,
  y : Double,
  z : Double,
  mat : V,
  angle~ : Double = -pi / 2,
) -> Unit {
  let item = mesh(
    make("TorusGeometry", [v(r), v(thickness), v(rows), v(cols)]),
    mat,
  )
  rotate(item, "x", angle)
  place(item, x, y, z)
  add(parent, item)
}

///|
fn plate(
  parent : V,
  w : Double,
  d : Double,
  thickness : Double,
  holes : Array[(Double, Double, Double)],
  mat : V,
  y : Double,
  r~ : Double = 0,
) -> Unit {
  let shape = blank("Shape")
  let a = w / 2
  let b = d / 2
  run(shape, "moveTo", [v(-a + r), v(-b)])
  for
    (x, z, h, k) in [
      (a, -b, 1, 1),
      (a, b, -1, 1),
      (-a, b, -1, -1),
      (-a, -b, 1, -1),
    ] {
    let dx = h.to_double() * r
    let dz = k.to_double() * r
    let horizontal = h == k
    run(shape, "lineTo", [
      v(if horizontal { x - dx } else { x }),
      v(if horizontal { z } else { z - dz }),
    ])
    if r > 0 {
      run(shape, "quadraticCurveTo", [
        v(x),
        v(z),
        v(if horizontal { x } else { x + dx }),
        v(if horizontal { z + dz } else { z }),
      ])
    }
  }
  run(shape, "closePath", [])
  for (x, z, radius) in holes {
    let hole = blank("Path")
    run(hole, "absarc", [v(x), v(-z), v(radius), v(0), v(pi * 2), v(true)])
    run(p(shape, "holes"), "push", [hole])
  }
  let item = mesh(
    make("ExtrudeGeometry", [
      shape,
      obj({
        "depth": v(thickness),
        "bevelEnabled": v(false),
        "curveSegments": v(if r > 0 { 16 } else { 20 }),
      }),
    ]),
    mat,
  )
  rotate(item, "x", -pi / 2)
  put(position(item), "y", y)
  put(item, "castShadow", true)
  put(item, "receiveShadow", true)
  add(parent, item)
}

///|
/// Component dimensions are in mm. Each instance keeps its own reference.
fn component_body(
  parent : V,
  id : String,
  kind : String,
  width : Double,
  depth : Double,
  height : Double,
  text~ : String = "",
) -> V {
  let root = group(parent)
  put(root, "name", id)
  put(data(root), "component", id)
  let (w, d, t) = (width * 0.04, depth * 0.04, height * 0.04)
  match kind {
    "resistor" | "capacitor" => {
      block(
        root,
        w * 0.7,
        t,
        d,
        0,
        t / 2,
        0,
        if kind == "capacitor" {
          ceramic
        } else {
          resistor
        },
        radius=0.002,
      )
      for sign in [-1.0, 1.0] {
        block(
          root,
          w * 0.19,
          t * 0.96,
          d * 1.02,
          sign * w * 0.405,
          t / 2,
          0,
          metal,
          radius=0.001,
        )
      }
    }
    "inductor" => {
      block(root, w, t, d, 0, t / 2, 0, resistor, radius=0.008)
      block(
        root,
        w * 0.91,
        t * 0.12,
        d * 0.91,
        0,
        t * 0.98,
        0,
        metal,
        radius=0.005,
      )
      for sign in [-1.0, 1.0] {
        block(
          root,
          w * 0.15,
          0.012,
          d * 0.75,
          sign * w * 0.45,
          0.008,
          0,
          metal,
          radius=0.001,
        )
      }
      if text != "" {
        caption(root, text, 0, t * 1.06, 0, 0.075, color="#51565b")
      }
    }
    "crystal" => {
      block(root, w, t, d, 0, t / 2, 0, metal, radius=0.009)
      block(root, w * 0.87, t * 0.2, d * 0.85, 0, t, 0, silver, radius=0.006)
    }
    _ => {
      block(root, w, t, d, 0, t / 2, 0, dark, radius=0.008)
      if kind == "soc" {
        block(
          root,
          w * 0.93,
          t * 0.3,
          d * 0.93,
          0,
          t * 0.99,
          0,
          silver,
          radius=0.008,
        )
        caption(root, "Rockchip", 0, t * 1.16, -d * 0.19, 0.24, color="#3b4145")
        caption(root, "RK3588", 0, t * 1.16, d * 0.02, 0.19, color="#3b4145")
      } else if kind == "qfn" {
        let count = (width / 0.55).round().to_int().max(4)
        for i in 0..<count {
          let pos = -w * 0.42 +
            i.to_double() * w * 0.84 / (count - 1).to_double()
          for side in [-1.0, 1.0] {
            block(
              root,
              0.012,
              0.01,
              0.018,
              pos,
              0.004,
              side * d * 0.49,
              metal,
              radius=0.001,
            )
            block(
              root,
              0.018,
              0.01,
              0.012,
              side * w * 0.49,
              0.004,
              pos * d / w,
              metal,
              radius=0.001,
            )
          }
        }
      }
      if text != "" && kind != "soc" {
        caption(
          root,
          text,
          0,
          t + 0.003,
          0,
          0.17.min(width * 0.012),
          color="#a8b1b7",
        )
      }
    }
  }
  visit(root, o => {
    if yes(o, "isMesh") {
      put(o, "castShadow", true)
      put(o, "receiveShadow", true)
    }
  })
  root
}
