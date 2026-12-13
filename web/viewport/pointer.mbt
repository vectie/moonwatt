///|
fn ancestor(item : V, key : String) -> String {
  let mut node = item
  while present(node) {
    let name = s(data(node), key)
    if name != "" {
      return name
    }
    node = p(node, "parent")
  }
  ""
}

///|
fn Viewport::hit(self : Viewport, rect : V, event : V) -> V {
  let x = (n(event, "clientX") - n(rect, "left")) / n(rect, "width") * 2 - 1
  let y = 1.0 - (n(event, "clientY") - n(rect, "top")) / n(rect, "height") * 2
  run(self.raycaster, "setFromCamera", [
    make("Vector2", [v(x), v(y)]),
    self.camera,
  ])
  let hits = c(self.raycaster, "intersectObjects", [list(self.picks), v(true)])
  for row in items(hits) {
    let item = p(row, "object")
    let mut node = item
    while present(node) && yes(node, "visible") {
      node = p(node, "parent")
    }
    if !present(node) {
      return item
    }
  }
  g("undefined")
}

///|
fn click(id : String) -> Unit {
  let button = by_id(id)
  if present(button) {
    run(button, "click", [])
  }
}

///|
fn Viewport::pointers(self : Viewport, canvas : V, tooltip : V) -> Unit {
  let mut down : (Double, Double)? = None
  observe(canvas, "pointermove", event => {
    if yes(event, "buttons") {
      put(tooltip, "hidden", true)
      return
    }
    let rect = c(canvas, "getBoundingClientRect", [])
    let item = self.hit(rect, event)
    let name = if yes(data(item), "land") {
      s(data(item), "land")
    } else if yes(data(item), "pin") {
      s(data(item), "pin")
    } else {
      ancestor(item, "component")
    }
    put(tooltip, "hidden", name == "")
    put(tooltip, "textContent", name)
    let x = (n(event, "clientX") - n(rect, "left") + 12).min(
      n(rect, "width") - 120,
    )
    let y = n(event, "clientY") - n(rect, "top") - 35
    put(p(tooltip, "style"), "left", "\{x}px")
    put(p(tooltip, "style"), "top", "\{y}px")
    put(
      p(canvas, "style"),
      "cursor",
      if present(item) {
        "pointer"
      } else {
        "grab"
      },
    )
  })
  observe(canvas, "pointerleave", _ => put(tooltip, "hidden", true))
  observe(canvas, "pointerdown", event => {
    down = Some((n(event, "clientX"), n(event, "clientY")))
  })
  observe(canvas, "pointerup", event => {
    guard down is Some((x, y)) else { return }
    down = None
    let dx = n(event, "clientX") - x
    let dy = n(event, "clientY") - y
    if dx * dx + dy * dy > 49 {
      return
    }
    let item = self.hit(c(canvas, "getBoundingClientRect", []), event)
    if !present(item) {
      return
    }
    let page = s(self.state, "page")
    let component = if page == "desk" && yes(data(item), "land") {
      s(data(item), "land")
    } else {
      ancestor(item, "component")
    }
    if yes(data(item), "pin") && page == "workbench" {
      click("pin-" + s(data(item), "pin"))
    } else if component != "" && !(page is ("assemble" | "quiz")) {
      let input = by_id("component-pick")
      if present(input) {
        put(input, "value", component)
        run(input, "dispatchEvent", [
          construct("Event", [v("input"), obj({ "bubbles": v(true) })]),
        ])
      }
    } else {
      let part = ancestor(item, "part")
      if part != "" {
        click("part-" + part)
      }
    }
  })
}
