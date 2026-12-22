///|
/// Mechanical constraints retain their coordinates. Everything else is
/// expressed in local pad coordinates, regardless of the original origin.
pub fn blind(parts : Array[@t1.Part], fixed : Array[String]) -> Array[@t1.Part] {
  let input = parts.map(p => {
    if fixed.contains(p.id) {
      p
    } else {
      @opt.place(p, 0, 0)
    }
  })
  input.sort_by((a, b) => a.id.compare(b.id))
  input
}

///|
fn fits_site(
  p : @t1.Part,
  x : Int32,
  y : Int32,
  placed : Array[@t1.Part],
  space : Int32,
) -> Bool {
  for a in placed {
    if a.id == p.id ||
      (a.x - x).abs() * 2 >= a.w + p.w + 2 * space ||
      (a.y - y).abs() * 2 >= a.h + p.h + 2 * space {
      continue
    }
    if @opt.rear(p) == @opt.rear(a) ||
      p.pads.any(t => t.drill > 0) ||
      a.pads.any(t => {
        t.drill > 0 &&
        (t.x - x).abs() * 2 < t.w + p.w + 2 * space &&
        (t.y - y).abs() * 2 < t.h + p.h + 2 * space
      }) {
      return false
    }
  }
  true
}

///|
/// A net with 100 loads must not pull every part to the rail centroid.
/// Weight sparse neighbours and use a local terminal on dense supply nets.
fn site(
  p : @t1.Part,
  placed : Array[@t1.Part],
  degree : Map[String, Int32],
  w : Int32,
  h : Int32,
  refine : Bool,
  space : Int32,
) -> @t1.Part raise {
  let targets : Array[(Int32, Int32, Int32, Int32, Int32)] = []
  for a in p.pads {
    if a.net == "" || a.net == "GND" {
      continue
    }
    let fan = degree[a.net]
    let mut best = 999999
    let mut nearest = (0, 0)
    for q in placed {
      if p.id == q.id {
        continue
      }
      for b in q.pads {
        if b.net != a.net {
          continue
        }
        if refine && fan > 6 {
          let dist = (b.x - p.x).abs() +
            (b.y - p.y).abs() +
            (if q.id.has_prefix("U") { 0 } else { 4000 })
          if dist < best {
            best = dist
            nearest = (b.x, b.y)
          }
        } else {
          targets.push(
            (a.x - p.x, a.y - p.y, b.x, b.y, if refine { 24 / fan } else { 1 }),
          )
        }
      }
    }
    if best < 999999 {
      targets.push((a.x - p.x, a.y - p.y, nearest.0, nearest.1, 1))
    }
  }
  let mut result = None
  let mut score = 1.0e30
  for sign in (if refine { [1, -1] } else { [1] }) {
    let mut cx = 0
    let mut cy = 0
    let mut weight = 0
    for (dx, dy, x, y, k) in targets {
      cx += (x - sign * dx) * k
      cy += (y - sign * dy) * k
      weight += k
    }
    let x0 = if weight == 0 { w / 2 } else { cx / weight }
    let y0 = if weight == 0 { h / 2 } else { cy / weight }
    let mut stop = w.max(h) / 400
    fn attempt(x : Int32, y : Int32, r : Int32) -> Unit {
      if x < p.w / 2 + 1200 ||
        y < p.h / 2 + 1200 ||
        x > w - p.w / 2 - 1200 ||
        y > h - p.h / 2 - 1200 {
        return
      }
      if !fits_site(p, x, y, placed, space) {
        return
      }
      let mut cost = 0.0
      for (dx, dy, u, v, k) in targets {
        cost += k.to_double() *
          @opt.distance(x + sign * dx, y + sign * dy, u, v)
      }
      if cost < score {
        score = cost
        result = Some((x, y, sign))
      }
      stop = stop.min(r + 2)
    }
    if refine && (p.x, p.y) != (0, 0) {
      attempt(p.x, p.y, stop)
    }
    for r = 0; r <= stop; r = r + 1 {
      for i in -r..<=r {
        for j in [-r, r] {
          attempt(x0 + i * 400, y0 + j * 400, r)
          attempt(x0 + j * 400, y0 + i * 400, r)
        }
      }
    }
  }
  guard result is Some((x, y, sign)) else { fail("No legal site for " + p.id) }
  @opt.place(p, x, y, turns=if sign == 1 { 0 } else { 2 })
}

///|
/// Deterministic cold start. No carrier-specific reference locations or
/// running order. Revisit sites once the other ends of each net exist.
pub fn netplace(
  input : Array[@t1.Part],
  fixed : Array[String],
  w : Int32,
  h : Int32,
  passes~ : Int32 = 0,
  space~ : Int32 = 300,
) -> Array[@t1.Part] raise {
  let parts = blind(input, fixed)
  let placed = parts.filter(p => fixed.contains(p.id))
  let free = parts.filter(p => !fixed.contains(p.id))
  let degree : Map[String, Int32] = Map([])
  for p in parts {
    for a in p.pads {
      degree[a.net] = degree.get(a.net).unwrap_or(0) + 1
    }
  }
  free.sort_by((a, b) => {
    (b.pads.length(), b.w + b.h).compare((a.pads.length(), a.w + a.h))
  })
  for p in free {
    placed.push(site(p, placed, degree, w, h, false, space))
  }
  for _ in 0..<passes {
    for i in (placed.length() - free.length())..<placed.length() {
      placed[i] = site(placed[i], placed, degree, w, h, true, space)
    }
  }
  placed.sort_by((a, b) => a.id.compare(b.id))
  placed
}

///|
pub fn spans(parts : Array[@t1.Part]) -> Map[String, Double] {
  let box : Map[String, (Int32, Int32, Int32, Int32)] = Map([])
  for p in parts {
    for a in p.pads {
      if a.net == "" {
        continue
      }
      let (x, y, u, v) = box.get(a.net).unwrap_or((a.x, a.y, a.x, a.y))
      box[a.net] = (x.min(a.x), y.min(a.y), u.max(a.x), v.max(a.y))
    }
  }
  let lengths = Map([])
  for k, (x, y, u, v) in box {
    lengths[k] = (u - x + v - y).to_double() / 1000
  }
  lengths
}
