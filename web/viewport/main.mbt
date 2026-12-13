///|
struct Viewport {
  mut host : V
  mut view : V
  mut scene : V
  mut camera : V
  mut controls : V
  mut content : V
  mut state : V
  mut resize : V
  mut selection : V
  mut pin_label : V
  mut marker : V
  previews : Previews
  raycaster : V
  projected : V
  reduced : V
  models : Array[V]
  picks : Array[V]
  endpoints : Map[String, V]
  labels : Array[V]
  targets : Array[(V, Int32)]
  mut saved : (String, V, V)?
  mut force_camera : Bool
  mut dirty : Bool
  mut pending : Bool
  mut pose : String
  mut signature : String
  mut last_time : Double
  mut phase : Double
}

///|
async fn main {
  load_catalog() catch {
    err => {
      run(g("console"), "warn", [v(err.to_string())])
      for
        item in items(
          c(g("document"), "querySelectorAll", [
            v("#viewport, .mw-preview-state"),
          ]),
        ) {
        put(item, "textContent", "3D view unavailable. Reload to retry.")
      }
      return
    }
  }
  let empty = g("undefined")
  let app : Viewport = {
    host: empty,
    view: empty,
    scene: empty,
    camera: empty,
    controls: empty,
    content: empty,
    state: empty,
    resize: empty,
    selection: empty,
    pin_label: empty,
    marker: empty,
    previews: { cache: Map([]), requested: false, },
    raycaster: blank("Raycaster"),
    projected: blank("Vector3"),
    reduced: c(@js.globalThis, "matchMedia", [
      v("(prefers-reduced-motion: reduce)"),
    ]),
    models: [],
    picks: [],
    endpoints: Map([]),
    labels: [],
    targets: [],
    saved: None,
    force_camera: false,
    dirty: true,
    pending: false,
    pose: "",
    signature: "",
    last_time: 0,
    phase: 0,
  }
  observe(app.reduced, "change", _ => app.invalidate())
  observe(g("document"), "visibilitychange", _ => app.invalidate())
  observe(g("document"), "elf-cad-status", _ => {
    app.force_camera = s(app.state, "page") is ("workbench" | "kit" | "desk") ||
      s(app.state, "camera") == "component"
    app.signature = ""
    app.update()
  })
  let mut queued = false
  let schedule = () => {
    if queued {
      return
    }
    queued = true
    run(@js.globalThis, "queueMicrotask", [
      v(() => {
        queued = false
        app.update()
      }),
    ])
  }
  let observer = construct("MutationObserver", [v(schedule)])
  let options = obj({
    "subtree": v(true),
    "childList": v(true),
    "attributes": v(true),
    "attributeFilter": list([v("data-scene")]),
  })
  run(observer, "observe", [by_id("app"), options])
  app.update()
}

///|
fn view_key(state : V) -> String {
  signature([
    p(state, "source"),
    p(state, "board"),
    p(state, "device_board"),
    p(state, "fit"),
    p(state, "camera"),
    if s(state, "camera") == "component" {
      p(state, "hardware_id")
    } else {
      v("")
    },
  ])
}

///|
fn dispose(root : V) -> Unit {
  visit(root, item => {
    put(data(item), "disposed", true)
    if yes(item, "geometry") {
      run(p(item, "geometry"), "dispose", [])
    }
    let mat = p(item, "material")
    if yes(mat, "map") {
      run(p(mat, "map"), "dispose", [])
      run(mat, "dispose", [])
    }
  })
}

///|
fn Viewport::clear_models(self : Viewport) -> Unit {
  self.models.clear()
  self.picks.clear()
  self.endpoints.clear()
  self.targets.clear()
  self.labels.clear()
}

///|
fn Viewport::attach(self : Viewport, next : V) -> Unit {
  if same(self.host, next) {
    return
  }
  if s(self.state, "page") == "desk" && present(self.controls) {
    self.saved = Some(
      (
        view_key(self.state),
        c(position(self.camera), "clone", []),
        c(p(self.controls, "target"), "clone", []),
      ),
    )
  }
  if present(self.resize) {
    run(self.resize, "disconnect", [])
  }
  if present(self.controls) {
    run(self.controls, "dispose", [])
  }
  if present(self.view) {
    run(self.view, "dispose", [])
  }
  if present(self.scene) {
    dispose(self.scene)
  }
  self.host = next
  self.signature = ""
  self.clear_models()
  let empty = g("undefined")
  self.state = empty
  self.marker = empty
  self.controls = empty
  self.view = empty
  self.camera = empty
  self.scene = empty
  self.content = empty
  self.selection = empty
  self.pin_label = empty
  self.resize = empty
  if !present(next) {
    return
  }
  let scene = blank("Scene")
  self.scene = scene
  let camera = make("PerspectiveCamera", [v(38), v(1), v(0.1), v(100)])
  self.camera = camera
  let view = renderer() catch {
    _ => {
      put(
        next, "textContent", "3D view unavailable. Use the pin map and parts list to continue.",
      )
      return
    }
  }
  self.view = view
  run(view, "setPixelRatio", [v(n(@js.globalThis, "devicePixelRatio").min(2))])
  put(p(view, "shadowMap"), "enabled", true)
  put(p(view, "shadowMap"), "type", p(engine, "PCFSoftShadowMap"))
  set_output(view)
  put(view, "toneMappingExposure", 1)
  let canvas = p(view, "domElement")
  run(next, "appendChild", [canvas])
  let controls = make("OrbitControls", [camera, canvas])
  self.controls = controls
  put(controls, "enableDamping", true)
  put(controls, "maxPolarAngle", pi * 0.88)
  put(controls, "minDistance", 3)
  put(controls, "maxDistance", 28)
  observe(controls, "change", _ => self.invalidate())
  observe(canvas, "webglcontextrestored", _ => {
    self.dirty = true
    self.invalidate()
  })
  add(scene, make("HemisphereLight", [v(0xffffff), v(0x78898b), v(2.8)]))
  let sun = lighting(scene, 0xffffff, 3.5, -5, 10, 4)
  put(sun, "castShadow", true)
  let shadow = p(sun, "shadow")
  run(p(shadow, "mapSize"), "set", [v(1024), v(1024)])
  run(g("Object"), "assign", [
    p(shadow, "camera"),
    obj({ "left": v(-12), "right": v(12), "top": v(12), "bottom": v(-12) }),
  ])
  put(shadow, "bias", -0.001)
  ignore(lighting(scene, 0xa5bdff, 1.2, 4, 6, -8))
  let under = lighting(scene, 0xc8dfff, 2.4, 0, -8, 4)
  put(under, "visible", false)
  put(data(scene), "under", under)
  let floor = mesh(
    make("PlaneGeometry", [v(80), v(80)]),
    make("ShadowMaterial", [obj({ "opacity": v(0.13) })]),
  )
  rotate(floor, "x", -pi / 2)
  put(position(floor), "y", -0.03)
  put(floor, "receiveShadow", true)
  add(scene, floor)
  let grid = make("GridHelper", [v(60), v(120), v(0xc8d2dc), v(0xdce2e8)])
  put(p(grid, "material"), "transparent", true)
  put(p(grid, "material"), "opacity", 0.23)
  put(p(grid, "material"), "depthWrite", false)
  add(scene, grid)
  put(data(scene), "grid", grid)
  put(data(scene), "floor", floor)
  self.content = group(scene)
  self.selection = group(scene)
  let resize = () => {
    if !same(self.view, view) {
      return
    }
    let rect = c(next, "getBoundingClientRect", [])
    let w = n(rect, "width")
    let h = n(rect, "height")
    let aspect = w / h.max(1)
    let changed = (n(camera, "aspect") - aspect).abs() > 0.001
    self.dirty = true
    run(view, "setSize", [v(w), v(h), v(false)])
    put(camera, "aspect", aspect)
    run(camera, "updateProjectionMatrix", [])
    self.invalidate()
    if changed && s(self.state, "page") is ("workbench" | "kit" | "desk") {
      self.force_camera = true
      self.signature = ""
      self.update()
    }
  }
  self.resize = construct("ResizeObserver", [v(resize)])
  run(self.resize, "observe", [next])
  fn overlay(tag : String, class_name : String) -> V {
    let item = element(tag)
    put(item, "className", class_name)
    put(item, "hidden", true)
    run(next, "appendChild", [item])
    item
  }
  self.pin_label = overlay("span", "mw-marker")
  let tooltip = overlay("div", "viewport-tooltip")
  let loading = overlay("div", "viewport-load")
  run(loading, "setAttribute", [v("role"), v("status")])
  put(data(scene), "loading", loading)
  self.pointers(canvas, tooltip)
}
