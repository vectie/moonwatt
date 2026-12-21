///|
/// Socket-specific breakout candidates for the two overlapping USB pin
/// rows. These are actual raster centre lines in the unchanged Rev T
/// footprints. Test against all occupied layers, drill and return masks.
fn UField::escape_ok(u : UField, t : @t1.Track) -> Bool {
  let s = u.engine
  let g = s.g
  if t.layer == "via" {
    let k = r_cell(t.x, t.y, 0)
    return !g.drill[k] && s.returns[k] && s.use_count[k + 4 * RC] == 0
  }
  let id = g.owners[t.net]
  u_cells(t).all(k => {
    s_usable(k) && (g.mask[k] == 0 || g.mask[k] == id) && s.use_count[k] == 0
  })
}

///|
fn u_poly(
  out : Array[@t1.Track],
  name : String,
  layer : String,
  pts : Array[XY],
) -> Unit {
  for i in 1..<pts.length() {
    let (x, y) = pts[i - 1]
    let (u, v) = pts[i]
    if (x, y) != (u, v) {
      out.push({ net: name, layer, x, y, u, v, width: 120, })
    }
  }
}

///|
fn UField::exits(
  u : UField,
  root : String,
  bank : Map[String, Array[@t1.Track]],
) -> Array[Array[@t1.Track]] {
  let n = root + "_N"
  let held = bank[n]
  let result = []
  if root == "SERVICE" {
    // J34. Split near B7 and approach A7 from the outside of the two pads.
    let rest = held.filter(t => t.layer != "F.Cu" || t.y >= 63040)
    for dx in [-160, -80, 0, 80, 160, 240] {
      for gap in [320, 400, 480] {
        let wall = 8800 + dx
        let outer = wall + gap
        let path = []
        u_poly(path, n, "F.Cu", [(6800, 54320), (7520, 54320), (7760, 54560)])
        u_poly(path, n, "F.Cu", [(7520, 54320), (7680, 54320), (7920, 54080)])
        u_poly(path, n, "F.Cu", [
          (7760, 54560),
          (wall - 560, 54560),
          (wall, 55120),
          (wall, 55200),
          (wall - 160, 55360),
          (6800, 55360),
        ])
        u_poly(path, n, "F.Cu", [
          (7760, 54560),
          (8000, 54320),
          (outer - 800, 54320),
          (outer, 55120),
          (outer, 63040 - (16080 - outer)),
          (16080, 63040),
        ])
        if path.all(t => u.escape_ok(t)) {
          result.push(rest + path)
        }
      }
    }
  } else if root == "TYPEC0_OTG" {
    // J33. Join the L3 trunk to the B.Cu link between the two
    // through vias rather than feeding the B7 contact through A7.
    let rest = held.filter(t => {
      !((t.layer == "F.Cu" && t.y == 69360 && (t.u == 7360 || t.u == 7680)) ||
      (t.layer == "via" && t.x == 7680 && t.y == 69680) ||
      (t.layer == "In2.Cu" && t.y > 66720) ||
      (t.layer == "B.Cu" && t.x == 8400 && t.y == 69760))
    })
    for i in 0..<=10 {
      let x = 7040 + 80 * i
      for j in 0..<=9 {
        let y = 69760 - 80 * j
        let via = @t1.Track::{
          net: n,
          layer: "via",
          x,
          y,
          u: x,
          v: y,
          width: 400,
        }
        if !u.escape_ok(via) {
          continue
        }
        let path = [via]
        u_poly(path, n, "In2.Cu", [
          (7440, 66720),
          (7440, y - (x - 7440).abs()),
          (x, y),
        ])
        u_poly(path, n, "B.Cu", [(x, y), (x, 69760)])
        u_poly(path, n, "B.Cu", [(8400, 69760), (x, 69760), (7040, 69760)])
        if path.all(t => u.escape_ok(t)) {
          result.push(rest + path)
        }
      }
    }
  }
  result
}

///|
/// J34 has space on the common P run between the CC escape and J33.
/// Move the diagonal in the available window before the two contact
/// arms diverge. All candidates have the same four 45 degree bends.
fn UField::service_arm(
  u : UField,
  ts : Array[@t1.Track],
) -> Array[Array[@t1.Track]] {
  let rest = ts.filter(t => {
    !((t.x, t.y) == (8480, 55760) && (t.u, t.v) == (15760, 63040))
  })
  let out = []
  if rest.length() == ts.length() {
    return out
  }
  for x in [9360, 9520, 9680, 9840] {
    let y = 55760 + x - 8480
    for d in [1440, 1600, 1760, 1920, 2080, 2240] {
      let path = []
      u_poly(path, "SERVICE_P", "F.Cu", [
        (8480, 55760),
        (x, y),
        (x, y + d),
        (x + 400, y + d + 400),
        (x + d + 400, y + d + 400),
        (15760, 63040),
      ])
      if path.all(t => u.escape_ok(t)) {
        out.push(rest + path)
      }
    }
  }
  out
}
