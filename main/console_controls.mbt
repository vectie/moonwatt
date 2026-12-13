///|
struct StickPointer {
  button : String
  stick : String
  bounds : V
}

///|
fn console_axis(raw_x : Double, raw_y : Double) -> (Int32, Int32) {
  let scale = (raw_x * raw_x + raw_y * raw_y).sqrt().max(1)
  (
    (raw_x * 1000 / scale).round().to_int(),
    (raw_y * 1000 / scale).round().to_int(),
  )
}

///|
fn start_console_controls() -> Unit {
  let doc = g("document")
  let buttons : Map[String, Int32] = {
    "Space": 11,
    "ArrowUp": 0,
    "ArrowDown": 1,
    "ArrowLeft": 2,
    "ArrowRight": 3,
    "KeyP": 8,
    "KeyZ": 5,
    "KeyC": 6,
    "Enter": 10,
  }
  let axes = [
    ["KeyA", "KeyD", "KeyW", "KeyS"],
    ["KeyJ", "KeyL", "KeyI", "KeyK"],
  ]
  let keys : Set[String] = Set([])
  let pointers : Map[Int32, StickPointer] = Map([])
  fn send(value : String) -> Unit {
    dispatch_input(by_id("t1-r2-event"), value)
  }
  fn stick(index : Int32) -> Unit {
    fn value(i : Int32) -> Int32 {
      if keys.contains(axes[index][i]) {
        750
      } else {
        0
      }
    }
    send("axis:\{index}:\{value(1)-value(0)}:\{value(3)-value(2)}")
  }
  fn move_stick(pointer : StickPointer, event : V) -> Unit {
    let rect = pointer.bounds
    let x = (n(event, "clientX") - n(rect, "left")) * 2 / n(rect, "width") - 1
    let y = (n(event, "clientY") - n(rect, "top")) * 2 / n(rect, "height") - 1
    let (dx, dy) = console_axis(x, y)
    send("axis:\{pointer.stick}:\{dx}:\{dy}")
  }
  on(doc, "pointerdown", event => {
    let target = closest(
      @host.p(event, "target"),
      "[data-r2-key], [data-r2-stick]",
    )
    if !present(target) || int(event, "button") != 0 {
      return
    }
    let id = int(event, "pointerId")
    run(target, "setPointerCapture", [v(id)])
    let data = @host.p(target, "dataset")
    let pointer : StickPointer = {
      button: s(data, "r2Key"),
      stick: s(data, "r2Stick"),
      bounds: c(target, "getBoundingClientRect", []),
    }
    pointers[id] = pointer
    if pointer.button != "" {
      send("down:" + pointer.button)
    } else {
      move_stick(pointer, event)
    }
  })
  on(doc, "pointermove", event => {
    if pointers.get(int(event, "pointerId")) is Some(pointer) &&
      pointer.stick != "" {
      move_stick(pointer, event)
    }
  })
  for event in ["pointerup", "pointercancel", "lostpointercapture"] {
    on(doc, event, e => {
      let id = int(e, "pointerId")
      guard pointers.get(id) is Some(pointer) else { return }
      pointers.remove(id)
      if pointer.button != "" {
        send("up:" + pointer.button)
      } else if pointer.stick != "" {
        send("axis:" + pointer.stick + ":0:0")
      }
    })
  }
  on(doc, "click", event => {
    let target = @host.p(event, "target")
    let command = s(
      @host.p(closest(target, "[data-r2-command]"), "dataset"),
      "r2Command",
    )
    if command != "" {
      pointers.clear()
      keys.clear()
      send(command)
      return
    }
    let key = s(@host.p(closest(target, "[data-r2-key]"), "dataset"), "r2Key")
    if key != "" && int(event, "detail") == 0 && key != "11" {
      send("pulse:" + key)
    }
  })
  fn handle_key(event : V, pressed : Bool) -> Unit {
    let target = @host.p(event, "target")
    if yes(event, "ctrlKey") ||
      yes(event, "metaKey") ||
      yes(event, "altKey") ||
      matches(target, "input,textarea,select") {
      return
    }
    let focused = closest(target, "button")
    let enable = s(@host.p(focused, "dataset"), "r2Key") == "11"
    let code = s(event, "code")
    let button = if enable && code == "Enter" {
      Some(11)
    } else {
      buttons.get(code)
    }
    if pressed && present(focused) && code is ("Space" | "Enter") && !enable {
      return
    }
    let axis = if axes[0].contains(code) {
      0
    } else if axes[1].contains(code) {
      1
    } else {
      -1
    }
    if button is None && axis < 0 {
      return
    }
    if !pressed && !keys.contains(code) {
      return
    }
    run(event, "preventDefault", [])
    if yes(event, "repeat") {
      return
    }
    if pressed {
      keys.insert(code)
    } else {
      keys.remove(code)
    }
    if button is Some(index) {
      send((if pressed { "down:" } else { "up:" }) + index.to_string())
    } else {
      stick(axis)
    }
  }
  on(doc, "keydown", e => handle_key(e, true))
  on(doc, "keyup", e => handle_key(e, false))
  fn lost() -> Unit {
    keys.clear()
    pointers.clear()
    send("lost")
  }
  on(g("window"), "blur", _ => lost())
  on(doc, "visibilitychange", _ => if yes(doc, "hidden") { lost() })
  let tick = () => {
    if !yes(doc, "hidden") {
      send(
        "tick:" +
        c(g("Math"), "trunc", [c(g("performance"), "now", [])]).to_string(),
      )
    }
  }
  let timer = c(@js.globalThis, "setInterval", [v(tick), v(20)])
  on(g("window"), "pagehide", _ => run(@js.globalThis, "clearInterval", [timer]))
}
