///|
fn board_model(
  kind : String,
  pins : Array[V],
  picks : Array[V],
  endpoints : Map[String, V],
) -> V {
  if kind == "elf" {
    return elf_board(pins, picks, endpoints)
  }
  let root = blank("Group")
  let layers = parts(root)
  let narrow = kind
    is ("nano" | "pico" | "stm32" | "esp32" | "nodemcu" | "t1-feather")
  let mega = kind == "mega"
  let esp = kind is ("esp32" | "nodemcu")
  let w = if narrow { 1.55 } else if mega { 4.2 } else { 3.1 }
  let d = if narrow { 3.1 } else { 2.65 }
  let color = match kind {
    "pi4" | "pico" => 0x24785b
    "stm32" => 0x24649f
    "esp32" | "nodemcu" => 0x273943
    _ => 0x167b90
  }
  block(root, w, 0.11, d, 0, 0.1, 0, material(color, metalness=0.12))
  for x in [-w / 2 + 0.18, w / 2 - 0.18] {
    for z in [-d / 2 + 0.18, d / 2 - 0.18] {
      ring(root, 0.085, 0.027, 8, 16, x, 0.165, z, gold, angle=pi / 2)
      post(root, 0.06, 0.016, x, 0.17, z, dark)
    }
  }
  for i in 0..<18 {
    let x = -w * 0.38 + i.to_double() * w * 0.04
    let z = 0.45 + (i % 3).to_double() * 0.12
    let points = list([
      vec(x, 0.161, d * 0.39),
      vec(x, 0.161, z),
      vec(x + 0.18, 0.161, z - 0.18),
      vec(0.1, 0.161, z - 0.18),
    ])
    let curve = make("CatmullRomCurve3", [
      points,
      v(false),
      v("catmullrom"),
      v(0.02),
    ])
    add(
      root,
      mesh(
        make("TubeGeometry", [curve, v(12), v(0.012), v(4), v(false)]),
        material(0x55a18a, metalness=0.35),
      ),
    )
  }
  let chip = layers[0]
  block(
    chip,
    if narrow {
      0.76
    } else {
      0.62
    },
    0.17,
    if narrow {
      0.82
    } else {
      1.3
    },
    0,
    0.26,
    0.02,
    dark,
  )
  for i in 0..<12 {
    for side in [-1.0, 1.0] {
      block(
        chip,
        0.14,
        0.035,
        0.035,
        side * (if narrow { 0.44 } else { 0.37 }),
        0.25,
        -0.52 + i.to_double() * 0.1,
        metal,
        radius=0,
      )
    }
  }
  let title = match kind {
    "esp32" | "nodemcu" => "ESPRESSIF"
    "pi4" => "BCM2711"
    "pico" | "t1-feather" => "RP2040"
    _ => "ATMEL"
  }
  caption(chip, title, 0, 0.36, 0, 0.34)
  if esp {
    block(chip, 1.15, 0.17, 1.24, 0, 0.28, -0.65, metal)
  }
  let usb = layers[1]
  let usb_x = if narrow { 0.0 } else { -w / 2 + 0.15 }
  block(
    usb,
    if narrow {
      0.65
    } else {
      0.75
    },
    0.4,
    0.65,
    usb_x,
    0.35,
    -d / 2 + 0.24,
    metal,
  )
  block(
    usb,
    if narrow {
      0.43
    } else {
      0.55
    },
    0.2,
    0.08,
    usb_x,
    0.35,
    -d / 2 - 0.1,
    dark,
  )
  if kind == "pi4" {
    block(usb, 0.85, 0.65, 0.75, -w / 2 + 0.3, 0.45, d / 2 - 0.5, metal)
    block(usb, 0.62, 0.33, 0.08, -w / 2 + 0.3, 0.46, d / 2 - 0.08, dark)
  }
  block(layers[2], 0.36, 0.19, 0.38, -w * 0.24, 0.27, d * 0.21, dark)
  for i in 0..<2 {
    post(
      layers[2],
      0.12,
      0.3,
      -w * 0.3 + i.to_double() * 0.3,
      0.32,
      d * 0.32,
      metal,
    )
  }
  for i, side in [-1.0, 1.0] {
    let x = side * (w / 2 - 0.16)
    block(layers[3 + i], 0.15, 0.18, d * 0.7, x, 0.25, 0.1, dark)
    let count = if mega { 16 } else { 12 }
    for j in 0..<count {
      post(
        layers[3 + i],
        0.025,
        0.08,
        x,
        0.37,
        -d * 0.3 + j.to_double() * d * 0.055,
        gold,
      )
    }
  }
  caption(
    root,
    kind.to_upper(),
    0,
    0.18,
    d * 0.37,
    if narrow {
      0.4
    } else {
      0.65
    },
  )
  block(layers[6], 0.23, 0.12, 0.23, w * 0.25, 0.23, -d * 0.33, metal)
  post(layers[6], 0.06, 0.07, w * 0.25, 0.33, -d * 0.33, dark)
  block(layers[7], 0.24, 0.12, 0.4, w * 0.21, 0.23, d * 0.22, metal)
  for i in 0..<20 {
    block(
      root,
      0.06,
      0.035,
      0.12,
      -0.45 + (i % 5).to_double() * 0.22,
      0.185,
      0.55 + (i / 5).to_double() * 0.12,
      if i % 3 != 0 {
        dark
      } else {
        material(0xbbaa89)
      },
      radius=0.01,
    )
  }
  let led = material(0x45cba1)
  run(p(led, "emissive"), "set", [v(0x0a6b45)])
  post(root, 0.04, 0.035, w * 0.2, 0.19, -0.6, led)
  let pin_group = group(root)
  for i, pin in pins {
    let x = if i % 2 == 1 { w / 2 - 0.12 } else { -w / 2 + 0.12 }
    let z = -d * 0.34 + (i / 2).to_double() * d * 0.084
    let fill = match s(pin, "role") {
      "ground" => 0x344154
      "power" => 0xde8656
      _ => 0x6c92f2
    }
    register_pin(
      pin,
      cylinder(
        pin_group,
        0.065,
        0.08,
        x,
        0.53,
        z,
        material(fill, metalness=0.5),
      ),
      picks,
      endpoints,
    )
  }
  put(data(root), "led", led)
  put(data(root), "pinGroup", pin_group)
  put(data(root), "labelText", kind.to_upper())
  root
}

///|
fn module_model(
  node : V,
  pins : Array[V],
  picks : Array[V],
  endpoints : Map[String, V],
) -> V {
  let root = blank("Group")
  let kind = s(node, "kind")
  let name = s(node, "id")
  let passive = kind is ("resistor" | "capacitor")
  match kind {
    "t1-pullup" | "t1-series" | "t1-pulldown" => {
      let value = match kind {
        "t1-pullup" => "10 kΩ"
        "t1-series" => "1 kΩ"
        _ => "100 kΩ"
      }
      put(position(component_body(root, name, "resistor", 12, 5, 3)), "y", 0.2)
      caption(root, value, 0, 0.34, 0, 0.19, color="#8c9bad")
    }
    "resistor" | "capacitor" => {
      let id = "NODE." + name
      let value = if kind == "resistor" { "1K" } else { "1uF" }
      put(position(component_body(root, id, kind, 12, 5, 3)), "y", 0.2)
      put(data(root), "component", id)
      put(
        data(root),
        "valueLabel",
        label(root, value, 0, 0.34, 0, 0.19, color="#8c9bad"),
      )
      put(data(root), "renderedValue", value)
    }
    "sts" | "servo" => {
      block(
        root,
        1.25,
        0.8,
        1.28,
        0,
        0.5,
        0,
        material(if kind == "sts" { 0x3d5262 } else { 0x3378c1 }, metalness=0.4),
      )
      block(root, 1.55, 0.13, 0.32, 0, 0.6, 0, dark)
      post(root, 0.36, 0.16, 0, 0.98, 0, metal)
      put(
        data(root),
        "servoArm",
        box(root, 1.1, 0.08, 0.18, 0.22, 1.1, 0, body_mat),
      )
      caption(
        root,
        match name {
          "pan" => "ID 7 · PAN"
          "tilt" => "ID 8 · TILT"
          _ => "SG90"
        },
        0,
        0.93,
        0.48,
        0.48,
      )
    }
    "battery" | "servo-power" => {
      block(root, 1.7, 0.65, 1.05, 0, 0.4, 0, material(0x283340))
      block(root, 1.62, 0.07, 0.25, 0, 0.77, 0, material(0xf2a246))
      caption(
        root,
        if kind == "servo-power" {
          "SERVO POWER"
        } else {
          "EXTERNAL POWER"
        },
        0,
        0.81,
        0.1,
        0.53,
      )
    }
    _ => {
      let adapter = kind == "interface"
      block(
        root,
        if adapter {
          1.9
        } else {
          1.3
        },
        0.09,
        1.25,
        0,
        0.15,
        0,
        material(if adapter { 0x217960 } else { 0x216e86 }),
      )
      match kind {
        "led" | "rgb" => {
          let led = material(0xd95751, metalness=0.15, roughness=0.2)
          put(led, "transparent", true)
          put(led, "opacity", 0.9)
          put(led, "emissive", make("Color", [v(0x290000)]))
          let bulb = mesh(make("SphereGeometry", [v(0.23), v(20), v(12)]), led)
          place(bulb, 0, 0.5, 0)
          add(root, bulb)
          put(data(root), "led", led)
          for x in [-0.08, 0.08] {
            post(root, 0.02, 0.26, x, 0.3, 0, metal)
          }
          block(root, 0.36, 0.08, 0.12, -0.27, 0.24, 0.34, material(0xc4a877))
        }
        "pot" => {
          post(root, 0.33, 0.28, 0, 0.35, 0, metal)
          post(root, 0.16, 0.4, 0, 0.6, 0, dark)
        }
        "t1-stick" => {
          block(root, 0.8, 0.3, 0.8, 0, 0.34, 0, metal)
          post(root, 0.13, 0.38, 0, 0.59, 0, dark)
          post(root, 0.39, 0.15, 0, 0.82, 0, dark)
        }
        "ultrasonic" =>
          for x in [-0.36, 0.36] {
            post(root, 0.26, 0.35, x, 0.4, 0, metal)
            post(root, 0.2, 0.02, x, 0.59, 0, dark)
          }
        "oled" => {
          block(root, 1.05, 0.1, 0.7, 0, 0.27, 0, dark)
          caption(root, "23°C  55%", 0, 0.34, 0, 0.4, color="#75dcff")
        }
        "button" | "t1-enable" | "t1-grip" | "t1-pause" => {
          block(root, 0.65, 0.2, 0.65, 0, 0.3, 0, metal)
          post(
            root,
            0.24,
            0.2,
            0,
            0.5,
            0,
            material(if kind == "t1-pause" { 0xe9b148 } else { 0xde7457 }),
          )
        }
        "motor" => {
          post(root, 0.32, 1, 0, 0.6, 0, material(0xe9b148))
          rotate(cylinder(root, 0.6, 0.23, 0.58, 0.6, 0, dark), "z", pi / 2)
        }
        _ => {
          block(root, 0.54, 0.16, 0.4, -0.27, 0.29, 0, dark)
          if adapter {
            block(root, 0.54, 0.16, 0.4, 0.44, 0.29, 0, dark)
            caption(root, "U1 126", -0.36, 0.39, 0, 0.24)
            caption(root, "U2 125", 0.44, 0.39, 0, 0.24)
          }
          for i in 0..<5 {
            block(
              root,
              0.12,
              0.05,
              0.075,
              -0.65 + i.to_double() * 0.28,
              0.23,
              0.4,
              material(0xc2a77b),
              radius=0.01,
            )
          }
        }
      }
    }
  }
  for i, pin in pins {
    let x = if passive {
      if i == 0 {
        -0.31
      } else {
        0.31
      }
    } else {
      -0.55 + i.to_double() * 1.1 / (pins.length() - 1).max(1).to_double()
    }
    let fill = if s(pin, "role") == "ground" {
      0x333c4f
    } else if s(pin, "role") == "external" || s(pin, "label") == "VMOTOR" {
      0xd8874a
    } else {
      0x7396ef
    }
    let dot = cylinder(
      root,
      if passive {
        0.045
      } else {
        0.07
      },
      0.13,
      x,
      0.32,
      if passive {
        0.0
      } else {
        0.66
      },
      material(fill, metalness=0.6),
    )
    register_pin(pin, dot, picks, endpoints)
  }
  let title = match kind {
    "interface" => "AUTO HALF-DUPLEX"
    "sts" => if name == "pan" { "PAN / ID 7" } else { "TILT / ID 8" }
    _ => kind.replace(old="-", new=" ").to_upper()
  }
  put(data(root), "labelText", title)
  root
}

///|
/// Unassociated imports show footprint origins, never guessed bodies.
fn placements(records : Array[V]) -> V {
  let root = blank("Group")
  let reg = registry()
  let layer = group(root)
  put(data(root), "parts", list([layer]))
  put(data(root), "components", reg)
  let bounds = blank("Box3")
  for row in records {
    run(bounds, "expandByPoint", [vec(n(row, "x"), n(row, "y"), 0)])
  }
  let center = c(bounds, "getCenter", [blank("Vector3")])
  let span = c(bounds, "getSize", [blank("Vector3")])
  let scale = 4.0 / n(span, "x").max(n(span, "y")).max(1)
  for row in records {
    let dot = cylinder(
      layer,
      0.045,
      0.045,
      (n(row, "x") - n(center, "x")) * scale,
      0.03,
      (n(row, "y") - n(center, "y")) * scale,
      accent,
    )
    register(reg, s(row, "ref"), dot)
  }
  root
}
