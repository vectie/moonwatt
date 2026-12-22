///|
/// Octilinear lower bound. Explicitly search all legal CAN permutations
/// before spending routing time on the most promising pinout.
fn t2_bound(a : @t1.Pad, b : @t1.Pad) -> Int32 {
  let dx = (a.x - b.x).abs()
  let dy = (a.y - b.y).abs()
  dx.max(dy) + 414 * dx.min(dy) / 1000
}

///|
fn t2_pin_order(d : @compiler.Design) -> Array[(Array[Int32], Int32)] raise {
  let out = []
  for slots in @compiler.pin_maps() {
    let ps = @compiler.assign(d.parts, slots)
    let mut bound = 0
    for p in ps {
      if p.id != "U20" && p.id != "U21" {
        continue
      }
      for a in p.pads {
        if @opt.can_control(a.net) {
          guard d.nets[a.net].iter().find_first(k => k.has_prefix("U1"))
            is Some(key) else {
            fail("Missing PHY")
          }
          bound += t2_bound(a, d.pins[key])
        }
      }
    }
    out.push((slots, bound))
  }
  out.sort_by((a, b) => a.1.compare(b.1))
  out
}

///|
/// Place series parts against both endpoints. Keep reserved volumes
/// and the fixed copper of every other module as hard obstacles.
fn t2_place(
  s : @compiler.Spec,
  d : @compiler.Design,
  r : Router,
  mode : Int32,
) -> Int32 {
  let mut count = 0
  for id in (if mode == 2 { s.movable.rev() } else { s.movable }) {
    let p = d.by_ref[id]
    let other = p.pads.map(a => {
      d.pins[d.nets[a.net]
      .iter()
      .find_first(k => !k.has_prefix(id + ":"))
      .unwrap()]
    })
    let fixed = { ..r, parts: r.parts.filter(q => q.id != id), }
    fn cost(q : @t1.Part) -> Int32 {
      let a = t2_bound(q.pads[0], other[0])
      let b = t2_bound(q.pads[1], other[1])
      a + b + (if mode == 2 { a / 5 } else { (a - b).abs() / 10 })
    }
    let mut best = cost(p)
    let mut pick = p
    for i in -16..<=16 {
      for j in -16..<=16 {
        let x = p.x + i * 2000
        let y = p.y + j * 2000
        if x < 1500 ||
          x > r.width - 1500 ||
          y < 1500 ||
          y > r.height - 1500 ||
          @opt.distance(x, y, p.x, p.y) * 1000 > s.max_move.to_double() {
          continue
        }
        for turns in 0..<4 {
          let q = @opt.place(p, x, y, turns~)
          let c = cost(q)
          count += 1
          if c < best && r_space(fixed, q, x, y) {
            pick = q
            best = c
          }
        }
      }
    }
    for i, q in r.parts {
      if q.id == id {
        r.parts[i] = pick
      }
    }
  }
  count
}

///|
fn t2_jobs(
  grid : RGrid,
  names : Array[String],
  taps~ : Map[String, RPin] = Map([]),
  carrier~ : Bool = false,
) -> Array[SNet] raise {
  let jobs = []
  for n in names {
    let pins = []
    if taps.get(n) is Some(anchor) {
      pins.push(anchor)
    }
    for p in grid.r.parts {
      if taps.contains(n) && p.id != "J40" {
        continue
      }
      for a in p.pads {
        if a.net == n {
          pins.push(RPin::{
            address: p.id + ":" + a.id,
            cell: r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 }),
            hole: a.drill > 0,
          })
        }
      }
    }
    guard (carrier || (!s_monitored(n) && @opt.is_signal(n))) &&
      pins.length() >= 2 else {
      fail("Cannot rebuild " + n)
    }
    let tree = []
    let done = [pins.remove(0)]
    while !pins.is_empty() {
      let mut best = 1.0e9
      let mut index = 0
      let mut to = done[0]
      for i, a in pins {
        let (x, y) = r_xy(a.cell)
        for b in done {
          let (u, v) = r_xy(b.cell)
          let span = @opt.distance(x, y, u, v)
          if span < best {
            best = span
            index = i
            to = b
          }
        }
      }
      let pin = pins.remove(index)
      done.push(pin)
      tree.push(SBranch::{ pin, to: Some(to), path: [], dirty: true, })
    }
    jobs.push(SNet::{ name: n, id: grid.owners[n], tree, })
  }
  jobs
}

///|
/// Charge all participating nets for contested cells,
/// then freeze and polish after convergence. No partial result can win.
fn t2_route(
  r : Router,
  names : Array[String],
  radius : Int32,
  via : Int32,
  taps~ : Map[String, RPin] = Map([]),
) -> Int32 raise {
  let grid = RGrid::new(r)
  if r.height < 113000 {
    for k in ((r.height - 500) / RS * RX)..<RC {
      grid.drill[k] = true
      for z in 0..<4 {
        grid.block(k + z * RC, -1)
      }
    }
  }
  let jobs = t2_jobs(grid, names, taps~)
  let mask = FixedArray::make(RC, false)
  for t in r.traces {
    if t.net == "GND" && t.layer == "via" {
      t_cover(mask, t.x, t.y, radius~)
    }
  }
  for p in r.parts {
    for a in p.pads {
      if a.net == "GND" && a.drill > 0 {
        t_cover(mask, a.x, a.y, radius~)
      }
    }
  }
  for k in 0..<RC {
    if !mask[k] {
      grid.drill[k] = true
    }
  }
  let engine = SRoute::new(grid)
  engine.extra_via = via
  for pass in 0..<24 {
    engine.fee = 80 + pass * 35
    for n in jobs {
      for b in n.tree {
        engine.paint(b, -1)
        engine.holes(b, 1)
      }
      for b in n.tree {
        if !b.dirty {
          continue
        }
        engine.holes(b, -1)
        let path = engine.search(n, b, pass % 2 == 1)
        if !path.is_empty() {
          b.path = path
        }
        engine.holes(b, 1)
      }
      for b in n.tree {
        engine.paint(b, 1)
        engine.holes(b, -1)
      }
    }
    let mut solved = true
    for n in jobs {
      for b in n.tree {
        engine.paint(b, -1)
      }
      for b in n.tree {
        b.dirty = b.path.is_empty() || engine.conflict(b, 25 + pass * 12) > 0
        if b.dirty {
          solved = false
        }
      }
      for b in n.tree {
        engine.paint(b, 1)
      }
    }
    if solved {
      ignore(engine.polish(jobs))
      for n in jobs {
        for b in n.tree {
          engine.emit(n, b)
        }
      }
      return pass + 1
    }
    if pass == 3 && jobs.any(n => n.tree.any(b => b.path.is_empty())) {
      println(
        "Unreachable: " +
        jobs
        .filter(n => n.tree.any(b => b.path.is_empty()))
        .map(n => n.name)
        .join(", "),
      )
      return 0
    }
  }
  0
}

///|
/// Reclaim only standalone 0.4 mm ground stitches. Freeze the closest
/// return for *every* non-ground barrel, all thermal/land connections
/// and all trace contacts. Keep an adjacent ground within 2.5 mm.
/// Ground fill and reference shadows are checked again after refill.
fn t2_stitches(r : Router) -> Array[XY] {
  let fixed : Set[XY] = Set([])
  let removed = []
  for t in r.traces {
    if t.layer == "via" &&
      t.net != "GND" &&
      @opt.nearest_ground(t, r.parts, r.traces) is Some((x, y, _)) {
      fixed.insert((x, y))
    }
  }
  let grounds = r.traces.filter(t => t.net == "GND" && t.layer == "via")
  let leads = r.traces.filter(t => t.net == "GND" && t.layer != "via")
  let mut i = r.traces.length()
  while i > 0 {
    i -= 1
    let t = r.traces[i]
    let k = (t.x, t.y)
    if t.net != "GND" ||
      t.layer != "via" ||
      t.width != 400 ||
      fixed.contains(k) ||
      leads.any(w => to_segment(w, t.x, t.y) <= 300 + w.width.to_double() / 2) ||
      r.parts.any(p => p.pads.any(a => i_land_gap(p, a, t.x, t.y) < 350)) {
      continue
    }
    let mut best = 2.5
    let mut mate = None
    for v in grounds {
      if v == t || removed.contains((v.x, v.y)) {
        continue
      }
      let dist = @opt.distance(t.x, t.y, v.x, v.y)
      if dist < best {
        best = dist
        mate = Some((v.x, v.y))
      }
    }
    if mate is Some(other) {
      removed.push(k)
      fixed.insert(other)
      ignore(r.traces.remove(i))
    }
  }
  removed
}
