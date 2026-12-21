///|
fn dense_planes(rev : String) -> Array[@t1.Zone] {
  if rev == "S" || rev == "T" {
    return s_planes(dense_planes("R"))
  }
  // Keep FP18 north of the wider LP0 launch. With overlapping zones,
  // refilling the same outlines can change the usable FP10 cross-section.
  if rev == "J" ||
    rev == "K" ||
    rev == "L" ||
    rev == "M" ||
    rev == "N" ||
    rev == "O" ||
    rev == "P" ||
    rev == "Q" ||
    rev == "R" {
    return @opt.i_planes().map(z => {
      if z.net != "FP18" && z.net != "FP10" {
        return z
      }
      {
        ..z,
        polygon: z.polygon.map(pt => {
          match (z.net, pt) {
            (_, (82900, y)) => (82200, y)
            (_, (83100, y)) => (82400, y)
            ("FP10", (77300, y)) => (78800, y)
            ("FP18", (77800, 40500)) => (79200, 40500)
            ("FP18", (77800, 33700)) => (79200, 33000)
            ("FP18", (74000, 33700)) => (74000, 33000)
            _ => pt
          }
        }),
      }
    })
  }
  if rev == "I" {
    return @opt.i_planes()
  }
  if rev == "H" {
    @opt.h_planes()
  } else {
    @opt.d_planes()
  }
}

///|
/// VIO now has its own inner region. Retain direct capacitor paths for both
/// translators. All front / rear signal traces are immutable obstacles.
fn h_seed(ps : Array[@t1.Part], seed : Array[@t1.Track]) -> Router {
  let ts = seed.filter(t => {
    t.net != "VIO" && !(t.net == "FP10" && t.u == 85000 && t.v == 15800)
  })
  let r : Router = {
    parts: ps,
    width: @opt.D_WIDTH,
    height: @opt.D_HEIGHT,
    mode: 7,
    traces: ts,
    pads: Map([]),
  }
  r.path(
    "FP10",
    "B.Cu",
    [(83000, 15800), (83400, 15800), (83600, 16000)],
    w=220,
  )
  for
    points in [
      [(62800, 69700), (63650, 69700)],
      [(65600, 69550), (65600, 68850)],
      [(68400, 70500), (69450, 70500)],
      [(62800, 76700), (62950, 76550), (65600, 76550)],
      [(63800, 81000), (63800, 79850)],
      [(66200, 83400), (67800, 83400)],
      [(67000, 83400), (67000, 82600)],
    ] {
    r.path("VIO", "F.Cu", points, w=240)
  }
  for
    pt in [
      (63650, 69700),
      (65600, 68850),
      (69450, 70500),
      (63850, 76550),
      (63800, 79850),
      (67000, 82600),
    ] {
    r.via("VIO", pt)
  }
  r.path("VIO", "B.Cu", [(63650, 69700), (64750, 69700), (65600, 68850)], w=240)
  r
}

///|
fn refine_h(ps : Array[@t1.Part], seed : Array[@t1.Track]) -> Array[@t1.Track] {
  let (backward, first) = h_trials()[H_SELECTED]
  h_trial(ps, seed, backward, first)
}

///|
fn h_trial(
  ps : Array[@t1.Part],
  seed : Array[@t1.Track],
  reverse : Bool,
  angle : Int32,
) -> Array[@t1.Track] {
  let r = h_seed(ps, seed)
  fn measure(ts : Array[@t1.Track]) -> Double {
    @opt.measure(ps, ts, @opt.D_WIDTH, @opt.D_HEIGHT).power
  }
  let mut left = measure(seed) - measure(r.traces)
  let count = r.traces.length()
  for j in 0..<count {
    let i = if reverse { count - 1 - j } else { j }
    left -= r.dogbone(i, reverse, angle, left)
  }
  r.traces.retain(t => t.layer != "retired")
  r.fine_drops(left, reverse)
  r.stagger_h()
  r.traces
}

///|
/// Detach only isolated drops. A shared branch, switcher or parallel
/// current path must not quietly lose a barrel when another site wins.
fn Router::dogbone(
  r : Router,
  i : Int32,
  reverse : Bool,
  angle : Int32,
  left : Double,
) -> Double {
  let v = r.traces[i]
  guard v.layer == "via" &&
    ["GND", "FP10", "FP18", "FP33", "LOGIC33"].contains(v.net) else {
    return 0.0
  }
  let power = v.net != "GND"
  let owners = r.parts.filter(p => @opt.crosses_land(v, p))
  guard owners.length() == 1 else { return 0.0 }
  let p = owners[0]
  let ball = p.footprint == "FTG256"
  guard ball ||
    p.group == "Rear FPGA bypass" ||
    (
      !power &&
      (
        p.footprint == "LQFP64" ||
        p.footprint == "0805" ||
        p.footprint == "0402"
      )
    ) else {
    return 0.0
  }
  if p.group == "Buck" {
    return 0.0
  }
  if r.mode == 7 && v.x >= 81500 && v.x <= 86300 && v.y >= 13700 && v.y <= 15800 {
    return 0.0
  }
  let face = if @opt.rear(p) { "B.Cu" } else { "F.Cu" }
  let a = p.pads
    .iter()
    .find_first(a => {
      a.net == v.net &&
      (a.x - v.x).abs() <= a.w / 2 + 100 &&
      (a.y - v.y).abs() <= a.h / 2 + 100
    })
    .unwrap()
  let remove : Array[Int32] = []
  let guard_vias = []
  let mut cap : XY? = None
  for j, t in r.traces {
    if i == j {
      continue
    }
    if t.layer == "via" {
      if !power &&
        @opt.is_signal(t.net) &&
        @opt.distance(t.x, t.y, v.x, v.y) < 1.86 &&
        @opt.reference_gap(t, r.parts, r.traces) is Some(d) &&
        @opt.distance(t.x, t.y, v.x, v.y) <= d + 0.0001 {
        guard_vias.push((t, d))
      }
      continue
    }
    if t.net != v.net ||
      to_segment(t, v.x, v.y) > 200.0 + (t.width / 2).to_double() {
      continue
    }
    if t.layer == face &&
      t.u == v.x &&
      t.v == v.y &&
      (t.x - a.x).abs() <= 110 &&
      (t.y - a.y).abs() <= 110 {
      remove.push(j)
    } else if ball && t.layer == "B.Cu" {
      if t.u != v.x || t.v != v.y {
        continue
      }
      if cap is Some(_) {
        return 0.0
      }
      let mut xy = (t.x, t.y)
      remove.push(j)
      for k, s in r.traces {
        if s.layer == "B.Cu" && s.net == v.net && (s.u, s.v) == xy {
          xy = (s.x, s.y)
          remove.push(k)
        }
      }
      guard r.parts.any(q => {
        q.group == "Rear FPGA bypass" &&
        q.pads.any(b => {
          b.net == v.net && b.x == xy.0 && (b.y - xy.1).abs() <= 100
        })
      }) else {
        return 0.0
      }
      cap = Some(xy)
    } else {
      return 0.0
    }
  }
  for k, t in r.traces {
    if !remove.contains(k) &&
      t.layer != "via" &&
      t.net == v.net &&
      to_segment(t, v.x, v.y) < 310.0 {
      return 0.0
    }
  }
  let old = remove.fold(init=0.0, fn(s, k) { s + @opt.length(r.traces[k]) })
  let width = if p.footprint == "LQFP64" { 120 } else { 220 }
  let other = { ..r, traces: r.traces.filter(t => t != v), }
  let dirs = if ball {
    [(1, 1), (-1, -1), (-1, 1), (1, -1)]
  } else {
    [(0, 1), (0, -1), (1, 0), (-1, 0)]
  }
  if reverse {
    dirs.rev_in_place()
  }
  let mut best = 1.0e9
  let mut pick = None
  for (dx, dy) in dirs {
    for
      (sx, sy) in (if ball && r.mode == 8 {
        i_sites(angle)
      } else if ball {
        [
          (angle, angle),
          (450, 450),
          (500, 500),
          (250, 450),
          (450, 250),
          (150, 500),
          (500, 150),
          (350, 400),
          (400, 350),
          (400, 550),
          (550, 400),
        ]
      } else {
        [
          (450, 450),
          (600, 600),
          (650, 650),
          (750, 750),
          (800, 800),
          (900, 900),
          (1050, 1050),
        ]
      }) {
      let x = a.x + dx * sx
      let y = a.y + dy * sy
      if (
          v.net == "FP10" &&
          ((x > 83600 && y > 13700) || (x >= 82500 && y >= 13600 && y <= 15800))
        ) ||
        (v.net == "FP18" && x < 84400) {
        continue
      }
      if !h_clear(other, v.net, "via", x, y, v.width / 2) {
        continue
      }
      if guard_vias.any(q => @opt.distance(q.0.x, q.0.y, x, y) > q.1) {
        continue
      }
      if power &&
        other.traces.any(t => {
          @opt.is_signal(t.net) && to_segment(t, x, y) < 480.0
        }) {
        continue
      }
      let rear = match cap {
        Some(pt) => @opt.distance(pt.0, pt.1, x, y)
        None => 0.0
      }
      if rear > 1.25 {
        continue
      }
      let delta = @opt.distance(a.x, a.y, x, y) + rear - old
      let score = delta + (if ball && sx != sy { 0.10 } else { 0.0 })
      if score >= best || (power && delta > left) {
        continue
      }
      if !h_lead_clear(other, v.net, face, (a.x, a.y), (x, y), width) {
        continue
      }
      if cap is Some(pt) && !h_lead_clear(other, v.net, "B.Cu", pt, (x, y), 220) {
        continue
      }
      best = score
      pick = Some((x, y, delta))
    }
  }
  guard pick is Some((x, y, delta)) else { return 0.0 }
  r.traces[i] = { ..v, x, y, u: x, v: y, }
  // Keep indices stable through the sweep. Discard superseded links once.
  for k in remove {
    r.traces[k] = { ..r.traces[k], layer: "retired", }
  }
  r.line(v.net, face, (a.x, a.y), (x, y), width)
  if cap is Some(pt) {
    r.line(v.net, "B.Cu", pt, (x, y), 220)
  }
  if power {
    delta
  } else {
    0.0
  }
}
