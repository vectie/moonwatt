///|
let model_cache : Map[String, @js.Promise[V]] = Map([])

///|
async fn board_copy(name : String) -> V {
  if !model_cache.contains(name) {
    model_cache[name] = @js.Promise::from_async(() => load_board(name))
  }
  errdefer model_cache.remove(name)
  c(model_cache[name].wait(), "clone", [v(true)])
}

///|
fn change_material(node : V, convert : (V) -> V) -> Unit {
  let mat = p(node, "material")
  put(
    node,
    "material",
    if c(g("Array"), "isArray", [mat]).cast() {
      list(items(mat).map(convert))
    } else {
      convert(mat)
    },
  )
}

///|
fn cad_finish(mat : V) -> V {
  match number(v(s(mat, "name").trim_start(chars="mat_").to_owned())).to_int() {
    43 | 44 => pcb_blue
    45 => edge
    39 | 40 | 0 => gold
    41 | 42 => silk
    4 | 29 => plastic
    16 | 17 => green_led
    1 | 2 | 7 | 10 | 13 | 14 | 18 | 20 | 24 | 25 | 28 | 30 | 34 | 36 | 38 =>
      metal
    3 | 8 | 11 | 15 | 19 | 27 | 31 | 33 => ceramic
    _ => dark
  }
}

///|
fn transform(x : Double, y : Double, z : Double) -> V {
  let base = c(blank("Matrix4"), "makeTranslation", [
    v(x * 0.04),
    v(y),
    v(z * 0.04),
  ])
  run(base, "multiply", [c(blank("Matrix4"), "makeRotationY", [v(pi)])])
  c(base, "multiply", [c(blank("Matrix4"), "makeScale", [v(40), v(40), v(40)])])
}

///|
fn cad_status(root : V, success : Bool, text : String) -> Unit {
  put(data(root), if success { "cadLoaded" } else { "cadError" }, true)
  run(g("document"), "dispatchEvent", [
    construct("CustomEvent", [v("elf-cad-status"), obj({ "detail": v(text) })]),
  ])
}

///|
fn rotation(part : V) -> Double {
  magnitude(part, "at", 3) * pi / 180
}

///|
fn pad_xy(part : V, pad : V) -> (Double, Double) {
  let angle = rotation(part)
  let x = magnitude(pad, "at", 1)
  let y = magnitude(pad, "at", 2)
  (
    magnitude(part, "at", 1) + x * @math.cos(angle) + y * @math.sin(angle),
    magnitude(part, "at", 2) - x * @math.sin(angle) + y * @math.cos(angle),
  )
}

///|
fn pin_at(part : V, num : String) -> V? {
  for row in items(p(part, "pads")) {
    if s(row, "number") == num {
      return Some(row)
    }
  }
  None
}

///|
fn span(pads : Array[V], axis : Int32, origin~ : Bool = false) -> Double {
  if pads.is_empty() {
    return 0
  }
  let mut lo = if origin { 0.0 } else { magnitude(pads[0], "at", axis) }
  let mut hi = lo
  for pad in pads {
    let value = magnitude(pad, "at", axis)
    lo = lo.min(value)
    hi = hi.max(value)
  }
  hi - lo
}

///|
fn layer_index(id : String) -> Int32 {
  match id {
    "P13" | "P8" | "P22" => 1
    "P26" => 3
    "P28" => 4
    "P1" | "P2" | "P3" | "P4" | "P14" | "P15" | "P16" => 5
    "K1" | "K2" | "K3" | "P5" | "P7" | "P10" | "P17" | "P18" => 6
    _ => 2
  }
}

///|
/// Rotate the Altium ELF 2 V1.2 carrier into its catalog view. One scene
/// unit is 25 mm. Footprint origins may lie far from their actual pads.
fn carrier_xy(x : Double, y : Double) -> (Double, Double) {
  ((148.501105 - x) * 0.04, (105.0036 - y) * 0.04)
}

///|
fn carrier_pad(part : V, pad : V) -> (Double, Double) {
  let (x, z) = pad_xy(part, pad)
  carrier_xy(x, z)
}

///|
fn carrier_part(reg : V, layers : Array[V], part : V) -> Unit {
  let id = s(part, "ref")
  let pads = items(p(part, "pads"))
  let hole = s(part, "footprint").contains("HOLE") && !pads.is_empty()
  let (x, z) = if hole {
    carrier_pad(part, pads[0])
  } else {
    carrier_xy(magnitude(part, "at", 1), magnitude(part, "at", 2))
  }
  let item = group(layers[layer_index(id)])
  place(item, x, 0.155, z)
  rotate(item, "y", rotation(part))
  if s(part, "layer") == "B.Cu" {
    put(position(item), "y", 0.115)
    rotate(item, "x", pi)
  }
  register(reg, id, item)
  if hole {
    let outer = magnitude(pads[0], "size", 1)
    let inner = magnitude(pads[0], "drill", 1)
    let a = (if outer == 0 { 3.2 } else { outer }) * 0.02
    let b = (if inner == 0 { 2.0 } else { inner }) * 0.02
    ring(item, (a + b) / 2, 0.002.max((a - b) / 2), 6, 24, 0, 0, 0, gold)
  } else if id is ("P1" | "P2" | "P3" | "P4") {
    block(item, 0.88, 0.052, 0.12, 0, 0.026, 0, plastic, radius=0.003)
    block(item, 0.82, 0.023, 0.045, 0, 0.058, 0, dark, radius=0.002)
    for i in 0..<50 {
      for z in [-0.04, 0.04] {
        block(
          item,
          0.006,
          0.006,
          0.022,
          -0.392 + i.to_double() * 0.016,
          0.059,
          z,
          gold,
          radius=0,
        )
      }
    }
  } else if id is ("K1" | "K2" | "K3") {
    block(item, 0.18, 0.06, 0.16, 0, 0.03, 0, metal, radius=0.006)
    post(item, 0.045, 0.035, 0, 0.077, 0, plastic)
  } else if id is ("P17" | "P18") {
    let (w, d) = if id == "P17" { (0.59, 0.5) } else { (0.35, 0.32) }
    block(item, w, 0.17, d, 0, 0.085, 0, metal, radius=0.014)
    block(item, w * 0.79, 0.10, 0.012, 0, 0.08, d * 0.51, dark, radius=0.009)
    block(item, w * 0.62, 0.024, 0.022, 0, 0.08, d * 0.54, dark, radius=0.003)
  } else if id.has_prefix("P") {
    let w = (span(pads, 1) + 2).max(3) * 0.04
    let d = (span(pads, 2) + 2).max(3) * 0.04
    block(item, w, 0.10, d, 0, 0.05, 0, plastic, radius=0.004)
    block(item, w * 0.78, 0.04, d * 0.55, 0, 0.10, 0, dark, radius=0.002)
  } else if !id.has_prefix("M") {
    let tiny = s(part, "footprint").contains("0201")
    let ic = id.has_prefix("U") || id.has_prefix("Q")
    let kind = if ic {
      "qfn"
    } else if id.has_prefix("C") {
      "capacitor"
    } else {
      "resistor"
    }
    let (w, d, t) = if ic {
      (span(pads, 1).max(1.2), span(pads, 2).max(1.2), 1.0)
    } else if tiny {
      (0.6, 0.3, 0.3)
    } else {
      (1.0, 0.5, 0.5)
    }
    ignore(component_body(item, id, kind, w, d, t))
  }
}

///|
fn line_geometry(points : Array[V]) -> V {
  c(blank("BufferGeometry"), "setFromPoints", [list(points)])
}

///|
/// The module's own CAD and internal netlist are unavailable. Keep its
/// reconstructed geometry and logical boundaries separate from carrier CAD.
fn core_module(parent : V, reg : V, refs : Map[String, V]) -> Unit {
  place(parent, 0.08, 0, -0.08)
  let board = group(parent)
  register(reg, "CORE.BOARD", board)
  let holes = [
    (-0.89, -1.25, 0.044),
    (0.89, -1.25, 0.044),
    (-0.89, 1.25, 0.044),
    (0.89, 1.25, 0.044),
  ]
  plate(board, 2, 2.72, 0.064, holes, pcb_blue, 0.22)
  for (x, z, _) in holes {
    ring(board, 0.06, 0.014, 6, 24, x, 0.286, z, gold)
  }
  for part in items(p(catalog.val, "core")) {
    let id = "CORE." + at(part, 0).to_string()
    fn value(i : Int32) -> Double {
      number(at(part, i))
    }
    let w = value(4)
    let d = value(5)
    let item = component_body(
      parent,
      id,
      at(part, 1).to_string(),
      w,
      d,
      value(6),
      text=s(part, "8"),
    )
    place(item, value(2) * 0.04, 0.285, value(3) * 0.04)
    rotate(item, "y", value(7) * pi / 180)
    put(reg, id, item)
    if w > 5 {
      let a = w * 0.021
      let b = d * 0.021
      let geometry = line_geometry([
        vec(-a, 0, -b),
        vec(a, 0, -b),
        vec(a, 0, b),
        vec(-a, 0, b),
      ])
      let line = make("LineLoop", [
        geometry,
        make("LineBasicMaterial", [obj({ "color": v(0xdce8e5) })]),
      ])
      place(line, value(2) * 0.04, 0.2855, value(3) * 0.04)
      rotate(line, "y", value(7) * pi / 180)
      add(board, line)
    }
  }
  for
    (text, x, z, scale) in [
      ("FORLINX", -0.84, 0.05, 0.16),
      ("FET3588-C", -0.84, 0.5, 0.11),
      ("RoHS", -0.8, -0.76, 0.1),
    ] {
    run(label(board, text, x, 0.287, z, scale, color="#dce8e5"), "rotateZ", [
      v(pi / 2),
    ])
  }
  for i in 1..<=4 {
    let source = refs["P\{i}"]
    let item = group(parent)
    register(reg, "CORE.J\{i}", item)
    let (x, z) = carrier_xy(
      magnitude(source, "at", 1),
      magnitude(source, "at", 2),
    )
    place(item, x - 0.08, 0.193, z + 0.08)
    rotate(item, "y", rotation(source))
    block(item, 0.82, 0.054, 0.12, 0, 0, 0, dark, radius=0.003)
    for j in 0..<50 {
      for side in [-0.04, 0.04] {
        block(
          item,
          0.006,
          0.018,
          0.022,
          -0.392 + j.to_double() * 0.016,
          -0.01,
          side,
          gold,
          radius=0,
        )
      }
    }
  }
}

///|
fn antenna(parent : V, reg : V) -> Unit {
  plate(
    parent,
    4.5,
    0.64,
    0.064,
    [(-2.1, 0.0, 0.07), (0.2, 0, 0.07), (2.1, 0, 0.07)],
    pcb_blue,
    0.12,
  )
  put(position(parent), "z", -3.2)
  for i in 0..<6 {
    let x = -1.95 + i.to_double() * 0.76
    let item = group(parent)
    place(item, x, 0.28, 0)
    register(reg, "ANT.SMA\{i+1}", item)
    post(item, 0.09, 0.19, 0, 0.02, 0.02, gold)
    rotate(cylinder(item, 0.075, 0.38, 0, 0.04, -0.18, gold), "x", pi / 2)
    let nut = mesh(
      make("CylinderGeometry", [v(0.115), v(0.115), v(0.075), v(6)]),
      gold,
    )
    rotate(nut, "x", pi / 2)
    place(nut, 0, 0.04, -0.13)
    add(item, nut)
    for j in 0..<7 {
      ring(
        item,
        0.078,
        0.009,
        5,
        20,
        0,
        0.04,
        -0.21 - j.to_double() * 0.025,
        gold,
        angle=0,
      )
    }
    if i == 2 || i == 3 {
      let rod = group(item)
      place(rod, 0, 0.04, -0.42)
      rotate(rod, "y", if i == 2 { -0.13 } else { 0.06 })
      rotate(cylinder(rod, 0.12, 0.39, 0, 0, -0.14, dark), "x", pi / 2)
      rotate(
        cylinder(rod, 0.075, 1.55, 0, 0, -1.1, dark, bottom=0.1),
        "x",
        pi / 2,
      )
      for j in 0..<12 {
        ring(
          rod,
          0.122,
          0.006,
          4,
          20,
          0,
          0,
          -0.08 - j.to_double() * 0.019,
          dark,
          angle=0,
        )
      }
    }
    let ex = if i < 3 { -0.9 } else { 0.9 }
    let ez = 2.25 + (i % 3).to_double() * 0.22
    let path = [
      vec(x, 0.2, 0.17),
      vec(x + (if i % 2 == 1 { 0.22 } else { -0.14 }), 0.08, 0.54),
      vec(ex + (if i % 2 == 1 { 0.5 } else { -0.4 }), 0.09, 1.7),
      vec(ex, 0.27, ez),
    ]
    place(tube(item, path, 36, 0.009, 6, dark), -x, -0.28, 0)
    post(item, 0.025, 0.025, ex - x, -0.01, ez, gold)
  }
  caption(
    parent,
    "FORLINX · FIT-ANT-1.0",
    0.4,
    0.19,
    0.21,
    0.15,
    color="#dce8e5",
  )
}

///|
fn disabled_components(state : V) -> Set[String] {
  let disabled = Set([])
  for edit in items(p(state, "hardware_edits")) {
    if !yes(edit, "enabled") {
      disabled.insert(s(edit, "id"))
    }
  }
  disabled
}

///|
fn inferred_links(root : V, parent : V, reg : V) -> Unit {
  let layer = group(parent)
  let mat = make("LineBasicMaterial", [
    obj({ "color": v(0xda9b32), "depthTest": v(false) }),
  ])
  let cpu = p(reg, "CORE.RK3588")
  let links : Map[String, V] = Map([])
  for id in ["CORE.RAM1", "CORE.RAM2", "CORE.EMMC", "CORE.PMIC"] {
    let target = p(reg, id)
    if !present(cpu) || !present(target) {
      continue
    }
    let a = c(position(cpu), "clone", [])
    let b = c(position(target), "clone", [])
    put(a, "y", 0.49)
    put(b, "y", 0.49)
    let length : Double = c(a, "distanceTo", [b]).cast()
    let dashes = []
    for start = 0.0; start < length; start = start + 0.095 {
      for t in [start / length, ((start + 0.055) / length).min(1)] {
        dashes.push(c(c(a, "clone", []), "lerp", [b, v(t)]))
      }
    }
    let line = make("LineSegments", [line_geometry(dashes), mat])
    put(line, "renderOrder", 8)
    add(layer, line)
    links[id] = line
  }
  put(data(root), "updateLinks", (state : V) => {
    put(layer, "visible", yes(state, "elf_hypothesis"))
    let removed = disabled_components(state)
    for id, line in links {
      put(
        line,
        "visible",
        !removed.contains("CORE.RK3588") && !removed.contains(id),
      )
    }
  })
}
