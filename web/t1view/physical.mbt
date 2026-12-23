///|
/// Scene coordinates use micrometres with the same top datum as the PCB.
pub(all) struct Scene {
  board_h : Int32
  legend : String
  parts : Array[@t1.Part]
  tracks : Array[@t1.Track]
  bores : Map[Int32, (Int32, Int32)]
  fills : Array[(String, String, String)]
  face : Int32
  rear : Bool
  assembly : Bool
  spread : Int32
  mask : Bool
  silk : Bool
  paste : Bool
  bodies : Bool
  labels : Bool
  som : Bool
  selection : String
  pin : String
  net : String
  via : Int32
}

///|
pub let foils : Array[String] = [
  "F.Cu", "In1.Cu", "In2.Cu", "In3.Cu", "In4.Cu", "B.Cu",
]

///|
pub let palette : Array[String] = [
  "#fa6154", "#e2b344", "#44ccc2", "#ad90f8", "#7eaf5a", "#539afc",
]

///|
/// Rev U source stack from k_stack. Keep copper starts, cores and both mask films.
let thickness : Array[Double] = [
  30.48, 35, 99.4, 15.2, 550, 15.2, 108.8, 15.2, 550, 15.2, 99.4, 35, 30.48,
]

///|
pub fn depth(i : Int32) -> Double {
  let mut z = 0.0
  for j in 0..<i {
    z += thickness[j]
  }
  z
}

///|
pub fn foil_z(layer : Int32) -> Double {
  depth(1 + layer * 2) + thickness[1 + layer * 2] / 2
}

///|
fn mounted(p : @t1.Part) -> Bool {
  p.fit != "BARE" && p.fit != "DNP" && p.height > 0
}

///|
fn np(p : @t1.Part, a : @t1.Pad) -> Bool {
  p.footprint == "NPTH" || a.id.has_prefix("NP")
}

///|
fn drill(p : @t1.Part, a : @t1.Pad) -> (Int32, Int32) {
  if a.drill == 0 || a.w == a.h {
    return (a.drill, a.drill)
  }
  let major = if p.id == "J35" { 2500 } else { a.w.max(a.h) - 400 }
  if a.w > a.h {
    (major, a.drill)
  } else {
    (a.drill, major)
  }
}

///|
fn silks(
  parts : Array[@t1.Part],
  legend~ : String = "T1 / U",
) -> Array[(Int32, Int32, String)] {
  let print = [(18600, 7800, legend), (96500, 91600, "+ IN12 -")]
  for part in parts {
    if part.id == "J1" {
      print.push((part.x + 1700, part.y - 4000, "+ SOM12 -"))
    }
    if part.id.has_prefix("J") && part.group.has_prefix("CAN") {
      print.push(
        (
          part.x,
          part.y - 4700,
          part.group +
          (if part.pads[0].x > part.x { " G H L" } else { " L H G" }),
        ),
      )
    }
  }
  print
}

///|
fn film(p : @t1.Part, a : @t1.Pad, paste : Bool) -> Bool {
  !paste || (a.drill == 0 && mounted(p))
}

///|
fn custom(p : @t1.Part, a : @t1.Pad) -> Bool {
  p.id == "U23" && a.id == "57"
}

///|
fn pin_side(p : @t1.Part, i : Int32, a : @t1.Pad) -> Bool {
  a.drill > 0 || (if @opt.rear(p) { i == 5 } else { i == 0 })
}

///|
fn dist(t : @t1.Track, x : Double, y : Double) -> Double {
  let dx = (t.u - t.x).to_double()
  let dy = (t.v - t.y).to_double()
  let a = x - t.x.to_double()
  let b = y - t.y.to_double()
  let r = ((a * dx + b * dy) / (dx * dx + dy * dy).max(1)).clamp(min=0, max=1)
  let ex = a - dx * r
  let ey = b - dy * r
  (ex * ex + ey * ey).sqrt()
}

///|
fn rounded_land(p : @t1.Part, a : @t1.Pad) -> Bool {
  p.footprint == "FTG256" ||
  (
    a.drill > 0 &&
    (a.w != a.h || a.id != p.pads[0].id || p.id == "J3" || np(p, a))
  )
}

///|
/// Signed distance to the pad boundary, including circular and oval ends.
fn land_distance(p : @t1.Part, a : @t1.Pad, x : Double, y : Double) -> Double {
  let r = if rounded_land(p, a) { a.w.min(a.h).to_double() / 2 } else { 0.0 }
  let dx = (x - a.x.to_double()).abs() - a.w.to_double() / 2 + r
  let dy = (y - a.y.to_double()).abs() - a.h.to_double() / 2 + r
  if dx <= 0 || dy <= 0 {
    dx.max(dy) - r
  } else {
    (dx * dx + dy * dy).sqrt() - r
  }
}

///|
/// Trace and land contacts are checked against the via disc. Query the actual
/// same-net refill separately, never the unfilled zone bounding polygon.
pub fn contacts(
  parts : Array[@t1.Part],
  tracks : Array[@t1.Track],
  via : @t1.Track,
  planes : (String, Int32, Int32) -> Bool,
) -> Array[String] {
  let rad = via.width.to_double() / 2
  Array::makei(6, fn(i) {
    let layer = foils[i]
    let trace = tracks.any(t => {
      t.net == via.net &&
      t.layer == layer &&
      dist(t, via.x.to_double(), via.y.to_double()) <=
      rad + t.width.to_double() / 2
    })
    let pad = parts.any(p => {
      p.pads.any(a => {
        if a.net != via.net || np(p, a) || !pin_side(p, i, a) {
          return false
        }
        land_distance(p, a, via.x.to_double(), via.y.to_double()) <= rad
      })
    })
    let fill = planes(layer, via.x, via.y)
    let kinds = []
    if trace {
      kinds.push("Trace")
    }
    if pad {
      kinds.push("Pad")
    }
    if fill {
      kinds.push("Fill")
    }
    kinds.join(" + ")
  })
}

///|
priv struct Camera {
  mut yaw : Double
  mut tilt : Double
  mut zoom : Double
  mut pan_x : Double
  mut pan_y : Double
}

///|
fn Camera::new() -> Camera {
  { yaw: 0, tilt: 0.36, zoom: 1, pan_x: 0, pan_y: 0, }
}

///|
priv struct Projection {
  a : Double
  b : Double
  c : Double
  d : Double
  e : Double
  f : Double
  rise : Double
  scale : Double
}

///|
fn Projection::point(
  s : Projection,
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double) {
  (s.a * x + s.c * y + s.e, s.b * x + s.d * y + s.f - z * s.rise)
}

///|
fn Projection::unproject(
  s : Projection,
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double) {
  let dx = x - s.e
  let dy = y - s.f + z * s.rise
  let k = s.a * s.d - s.b * s.c
  ((s.d * dx - s.c * dy) / k, (s.a * dy - s.b * dx) / k)
}

///|
fn Scene::exploded(s : Scene) -> Bool {
  s.assembly && s.spread > 0
}

///|
fn Scene::surface(s : Scene, i : Int32) -> Double {
  if !s.exploded() {
    return 0
  }
  let k = if s.rear { i - 5 } else { -i }
  k.to_double() * s.spread.to_double() * 310 +
  (if s.rear { foil_z(i) - foil_z(5) } else { foil_z(0) - foil_z(i) })
}

///|
fn Scene::height(s : Scene) -> Double {
  if s.exploded() {
    s.spread.to_double() * 175
  } else {
    0
  }
}

///|
fn Scene::far_mount(s : Scene) -> Double {
  s.surface(if s.rear { 0 } else { 5 }) - s.height()
}

///|
fn Scene::planes(s : Scene) -> Array[Int32] {
  if !s.exploded() {
    return [if s.assembly { if s.rear { 5 } else { 0 } } else { s.face }]
  }
  if s.rear {
    [0, 1, 2, 3, 4, 5].filter(i => i <= s.face)
  } else {
    [5, 4, 3, 2, 1, 0].filter(i => i >= s.face)
  }
}

///|
fn Scene::project(
  s : Scene,
  cam : Camera,
  w : Double,
  h : Double,
) -> Projection {
  let yaw = if s.assembly { cam.yaw } else { 0.0 }
  let tilt = if s.assembly { cam.tilt } else { 0.0 }
  let mirror = if s.assembly && s.rear { -1.0 } else { 1.0 }
  let u = @math.cos(yaw)
  let t = @math.sin(yaw)
  let k = @math.cos(tilt)
  let z = @math.sin(tilt)
  let planes = s.planes()
  let hi = s.surface(planes.last().unwrap()) +
    (if s.bodies && s.assembly && (!s.exploded() || planes.length() == 6) {
      s.height() + 14500
    } else {
      1600
    })
  let lo = if s.exploded() && s.populated() {
    s.far_mount() - 14500
  } else {
    s.surface(planes[0]) - 1600
  }
  let width = 122000.0 * u.abs() + s.board_h.to_double() * t.abs()
  let height = (s.board_h.to_double() * u.abs() + 122000.0 * t.abs()) * k +
    (hi - lo) * z
  let scale = (w / width).min(h / height) * 0.91 * cam.zoom
  let a = scale * u * mirror
  let b = scale * t * k * mirror
  let c = -scale * t
  let d = scale * u * k
  let rise = z * scale
  let e = w / 2 + cam.pan_x - 61000.0 * a - s.board_h.to_double() / 2 * c
  let f = h / 2 +
    cam.pan_y -
    61000.0 * b -
    s.board_h.to_double() / 2 * d +
    rise * (lo + hi) / 2
  { a, b, c, d, e, f, rise, scale, }
}

///|
/// Bore bounds are zero-based, inclusive foil indices. Unlisted holes
/// retain the through-via convention used by the earlier boards.
fn Scene::drilled(s : Scene, index : Int32, foil : Int32) -> Bool {
  match s.bores.get(index) {
    Some((lo, hi)) => foil >= lo && foil <= hi
    None => true
  }
}
