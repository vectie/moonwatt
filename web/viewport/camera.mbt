///|
fn changed(old : V, state : V, key : String) -> Bool {
  !same(p(old, key), p(state, key))
}

///|
fn Viewport::focus(self : Viewport, id : String) -> V {
  for model in self.models {
    let component = p(p(data(model), "components"), id)
    if present(component) {
      return component
    }
    if s(data(model), "component") == id && id != "" {
      return model
    }
  }
  g("undefined")
}

///|
fn Viewport::position_camera(
  self : Viewport,
  restore : (String, V, V)?,
) -> Unit {
  let state = self.state
  let desk = s(state, "page") == "desk"
  let bench = s(state, "workspace") == "circuits" &&
    s(state, "page") == "workbench"
  let robot = s(state, "workspace") == "robots"
  let nodes = items(p(state, "nodes"))
  let elf = !robot &&
    (if bench {
      nodes.iter().any(node => s(node, "kind") == "elf")
    } else {
      s(state, "board") == "elf"
    })
  let target = if robot {
    vec(0, 1.7, 0)
  } else {
    vec(
      if bench {
        0.3
      } else {
        0.0
      },
      if elf {
        0.15
      } else {
        0.0
      },
      if elf {
        -1.6
      } else {
        0.0
      },
    )
  }
  let size = if bench {
    ((nodes.length() + 4) / 5 * 5 + 8).max(12).to_double()
  } else if robot {
    7.3
  } else if elf {
    9.6
  } else {
    7.9
  }
  let mode = s(state, "camera")
  // Keep the connector edge at the top of both registered photographs.
  let rear_photo = s(state, "board") == "pp002111" && s(state, "side") == "back"
  let direction = match mode {
    "top" => vec(0, size * 1.35, 0.01)
    "bottom" => vec(0, -size * 1.35, if rear_photo { -0.01 } else { 0.01 })
    "side" => vec(size * 1.2, size * 0.15, 0)
    "front" | "back" =>
      vec(
        0,
        size * (if robot { 0.08 } else { 0.65 }),
        if mode == "front" {
          size
        } else {
          -size
        },
      )
    "iso" if desk && rear_photo => vec(-0.16, -1, -0.46)
    "iso" if desk => vec(0.16, 1, 0.46)
    "component" if desk =>
      vec(
        0,
        if s(state, "side") == "back" {
          -1.0
        } else {
          1.0
        },
        if rear_photo {
          -0.04
        } else {
          0.04
        },
      )
    _ => vec(size * 0.52, size * (if robot { 0.3 } else { 0.95 }), size * 0.75)
  }
  put(self.controls, "maxPolarAngle", if desk { pi } else { pi * 0.88 })
  put(self.controls, "maxDistance", if bench { 60 } else { 28 })
  put(self.controls, "minDistance", 0.12)
  put(self.camera, "near", if mode == "component" { 0.005 } else { 0.1 })
  run(self.camera, "updateProjectionMatrix", [])
  let focus = self.focus(s(state, "hardware_id"))
  let s3 = s(state, "device_board") == "s3"
  let width = n(self.host, "clientWidth")
  let (center, eye) = if restore is Some((_, saved_eye, saved_target)) {
    (saved_target, saved_eye)
  } else if mode == "component" &&
    present(focus) &&
    !c(bounds_of(focus), "isEmpty", []).cast() {
    fit_models([focus], self.camera, c(direction, "normalize", []), 0.45, 1.12)
  } else if desk && !self.models.is_empty() {
    let margin = if s3 {
      1.38
    } else if mode != "iso" {
      1.21
    } else if width < 550 {
      1.1
    } else {
      1.13
    }
    fit_models(
      visible_models(self.models[0]),
      self.camera,
      c(direction, "normalize", []),
      1,
      margin,
    )
  } else if (bench || s(state, "page") is ("kit" | "devices")) &&
    !self.models.is_empty() {
    let margin = if s(state, "page") == "devices" {
      if s3 && width < 500 {
        1.55
      } else {
        1.3
      }
    } else {
      1.12
    }
    fit_models(
      self.models,
      self.camera,
      c(direction, "normalize", []),
      5,
      margin,
    )
  } else {
    (target, c(direction, "add", [target]))
  }
  run(p(self.controls, "target"), "copy", [center])
  run(position(self.camera), "copy", [eye])
  run(self.camera, "lookAt", [center])
  run(self.controls, "update", [])
}

///|
fn Viewport::camera_update(self : Viewport, old : V, structural : Bool) -> Unit {
  let state = self.state
  let desk = s(state, "page") == "desk"
  for model in self.models {
    if yes(data(model), "updateLayout") &&
      c(data(model), "updateLayout", [state]).cast() {
      self.force_camera = true
    }
  }
  if s(state, "page") is ("kit" | "devices") && changed(old, state, "explode") {
    self.force_camera = true
  }
  if self.saved is Some((key, _, _)) && (!desk || key != view_key(state)) {
    self.saved = None
  }
  let restore = if !present(old) || self.force_camera {
    self.saved
  } else {
    None
  }
  if present(old) && changed(old, state, "zoom") {
    self.saved = None
  }
  if structural ||
    changed(old, state, "fit") ||
    changed(old, state, "camera") ||
    self.force_camera ||
    (s(state, "camera") == "component" && changed(old, state, "hardware_id")) {
    self.force_camera = false
    self.position_camera(restore)
  }
  if desk &&
    restore is None &&
    (!present(old) || changed(old, state, "zoom")) &&
    (!present(old) || !changed(old, state, "fit")) {
    let target = p(self.controls, "target")
    let eye = position(self.camera)
    run(eye, "sub", [target])
    run(eye, "multiplyScalar", [
      v(@math.pow(0.8, n(state, "zoom") - n(old, "zoom"))),
    ])
    run(eye, "add", [target])
    run(self.controls, "update", [])
  }
}
