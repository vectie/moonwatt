///|
fn Viewport::bench(self : Viewport) -> Unit {
  let nodes = items(p(self.state, "nodes"))
  let colors = [0x5274db, 0xd2864b, 0x7f68c0, 0x319a83, 0xc6586a]
  for i, node in nodes {
    let kind = s(node, "kind")
    let board = kind
      is ("uno"
      | "nano"
      | "mega"
      | "esp32"
      | "nodemcu"
      | "pico"
      | "stm32"
      | "pi4"
      | "elf"
      | "t1-feather")
    let pins = items(at(p(self.state, "pins"), i))
    let model = if board {
      board_model(kind, pins, self.picks, self.endpoints)
    } else {
      module_model(node, pins, self.picks, self.endpoints)
    }
    let x = if nodes.length() <= 2 {
      if i == 0 {
        -1.4
      } else {
        1.65
      }
    } else if i == 0 {
      if kind == "elf" {
        -3.5
      } else {
        -3.0
      }
    } else if i == 1 {
      0.1
    } else {
      2.9 + ((i - 2) / 3).to_double() * 2.4
    }
    let z = if i < 2 { 0.1 } else { [-1.85, 0.25, 2.25][(i - 2) % 3] }
    place(model, x, 0, z)
    put(data(model), "nodeKind", kind)
    add(self.content, model)
    self.models.push(model)
    if yes(data(model), "elfCad") {
      self.picks.append(items(p(data(model), "parts")))
      self.picks.push(p(p(data(model), "components"), "PCB"))
    }
    if yes(data(model), "component") {
      self.picks.push(model)
    }
    self.labels.push(
      label(
        self.content,
        s(data(model), "labelText"),
        x,
        0.035,
        z + (if board { 2.3 } else { 1.0 }),
        if board {
          0.9
        } else {
          0.65
        },
        color="#63748a",
      ),
    )
  }
  run(self.content, "updateMatrixWorld", [v(true)])
  for i, wire in items(p(self.state, "wires")) {
    guard self.endpoints.get(s(wire, "a")) is Some(left) &&
      self.endpoints.get(s(wire, "b")) is Some(right) else {
      continue
    }
    let a = c(left, "getWorldPosition", [blank("Vector3")])
    let b = c(right, "getWorldPosition", [blank("Vector3")])
    let middle = c(c(a, "clone", []), "lerp", [b, v(0.5)])
    put(middle, "y", n(middle, "y") + 0.5 + (i % 4).to_double() * 0.16)
    fn lifted(point : V) -> V {
      c(c(point, "clone", []), "add", [vec(0, 0.25, 0)])
    }
    ignore(
      tube(
        self.content,
        [a, lifted(a), middle, lifted(b), b],
        35,
        0.027,
        8,
        material(colors[i % colors.length()], metalness=0.15),
      ),
    )
  }
}

///|
fn Viewport::populate(self : Viewport) -> Unit {
  let state = self.state
  dispose(self.content)
  run(self.content, "clear", [])
  self.clear_models()
  if s(state, "workspace") == "robots" {
    let model = robot_model(s(state, "robot"))
    add(self.content, model)
    self.models.push(model)
    rotate(model, "y", pi - 0.3)
    self.picks.append(items(p(data(model), "parts")))
  } else if s(state, "page") != "workbench" {
    let kind = s(state, "board")
    let model = if kind == "placements" {
      placements(items(p(state, "placements")))
    } else if kind == "pp002111" {
      photo_reference()
    } else if s(state, "page") == "devices" || kind == "device" {
      connected_board(s(state, "device_board"))
    } else if s(state, "page") == "kit" {
      kit_board()
    } else {
      board_model(
        kind,
        items(p(state, "explore_pins")),
        self.picks,
        self.endpoints,
      )
    }
    add(self.content, model)
    self.models.push(model)
    self.picks.clear()
    self.picks.append(items(p(data(model), "parts")))
    let pcb = p(p(data(model), "components"), "PCB")
    if present(pcb) {
      self.picks.push(pcb)
    }
  } else {
    self.bench()
  }
  for model in self.models {
    for i, layer in items(p(data(model), "parts")) {
      put(data(layer), "base", c(position(layer), "clone", []))
      self.targets.push((layer, i))
    }
  }
}

///|
fn shift(o : V, axis : String, delta : Double) -> Unit {
  put(o, axis, n(o, axis) + delta)
}

///|
fn show_part(state : V, layer : V, i : Int32) -> Unit {
  let assembly = s(state, "page") == "assemble"
  let ghost = assembly && i == int(state, "assembly")
  put(layer, "visible", !assembly || i <= int(state, "assembly"))
  visit(layer, item => {
    if !yes(item, "isMesh") {
      return
    }
    let meta = data(item)
    if !yes(meta, "originalMaterial") {
      put(meta, "originalMaterial", p(item, "material"))
    }
    if ghost {
      if !yes(meta, "ghost") {
        put(
          meta,
          "ghost",
          make("MeshStandardMaterial", [
            obj({
              "color": v(0x6690ef),
              "transparent": v(true),
              "opacity": v(0.2),
              "wireframe": v(true),
            }),
          ]),
        )
      }
      put(item, "material", p(meta, "ghost"))
    } else if same(p(state, "part"), v(i)) {
      if !yes(meta, "highlight") {
        put(meta, "highlight", material(0x688ff4, metalness=0.2))
      }
      put(item, "material", p(meta, "highlight"))
    } else {
      put(item, "material", p(meta, "originalMaterial"))
    }
  })
  let pos = position(layer)
  run(pos, "copy", [p(data(layer), "base")])
  if yes(state, "explode") && !assembly {
    let parent = data(p(layer, "parent"))
    if yes(parent, "kit") {
      if i == 0 {
        shift(pos, "y", 1.6)
      }
    } else if yes(parent, "elfCad") {
      shift(
        pos,
        "y",
        match i {
          0 => 1.65
          7 => 0.3
          _ => 0.35
        },
      )
      if i == 1 {
        shift(pos, "x", -0.4)
      }
      if i == 6 {
        shift(pos, "x", 0.4)
      }
    } else {
      shift(pos, "y", 0.25 + i.to_double() * 0.19)
      shift(
        pos,
        "x",
        (if i % 2 == 1 { 1.0 } else { -1.0 }) * i.to_double() * 0.05,
      )
    }
  }
}

///|
fn components(model : V) -> Array[(String, V)] {
  let parts = p(data(model), "components")
  if !present(parts) {
    return []
  }
  items(c(g("Object"), "keys", [parts])).map(key => {
    let id = key.to_string()
    (id, p(parts, id))
  })
}

///|
fn apply_edits(model : V, state : V, edits : Map[String, V]) -> Unit {
  fn enabled(key : String) -> Bool {
    edits.get(key) is None || !same(p(edits[key], "enabled"), v(false))
  }
  let info = data(model)
  if yes(info, "elfCad") {
    if s(state, "page") == "desk" {
      put(at(p(info, "parts"), 7), "visible", false)
    }
    if s(state, "page") != "assemble" {
      put(
        at(p(info, "parts"), 0),
        "visible",
        !same(p(state, "core_visible"), v(false)),
      )
    }
    put(p(info, "pinGroup"), "visible", enabled("P26"))
  }
  for (key, item) in components(model) {
    put(item, "visible", enabled(key))
  }
  if yes(info, "updateLinks") {
    run(info, "updateLinks", [state])
  }
  if yes(info, "component") {
    let id = s(info, "component")
    put(model, "visible", enabled(id))
    let value = if edits.get(id) is Some(edit) && yes(edit, "value") {
      s(edit, "value")
    } else if s(info, "nodeKind") == "resistor" {
      "1K"
    } else {
      "1uF"
    }
    if value != s(info, "renderedValue") && yes(info, "valueLabel") {
      let old = p(info, "valueLabel")
      dispose(old)
      run(model, "remove", [old])
      put(
        info,
        "valueLabel",
        label(model, value, 0, 0.34, 0, 0.19, color="#8c9bad"),
      )
      put(info, "renderedValue", value)
    }
    if yes(info, "valueLabel") {
      put(p(info, "valueLabel"), "visible", yes(state, "labels"))
    }
  }
}

///|
fn Viewport::update(self : Viewport) -> Unit {
  self.previews.mount()
  let host = by_id("viewport")
  if !same(self.host, host) {
    self.attach(host)
  }
  if !present(host) || !present(self.view) {
    return
  }
  let raw = s(p(host, "dataset"), "scene")
  if raw == self.signature {
    return
  }
  let state : V = @js.Error_::wrap(() => c(g("JSON"), "parse", [v(raw)])) catch {
    _ => return
  }
  self.invalidate()
  self.dirty = true
  let old = self.state
  self.state = state
  self.signature = raw
  let structural = !present(old) ||
    ["source", "workspace", "page", "board", "robot", "device_board"]
    .iter()
    .any(key => changed(old, state, key)) ||
    signature([p(old, "nodes"), p(old, "wires")]) !=
    signature([p(state, "nodes"), p(state, "wires")])
  if structural {
    self.populate()
  }
  self.camera_update(old, structural)
  let desk = s(state, "page") == "desk"
  for label in self.labels {
    put(label, "visible", yes(state, "labels"))
  }
  let mut waiting = false
  let mut failed = false
  for model in self.models {
    let meta = data(model)
    if yes(meta, "elfCad") || yes(meta, "kit") {
      let ready = yes(meta, "cadLoaded")
      if !ready {
        waiting = true
      }
      if yes(meta, "cadError") {
        failed = true
      }
      put(model, "visible", ready)
    }
  }
  let scene = data(self.scene)
  let loading = p(scene, "loading")
  put(loading, "hidden", !waiting)
  put(
    loading,
    "textContent",
    if failed {
      "The hardware model could not load. Reload to retry."
    } else {
      "Loading source hardware models…"
    },
  )
  let below = s(state, "camera") == "bottom" ||
    (desk && s(state, "side") == "back")
  put(p(scene, "floor"), "visible", !below)
  put(p(scene, "grid"), "visible", !below && !desk)
  put(p(scene, "under"), "visible", below)
  for key, item in self.endpoints {
    run(p(item, "scale"), "setScalar", [
      v(if key == s(state, "selected") { 1.7 } else { 1.0 }),
    ])
  }
  for (layer, i) in self.targets {
    show_part(state, layer, i)
  }
  let edits : Map[String, V] = Map([])
  for edit in items(p(state, "hardware_edits")) {
    edits[s(edit, "id")] = edit
  }
  for model in self.models {
    apply_edits(model, state, edits)
  }
  self.highlight(waiting)
}
