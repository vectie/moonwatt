///|
fn Scene::populated(s : Scene) -> Bool {
  s.assembly && s.bodies && (!s.exploded() || s.planes().length() == 6)
}

///|
fn Scene::packages(s : Scene, q : Projection) -> Array[@t1.Part] {
  let visible = s.parts.filter(part => {
    @opt.rear(part) == s.rear && mounted(part)
  })
  fn distance(part : @t1.Part) {
    q.b * part.x.to_double() + q.d * part.y.to_double()
  }
  visible.sort_by((a, b) => distance(a).compare(distance(b)))
  visible
}

///|
fn Scene::see_through(s : Scene, p : @t1.Part) -> Bool {
  if s.exploded() {
    return false
  }
  if s.via >= 0 && s.via < s.tracks.length() {
    let t = s.tracks[s.via]
    return (p.x - t.x).abs() <= p.w / 2 && (p.y - t.y).abs() <= p.h / 2
  }
  p.id == s.selection && s.pin != ""
}

///|
fn Brush::assembly(b : Brush) -> Unit {
  let s = b.scene
  let q = b.lens
  let z = s.height()
  let list = s.packages(q)
  b.plane(z)
  if !s.exploded() {
    for part in list {
      if s.see_through(part) {
        continue
      }
      let delta = (part.height / 5).min(1300)
      b.box(
        part.x + delta / 3,
        part.y + delta,
        part.w + 250,
        part.h + 320,
        "#06191456",
        r=200,
      )
    }
  }
  for part in list {
    if s.see_through(part) {
      put(b.ctx, "globalAlpha", 0.12)
      b.package_body(part, z)
      put(b.ctx, "globalAlpha", 1)
    } else {
      b.package_body(part, z)
    }
  }
  if s.som && !s.rear {
    let offset = z + 1500
    b.solid(
      36500,
      63000,
      50000,
      68000,
      offset,
      offset + 1600,
      "#174e48",
      "#112c31",
    )
    b.solid(
      36500,
      59500,
      23000,
      23000,
      offset + 1600,
      offset + 3500,
      "#262f39",
      "#15171a",
    )
    b.word(36500, 59500, 2300, "RK3588", "#bbc9cf", 19000)
    b.plane(offset + 1600)
    b.word(36500, 85000, 2100, "FET3588-C", "#f8ebcd", 31000)
    for x in [13500, 59500] {
      for y in [31000, 95000] {
        b.dot(x, y, 1800, "#dfb961")
        b.dot(x, y, 1050, "#14212d")
      }
    }
  }
}

///|
fn Brush::marks(b : Brush) -> Unit {
  let s = b.scene
  let layer = s.planes().last().unwrap()
  let z = s.surface(layer)
  let has = s.populated()
  let current = s.parts.iter().find_first(part => part.id == s.selection)
  if s.labels && !has && b.lens.scale > 0.021 {
    b.plane(z)
    for p in s.parts {
      for a in p.pads {
        if !pin_side(p, layer, a) ||
          a.drill > 0 ||
          a.w.to_double() * b.lens.scale < 22 ||
          a.h.to_double() * b.lens.scale < 13 {
          continue
        }
        let size = (13.0 / b.lens.scale).to_int().min(a.h / 2)
        let two = a.net != "" && a.h >= size * 3 && a.w > size * 3
        let color = if s.mask || s.paste || (a.net != "" && s.net == a.net) {
          "#2c2217"
        } else {
          "#131e2c"
        }
        b.word(
          a.x,
          a.y - (if two { size * 3 / 5 } else { 0 }),
          size,
          a.id,
          color,
          a.w * 4 / 5,
        )
        if two {
          b.word(a.x, a.y + size * 3 / 5, size, a.net, color, a.w * 4 / 5)
        }
      }
    }
  }
  if s.labels && (layer == 0 || layer == 5) {
    for part in s.parts {
      if @opt.rear(part) != (layer == 5) ||
        part.w.to_double() * b.lens.scale < 27 {
        continue
      }
      b.plane(if has { s.height() + part.height.to_double() } else { z })
      let size = (12.0 / b.lens.scale).to_int().min(1200)
      let y = if has { part.y } else { part.y - part.h / 2 - size }
      b.box(
        part.x,
        y,
        part.w.min(size * 5),
        size * 13 / 10,
        "#081521c9",
        r=size / 6,
      )
      b.word(part.x, y, size, part.id, "#f6fbff", part.w.min(size * 9 / 2))
    }
  }
  if current is Some(part) {
    let same_side = @opt.rear(part) == (layer == 5) &&
      (layer == 5 || layer == 0)
    if same_side && s.via < 0 {
      b.plane(
        if has && mounted(part) {
          s.height() + part.height.to_double()
        } else {
          z
        },
      )
      b.outline(part.x, part.y, part.w, part.h, "#efffa0")
    }
    if s.via < 0 &&
      part.pads.iter().find_first(a => a.id == s.pin) is Some(a) &&
      pin_side(part, layer, a) {
      b.plane(z)
      if a.w == a.h && rounded_land(part, a) {
        b.target(a.x, a.y, a.w, a.h)
      } else {
        b.outline(a.x, a.y, a.w, a.h, "#fff7ba")
      }
    }
  }
  if s.via >= 0 && s.via < s.tracks.length() {
    let hole = s.tracks[s.via]
    let planes = s.planes().filter(i => s.drilled(s.via, i))
    if planes.is_empty() {
      return
    }
    if s.exploded() {
      let z = s.surface(planes.last().unwrap())
      b.plane(z)
      let (u, v) = b.lens.point(
        hole.x.to_double(),
        hole.y.to_double(),
        s.surface(planes[0]),
      )
      let (x, y) = b.lens.unproject(u, v, z)
      b.wire(
        hole.x,
        hole.y,
        x.to_int(),
        y.to_int(),
        (2.0 / b.lens.scale).to_int(),
        "#ffe98b",
      )
    }
    for l in planes {
      b.plane(s.surface(l))
      b.target(hole.x, hole.y, hole.width, hole.width)
    }
  }
}

///|
/// Cache only unselected physical sheets at fit scale. At high zoom draw
/// vector geometry again so a pad or slot is not a magnified bitmap.
fn Brush::sheet(b : Brush, i : Int32, cache : Map[Int32, V]) -> Unit {
  let z = b.scene.surface(i)
  let thin = if b.scene.exploded() {
    thickness[2 * i + 1]
  } else {
    depth(thickness.length())
  }
  b.solid(
    61000,
    b.scene.board_h / 2,
    122000,
    b.scene.board_h,
    z - thin,
    z,
    "#0d1522",
    "#775938",
  )
  if b.lens.scale > 0.022 {
    b.foil(i)
  } else {
    let source = cache.get_or_init(i, fn() {
      if !b.scene.exploded() && cache.length() >= 2 {
        cache.clear()
      }
      let surface = c(g("document"), "createElement", [v("canvas")])
      let scale = if b.scene.exploded() { 12 } else { 20 }
      put(surface, "width", 122 * scale)
      put(surface, "height", (b.scene.board_h * scale + 999) / 1000)
      let k = scale.to_double() / 1000
      let screen = Brush::{
        ..b,
        ctx: c(surface, "getContext", [v("2d")]),
        lens: { a: k, b: 0, c: 0, d: k, e: 0, f: 0, rise: 0, scale: k, },
        ratio: 1,
      }
      screen.plane(0)
      screen.foil(i)
      surface
    })
    run(b.ctx, "drawImage", [source, v(0), v(0), v(122000), v(b.scene.board_h)])
  }
  b.highlight(i)
  if b.scene.exploded() {
    b.word(6500, 106000, 3600, "L" + (i + 1).to_string(), "#ffffff", 9200)
  }
}

///|
fn Brush::draw(b : Brush, cache : Map[Int32, V]) -> Unit {
  // The far assembly is seen from the solder side. Expose its contacts.
  if b.scene.exploded() && b.scene.populated() {
    let other = Scene::{ ..b.scene, rear: !b.scene.rear, }
    let z = b.scene.far_mount()
    for p in other.packages(b.lens) {
      let ceramic = family(p) == "Capacitor"
      b.solid(
        p.x,
        p.y,
        p.w,
        p.h,
        z - p.height.to_double(),
        z,
        if ceramic {
          "#b69368"
        } else {
          "#434b56"
        },
        "#1a2532",
      )
      for a in p.pads {
        if np(p, a) {
          continue
        }
        if a.drill > 0 {
          b.dot(a.x, a.y, a.drill / 3, "#dab060")
        } else {
          b.land(p, a, 0, "#c8d0d2")
        }
      }
    }
  }
  for i in b.scene.planes() {
    b.sheet(i, cache)
  }
  if b.scene.populated() {
    b.assembly()
  }
  b.marks()
}

///|
priv enum Target {
  Module
  Part(String)
  Pin(String)
  Net(String)
  Hole(Int32)
  Face(Int32)
  Empty
}

///|
fn Scene::hit(s : Scene, q : Projection, x : Double, y : Double) -> Target {
  if s.populated() {
    if s.som && !s.rear {
      let (u, v) = q.unproject(x, y, s.height() + 3100)
      if (u - 36500).abs() <= 25000 && (v - 63000).abs() <= 34000 {
        return Module
      }
    }
    let parts = s.packages(q)
    parts.rev_in_place()
    for part in parts {
      if s.see_through(part) {
        continue
      }
      let (a, b) = q.unproject(x, y, s.height() + part.height.to_double())
      if (a - part.x.to_double()).abs() <= part.w.to_double() / 2 &&
        (b - part.y.to_double()).abs() <= part.h.to_double() / 2 {
        return Part(part.id)
      }
    }
  }
  let sheets = s.planes()
  sheets.rev_in_place()
  for i in sheets {
    let (u, w) = q.unproject(x, y, s.surface(i))
    if u < 0 || u > 122000 || w < 0 || w > s.board_h.to_double() {
      continue
    }
    let reach = (3.0 / q.scale).min(390)
    let mut gap = reach
    let mut best = Empty
    for j, t in s.tracks {
      if t.layer == "via" && s.drilled(j, i) {
        let d = dist(t, u, w) - t.width.to_double() / 2
        if d < gap {
          best = Hole(j)
          gap = d
        }
      }
    }
    if best is Hole(_) && gap <= 0 {
      return best
    }
    for part in s.parts {
      for a in part.pads {
        if !pin_side(part, i, a) {
          continue
        }
        let distance = land_distance(part, a, u, w)
        if distance < gap {
          best = Pin(part.id + ":" + a.id)
          gap = distance
        }
      }
    }
    if !(best is Empty) && gap <= 0 {
      return best
    }
    for t in s.tracks {
      if t.layer != foils[i] {
        continue
      }
      let d = dist(t, u, w) - t.width.to_double() / 2
      if d < gap {
        best = Net(t.net)
        gap = d
      }
    }
    if !(best is Empty) {
      return best
    }
    if s.exploded() {
      return Face(i)
    }
    break
  }
  if s.exploded() && s.populated() {
    let (a, b) = q.unproject(x, y, s.far_mount())
    for p in s.parts {
      if @opt.rear(p) != s.rear &&
        mounted(p) &&
        (a - p.x.to_double()).abs() <= p.w.to_double() / 2 &&
        (b - p.y.to_double()).abs() <= p.h.to_double() / 2 {
        return Part(p.id)
      }
    }
  }
  Empty
}
