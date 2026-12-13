///|
fn bounds_of(item : V) -> V {
  c(blank("Box3"), "setFromObject", [item])
}

///|
fn visible_models(board : V) -> Array[V] {
  if !yes(data(board), "elfCad") {
    return [board]
  }
  let layers = items(p(data(board), "parts"))
  let visible = [p(p(data(board), "components"), "PCB")]
  for i in 0..<7 {
    visible.push(layers[i])
  }
  visible
}

///|
fn fit_models(
  models : Array[V],
  camera : V,
  direction : V,
  minimum : Double,
  margin : Double,
) -> (V, V) {
  let bounds = blank("Box3")
  for model in models {
    run(bounds, "union", [bounds_of(model)])
  }
  let target = c(bounds, "getCenter", [blank("Vector3")])
  fn cross(a : V, b : V) -> V {
    c(c(blank("Vector3"), "crossVectors", [a, b]), "normalize", [])
  }
  let right = cross(p(camera, "up"), direction)
  let up = cross(direction, right)
  let tangent = @math.tan(n(camera, "fov") * pi / 360)
  let mut distance = minimum
  let sides = ["min", "max"]
  for x in sides {
    for y in sides {
      for z in sides {
        let point = vec(
          n(p(bounds, x), "x"),
          n(p(bounds, y), "y"),
          n(p(bounds, z), "z"),
        )
        run(point, "sub", [target])
        fn dot(axis : V) -> Double {
          c(point, "dot", [axis]).cast()
        }
        let depth = dot(direction)
        distance = distance
          .max(
            dot(right).abs() * margin / (tangent * n(camera, "aspect")) + depth,
          )
          .max(dot(up).abs() * margin / tangent + depth)
      }
    }
  }
  (
    target,
    c(c(target, "clone", []), "addScaledVector", [direction, v(distance)]),
  )
}

///|
fn renderer() -> V raise {
  @js.Error_::wrap(() => {
    make("WebGLRenderer", [obj({ "alpha": v(true), "antialias": v(true) })])
  })
}

///|
fn lighting(
  scene : V,
  color : Int32,
  intensity : Double,
  x : Double,
  y : Double,
  z : Double,
) -> V {
  let sun = make("DirectionalLight", [v(color), v(intensity)])
  place(sun, x, y, z)
  add(scene, sun)
  sun
}

///|
fn set_output(renderer : V) -> Unit {
  run(renderer, "setClearColor", [v(0), v(0)])
  put(renderer, "outputColorSpace", p(engine, "SRGBColorSpace"))
  put(renderer, "toneMapping", p(engine, "ACESFilmicToneMapping"))
}

///|
fn element(name : String) -> V {
  c(g("document"), "createElement", [v(name)])
}

///|
fn by_id(name : String) -> V {
  c(g("document"), "getElementById", [v(name)])
}

///|
fn observe(target : V, event : String, on_event : (V) -> Unit) -> Unit {
  run(target, "addEventListener", [v(event), v(on_event)])
}

///|
fn next_frame(fn_ : (Double) -> Unit) -> Unit {
  run(@js.globalThis, "requestAnimationFrame", [v(fn_)])
}

///|
async fn frame_boundary() -> Unit {
  let register = (resolve : (Double) -> Unit) => next_frame(resolve)
  let promise : @js.Promise[Double] = @js.globalThis.new_with_string(
    "Promise",
    [v(register)],
  )
  ignore(promise.wait())
}

///|
struct Previews {
  cache : Map[String, V]
  mut requested : Bool
}

///|
fn Previews::mount(self : Previews) -> Unit {
  let cards = items(
    c(g("document"), "querySelectorAll", [v("[data-board-preview]")]),
  )
  if cards.is_empty() {
    return
  }
  if !self.requested {
    self.requested = true
    ignore(
      @js.Promise::from_async(() => {
        self.generate() catch {
          err =>
            run(g("console"), "warn", [
              v("Board preview unavailable"),
              v(err.to_string()),
            ])
        }
        for id in ["elf", "s3", "prx100"] {
          if !self.cache.contains(id) {
            self.cache[id] = g("undefined")
          }
        }
        self.mount()
      }),
    )
  }
  for card in cards {
    guard self.cache.get(s(p(card, "dataset"), "boardPreview")) is Some(canvas) else {
      continue
    }
    if present(canvas) {
      if !same(p(canvas, "parentNode"), card) {
        run(card, "appendChild", [canvas])
      }
    } else {
      let fallback = c(card, "querySelector", [v(".mw-preview-state")])
      if present(fallback) &&
        s(fallback, "textContent") != "Preview unavailable" {
        put(fallback, "textContent", "Preview unavailable")
      }
    }
  }
}

///|
/// A single off-screen renderer supplies the three cached catalog stills.
async fn Previews::generate(self : Previews) -> Unit {
  let view = renderer()
  defer run(view, "dispose", [])
  run(view, "setSize", [v(800), v(504), v(false)])
  set_output(view)
  let scene = blank("Scene")
  let camera = make("PerspectiveCamera", [
    v(30),
    v(800.0 / 504),
    v(0.05),
    v(100),
  ])
  add(scene, make("HemisphereLight", [v(0xffffff), v(0x8da6c1), v(2.6)]))
  ignore(lighting(scene, 0xfffcfa, 3.3, -4, 11, 5))
  let elf = elf_board([], [], Map([]))
  for id in ["s3", "prx100", "elf"] {
    frame_boundary()
    if id == "elf" {
      while !yes(data(elf), "cadLoaded") && !yes(data(elf), "cadError") {
        frame_boundary()
      }
      if yes(data(elf), "cadError") {
        continue
      }
      put(at(p(data(elf), "parts"), 7), "visible", false)
    }
    let board = if id == "elf" { elf } else { connected_board(id) }
    add(scene, board)
    let axis = if id == "s3" {
      vec(0.53, 1.15, 0.09)
    } else {
      vec(0.12, 1.1, 0.54)
    }
    let (target, eye) = fit_models(
      visible_models(board),
      camera,
      c(axis, "normalize", []),
      1,
      1.08,
    )
    run(position(camera), "copy", [eye])
    run(camera, "lookAt", [target])
    run(view, "render", [scene, camera])
    let canvas = element("canvas")
    put(canvas, "width", 800)
    put(canvas, "height", 504)
    run(c(canvas, "getContext", [v("2d")]), "drawImage", [
      p(view, "domElement"),
      v(0),
      v(0),
    ])
    self.cache[id] = canvas
    run(scene, "remove", [board])
    self.mount()
  }
}
