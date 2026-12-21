///|
/// All prices apply to both halves of one candidate. The four signal layers
/// share a via raster. Ground planes never participate in the search.
struct UStyle {
  via : Int32
  stub : Int32
  inner : Int32
  bend : Int32
  parallel : Int32
  split : Int32
}

///|
struct UField {
  engine : SRoute
  pins : Map[String, SNet]
  ends : Map[String, Array[(RPin, RPin)]]
  disks : Map[Int32, Array[Int32]]
}

///|
fn UField::disk(u : UField, radius : Int32) -> Array[Int32] {
  u.disks.get_or_init(radius, () => s_disk(radius))
}

///|
fn u_cells(t : @t1.Track) -> Array[Int32] {
  if t.layer == "via" {
    return [r_cell(t.x, t.y, 0)]
  }
  let a = r_cell(t.x, t.y, t_layer(t.layer))
  let b = r_cell(t.u, t.v, t_layer(t.layer))
  let n = (t.x - t.u).abs().max((t.y - t.v).abs()) / RS
  let d = (b - a) / n
  Array::makei(n + 1, i => a + i * d)
}

///|
/// Add/remove a complete trial, including the barrel shadow on all layers.
/// A selected mate takes up clearance but never adds crosstalk cost.
fn UField::stamp(
  u : UField,
  copper : Array[@t1.Track],
  d : Int32,
  mate~ : Int32 = 0,
) -> Unit {
  let s = u.engine
  let demand = s.use_count
  let corridor = u.disk(570)
  let near = u.disk(412)
  for t in copper {
    if t.layer == "via" {
      let k = r_cell(t.x, t.y, 0)
      for a in s.barrels {
        for z in 0..<4 {
          demand[k + a + z * RC] += d
        }
      }
      for a in s.rings {
        demand[k + a + 4 * RC] += d
      }
      continue
    }
    let body = u.disk(t.width / 2 + 166)
    let drill = u.disk(t.width / 2 + 306)
    for k in u_cells(t) {
      for a in body {
        demand[k + a] += d
      }
      for a in drill {
        demand[4 * RC + k % RC + a] += d
      }
      if mate == 0 {
        for a in corridor {
          s.history[k + a] += d
        }
      } else {
        for a in near {
          s.g.mates[k + a] = if d == 1 { mate } else { 0 }
        }
      }
    }
  }
}

///|
fn UField::new(
  g : Geometry,
  bank : Map[String, Array[@t1.Track]],
) -> UField raise {
  let fixed = g.traces.filter(t => !bank.contains(t.net))
  let r = { ..k_router(g), traces: fixed, width: 122000, }
  let grid = RGrid::new(r)
  let mask = FixedArray::make(RC, false)
  for t in fixed {
    if t.net == "GND" && t.layer == "via" {
      t_cover(mask, t.x, t.y, radius=1470)
    }
  }
  for p in g.parts {
    for a in p.pads {
      if a.net == "GND" && a.drill > 0 {
        t_cover(mask, a.x, a.y, radius=1470)
      }
    }
  }
  let s = SRoute::new(grid, returns=mask)
  s.fee = -3
  let u = UField::{ engine: s, pins: Map([]), ends: Map([]), disks: Map([]), }
  for n in s_forest(grid, i_baseline("public/t1-q/T1-Q.").parts.length()) {
    if bank.contains(n.name) {
      u.pins[n.name] = n
    }
  }
  for name, ts in bank {
    let ends = []
    for
      side in (if name.has_prefix("SERVICE_") || name.has_prefix("TYPEC0_OTG_") {
        ["A", "B"]
      } else {
        [""]
      }) {
      ends.push(t_terminals(g, name, side))
    }
    u.ends[name] = ends
    guard u.pins.contains(name) else { fail("No routing tree " + name) }
    u.stamp(ts, 1)
  }
  // The clearance mask above already contains fixed copper. Include
  // unrelated fixed signal runs in the soft spacing penalty as well.
  let offsets = u.disk(570)
  for t in fixed {
    if t.net == "GND" || t.layer == "via" {
      continue
    }
    let z = t_layer(t.layer)
    if z < 0 {
      continue
    }
    let n = (t.x - t.u).abs().max((t.y - t.v).abs()) / RS + 1
    for i in 0..<=n {
      let cell = r_cell(t.x + (t.u - t.x) * i / n, t.y + (t.v - t.y) * i / n, z)
      for a in offsets {
        let k = cell + a
        if k >= 0 && k < 4 * RC {
          s.history[k] += 1
        }
      }
    }
  }
  u
}

///|
fn u_branch(p : RPin, q : RPin) -> SBranch {
  { pin: p, to: Some(q), path: [], dirty: true, }
}

///|
/// Try both a pin tree and an endpoint trunk. For the latter, attach
/// remaining contacts to the closest grid cell of the growing route.
fn UField::walk(
  u : UField,
  name : String,
  style : UStyle,
  reverse : Bool,
  trunk : Bool,
  fork~ : Int32 = 0,
) -> Array[@t1.Track] {
  let s = u.engine
  let n = u.pins[name]
  let r = s.g.r
  let base = r.traces.length()
  let paths : Array[SBranch] = []
  let ends = u.ends[name]
  let (start, finish) = ends[if reverse { ends.length() - 1 } else { 0 }]
  let todo = if trunk { [u_branch(start, finish)] } else { n.tree.copy() }
  let rest : Array[RPin] = []
  if trunk {
    for b in n.tree {
      for a in [b.pin, b.to.unwrap()] {
        if a.address != start.address &&
          a.address != finish.address &&
          !rest.any(x => x.address == a.address) {
          rest.push(a)
        }
      }
    }
  }
  let mut ok = true
  if fork > 0 {
    let ja = if ends[0].1.address.has_prefix("J") {
      ends[0].1
    } else {
      ends[0].0
    }
    let jb = if ends[1].1.address.has_prefix("J") {
      ends[1].1
    } else {
      ends[1].0
    }
    let path = s.search(n, u_branch(ja, jb), false, style~)
    if path.length() < 3 {
      return []
    }
    let at = path[((path.length() - 1) * fork / 12).clamp(
        min=1,
        max=path.length() - 2,
      )]
    let arm = { ..u_branch(ja, jb), path, }
    paths.push(arm)
    s.holes(arm, 1)
    s.emit(n, arm)
    todo[0] = u_branch(
      if start.address.has_prefix("J") {
        finish
      } else {
        start
      },
      { address: "fork", cell: at, hole: false, },
    )
    rest.retain(x => x.address != ja.address && x.address != jb.address)
  }
  while !todo.is_empty() || !rest.is_empty() {
    if todo.is_empty() {
      let mut pick = 0
      let mut at = 0
      let mut best = 999999
      for b in paths {
        for k in b.path {
          let (x, y) = r_xy(k)
          for j, a in rest {
            let (ax, ay) = r_xy(a.cell)
            let cost = (ax - x).abs() +
              (ay - y).abs() +
              (if k / RC == a.cell / RC { 0 } else { 3200 })
            if cost < best {
              best = cost
              pick = j
              at = k
            }
          }
        }
      }
      todo.push(
        u_branch(rest.remove(pick), {
          address: "junction",
          hole: false,
          cell: at,
        }),
      )
    }
    let b = todo.remove(0)
    let path = s.search(n, b, reverse, style~)
    if path.is_empty() {
      ok = false
      break
    }
    let a = { ..b, path, }
    paths.push(a)
    s.holes(a, 1)
    s.emit(n, a)
  }
  for a in paths {
    s.holes(a, -1)
  }
  let result = if ok { r.traces[base:].to_owned() } else { [] }
  while r.traces.length() > base {
    ignore(r.traces.pop())
  }
  result
}

///|
struct UChoice {
  copper : Array[@t1.Track]
  da : Double
  db : Double
  price : Double
  stubs : Int32
  vias : Int32
}

///|
fn UChoice::error(c : UChoice) -> Double {
  c.da.abs().max(c.db.abs())
}

///|
fn UField::choice(
  u : UField,
  root : String,
  copper : Array[@t1.Track],
) -> UChoice? {
  let mut vias = 0
  let mut stubs = 0
  let mut price = 0.0
  let mut da = 0.0
  let mut db = 0.0
  for t in copper {
    if t.layer == "via" {
      vias += 1
      let span = t_stub_layers(t, copper) catch { _ => return None }
      if span != (1, 6) {
        stubs += 1
      }
    } else {
      price += 0.035 +
        @opt.length(t) * (if t.layer.has_prefix("In") { 0.17 } else { 0.06 })
    }
  }
  for suffix in ["_P", "_N"] {
    let name = root + suffix
    let ends = u.ends[name]
    let sign = if suffix == "_P" { 1.0 } else { -1.0 }
    let a = t_measure(copper, name, ends[0].0, ends[0].1) catch {
      _ => return None
    }
    let b = if ends.length() == 2 {
      t_measure(copper, name, ends[1].0, ends[1].1) catch {
        _ => return None
      }
    } else {
      a
    }
    da += sign * a.length
    db += sign * b.length
    price += (a.length + b.length) * 0.05
  }
  // Count actual occupied grid distance near a foreign net. Charge loss
  // of same-layer coupling independently of the P/N length objective.
  for suffix in ["_P", "_N"] {
    let n = root + suffix
    let id = u.pins[n].id
    let mate = copper.filter(t => t.net != n)
    u.stamp(mate, 1, mate=id)
    for t in copper {
      if t.net != n || t.layer == "via" {
        continue
      }
      let cells = u_cells(t)
      let unit = @opt.length(t) / cells.length().to_double()
      for k in cells {
        if u.engine.history[k] > 0 {
          price += unit * 0.48
        }
        if u.engine.g.mates[k] != id {
          price += unit * 0.14
        }
      }
    }
    u.stamp(mate, -1, mate=id)
  }
  Some({
    copper,
    da,
    db,
    price: price + vias.to_double() * 1.1 + stubs.to_double() * 2.1,
    stubs,
    vias,
  })
}

///|
fn UField::choices(
  u : UField,
  root : String,
  bank : Map[String, Array[@t1.Track]],
) -> Array[UChoice] {
  let p = root + "_P"
  let n = root + "_N"
  let old = u.choice(root, bank[p] + bank[n]).unwrap()
  let choices = [old]
  fn accept(a : Array[@t1.Track], b : Array[@t1.Track]) -> Unit {
    if a.is_empty() || b.is_empty() {
      return
    }
    let tracks = a + b
    if choices.any(x => x.copper == tracks) {
      return
    }
    if u.choice(root, tracks) is Some(t) &&
      t.vias <= old.vias + 1 &&
      t.stubs <= old.stubs {
      choices.push(t)
    }
  }
  let styles : Array[UStyle] = [
    { via: 360, stub: 450, inner: 7, bend: 21, parallel: 12, split: 7, },
    { via: 180, stub: 200, inner: 4, bend: 10, parallel: 3, split: 3, },
    { via: 490, stub: 650, inner: 8, bend: 22, parallel: 18, split: 12, },
    { via: 210, stub: 320, inner: 5, bend: 17, parallel: 0, split: 0, },
  ]
  if u.ends[n].length() == 2 {
    u.stamp(bank[p], 1, mate=u.pins[n].id)
    let exits = u.exits(root, bank)
    u.stamp(bank[p], -1, mate=u.pins[n].id)
    for t in exits {
      accept(bank[p], t)
    }
    if root == "SERVICE" {
      for pos in u.service_arm(bank[p]) {
        for neg in exits {
          if !u_overlap(pos, neg) {
            accept(pos, neg)
          }
        }
      }
    }
  }
  for (one, two) in [(p, n), (n, p)] {
    if u.ends[two].length() == 2 {
      let id = u.pins[two].id
      u.stamp(bank[one], 1, mate=id)
      for fork in 1..<=11 {
        for rev in [false, true] {
          accept(bank[one], u.walk(two, styles[1], rev, true, fork~))
        }
      }
      u.stamp(bank[one], -1, mate=id)
    }
    for i, style in styles {
      for rev in [false, true] {
        let trunk = (i % 2 == 0) != rev
        let id = u.pins[two].id
        u.stamp(bank[one], 1, mate=id)
        let second = u.walk(two, style, rev, trunk)
        u.stamp(bank[one], -1, mate=id)
        accept(bank[one], second)
        let first = u.walk(one, { ..style, split: 0, }, rev, trunk)
        if first.is_empty() {
          continue
        }
        u.stamp(first, 1, mate=id)
        let partner = u.walk(two, style, !rev, trunk)
        u.stamp(first, -1, mate=id)
        accept(first, partner)
      }
    }
  }
  choices
}

///|
/// Different sections of the same channel can intersect after independent
/// search. Reject the joint proposal before committing either section.
fn u_overlap(a : Array[@t1.Track], b : Array[@t1.Track]) -> Bool {
  for t in a {
    let x = t.x.min(t.u) - 600
    let u = t.x.max(t.u) + 600
    let y = t.y.min(t.v) - 600
    let v = t.y.max(t.v) + 600
    for q in b {
      if (q.layer != t.layer && q.layer != "via" && t.layer != "via") ||
        q.x.min(q.u) > u ||
        q.x.max(q.u) < x ||
        q.y.min(q.v) > v ||
        q.y.max(q.v) < y {
        continue
      }
      let limit = (t.width + q.width).to_double() / 2 + 100.0
      for k in u_cells(t) {
        let (cx, cy) = r_xy(k)
        if to_segment(q, cx, cy) < limit {
          return true
        }
      }
      for k in u_cells(q) {
        let (cx, cy) = r_xy(k)
        if to_segment(t, cx, cy) < limit {
          return true
        }
      }
    }
  }
  false
}
