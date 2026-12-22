///|
priv struct Viewport {
  canvas : V
  mut scene : Scene
  camera : Camera
  cache : Map[Int32, V]
  paths : Map[String, V]
  observer : V
  mut queued : Bool
}

///|
let current : Ref[Viewport?] = Ref(None)

///|
fn Viewport::project(self : Viewport) -> Projection {
  self.scene.project(
    self.camera,
    n(self.canvas, "clientWidth").max(1),
    n(self.canvas, "clientHeight").max(1),
  )
}

///|
fn Viewport::refresh(self : Viewport) -> Unit {
  if self.queued {
    return
  }
  self.queued = true
  run(g("window"), "requestAnimationFrame", [
    v(fn() {
      self.queued = false
      let el = self.canvas
      if !yes(el, "isConnected") {
        return
      }
      let r = n(g("window"), "devicePixelRatio").clamp(min=1, max=2)
      let w = (n(el, "clientWidth") * r).to_int()
      let h = (n(el, "clientHeight") * r).to_int()
      if w < 1 || h < 1 {
        return
      }
      if int(el, "width") != w {
        put(el, "width", w)
      }
      if int(el, "height") != h {
        put(el, "height", h)
      }
      let ctx = c(el, "getContext", [v("2d")])
      run(ctx, "resetTransform", [])
      run(ctx, "clearRect", [v(0), v(0), v(w), v(h)])
      let brush = Brush::{
        ctx,
        scene: self.scene,
        lens: self.project(),
        ratio: r,
        paths: self.paths,
      }
      brush.draw(self.cache)
      let readout = c(g("document"), "getElementById", [v("u-scale")])
      if present(readout) {
        put(
          readout,
          "textContent",
          (self.camera.zoom * 100).round().to_int().to_string() + "%",
        )
      }
    }),
  ])
}

///|
fn Viewport::zoom(self : Viewport, k : Double, x : Double, y : Double) -> Unit {
  let cam = self.camera
  let factor = (cam.zoom * k).clamp(min=1, max=80) / cam.zoom
  cam.zoom *= factor
  cam.pan_x = cam.pan_x * factor + x * (1 - factor)
  cam.pan_y = cam.pan_y * factor + y * (1 - factor)
  self.refresh()
}

///|
fn Viewport::tool(self : Viewport, action : String) -> Unit {
  let cam = self.camera
  let s = self.scene
  match action {
    "in" => self.zoom(1.55, 0, 0)
    "out" => self.zoom(1 / 1.55, 0, 0)
    "orbit" => cam.yaw += 0.785398
    "tilt" => cam.tilt = if cam.tilt > 0.95 { 0 } else { cam.tilt + 0.28 }
    "top" => {
      cam.tilt = 0
      cam.yaw = 0
    }
    "find" | "follow" => {
      guard s.parts.iter().find_first(x => x.id == s.selection) is Some(part) else {
        return
      }
      let pin = part.pads.iter().find_first(a => a.id == s.pin)
      let (x, y, w, z) = if s.via >= 0 && s.via < s.tracks.length() {
        let t = s.tracks[s.via]
        (t.x, t.y, 3900, s.surface(s.planes().last().unwrap()))
      } else if pin is Some(a) {
        (
          a.x,
          a.y,
          (a.w.max(a.h) * 6).max(4500),
          s.surface(s.planes().last().unwrap()),
        )
      } else {
        (
          part.x,
          part.y,
          (part.w.max(part.h) * 2).max(4800),
          if s.populated() {
            s.height() + part.height.to_double()
          } else {
            s.surface(s.planes().last().unwrap())
          },
        )
      }
      if action == "follow" {
        let (u, v) = self.project().point(x.to_double(), y.to_double(), z)
        if u >= 0 &&
          v >= 0 &&
          u < n(self.canvas, "clientWidth") &&
          v < n(self.canvas, "clientHeight") {
          return
        }
      } else {
        cam.zoom = (122000.0 / w.to_double()).clamp(min=2, max=60)
      }
      cam.pan_x = 0
      cam.pan_y = 0
      let (u, v) = self.project().point(x.to_double(), y.to_double(), z)
      cam.pan_x = n(self.canvas, "clientWidth") / 2 - u
      cam.pan_y = n(self.canvas, "clientHeight") / 2 - v
    }
    _ => {
      cam.yaw = if s.exploded() { -0.28 } else { 0 }
      cam.tilt = if s.exploded() { 1.18 } else { 0.36 }
      cam.zoom = 1
      cam.pan_x = 0
      cam.pan_y = 0
    }
  }
  self.refresh()
}

///|
fn Viewport::bind(self : Viewport, send : (String, String) -> Unit) -> Unit {
  let el = self.canvas
  let cam = self.camera
  fn unproject(e : V) {
    let box = c(el, "getBoundingClientRect", [])
    (n(e, "clientX") - n(box, "left"), n(e, "clientY") - n(box, "top"))
  }
  fn on(event : String, callback : (V) -> Unit) {
    run(el, "addEventListener", [
      v(event),
      v(callback),
      obj({ "passive": v(false) }),
    ])
  }
  let mut drag = None
  on("pointerdown", e => {
    if !yes(e, "isPrimary") {
      return
    }
    let (x, y) = unproject(e)
    drag = Some((x, y, cam.pan_x, cam.pan_y, cam.yaw, cam.tilt))
    run(el, "setPointerCapture", [p(e, "pointerId")])
  })
  on("pointermove", e => {
    if !yes(e, "isPrimary") {
      return
    }
    let (x, y) = unproject(e)
    if drag is Some((a, b, px, py, yaw, tilt)) {
      if self.scene.assembly && !yes(e, "shiftKey") && int(e, "buttons") != 4 {
        cam.yaw = yaw + (x - a) * 0.009
        cam.tilt = (tilt + (y - b) * 0.007).clamp(min=0, max=1.41)
      } else {
        cam.pan_x = px + x - a
        cam.pan_y = py + y - b
      }
      self.refresh()
    } else {
      let readout = c(g("document"), "getElementById", [v("u-coord")])
      if present(readout) {
        let scene = self.scene
        let (a, b) = self
          .project()
          .unproject(x, y, scene.surface(scene.planes().last().unwrap()))
        put(
          readout,
          "textContent",
          if a >= 0 && b >= 0 && a <= 122000 && b <= scene.board_h.to_double() {
            ((a / 10).round() / 100).to_string() +
            " , " +
            ((b / 10).round() / 100).to_string() +
            " mm"
          } else {
            ""
          },
        )
      }
    }
  })
  on("pointercancel", _ => drag = None)
  on("pointerup", e => {
    guard yes(e, "isPrimary") && drag is Some((a, b, _, _, _, _)) else {
      return
    }
    drag = None
    let (x, y) = unproject(e)
    if (x - a).abs() + (y - b).abs() > 5 {
      return
    }
    let s = self.scene
    let q = self.project()
    match s.hit(q, x, y) {
      Module => send("som", "som")
      Part(id) => send("part", id)
      Pin(pin) => send("pad", pin)
      Net(net) => send("net", net)
      Hole(i) => send("via", i.to_string())
      Face(i) => send("foil", foils[i])
      Empty => {
        let i = s.planes().last().unwrap()
        let (u, w) = q.unproject(x, y, s.surface(i))
        let ctx = c(el, "getContext", [v("2d")])
        run(ctx, "save", [])
        run(ctx, "resetTransform", [])
        for (layer, net, d) in s.fills {
          if layer == foils[i] &&
            c(ctx, "isPointInPath", [
              self.paths.get_or_init(d, () => construct("Path2D", [v(d)])),
              v(u),
              v(w),
              v("evenodd"),
            ]).cast() {
            send("net", net)
            break
          }
        }
        run(ctx, "restore", [])
      }
    }
  })
  on("wheel", e => {
    if yes(e, "ctrlKey") {
      return
    }
    run(e, "preventDefault", [])
    let (x, y) = unproject(e)
    self.zoom(
      if n(e, "deltaY") < 0 {
        1.2
      } else {
        1 / 1.2
      },
      x - n(el, "clientWidth") / 2,
      y - n(el, "clientHeight") / 2,
    )
  })
  run(self.observer, "observe", [el])
}

///|
/// Detach resize callbacks when switching to Circuit. Normal pan, orbit
/// and zoom stay outside the UI update loop.
pub fn show(
  scene : Scene?,
  send : (String, String) -> Unit,
  action : String,
) -> Unit {
  let el = c(g("document"), "getElementById", [v("u-stage")])
  if current.val is Some(view) && (scene is None || !same(view.canvas, el)) {
    run(view.observer, "disconnect", [])
    current.val = None
  }
  guard scene is Some(next) && present(el) else { return }
  let view = if current.val is Some(view) {
    let prev = view.scene
    if prev.mask != next.mask ||
      prev.paste != next.paste ||
      prev.silk != next.silk ||
      prev.exploded() != next.exploded() ||
      prev.fills.length() != next.fills.length() {
      view.cache.clear()
    }
    view.scene = next
    if next.exploded() != prev.exploded() ||
      prev.assembly != next.assembly ||
      prev.rear != next.rear ||
      (next.exploded() && prev.face != next.face) {
      view.tool("fit")
    } else if view.camera.zoom > 1 &&
      (
        prev.selection != next.selection ||
        (next.pin != "" && next.pin != prev.pin) ||
        (next.via >= 0 && prev.via != next.via)
      ) {
      view.tool("follow")
    }
    view
  } else {
    let observer = construct("ResizeObserver", [
      v(fn() { if current.val is Some(vw) { vw.refresh() } }),
    ])
    let view = Viewport::{
      canvas: el,
      camera: Camera::new(),
      scene: next,
      observer,
      cache: Map([]),
      paths: Map([]),
      queued: false,
    }
    current.val = Some(view)
    view.bind(send)
    view.tool("fit")
    view
  }
  if action != "" {
    view.tool(action)
  }
  view.refresh()
}
