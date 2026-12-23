///|
using @host {
  type V,
  g,
  c,
  run,
  v,
  put,
  n,
  construct,
  p,
  present,
  yes,
  obj,
  same,
  int,
}

///|
priv struct Brush {
  ctx : V
  scene : Scene
  lens : Projection
  ratio : Double
  paths : Map[String, V]
}

///|
fn Brush::plane(b : Brush, z : Double) -> Unit {
  let q = b.lens
  let r = b.ratio
  run(b.ctx, "setTransform", [
    v(q.a * r),
    v(q.b * r),
    v(q.c * r),
    v(q.d * r),
    v(q.e * r),
    v((q.f - z * q.rise) * r),
  ])
}

///|
fn Brush::box(
  b : Brush,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  color : String,
  r~ : Int32 = 0,
) -> Unit {
  put(b.ctx, "fillStyle", color)
  if r > 0 {
    run(b.ctx, "beginPath", [])
    run(b.ctx, "roundRect", [v(x - w / 2), v(y - h / 2), v(w), v(h), v(r)])
    run(b.ctx, "fill", [])
  } else {
    run(b.ctx, "fillRect", [v(x - w / 2), v(y - h / 2), v(w), v(h)])
  }
}

///|
fn Brush::dot(
  b : Brush,
  x : Int32,
  y : Int32,
  r : Int32,
  color : String,
) -> Unit {
  run(b.ctx, "beginPath", [])
  run(b.ctx, "arc", [v(x), v(y), v(r), v(0), v(6.28318530718)])
  put(b.ctx, "fillStyle", color)
  run(b.ctx, "fill", [])
}

///|
fn Brush::target(b : Brush, x : Int32, y : Int32, w : Int32, h : Int32) -> Unit {
  let stroke = (1.6 / b.lens.scale).round().to_int().max(8)
  let r = (w.max(h) / 2 + stroke * 2).max(stroke * 4)
  run(b.ctx, "beginPath", [])
  run(b.ctx, "arc", [v(x), v(y), v(r), v(0), v(6.28318530718)])
  for (n, ink) in [(3, "#061828"), (1, "#ffed8e")] {
    put(b.ctx, "strokeStyle", ink)
    put(b.ctx, "lineWidth", n * stroke)
    run(b.ctx, "stroke", [])
  }
}

///|
fn Brush::wire(
  b : Brush,
  x : Int32,
  y : Int32,
  u : Int32,
  w : Int32,
  width : Int32,
  color : String,
) -> Unit {
  put(b.ctx, "strokeStyle", color)
  put(b.ctx, "lineWidth", width)
  run(b.ctx, "beginPath", [])
  run(b.ctx, "moveTo", [v(x), v(y)])
  run(b.ctx, "lineTo", [v(u), v(w)])
  run(b.ctx, "stroke", [])
}

///|
fn Brush::word(
  b : Brush,
  x : Int32,
  y : Int32,
  size : Int32,
  text : String,
  ink : String,
  limit : Int32,
) -> Unit {
  put(b.ctx, "font", "600 " + size.to_string() + "px ui-monospace,monospace")
  put(b.ctx, "textAlign", "center")
  put(b.ctx, "textBaseline", "middle")
  put(b.ctx, "fillStyle", ink)
  run(b.ctx, "save", [])
  run(b.ctx, "translate", [v(x), v(y)])
  if b.lens.a * b.lens.d < b.lens.b * b.lens.c {
    run(b.ctx, "scale", [v(-1), v(1)])
  }
  run(b.ctx, "fillText", [v(text), v(0), v(0), v(limit)])
  run(b.ctx, "restore", [])
}

///|
fn Brush::polygon(
  b : Brush,
  points : Array[(Double, Double)],
  ink : String,
) -> Unit {
  run(b.ctx, "beginPath", [])
  for i, pt in points {
    run(b.ctx, if i == 0 { "moveTo" } else { "lineTo" }, [v(pt.0), v(pt.1)])
  }
  run(b.ctx, "closePath", [])
  put(b.ctx, "fillStyle", ink)
  run(b.ctx, "fill", [])
}

///|
fn Brush::outline(
  b : Brush,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  ink : String,
) -> Unit {
  let lw = (2.0 / b.lens.scale).to_int().max(6)
  put(b.ctx, "lineWidth", lw)
  put(b.ctx, "strokeStyle", ink)
  run(b.ctx, "strokeRect", [
    v(x - w / 2 - lw),
    v(y - h / 2 - lw),
    v(w + 2 * lw),
    v(h + 2 * lw),
  ])
}

///|
fn Brush::land(
  b : Brush,
  part : @t1.Part,
  a : @t1.Pad,
  extra : Int32,
  ink : String,
) -> Unit {
  let w = a.w + 2 * extra
  let h = a.h + 2 * extra
  b.box(
    a.x,
    a.y,
    w,
    h,
    ink,
    r=if rounded_land(part, a) { w.min(h) / 2 } else { extra },
  )
}

///|
fn Brush::window(
  b : Brush,
  part : @t1.Part,
  a : @t1.Pad,
  paste : Bool,
  ink : String,
) -> Unit {
  if !film(part, a, paste) {
    return
  }
  if custom(part, a) {
    for ring in @opt.ep_windows(paste) {
      b.polygon(
        ring.map(q => ((q.0 + part.x).to_double(), (q.1 + part.y).to_double())),
        ink,
      )
    }
  } else {
    b.land(part, a, if paste { 0 } else { 30 }, ink)
  }
}

///|
fn Brush::foil(b : Brush, i : Int32) -> Unit {
  let s = b.scene
  let layer = foils[i]
  let outer = i == 0 || i == 5
  let masked = outer && s.mask && !s.exploded()
  let ink = if masked { "#39985a" } else { palette[i] }
  let base = if masked { "#146940" } else { "#0d1522" }
  b.box(61000, s.board_h / 2, 122000, s.board_h, base)
  for (l, _, d) in s.fills {
    if layer == l {
      put(b.ctx, "fillStyle", ink)
      put(b.ctx, "globalAlpha", 0.79)
      run(b.ctx, "fill", [
        b.paths.get_or_init(d, () => construct("Path2D", [v(d)])),
        v("evenodd"),
      ])
      put(b.ctx, "globalAlpha", 1)
    }
  }
  put(b.ctx, "lineCap", "round")
  for index, t in s.tracks {
    if t.layer == layer {
      b.wire(t.x, t.y, t.u, t.v, t.width, ink)
    }
    if t.layer == "via" && s.drilled(index, i) {
      b.dot(t.x, t.y, t.width / 2, if masked { "#369367" } else { "#85b3c4" })
    }
  }
  for part in s.parts {
    for a in part.pads {
      if !pin_side(part, i, a) {
        continue
      }
      if masked {
        b.window(part, a, false, "#103a31")
        if custom(part, a) {
          b.window(part, a, false, "#f6ce70")
        } else if !np(part, a) {
          b.land(part, a, 0, "#e9be62")
        }
      } else if !np(part, a) {
        b.land(part, a, 0, ink)
      }
      if outer && s.paste && !s.exploded() {
        b.window(part, a, true, "#edf2f6")
      }
    }
  }
  if i == 0 && s.silk && !s.exploded() {
    for (x, y, text) in silks(s.parts, legend=s.legend) {
      b.word(x, y, 1150, text, "#fffceb", 13000)
    }
  }
  // Drill only the physical span. A via aperture here represents the
  // drill, independent of whether a fabricator tents its mask.
  for part in s.parts {
    for a in part.pads {
      if a.drill > 0 {
        let (w, h) = drill(part, a)
        b.box(a.x, a.y, w, h, "#091421", r=w.min(h) / 2)
      }
    }
  }
  for index, t in s.tracks {
    if t.layer == "via" && s.drilled(index, i) {
      b.dot(
        t.x,
        t.y,
        @opt.via_drill(t.width) / 2,
        if masked {
          "#113f35"
        } else {
          "#080f19"
        },
      )
    }
  }
  put(b.ctx, "strokeStyle", if masked { "#84c695" } else { "#627991" })
  put(b.ctx, "lineWidth", 125)
  run(b.ctx, "strokeRect", [v(0), v(0), v(122000), v(s.board_h)])
}

///|
fn Brush::highlight(b : Brush, i : Int32) -> Unit {
  let s = b.scene
  if s.net == "" {
    return
  }
  let layer = foils[i]
  let halo = if b.lens.scale > 0.018 {
    0
  } else {
    (1.4 / b.lens.scale).to_int().min(350)
  }
  put(b.ctx, "lineCap", "round")
  for (l, net, d) in s.fills {
    if l == layer && net == s.net {
      put(b.ctx, "fillStyle", "#ffde884f")
      run(b.ctx, "fill", [
        b.paths.get_or_init(d, () => construct("Path2D", [v(d)])),
        v("evenodd"),
      ])
    }
  }
  for t in s.tracks {
    if t.net != s.net {
      continue
    }
    if t.layer == layer {
      b.wire(t.x, t.y, t.u, t.v, t.width + halo, "#ffdf69")
    }
  }
  for part in s.parts {
    for a in part.pads {
      if a.net != s.net || !pin_side(part, i, a) {
        continue
      }
      if s.paste && film(part, a, true) && !s.exploded() {
        b.window(part, a, true, "#fff4b7")
      } else if custom(part, a) && s.mask && !s.exploded() {
        b.window(part, a, false, "#ffdf69")
      } else if !np(part, a) {
        b.land(part, a, 0, "#ffdf69")
      }
      if a.drill != 0 {
        let (w, h) = drill(part, a)
        b.box(a.x, a.y, w, h, "#081322", r=w.min(h) / 2)
      }
    }
  }
  // Keep the drill visible even where traces terminate inside the annulus.
  for index, t in s.tracks {
    if t.layer != "via" || t.net != s.net || !s.drilled(index, i) {
      continue
    }
    if !s.mask || s.exploded() || (i != 0 && i != 5) {
      b.dot(t.x, t.y, t.width / 2 + halo / 2, "#ffdb77")
    }
    b.dot(t.x, t.y, @opt.via_drill(t.width) / 2, "#101e2e")
  }
}
