///|
priv struct Cell {
  name : String
  parts : Array[@t1.Part]
  tracks : Array[@t1.Track]
  dx : Int32
  dy : Int32
  turns : Int32
}

///|
fn cell_move(c : Cell, dx : Int32, dy : Int32, turns : Int32) -> Cell {
  {
    ..c,
    dx,
    dy,
    turns,
    parts: c.parts.map(p => @opt.place(p, p.x + dx, p.y + dy, turns~)),
    tracks: c.tracks.map(t => {
      ..t,
      x: t.x + dx,
      y: t.y + dy,
      u: t.u + dx,
      v: t.v + dy,
    }),
  }
}

///|
fn side_of(t : @t1.Track, x : Int32, y : Int32) -> Double {
  (t.u - t.x).to_double() * (y - t.y).to_double() -
  (t.v - t.y).to_double() * (x - t.x).to_double()
}

///|
fn foreign_touch(
  a : @t1.Track,
  b : @t1.Track,
  clearance~ : Int32 = 105,
) -> Bool {
  let holes = a.layer == "via" && b.layer == "via"
  if (a.layer != b.layer && a.layer != "via" && b.layer != "via") ||
    (a.net == b.net && !holes) {
    return false
  }
  let d = (a.width + b.width) / 2 + clearance
  if a.x.max(a.u) + d <= b.x.min(b.u) ||
    b.x.max(b.u) + d <= a.x.min(a.u) ||
    a.y.max(a.v) + d <= b.y.min(b.v) ||
    b.y.max(b.v) + d <= a.y.min(a.v) {
    return false
  }
  (
    side_of(a, b.x, b.y) * side_of(a, b.u, b.v) < 0 &&
    side_of(b, a.x, a.y) * side_of(b, a.u, a.v) < 0
  ) ||
  to_segment(a, b.x, b.y) < d.to_double() ||
  to_segment(a, b.u, b.v) < d.to_double() ||
  to_segment(b, a.x, a.y) < d.to_double() ||
  to_segment(b, a.u, a.v) < d.to_double()
}

///|
fn copper_on_body(
  p : @t1.Part,
  t : @t1.Track,
  clearance~ : Int32 = 110,
  rounded~ : Bool = false,
) -> Bool {
  let layer = if @opt.rear(p) { "B.Cu" } else { "F.Cu" }
  let reach = t.width / 2 + clearance
  if t.x.max(t.u) + reach + 2500 < p.x - p.w / 2 ||
    t.x.min(t.u) - reach - 2500 > p.x + p.w / 2 ||
    t.y.max(t.v) + reach + 2500 < p.y - p.h / 2 ||
    t.y.min(t.v) - reach - 2500 > p.y + p.h / 2 {
    return false
  }
  for a in p.pads {
    if (t.layer != layer && t.layer != "via" && a.drill == 0) ||
      (a.net == t.net && t.layer != "via") {
      continue
    }
    let w = a.w / 2 + reach
    let h = a.h / 2 + reach
    if t.x.max(t.u) <= a.x - w ||
      t.x.min(t.u) >= a.x + w ||
      t.y.max(t.v) <= a.y - h ||
      t.y.min(t.v) >= a.y + h {
      continue
    }
    if t.layer == "via" {
      if i_land_gap(p, a, t.x, t.y) < reach.to_double() {
        return true
      }
    } else if side_of(t, a.x, a.y).abs() <
      (t.v - t.y).abs().to_double() * w.to_double() +
      (t.u - t.x).abs().to_double() * h.to_double() {
      if rounded &&
        p.footprint != "FTG256" &&
        i_land_gap(p, a, t.x, t.y) >= reach.to_double() &&
        i_land_gap(p, a, t.u, t.v) >= reach.to_double() &&
        side_of(t, a.x, a.y).abs() >
        (t.v - t.y).abs().to_double() * (a.w / 2).to_double() +
        (t.u - t.x).abs().to_double() * (a.h / 2).to_double() &&
        [-1, 1].all(i => {
          [-1, 1].all(j => {
            to_segment(t, a.x + i * a.w / 2, a.y + j * a.h / 2) >=
            reach.to_double()
          })
        }) {
        continue
      }
      return true
    }
  }
  false
}

///|
fn cells_clash(c : Cell, other : Cell) -> Bool {
  for p in c.parts {
    for q in other.parts {
      if !r_box(p.x, p.y, p.w + 4000, p.h + 4000, q.x, q.y, q.w, q.h) {
        continue
      }
      if @opt.rear(p) == @opt.rear(q) ||
        p.group == "Mount" ||
        q.group == "Mount" {
        let gap = if p.height > 3000 && q.height > 3000 { 1500 } else { 250 }
        if r_box(p.x, p.y, p.w + 2 * gap, p.h + 2 * gap, q.x, q.y, q.w, q.h) {
          return true
        }
      }
      for a in p.pads {
        for b in q.pads {
          if a.drill == 0 && b.drill == 0 && @opt.rear(p) != @opt.rear(q) {
            continue
          }
          if r_box(a.x, a.y, a.w + 400, a.h + 400, b.x, b.y, b.w, b.h) {
            return true
          }
        }
      }
    }
    if other.tracks.any(t => copper_on_body(p, t)) {
      return true
    }
  }
  for t in c.tracks {
    if other.parts.any(p => copper_on_body(p, t)) ||
      other.tracks.any(s => foreign_touch(t, s)) {
      return true
    }
  }
  false
}
