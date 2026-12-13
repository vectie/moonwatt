///|
fn kit_finish(mat : V, id : String) -> V {
  let color = p(mat, "color")
  let r = n(color, "r")
  let green = n(color, "g")
  let b = n(color, "b")
  let hi = r.max(green).max(b)
  let lo = r.min(green).min(b)
  if green > r * 1.3 && green > b * 1.2 {
    return pcb_blue
  }
  if hi < 0.09 {
    return dark
  }
  if lo > 0.9 {
    return silk
  }
  if hi - lo < 0.08 {
    return if hi > 0.18 { metal } else { dark }
  }
  if id.has_prefix("C") {
    return ceramic
  }
  if r > green * 1.2 && b < r * 0.7 {
    return if id.has_prefix("J") { metal } else { gold }
  }
  if hi > 0.4 {
    plastic
  } else {
    dark
  }
}

///|
fn placed(part : V, board : V) -> Bool {
  (magnitude(part, "at", 1) - magnitude(board, "center", 0)).abs() <=
  n(board, "width") / 2 + 1 &&
  (magnitude(part, "at", 2) - magnitude(board, "center", 1)).abs() <=
  n(board, "height") / 2 + 1
}

///|
/// Unplaced footprints can extend beyond the board. Retain source metadata
/// and compact both vertex and index buffers for the viewport's camera fit.
fn crop_copper(item : V, board : V) -> Unit {
  run(item, "updateWorldMatrix", [v(true), v(true)])
  let x = magnitude(board, "center", 0)
  let z = magnitude(board, "center", 1)
  let h = n(board, "height") / 2 + 2
  let w = n(board, "width") / 2 + 2
  visit(item, o => {
    if !yes(o, "isMesh") {
      return
    }
    let source = p(o, "geometry")
    let attrs = p(source, "attributes")
    let pos = p(attrs, "position")
    let count = int(pos, "count")
    let vertex = blank("Vector3")
    let inside = FixedArray::makei(count, i => {
      run(c(vertex, "fromBufferAttribute", [pos, v(i)]), "applyMatrix4", [
        p(o, "matrixWorld"),
      ])
      (n(vertex, "x") * 1000 - x).abs() <= w &&
      (n(vertex, "z") * 1000 - z).abs() <= h
    })
    if inside.iter().all(b => b) {
      return
    }
    let indices = p(source, "index")
    let size = int(indices, "count")
    let remap = FixedArray::make(count, -1)
    let kept = construct("Uint32Array", [v(size)])
    let mut used = 0
    let mut next = 0
    fn original(i : Int32) -> Int32 {
      c(indices, "getX", [v(i)]).cast()
    }
    for i = 0; i < size; i = i + 3 {
      if inside[original(i)] ||
        inside[original(i + 1)] ||
        inside[original(i + 2)] {
        for j in i..<(i + 3) {
          let old = original(j)
          if remap[old] == -1 {
            remap[old] = next
            next += 1
          }
          kept.set_with_index(used, remap[old])
          used += 1
        }
      }
    }
    let geometry = blank("BufferGeometry")
    for key in items(c(g("Object"), "keys", [attrs])) {
      let attr = p(attrs, key.to_string())
      let stride = int(attr, "itemSize")
      let values = construct("Float32Array", [v(next * stride)])
      let array = p(attr, "array")
      for i in 0..<count {
        if remap[i] == -1 {
          continue
        }
        for j in 0..<stride {
          values.set_with_index(
            remap[i] * stride + j,
            at(array, i * stride + j),
          )
        }
      }
      run(geometry, "setAttribute", [
        key,
        make("BufferAttribute", [values, v(stride)]),
      ])
    }
    run(geometry, "setIndex", [
      make("BufferAttribute", [c(kept, "slice", [v(0), v(used)]), v(1)]),
    ])
    put(o, "geometry", geometry)
  })
}

///|
fn fallback_part(parent : V, part : V, id : String) -> V {
  let root = group(parent)
  let key = s(part, "ref")
  put(data(root), "component", id)
  rotate(root, "y", rotation(part))
  let bottom = s(part, "layer") == "B.Cu"
  put(position(root), "y", if bottom { -0.004 } else { 0.065 })
  if bottom {
    rotate(root, "x", pi)
  }
  let pads = items(p(part, "pads")).filter(pad => yes(pad, "number"))
  let w = span(pads, 1, origin=true).max(0.6)
  let d = span(pads, 2, origin=true).max(0.4)
  let footprint = s(part, "footprint")
  let value = s(part, "value")
  if ["BTB", "FPC", "J", "H", "USBC"]
    .iter()
    .any(prefix => key.has_prefix(prefix)) {
    let metallic = ["USB", "HDMI", "SATA", "NGFF", "HY911", "DC-"]
      .iter()
      .any(label => (footprint + " " + value).contains(label))
    let height = if value.contains("HY911") {
      12.0
    } else if footprint.contains("USB") || footprint.contains("HDMI") {
      5.0
    } else if key.contains("BTB") {
      2.5
    } else {
      2.0
    }
    block(
      root,
      (w + 1) * 0.04,
      height * 0.04,
      (d + 1) * 0.04,
      0,
      height * 0.02,
      0,
      if metallic {
        metal
      } else {
        plastic
      },
      radius=0.008,
    )
    block(
      root,
      w * 0.85 * 0.04,
      0.018,
      d * 0.62 * 0.04,
      0,
      height * 0.04 + 0.005,
      0,
      dark,
      radius=0.003,
    )
  } else if key.has_prefix("SW") {
    block(root, 0.12, 0.045, 0.10, 0, 0.023, 0, metal, radius=0.005)
    post(root, 0.026, 0.025, 0, 0.057, 0, dark)
  } else if !key.has_prefix("MR") {
    let kind = if key.has_prefix("R") {
      "resistor"
    } else if key.has_prefix("C") {
      "capacitor"
    } else if key.has_prefix("L") {
      "inductor"
    } else {
      "qfn"
    }
    let (width, depth, height) = if kind == "qfn" {
      ((w * 0.9).max(1.2), (d * 0.9).max(1.2), 1.4)
    } else {
      (w, d, 0.6)
    }
    ignore(
      component_body(
        root,
        id,
        kind,
        width,
        depth,
        height,
        text=if key == "U1" && value.contains("IMX415") { "IMX415" } else { "" },
      ),
    )
  }
  root
}

///|
async fn install_kit_board(root : V, board : V, reg : V, layer : V) -> Unit {
  let name = s(board, "id")
  let prefix = "ECB." + name + "."
  let copy = board_copy("ecb-" + name)
  if yes(data(root), "disposed") {
    return
  }
  let parent = if int(p(copy, "children"), "length") == 1 {
    at(p(copy, "children"), 0)
  } else {
    copy
  }
  let pcb = group(layer)
  register(reg, prefix + "BOARD", pcb)
  let refs : Map[String, V] = Map([])
  for part in items(p(board, "parts")) {
    refs[s(part, "ref")] = part
  }
  let cx = magnitude(board, "center", 0)
  let cz = magnitude(board, "center", 1)
  let matrix = transform(cx, 0, cz)
  for child in items(p(parent, "children")) {
    let key = s(child, "name")
    let id = prefix + key
    if refs.get(key) is Some(part) {
      if !placed(part, board) {
        continue
      }
    } else {
      crop_copper(child, board)
    }
    visit(child, o => {
      if yes(o, "isMesh") {
        change_material(o, mat => kit_finish(mat, key))
        put(o, "receiveShadow", true)
      }
    })
    run(child, "applyMatrix4", [matrix])
    if refs.contains(key) {
      if !yes(reg, id) {
        register(reg, id, group(layer))
      }
      add(p(reg, id), child)
    } else {
      add(pcb, child)
    }
  }
  for key, part in refs {
    let id = prefix + key
    if yes(reg, id) || !placed(part, board) {
      continue
    }
    let child = fallback_part(layer, part, id)
    put(position(child), "x", (cx - magnitude(part, "at", 1)) * 0.04)
    put(position(child), "z", (cz - magnitude(part, "at", 2)) * 0.04)
    put(reg, id, child)
  }
}

///|
fn strings(state : V, key : String) -> Array[String] {
  items(p(state, key)).map(value => value.to_string())
}

///|
fn signature(fields : Array[V]) -> String {
  c(g("JSON"), "stringify", [list(fields)]).to_string()
}

///|
fn free_mesh(o : V) -> Unit {
  if yes(o, "geometry") {
    run(p(o, "geometry"), "dispose", [])
  }
  if yes(o, "material") {
    run(p(o, "material"), "dispose", [])
  }
}

///|
fn kit_board() -> V {
  let kit = p(catalog.val, "kit")
  let root = blank("Group")
  let reg = registry()
  put(data(root), "components", reg)
  put(data(root), "kit", true)
  let boards = items(p(kit, "boards"))
  let layers = parts(root, count=boards.length())
  let by_id : Map[String, (V, V, V)] = Map([])
  let by_board : Map[String, V] = Map([])
  for i, board in boards {
    let layer = layers[i]
    let key = s(board, "id")
    by_board[key] = layer
    match key {
      "core" => place(layer, -4.15, 0.35, -3.6)
      "lcd" => place(layer, -4.9, 0, 2.2)
      "camera" => place(layer, 4.1, 0.1, -0.8)
      _ => ()
    }
    for part in items(p(board, "parts")) {
      by_id["ECB." + key + "." + s(part, "ref")] = (part, board, layer)
    }
    caption(
      layer,
      s(board, "title"),
      0,
      0.02,
      n(board, "height") * 0.02 + 0.35,
      0.48,
      color="#697b91",
    )
  }
  fn point(endpoint : String) -> V {
    let (id, num) = pin_key(endpoint)
    guard by_id.get(id) is Some((part, board, layer)) &&
      placed(part, board) &&
      pin_at(part, num) is Some(pad) else {
      return g("undefined")
    }
    let (x, z) = pad_xy(part, pad)
    run(layer, "updateWorldMatrix", [v(true), v(false)])
    c(layer, "localToWorld", [
      vec(
        (magnitude(board, "center", 0) - x) * 0.04,
        if s(part, "layer") == "B.Cu" {
          -0.005
        } else {
          0.067
        },
        (magnitude(board, "center", 1) - z) * 0.04,
      ),
    ])
  }
  put(data(root), "padPosition", point)
  put(data(root), "netPads", (net : String) => {
    let result = []
    for id, entry in by_id {
      let prefix = "ECB." + s(entry.1, "id") + "."
      for pad in items(p(entry.0, "pads")) {
        if yes(pad, "net") &&
          net == prefix + s(pad, "net") &&
          yes(pad, "number") {
          result.push(v(id + ":" + s(pad, "number")))
        }
      }
    }
    list(result)
  })
  let cables = group(root)
  let mut previous = ""
  fn clear() -> Unit {
    visit(cables, free_mesh)
    run(cables, "clear", [])
  }
  put(data(root), "updateLayout", (state : V) => {
    let disabled = disabled_components(state)
    let active = strings(state, "kit_links")
    let stacked = [1, 2, 3, 4]
      .iter()
      .all(i => {
        active.contains("btb\{i}") &&
        !disabled.contains("ECB.core.BTB_\{i}") &&
        !disabled.contains("ECB.base.BTB_\{i}")
      })
    let changed = !same(p(data(root), "stacked"), v(stacked))
    put(data(root), "stacked", stacked)
    let core = by_board["core"]
    // All four source connector centers share this XY offset.
    let base = if stacked {
      vec(-8.76916 * 0.04, 0.28, -11.26562 * 0.04)
    } else {
      vec(-4.15, 0.35, -3.6)
    }
    put(data(core), "base", base)
    run(position(core), "copy", [base])
    if yes(state, "explode") {
      put(position(core), "y", n(base, "y") + 1.6)
    }
    if changed {
      clear()
      previous = ""
    }
    changed
  })
  put(data(root), "updateLinks", (state : V) => {
    run(root, "updateWorldMatrix", [v(true), v(true)])
    let next = signature([
      p(state, "kit_links"),
      p(state, "hardware_edits"),
      p(state, "hardware_nets"),
      p(state, "explode"),
    ])
    if next == previous {
      return
    }
    previous = next
    clear()
    let active = strings(state, "kit_links")
    let nets = strings(state, "hardware_nets")
    let disabled = disabled_components(state)
    fn net_for(id : String, num : String) -> String {
      guard by_id.get(id) is Some((part, board, _)) &&
        pin_at(part, num) is Some(pad) &&
        yes(pad, "net") else {
        return ""
      }
      "ECB." + s(board, "id") + "." + s(pad, "net")
    }
    for link in items(p(kit, "links")) {
      let key = s(link, "id")
      let a = s(link, "a")
      let b = s(link, "b")
      let pins = int(link, "pins")
      if !active.contains(key) || disabled.contains(a) || disabled.contains(b) {
        continue
      }
      if pins == 100 && yes(data(root), "stacked") && !yes(state, "explode") {
        continue
      }
      let start = point(a + ":1")
      let end = point(b + ":1")
      if !present(start) || !present(end) {
        continue
      }
      fn path(x : V, y : V, rise : Double) -> Array[V] {
        let mid = c(c(x, "clone", []), "lerp", [y, v(0.5)])
        put(mid, "y", n(mid, "y") + rise)
        [x, mid, y]
      }
      ignore(
        tube(
          cables,
          path(start, end, 0.6),
          24,
          if pins == 100 {
            0.055
          } else {
            0.075
          },
          6,
          material(if pins == 100 { 0x617488 } else { 0xb69a62 }, roughness=0.6),
        ),
      )
      let mut drawn = 0
      for i in 1..<=pins {
        if drawn >= 24 {
          break
        }
        let num = i.to_string()
        let na = net_for(a, num)
        let nb = net_for(b, num)
        if na == "" || nb == "" || (!nets.contains(na) && !nets.contains(nb)) {
          continue
        }
        let x = point(a + ":" + num)
        let y = point(b + ":" + num)
        if present(x) && present(y) {
          ignore(
            tube(
              cables,
              path(x, y, 0.67 + drawn.to_double() * 0.003),
              20,
              0.012,
              5,
              make("MeshBasicMaterial", [obj({ "color": v(0xe2b24e) })]),
            ),
          )
          drawn += 1
        }
      }
    }
  })
  ignore(
    @js.Promise::from_async(() => {
      try {
        @async.with_task_group(group => {
          for i, board in boards {
            group.spawn_bg(() => install_kit_board(root, board, reg, layers[i]))
          }
        })
        if !yes(data(root), "disposed") {
          cad_status(root, true, "ECB kit loaded")
        }
      } catch {
        err => {
          run(g("console"), "error", [v("ECB CAD"), v(err.to_string())])
          cad_status(root, false, "")
        }
      }
    }),
  )
  root
}
