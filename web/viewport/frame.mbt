///|
/// Let damping and animation request follow-up frames. An idle CAD view
/// can contain millions of triangles and does not need continuous painting.
fn Viewport::invalidate(self : Viewport) -> Unit {
  if self.pending {
    return
  }
  self.pending = true
  next_frame(time => self.frame(time))
}

///|
fn update_motion(model : V, state : V, phase : Double) -> Unit {
  let info = data(model)
  let running = yes(state, "running")
  let value = n(state, "value")
  if yes(info, "led") {
    let brightness = if running {
      match int(state, "mission") {
        2 | 7 => if value > 50 { 1.0 } else { 0.02 }
        3 | 10 => value / 100
        6 => if value < 40 { 1.0 } else { 0.02 }
        1 => if @math.sin(phase * pi * 2) > 0 { 1.0 } else { 0.02 }
        _ => 0.02
      }
    } else {
      0.02
    }
    run(p(p(info, "led"), "emissive"), "setRGB", [
      v(brightness * 0.8),
      v(brightness * 0.12),
      v(brightness * 0.05),
    ])
  }
  if yes(info, "servoArm") {
    let active = running &&
      items(p(state, "nodes")).iter().any(node => s(node, "kind") == "pot")
    rotate(
      p(info, "servoArm"),
      "y",
      if active {
        (value / 100 - 0.5) * pi
      } else {
        0.0
      },
    )
  }
  if s(state, "workspace") == "robots" {
    let drive = s(state, "drive")
    let moving = s(state, "page") == "drive" && drive != "idle"
    let speed = if drive == "run" { 9.0 } else { 5.0 }
    let motion = p(state, "motion")
    place(model, n(motion, "x"), n(motion, "height"), n(motion, "z"))
    rotate(
      model,
      "z",
      if moving && drive == "flip" {
        @math.sin(phase * 2) * pi
      } else {
        0.0
      },
    )
    for i, limb in items(p(info, "limbs")) {
      let amplitude = if drive is ("punch" | "kungfu") {
        if i > 1 {
          1.2
        } else {
          0.1
        }
      } else {
        0.4
      }
      rotate(
        limb,
        "x",
        if moving {
          @math.sin(phase * speed + (i % 2).to_double() * pi) * amplitude
        } else {
          0.0
        },
      )
    }
  }
}

///|
fn class_toggle(el : V, name : String, value : Bool) -> Unit {
  run(p(el, "classList"), "toggle", [v(name), v(value)])
}

///|
fn Viewport::frame(self : Viewport, time : Double) -> Unit {
  self.pending = false
  if !yes(self.host, "isConnected") {
    if present(self.host) {
      self.attach(g("undefined"))
    }
    return
  }
  let dt = ((time - self.last_time) / 1000).min(0.05)
  self.last_time = time
  let state = self.state
  if yes(g("document"), "hidden") || !present(self.view) || !present(state) {
    return
  }
  self.phase += dt
  let animate = !yes(self.reduced, "matches")
  let auto_rotate = yes(state, "rotate") && animate
  put(self.controls, "autoRotate", auto_rotate)
  put(self.controls, "autoRotateSpeed", 1.2)
  run(self.controls, "update", [v(dt)])
  let page = s(state, "page")
  if animate &&
    (
      auto_rotate ||
      (yes(state, "running") && int(state, "mission") == 1) ||
      (
        s(state, "workspace") == "robots" &&
        page == "drive" &&
        s(state, "drive") != "idle"
      )
    ) {
    self.invalidate()
  }
  if page == "desk" {
    let a = position(self.camera)
    let b = p(self.controls, "target")
    let pose = signature([
      p(a, "x"),
      p(a, "y"),
      p(a, "z"),
      p(b, "x"),
      p(b, "y"),
      p(b, "z"),
    ])
    if !self.dirty && self.pose == pose {
      return
    }
    if !self.dirty {
      self.saved = None
    }
    self.dirty = false
    self.pose = pose
  }
  if animate {
    for model in self.models {
      update_motion(model, state, self.phase)
    }
  }
  if present(self.marker) {
    run(self.camera, "updateMatrixWorld", [])
    let point = self.projected
    run(c(point, "copy", [self.marker]), "project", [self.camera])
    let w = n(self.host, "clientWidth")
    let h = n(self.host, "clientHeight")
    let x = (1.0 + n(point, "x")) * w * 0.5
    let y = (1.0 - n(point, "y")) * h * 0.5
    let tag = self.pin_label
    put(
      tag,
      "hidden",
      ["x", "y", "z"].iter().any(axis => n(point, axis).abs() > 1),
    )
    put(p(tag, "style"), "transform", "translate(\{x}px,\{y}px)")
    class_toggle(
      tag,
      "mw-above",
      y > h - 120 || (s(state, "camera") == "component" && y > 75 && y < h / 2),
    )
    class_toggle(tag, "mw-inward", x > w - 105)
  }
  run(self.view, "render", [self.scene, self.camera])
}
