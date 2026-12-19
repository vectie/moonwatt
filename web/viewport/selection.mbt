///|
fn Viewport::outline(self : Viewport, item : V, color : Int32) -> Unit {
  let bounds = bounds_of(item)
  if c(bounds, "isEmpty", []).cast() {
    return
  }
  let helper = make("Box3Helper", [
    c(bounds, "expandByScalar", [v(0.008)]),
    v(color),
  ])
  put(p(helper, "material"), "depthTest", false)
  put(p(helper, "material"), "transparent", true)
  put(p(helper, "material"), "opacity", 0.85)
  add(self.selection, helper)
}

///|
fn Viewport::mark_pin(self : Viewport, model : V, id : String) -> Unit {
  let num = s(self.state, "pin")
  let pad = id + ":" + num
  let info = data(model)
  // On the power desk label the land, not the projecting pin tip.
  self.marker = if !present(p(self.state, "elf_power")) &&
    id == "P26" &&
    self.endpoints.get("hero.P" + num) is Some(pin) {
    c(pin, "getWorldPosition", [blank("Vector3")])
  } else if num != "" && yes(info, "padPosition") {
    c(info, "padPosition", [v(pad)])
  } else {
    g("undefined")
  }
  let matched = present(self.marker)
  let selected = p(p(info, "components"), id)
  if !matched && present(selected) {
    let bounds = bounds_of(selected)
    if !c(bounds, "isEmpty", []).cast() {
      self.marker = c(bounds, "getCenter", [blank("Vector3")])
    }
  }
  put(self.pin_label, "textContent", if matched { pad } else { id })
  class_toggle(
    self.pin_label,
    "mw-focus",
    s(self.state, "camera") == "component",
  )
  if present(selected) && id != "PCB" && yes(selected, "visible") {
    self.outline(selected, 0xffb31a)
  }
}

///|
fn Viewport::show_nets(self : Viewport, info : V) -> Unit {
  if !yes(info, "padPosition") {
    return
  }
  let state = self.state
  if yes(state, "hardware_net") {
    let nets = if yes(state, "hardware_nets") {
      strings(state, "hardware_nets")
    } else {
      [s(state, "hardware_net")]
    }
    let points = []
    for net in nets {
      for pad in items(c(info, "netPads", [v(net)])) {
        let point = c(info, "padPosition", [pad])
        if present(point) {
          points.push(point)
        }
      }
    }
    if !points.is_empty() {
      let geometry = make("SphereGeometry", [v(0.022), v(8), v(6)])
      let mat = make("MeshBasicMaterial", [
        obj({ "color": v(0xe9b958), "depthTest": v(false) }),
      ])
      let dots = make("InstancedMesh", [geometry, mat, v(points.length())])
      for i, point in points {
        let matrix = c(blank("Matrix4"), "makeTranslation", [
          p(point, "x"),
          p(point, "y"),
          p(point, "z"),
        ])
        run(dots, "setMatrixAt", [v(i), matrix])
      }
      add(self.selection, dots)
    }
  }
  for jumper in items(p(state, "hardware_jumpers")) {
    let a = c(info, "padPosition", [p(jumper, "a")])
    let b = c(info, "padPosition", [p(jumper, "b")])
    if !present(a) || !present(b) {
      continue
    }
    let mid = c(c(a, "clone", []), "lerp", [b, v(0.5)])
    shift(mid, "y", 0.35)
    ignore(tube(self.selection, [a, mid, b], 24, 0.018, 6, gold))
  }
}

///|
fn Viewport::highlight(self : Viewport, waiting : Bool) -> Unit {
  visit(self.selection, item => {
    if yes(item, "geometry") {
      run(p(item, "geometry"), "dispose", [])
    }
    let mat = p(item, "material")
    if present(mat) && !same(mat, gold) {
      run(mat, "dispose", [])
    }
  })
  run(self.selection, "clear", [])
  self.marker = g("undefined")
  put(self.pin_label, "hidden", true)
  let members = strings(self.state, "hardware_members")
  let page = s(self.state, "page")
  let id = s(self.state, "hardware_id")
  for model in self.models {
    run(model, "updateWorldMatrix", [v(true), v(true)])
    if page == "desk" && !waiting && id != "" {
      self.mark_pin(model, id)
    }
    for (key, item) in components(model) {
      if key == id && !(page is ("desk" | "assemble" | "quiz")) {
        self.outline(item, 0x5278da)
      } else if members.contains(key) && yes(item, "visible") {
        self.outline(item, 0xbd8a35)
      }
    }
    let key = s(data(model), "component")
    if key != "" && key == id {
      self.outline(model, 0x5278da)
    } else if members.contains(key) {
      self.outline(model, 0xbd8a35)
    }
    self.show_nets(data(model))
    self.power_paths(model)
  }
}
