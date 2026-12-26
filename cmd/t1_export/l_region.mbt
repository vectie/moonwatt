///|
/// Native pad addresses and ordered surface visits. A block discards old
/// topology, including side branches, before placing the components.
#derive(FromJson)
priv struct LBlock {
  routes : Array[Array[String]]
  release : Array[String]
  sites : Array[GSite]
  seed : Int32
  passes : Int32
  stitch : Bool?
  open : Array[XY]?
  edge : XY?
  early : Bool?
  returns : Bool?
  protect : Int32?
  anchor : Bool?
  close : Bool?
  reserve : Array[XY]?
  earth : Array[XY]?
  exact_drill : Bool?
  forks : Array[(String, String, Int32, Int32, Int32)]?
  raw : Bool?
  fast : Bool?
  keep : (String, String)?
  tap : XY?
}

///|
fn l_connect(
  h : Geometry,
  b : LBlock,
) -> (Array[SNet], Map[(String, String), String]) raise {
  let pins = Map([])
  let ids = net_ids(h.parts)
  for p in h.parts {
    for a in p.pads {
      if a.net == "" {
        continue
      }
      let addr = p.id + ":" + a.id
      let pin : RPin = {
        address: addr,
        cell: r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 }),
        hole: a.drill > 0,
      }
      pins[addr] = (a.net, pin)
    }
  }
  let orders = Map([])
  for (addr, net, x, y, z) in b.forks.unwrap_or([]) {
    guard !pins.contains(addr) &&
      addr.has_prefix("@") &&
      x > 640 &&
      x < 121360 &&
      y > 640 &&
      y < 110860 &&
      (z == 0 || z == 1) &&
      ids.contains(net) else {
      fail("Bad tap")
    }
    pins[addr] = (
      net,
      RPin::{ address: addr, cell: r_cell(x, y, z), hole: false, },
    )
  }
  let trees = Map([])
  let jobs = []
  let groups = Map([])
  for chain in b.routes {
    guard chain.length() >= 3 &&
      chain.length() % 2 == 1 &&
      pins.get(chain[0]) is Some((name, start)) else {
      fail("Invalid chain " + chain.join(" "))
    }
    let mut prev = start
    let tree = trees.get_or_init(name, () => {
      let out = []
      jobs.push(SNet::{ name, id: ids[name], tree: out, })
      out
    })
    let included = groups.get_or_init(name, () => Set([prev.address]))
    guard included.contains(prev.address) else {
      fail("Detached spur " + prev.address)
    }
    for i in 0..<(chain.length() / 2) {
      let order = chain[2 * i + 1]
      let end = chain[2 * i + 2]
      guard pins.get(end) is Some((n, q)) &&
        n == name &&
        !included.contains(end) &&
        h_legal(order) &&
        !order.contains("2") &&
        !order.contains("3") &&
        order.has_prefix((prev.cell / RC).to_string()) &&
        order.has_suffix((q.cell / RC).to_string()) else {
        fail(
          "Terminal or layer mismatch " + prev.address + " " + order + " " + end,
        )
      }
      included.insert(end)
      tree.push(u_branch(prev, q))
      orders[(prev.address, end)] = order
      prev = q
    }
  }
  for addr, (name, _) in pins {
    if groups.get(name) is Some(live) && !live.contains(addr) {
      fail("Omitted " + addr + " " + name)
    }
  }
  (jobs, orders)
}

///|
/// Price occupied copper on every iteration. High-speed branches keep
/// their foil order while slower controls may negotiate across four foils.
fn l_route(
  s : SRoute,
  jobs : Array[SNet],
  orders : Map[(String, String), String],
  b : LBlock,
  placed : Geometry,
) -> Unit raise {
  // Penalize unreferenced transitions during search, before space for a
  // stitch disappears. A larger price can trade length for a nearer return.
  let price = b.protect.unwrap_or(0)
  guard price >= 0 && price <= 2000 else { fail("Invalid return price") }
  if price > 0 {
    let covered = h_mask(placed)
    for i in 0..<RC {
      if !covered[i] {
        s.history[4 * RC + i] = price
      }
    }
  }
  let none = FixedArray::make(0, false)
  for (x, y) in b.reserve.unwrap_or([]) {
    guard x >= 800 && y >= 800 && x <= 121200 && y <= 110700 else {
      fail("Invalid drill exclusion")
    }
    t_cover(s.g.drill, x, y, radius=320)
  }
  let mut last = ""
  for pass in 0..<b.passes {
    s.fee = 65 + pass * 18
    for n in jobs {
      for a in n.tree {
        s.paint(a, -1)
        s.holes(a, 1)
      }
      for a in n.tree {
        if !a.dirty && s.conflict(a, 0) == 0 {
          continue
        }
        s.holes(a, -1)
        let dest = a.to.unwrap_or(a.pin)
        let mut path = []
        let seed = if pass < 3 { b.seed } else { (b.seed + pass) % 12 }
        if a.to is None {
          path = s.search(n, a, false)
        } else if orders.get((a.pin.address, dest.address)) is Some(order) {
          if seed >= 12 {
            s.g.mates.fill(0)
          }
          ignore(
            h_walk(
              s.g,
              n.name,
              r_xy(a.pin.cell),
              r_xy(dest.cell),
              order,
              seed,
              none,
              market=s,
              cells=path,
            ),
          )
        } else {
          path = s.search(n, a, seed % 2 == 1)
          if path.is_empty() {
            path = s.search(n, a, seed % 2 == 0)
          }
        }
        if path.is_empty() && a.path.is_empty() {
          fail("Blocked " + n.name + " " + a.pin.address + " " + dest.address)
        }
        if !path.is_empty() {
          a.path = path
        }
        s.holes(a, 1)
      }
      for a in n.tree {
        s.paint(a, 1)
        s.holes(a, -1)
      }
    }
    let bad = []
    for n in jobs {
      for a in n.tree {
        s.paint(a, -1)
      }
      for a in n.tree {
        a.dirty = s.conflict(a, 52 + 3 * pass) > 0
        if a.dirty {
          bad.push(a.pin.address)
        }
      }
      for a in n.tree {
        s.paint(a, 1)
      }
    }
    if bad.is_empty() {
      return
    }
    last = bad.join(" ")
  }
  fail("Congested " + last)
}

///|
fn l_blank(
  g : Geometry,
  b : LBlock,
  all : Array[FGroup],
  direct : Set[String],
) -> Geometry raise {
  let (prior, _) = l_connect(g, b)
  let active = Set::from_iter(prior.map(n => n.name).iter())
  let groups = all.filter(group => group.nets.any(n => active.contains(n)))
  guard !active.is_empty() &&
    active.to_array().all(n => groups.any(group => group.nets.contains(n))) &&
    b.passes > 0 else {
    fail("Expected high-speed terminals")
  }
  let controls = Set::from_iter(
    g.traces
    .iter()
    .filter(t => b.release.any(r => t.net.has_prefix(r)))
    .map(t => t.net),
  )
  guard controls.to_array().all(n => g_control(n) || l_local(n)) else {
    fail("Reserved copper")
  }
  let old = g.traces.filter(t => active.contains(t.net))
  let frame = {
    ..g,
    traces: g.traces.filter(t => {
      !active.contains(t.net) && !controls.contains(t.net)
    }),
  }
  let mut bare = if b.stitch.unwrap_or(true) {
    h_unstitch(frame, old)
  } else {
    frame
  }
  if b.anchor.unwrap_or(false) {
    // Preserve the last return of a via outside the released circuit.
    let keep = frame.traces.filter(t => {
      t.layer == "via" && t.net != "GND" && s_monitored(t.net)
    })
    let fixed = bare.traces.filter(t => t.layer == "via" && t.net == "GND")
    for t in keep {
      if @opt.reference_gap(t, bare.parts, fixed).unwrap_or(99) > 1.4674 {
        let mut d = 1.467413
        let mut found = None
        for via in frame.traces {
          if via.layer == "via" && via.net == "GND" {
            let gap = @opt.distance(t.x, t.y, via.x, via.y)
            if gap < d {
              found = Some(via)
              d = gap
            }
          }
        }
        if found is Some(via) && !fixed.contains(via) {
          fixed.push(via)
          bare.traces.push(via)
        }
      }
    }
  }
  let freed = frame.traces.filter(t => {
    t.net == "GND" && t.layer == "via" && !bare.traces.contains(t)
  })
  let leads = []
  for (x, y) in b.open.unwrap_or([]) {
    let (next, ends) = k_release(bare, x, y)
    bare = next
    leads.append(ends)
  }
  for d in b.sites {
    guard g.parts.iter().find_first(p => p.id == d.id) is Some(part) &&
      part.pads.all(a => {
        a.net == "" ||
        a.net == "GND" ||
        controls.contains(a.net) ||
        active.contains(a.net)
      }) else {
      fail("Reserved contact " + d.id)
    }
  }
  if b.edge is Some(edge) {
    bare = l_edge(bare, edge)
  }
  if b.early.unwrap_or(false) {
    bare = l_close(bare, leads)
    leads.clear()
  }
  let captured = Set([])
  if b.keep is Some(lock) {
    let (paths, ends) = m_branch(g, lock, b.tap)
    guard controls.contains(paths[0].net) &&
      ends
      .to_array()
      .all(k => {
        !b.sites.any(s => k.has_prefix(s.id + ":")) &&
        !(b.edge is Some(_) && k.has_prefix("J"))
      }) else {
      fail("Moving locked terminal")
    }
    for k in ends {
      captured.insert(k)
    }
    bare = { ..bare, traces: bare.traces + paths, }
  }
  let (placed, drops) = g_place(bare, b.sites, bare.traces)
  let (jobs, orders) = l_connect(placed, b)
  let fixed = placed.traces.copy()
  // Allocate space for a plane stitch before routing the launches on
  // either side. A stitch has to clear every layer of the fixed frame.
  for (x, y) in b.earth.unwrap_or([]) {
    guard x >= 800 &&
      y >= 800 &&
      x <= 121200 &&
      y <= 110700 &&
      h_clear({ ..k_router(placed), traces: fixed, }, "GND", "via", x, y, 205) &&
      !placed.parts.any(p => {
        p.pads.any(a => a.drill > 0 && i_land_gap(p, a, x, y) < 401)
      }) else {
      fail("No stitch site " + pos(x, y))
    }
    fixed.push(@t1.Track::{
      net: "GND",
      x,
      y,
      u: x,
      v: y,
      layer: "via",
      width: 400,
    })
  }
  let grid = RGrid::new(
    { ..k_router(placed), width: 122000, traces: fixed, },
    bores=g_bores(placed),
  )
  if b.exact_drill.unwrap_or(false) {
    l_detail(grid, placed, fixed, jobs)
  }
  let s = SRoute::new(grid)
  if b.returns.unwrap_or(false) && !leads.is_empty() {
    let tree = leads.map(t => {
      let pin : RPin = {
        address: pos(t.x, t.y),
        cell: r_cell(t.x, t.y, t_layer(t.layer)),
        hole: false,
      }
      SBranch::{ pin, to: None, dirty: true, path: [], }
    })
    jobs.push(SNet::{ name: "GND", id: grid.owners["GND"], tree, })
    leads.clear()
  }
  let forest = s_forest(grid, 0).filter(n => controls.contains(n.name))
  let aux = forest.map(n => {
    let tree = n.tree.filter(t => {
      !(captured.contains(t.pin.address) &&
      t.to is Some(pin) &&
      captured.contains(pin.address))
    })
    if b.tap is Some((x, y)) {
      fn attach(pin : RPin) -> RPin {
        if captured.contains(pin.address) {
          { ..pin, cell: r_cell(x, y, 2), hole: false, }
        } else {
          pin
        }
      }
      {
        ..n,
        tree: tree.map(t => { ..t, pin: attach(t.pin), to: t.to.map(attach), }),
      }
    } else {
      { ..n, tree, }
    }
  })
  guard captured.is_empty() ||
    forest.fold(init=0, (s, n) => s + n.tree.length()) -
    aux.fold(init=0, (s, n) => s + n.tree.length()) ==
    captured.length() - 1 else {
    fail("Disconnected locked subtree")
  }
  guard aux.length() == controls.length() && aux.all(n => !n.tree.is_empty()) else {
    fail("Control topology")
  }
  jobs.append(aux)
  l_route(s, jobs, orders, b, placed)
  for job in jobs {
    if job.name == "GND" && job.tree.any(t => t.path.length() > 31) {
      fail("Long ground drop")
    }
  }
  let start = fixed.length()
  for n in jobs {
    for a in n.tree {
      s.emit(n, a)
    }
  }
  let routed = f_canonical(fixed[start:].to_owned())
  // Explicit reservation holes precede the router's output in fixed.
  // Keep the physical holes too, not only their no-route shadows.
  let stitches = fixed[placed.traces.length():start].to_owned()
  let restore = freed.filter(t => {
    !fixed.any(q => {
      q.layer == "via" &&
      q.net == "GND" &&
      @opt.distance(t.x, t.y, q.x, q.y) < 0.51
    }) &&
    !routed.any(q => foreign_touch(q, t, clearance=105)) &&
    !placed.parts.any(p => drops.contains(p.id) && copper_on_body(p, t))
  })
  let mut h = { ..placed, traces: placed.traces + stitches + restore + routed, }
  for id in drops {
    let p = e_part(placed, id)
    for a in p.pads {
      if a.net != "GND" || a.drill != 0 {
        continue
      }
      let (x, y) = r_xy(r_cell(a.x, a.y, 0))
      leads.push(@t1.Track::{
        net: "GND",
        layer: if @opt.rear(p) {
          "B.Cu"
        } else {
          "F.Cu"
        },
        x,
        y,
        u: x,
        v: y,
        width: 160,
      })
    }
  }
  h = l_close(h, leads)
  if !b.raw.unwrap_or(false) {
    for group in groups {
      h = h_change(
        h,
        {
          "grade": true,
          "window": true,
          "surface": true,
          "phase": true,
          "fine": true,
          "match": if b.fast.unwrap_or(false) {
            []
          } else {
            group.roots
          },
        },
        group,
        direct,
      )
    }
  }
  if b.close.unwrap_or(false) {
    fan_ground(h, g, radius=1.4674)
  } else {
    h
  }
}

///|
fn l_local(n : String) -> Bool {
  n == "NetR102_1" || n == "NetR101_2"
}
