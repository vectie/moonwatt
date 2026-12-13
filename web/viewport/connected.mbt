///|
fn magnitude(row : V, key : String, i : Int32) -> Double {
  number(at(p(row, key), i))
}

///|
fn digits_display(o : V, w : Double, d : Double, t : Double) -> Unit {
  let digits = []
  let dw = w / 7.8
  let dh = d * 0.73
  for i in 0..<6 {
    let digit = group(o)
    place(digit, (i.to_double() - 2.5) * w / 6, t + 0.008, 0)
    let bits = []
    for
      (x, z, h) in [
        (0.0, -dh / 2, true),
        (dw / 2, -dh / 4, false),
        (dw / 2, dh / 4, false),
        (0, dh / 2, true),
        (-dw / 2, dh / 4, false),
        (-dw / 2, -dh / 4, false),
        (0, 0, true),
      ] {
      let mat = material(0x35151b, roughness=0.35)
      block(
        digit,
        if h {
          dw * 0.8
        } else {
          dw * 0.13
        },
        0.006,
        if h {
          dw * 0.13
        } else {
          dh * 0.36
        },
        x,
        0,
        z,
        mat,
        radius=0.004,
      )
      bits.push(mat)
    }
    digits.push(list(bits))
  }
  put(data(o), "digits", list(digits))
}

///|
/// These are reconstructed bodies. PRX100 schematic nets and S3 header
/// labels refer to source evidence, never to these drawing coordinates.
fn connected_body(parent : V, part : V) -> V {
  let wm = magnitude(part, "size", 0)
  let dm = magnitude(part, "size", 1)
  let hm = magnitude(part, "size", 2)
  let (w, d, t) = (wm * 0.04, dm * 0.04, hm * 0.04)
  let component = p(part, "component")
  let id = s(component, "id")
  let kind = s(part, "body")
  let text = s(part, "label")
  let root = group(parent)
  put(data(root), "component", id)
  match kind {
    "resistor"
    | "capacitor"
    | "inductor"
    | "crystal"
    | "qfn"
    | "semiconductor" =>
      ignore(
        component_body(
          root,
          id,
          if kind == "semiconductor" {
            "qfn"
          } else {
            kind
          },
          wm,
          dm,
          hm,
          text~,
        ),
      )
    "bga" | "qfp" => {
      block(root, w, t, d, 0, t / 2, 0, dark, radius=0.01)
      post(root, 0.018, 0.003, -w * 0.4, t + 0.003, -d * 0.4, silk)
      if kind == "qfp" {
        for i in 0..<20 {
          for sign in [-1.0, 1.0] {
            block(
              root,
              0.014,
              0.012,
              0.035,
              (i.to_double() / 19 - 0.5) * w * 0.9,
              0.015,
              sign * d * 0.53,
              metal,
              radius=0,
            )
            block(
              root,
              0.035,
              0.012,
              0.014,
              sign * w * 0.53,
              0.015,
              (i.to_double() / 19 - 0.5) * d * 0.9,
              metal,
              radius=0,
            )
          }
        }
      }
      caption(
        root,
        text,
        0,
        t + 0.005,
        0,
        if wm > 20 {
          0.27
        } else {
          0.15
        },
        color="#9aa5ab",
      )
      if id == "PRX100.U7" {
        caption(root, "ARTIX-7", 0, t + 0.005, -d * 0.28, 0.25, color="#9aa5ab")
        caption(root, "XILINX", 0, t + 0.005, d * 0.25, 0.15, color="#9aa5ab")
      }
    }
    "usb_a" | "usb_b" | "usb_c" | "hdmi" | "ethernet" => {
      block(root, w, t, d, 0, t / 2, 0, metal, radius=0.014)
      if kind is ("usb_a" | "ethernet") {
        block(
          root,
          0.006,
          t * 0.69,
          d * 0.85,
          w * 0.505,
          t * 0.48,
          0,
          dark,
          radius=0.008,
        )
      } else {
        block(
          root,
          w * 0.83,
          t * 0.69,
          0.008,
          0,
          t * 0.48,
          d * 0.505,
          dark,
          radius=0.008,
        )
      }
      match kind {
        "usb_c" => {
          block(
            root,
            w * 0.64,
            0.025,
            0.06,
            0,
            t * 0.5,
            d * 0.51,
            plastic,
            radius=0.003,
          )
          for i in 0..<12 {
            block(
              root,
              0.008,
              0.008,
              0.055,
              (i.to_double() - 5.5) * w * 0.045,
              t * 0.55,
              d * 0.52,
              gold,
              radius=0,
            )
          }
        }
        "ethernet" =>
          for z in [-d * 0.32, d * 0.32] {
            block(
              root,
              0.025,
              0.04,
              0.06,
              w * 0.51,
              t * 0.75,
              z,
              gold,
              radius=0.003,
            )
          }
        "usb_a" =>
          block(
            root,
            0.02,
            t * 0.22,
            d * 0.7,
            w * 0.515,
            t * 0.47,
            0,
            plastic,
            radius=0.002,
          )
        "hdmi" =>
          block(
            root,
            w * 0.6,
            0.02,
            0.02,
            0,
            t * 0.5,
            d * 0.52,
            gold,
            radius=0.002,
          )
        _ => ()
      }
    }
    "header" | "pmod" | "slot" => {
      block(root, w, t, d, 0, t / 2, 0, dark, radius=0.006)
      if kind == "slot" {
        block(
          root,
          w * 0.37,
          0.008,
          d * 0.92,
          0,
          t + 0.001,
          0,
          dark,
          radius=0.002,
        )
      } else if kind == "header" {
        let count = int(p(component, "pins"), "length")
        for i in 0..<count {
          let along = ((i / 2).to_double() - (count.to_double() / 2 - 1) / 2) *
            0.1016
          let across = ((i % 2).to_double() - 0.5) * 0.1016
          let (x, z) = if id.has_prefix("S3.") {
            (0.0, (i.to_double() - (count - 1).to_double() / 2) * 0.1016)
          } else if w > d {
            (along, across)
          } else {
            (across, along)
          }
          post(root, 0.019, 0.01, x, t + 0.006, z, gold)
          block(root, 0.016, 0.12, 0.016, x, -0.025, z, gold, radius=0)
        }
      } else {
        let (rows, cols) = if w > d { (6, 2) } else { (2, 6) }
        for i in 0..<rows {
          for j in 0..<cols {
            block(
              root,
              0.018,
              0.06,
              0.018,
              (i.to_double() - (rows - 1).to_double() / 2) * 0.1016,
              t * 0.4,
              (j.to_double() - (cols - 1).to_double() / 2) * 0.1016,
              gold,
              radius=0,
            )
          }
        }
      }
    }
    "button" => {
      block(root, w, t * 0.55, d, 0, t * 0.27, 0, metal, radius=0.01)
      post(root, w.min(d) * 0.27, t * 0.55, 0, t * 0.7, 0, plastic)
    }
    "slide" | "power_switch" => {
      block(root, w, t, d, 0, t / 2, 0, metal, radius=0.01)
      block(root, w * 0.7, 0.015, d * 0.8, 0, t + 0.005, 0, dark, radius=0.002)
      put(
        data(root),
        "knob",
        box(
          root,
          w * 0.56,
          0.07,
          d * 0.35,
          0,
          t + 0.035,
          d * 0.2,
          dark,
          radius=0.005,
        ),
      )
    }
    "led" | "rgb" => {
      let glow = material(
        if kind == "rgb" {
          0xeeeeeb
        } else {
          0xb6c59a
        },
        roughness=0.33,
      )
      block(root, w, t, d, 0, t / 2, 0, glow, radius=0.009)
      put(data(root), "glow", glow)
      if kind == "rgb" {
        post(root, w * 0.32, 0.008, 0, t + 0.006, 0, silver)
      }
    }
    "segment" => {
      block(root, w, t, d, 0, t / 2, 0, plastic, radius=0.01)
      digits_display(root, w, d, t)
    }
    "barrel" => {
      block(root, w, t * 0.7, d * 0.9, 0, t * 0.35, 0, dark, radius=0.01)
      for
        (r, h, z, mat) in [
          (w * 0.4, d, 0.0, dark),
          (w * 0.26, 0.007, -d * 0.51, silver),
          (w * 0.2, 0.009, -d * 0.52, dark),
        ] {
        rotate(cylinder(root, r, h, 0, t * 0.6, z, mat), "x", pi / 2)
      }
    }
    "buzzer" => {
      block(root, w, t * 0.7, d, 0, t * 0.35, 0, dark, radius=0.015)
      post(root, w.min(d) * 0.35, t * 0.3, 0, t * 0.85, 0, dark)
      post(root, 0.022, 0.004, 0, t * 1.005, 0, metal)
    }
    "sot223" => {
      block(root, w, t, d * 0.65, 0, t / 2, 0, dark, radius=0.004)
      block(
        root,
        w * 0.85,
        0.016,
        d * 0.45,
        0,
        0.005,
        -d * 0.4,
        metal,
        radius=0.003,
      )
      for i in 0..<3 {
        block(
          root,
          w * 0.18,
          0.012,
          d * 0.35,
          (i - 1).to_double() * w * 0.3,
          0.01,
          d * 0.42,
          metal,
          radius=0,
        )
      }
    }
    "s3module" => {
      block(root, w, 0.04, d, 0, 0.02, 0, pcb_blue, radius=0.01)
      block(
        root,
        w * 0.89,
        t * 0.8,
        d * 0.72,
        0,
        t * 0.4,
        d * 0.12,
        metal,
        radius=0.009,
      )
      caption(root, "S3-N16R8", 0, t * 0.81, d * 0.01, 0.19, color="#42484b")
      caption(root, "WiFi + BT", 0, t * 0.81, d * 0.23, 0.12, color="#42484b")
      for i in 0..<5 {
        block(
          root,
          0.016,
          0.004,
          d * 0.22,
          -w * 0.38 + i.to_double() * w * 0.18,
          0.043,
          -d * 0.37,
          gold,
          radius=0,
        )
        if i < 4 {
          block(
            root,
            w * 0.18,
            0.004,
            0.016,
            -w * 0.29 + i.to_double() * w * 0.18,
            0.043,
            -d * (if i % 2 == 1 { 0.27 } else { 0.47 }),
            gold,
            radius=0,
          )
        }
      }
      for i in 0..<14 {
        for sign in [-1.0, 1.0] {
          block(
            root,
            0.03,
            0.025,
            0.025,
            sign * w * 0.51,
            0.025,
            (i.to_double() - 6.5) * 0.055 + d * 0.12,
            gold,
            radius=0,
          )
        }
      }
    }
    "mount" => ring(root, w * 0.4, w * 0.09, 8, 24, 0, 0, 0, gold)
    "pot" => {
      block(root, w, t * 0.5, d, 0, t * 0.25, 0, plastic, radius=0.005)
      post(root, w * 0.35, t * 0.4, 0, t * 0.65, 0, metal)
      block(root, w * 0.5, 0.004, 0.012, 0, t * 0.86, 0, dark, radius=0)
    }
    "rf" => {
      post(root, w * 0.43, t * 0.5, 0, t * 0.25, 0, gold)
      post(root, w * 0.3, t * 0.5, 0, t * 0.7, 0, metal)
      post(root, w * 0.12, 0.006, 0, t * 0.96, 0, dark)
    }
    _ => ignore(component_body(root, id, "qfn", wm, dm, hm))
  }
  let bottom = yes(part, "bottom")
  place(
    root,
    magnitude(part, "at", 0) * 0.04,
    if bottom {
      -0.025
    } else {
      0.066
    },
    magnitude(part, "at", 1) * 0.04,
  )
  if bottom {
    rotate(root, "x", pi)
  }
  if id.has_prefix("PRX100.") && kind is ("usb_b" | "hdmi") {
    rotate(root, "y", pi)
  }
  root
}

///|
fn set_hex(mat : V, key : String, hex : Int32) -> Unit {
  run(p(mat, key), "setHex", [v(hex)])
}

///|
fn update_device(registry : V, state : V) -> Unit {
  let output = int(state, "device_output")
  let switches = if s(state, "device_mode") == "switches" {
    int(state, "device_value")
  } else {
    output
  }
  for i in 0..<8 {
    let led = p(registry, "PRX100.LED\{i}")
    let knob = p(registry, "PRX100.SW\{i}")
    if present(led) && yes(data(led), "glow") {
      set_hex(
        p(data(led), "glow"),
        "emissive",
        if (output & (1 << i)) != 0 {
          0x32c840
        } else {
          0
        },
      )
    }
    if present(knob) && yes(data(knob), "knob") {
      put(
        position(p(data(knob), "knob")),
        "z",
        if (switches & (1 << i)) != 0 {
          -0.06
        } else {
          0.06
        },
      )
    }
  }
  let display = p(registry, "PRX100.SEG1")
  if present(display) && yes(data(display), "digits") {
    let patterns = [0x3f, 0x06, 0x5b, 0x4f, 0x66, 0x6d, 0x7d, 0x07, 0x7f, 0x6f]
    let mut value = output.max(0)
    for i in 0..<6 {
      let digit = at(p(data(display), "digits"), 5 - i)
      for bit in 0..<7 {
        let on = !same(p(state, "device_ready"), v(false)) &&
          (patterns[value % 10] & (1 << bit)) != 0
        set_hex(at(digit, bit), "color", if on { 0x992331 } else { 0x35151b })
        set_hex(at(digit, bit), "emissive", if on { 0xb91924 } else { 0 })
      }
      value = value / 10
    }
  }
  let rgb = p(registry, "S3.RGB")
  if present(rgb) && yes(data(rgb), "glow") {
    let mat = p(data(rgb), "glow")
    for (key, high, low) in [("color", 1.0, 0.12), ("emissive", 0.7, 0.0)] {
      fn channel(mask : Int32) -> V {
        v(if (output & mask) != 0 { high } else { low })
      }
      run(p(mat, key), "setRGB", [channel(1), channel(2), channel(4)])
    }
  }
}

///|
fn pin_key(endpoint : String) -> (String, String) {
  match endpoint.split(":").to_array() {
    [id, num] => (id.to_owned(), num.to_owned())
    _ => ("", "")
  }
}

///|
fn connected_board(id : String) -> V {
  let model = if id == "s3" {
    p(catalog.val, "s3")
  } else {
    p(catalog.val, "prx")
  }
  let root = blank("Group")
  let registry = registry()
  put(data(root), "components", registry)
  let layers = parts(root)
  let pcb = group(root)
  let w = n(model, "width") * 0.04
  let d = n(model, "height") * 0.04
  let holes = if id == "s3" {
    []
  } else {
    [
      (-w / 2 + 0.2, -d / 2 + 0.2, 0.075),
      (w / 2 - 0.2, -d / 2 + 0.2, 0.075),
      (-w / 2 + 0.2, d / 2 - 0.2, 0.075),
      (w / 2 - 0.2, d / 2 - 0.2, 0.075),
      (-w * 0.33, d * 0.48, 0.075),
      (w * 0.08, d * 0.25, 0.075),
    ]
  }
  plate(
    pcb,
    w,
    d,
    0.064,
    holes,
    if id == "s3" {
      material(0x111a20, roughness=0.5)
    } else {
      pcb_blue
    },
    0,
    r=0.11,
  )
  for (x, z, _) in holes {
    ring(pcb, 0.1, 0.024, 8, 24, x, 0.071, z, gold)
  }
  let pads : Map[String, (V, V)] = Map([])
  let nets : Map[String, Array[V]] = Map([])
  for part in items(p(model, "parts")) {
    let component = p(part, "component")
    let key = s(component, "id")
    let item = connected_body(layers[int(component, "group")], part)
    put(registry, key, item)
    for pin in items(p(component, "pins")) {
      let net = s(pin, "net")
      let endpoint = key + ":" + s(pin, "number")
      pads[endpoint] = (item, pin)
      if net != "" {
        if !nets.contains(net) {
          nets[net] = []
        }
        nets[net].push(v(endpoint))
      }
      if id == "s3" && key is ("S3.J1" | "S3.J3") {
        let side = if magnitude(part, "at", 0) < 0 { -1.0 } else { 1.0 }
        let mut text = net
        for
          (from, to) in [
            ("S3.", ""),
            ("VCC_3V3", "3V3"),
            ("VCC_5V", "5V"),
            ("GPIO43", "TX"),
            ("GPIO44", "RX"),
            ("GPIO", ""),
            ("EN", "RST"),
          ] {
          text = text.replace(old=from, new=to)
        }
        caption(
          pcb,
          text,
          (magnitude(part, "at", 0) - side * 2.5) * 0.04,
          0.069,
          (magnitude(part, "at", 1) + n(pin, "y")) * 0.04,
          0.035,
          color="#dce8e5",
        )
      }
    }
  }
  if id == "s3" {
    caption(pcb, "ESP32-S3", 0, 0.069, 0.95, 0.12, color="#dce8e5")
    run(p(root, "scale"), "setScalar", [v(2)])
  } else {
    caption(
      pcb,
      "PRX100-DDR",
      -w * 0.22,
      0.069,
      d * 0.05,
      0.22,
      color="#dce8e5",
    )
  }
  put(data(root), "padPosition", (endpoint : String) => {
    match pads.get(endpoint) {
      Some((item, pin)) =>
        c(item, "localToWorld", [
          vec(n(pin, "x") * 0.04, 0.003, n(pin, "y") * 0.04),
        ])
      None => g("undefined")
    }
  })
  put(data(root), "netPads", (net : String) => list(nets.get(net).unwrap_or([])))
  put(data(root), "updateLinks", (state : V) => update_device(registry, state))
  put(data(root), "labelText", s(model, "title"))
  root
}
