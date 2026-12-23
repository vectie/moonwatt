///|
#derive(FromJson, ToJson)
struct GRegion {
  sites : Array[GSite]
  roots : Array[String]
  release : Array[String]
  passes : Int32
  laminate : Bool
  seed : Int32
  trial_count : Int32
}

///|
fn g_group_pick(all : Array[FGroup], scope : GRegion) -> Array[FGroup] {
  all.filter(b => {
    scope.roots.any(k => {
      b.roots.any(n => n == k || (k.length() > 1 && n.has_prefix(k)))
    })
  })
}

///|
fn g_run(
  g : Geometry,
  groups : Array[FGroup],
  config : GRegion,
  direct : Set[String],
  only~ : Array[String] = [],
  include_straps~ : Bool = false,
  split~ : Bool = false,
  stitch~ : Bool = false,
  depth~ : Bool = false,
  taps~ : String = "",
  follow~ : Int32 = 0,
  guide~ : Array[Int32] = [],
) -> Geometry raise {
  let full = Set::from_iter(groups.map(b => b.nets).flatten().iter())
  guard only.all(n => full.contains(n)) else { fail("Unknown leg") }
  let high = if only.is_empty() { full } else { Set::from_iter(only.iter()) }
  let removed = Set([])
  let locked = g.traces.filter(t => {
    if high.contains(t.net) || config.release.any(k => t.net.has_prefix(k)) {
      removed.insert(t.net)
      false
    } else {
      true
    }
  })
  guard !removed.is_empty() &&
    removed.to_array().all(n => high.contains(n) || g_control(n)) else {
    fail("Reserved net or empty region")
  }
  let subtrees = Map([])
  if taps != "" {
    for n in high {
      subtrees[n] = g_forks(g, n, taps, locked)
    }
  }
  let (placed, drops) = g_place(g, config.sites, locked)
  let fixed = placed.traces
  let r = { ..k_router(placed), traces: fixed, width: 122000, }
  let grid = RGrid::new(r, split~, bores=if depth { g_bores(g) } else { [] })
  let mask = FixedArray::make(RC, stitch)
  for t in fixed {
    if t.net == "GND" && t.layer == "via" {
      t_cover(mask, t.x, t.y, radius=1470)
    }
  }
  for p in placed.parts {
    for a in p.pads {
      if a.net == "GND" && a.drill > 0 {
        t_cover(mask, a.x, a.y, radius=1470)
      }
    }
  }
  let s = SRoute::new(grid, returns=mask)
  if groups.any(b => b.keys[0].contains("CSI2")) {
    for x in 657..<=805 {
      for y in 1050..<=1137 {
        let xy = x + y * RX
        if ![
            (57680, 88560),
            (57760, 86240),
            (56240, 86720),
            (60800, 84320),
            (58720, 84480),
            (58720, 85040),
          ].contains(r_xy(xy)) {
          grid.drill[xy] = true
        }
      }
    }
  }
  s.fee = -1
  for p in placed.parts {
    if !drops.contains(p.id) {
      continue
    }
    for a in p.pads {
      if a.net != "GND" || a.drill > 0 {
        continue
      }
      let pin : RPin = {
        address: p.id + ":" + a.id,
        cell: r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 }),
        hole: false,
      }
      let b : SBranch = { pin, to: None, dirty: true, path: [], }
      let n : SNet = { id: grid.owners["GND"], name: "GND", tree: [b], }
      b.path = s.search(n, b, false)
      guard !b.path.is_empty() else { fail("GND " + pin.address) }
      let start = fixed.length()
      s.emit(n, b)
      for j in start..<fixed.length() {
        let t = fixed[j]
        grid.paint(t)
        if t.layer == "via" {
          t_cover(mask, t.x, t.y, radius=1470)
        }
      }
    }
  }
  let nets = s_forest(
    grid,
    if include_straps {
      0
    } else {
      i_baseline("public/t1-q/T1-Q.").parts.length()
    },
  ).filter(n => removed.contains(n.name))
  for n in nets {
    if subtrees.get(n.name) is Some(tree) {
      n.tree.clear()
      n.tree.append(tree)
      if !guide.is_empty() {
        guard guide is [x, y, z] &&
          x > 800 &&
          x < 121200 &&
          y > 800 &&
          y < 110700 &&
          z >= 0 &&
          z < 4 &&
          tree is [leg] &&
          leg.to is Some(end) else {
          fail("Guide requires a single branch")
        }
        let center = r_cell(x, y, z)
        let mut best = 99999
        let mut at = center
        for dx in -12..<=12 {
          for dy in -12..<=12 {
            let k = center + dx + dy * RX
            let d = dx * dx + dy * dy
            if d < best &&
              grid.mask[k] == 0 &&
              s_usable(k) &&
              [-1, 1, RX, -RX].filter(j => grid.mask[k + j] == 0).length() >= 2 {
              at = k
              best = d
            }
          }
        }
        guard best < 99999 else { fail("No guide access") }
        let pin : RPin = { address: n.name, cell: at, hole: false, }
        println(
          "pass " +
          n.name +
          " at " +
          r_xy(at).0.to_string() +
          "," +
          r_xy(at).1.to_string() +
          " " +
          r_layer(z),
        )
        n.tree.clear()
        n.tree.push(u_branch(leg.pin, pin))
        n.tree.push(u_branch(pin, end))
      }
    }
  }
  for name in removed {
    if !nets.any(n => n.name == name) {
      fail("missing " + name)
    }
  }
  println("nets " + nets.length().to_string())
  let mut best = None
  let mut price = 1.0e20
  let mut count = 0
  for trial in config.seed..<(config.seed + config.trial_count) {
    let work = nets.copy()
    if trial % 2 == 1 {
      work.rev_in_place()
    }
    for _ in 0..<(trial / 2 % work.length()) {
      work.push(work.remove(0))
    }
    if trial > config.seed {
      for n in nets {
        for b in n.tree {
          s.paint(b, -1)
          b.path = []
          b.dirty = true
        }
      }
      s.history.fill(0)
      grid.mates.fill(0)
    }
    if follow > 0 {
      s.follow = follow
      for t in fixed {
        if t.layer == "via" || !full.contains(t.net) || high.contains(t.net) {
          continue
        }
        let mate = t.net[:t.net.length() - 1].to_owned() +
          (if t.net.has_suffix("_P") { "N" } else { "P" })
        let id = grid.owners[mate]
        for k in u_cells(t) {
          for dx in -6..<=6 {
            for dy in -6..<=6 {
              if dx * dx + dy * dy <= 36 {
                grid.mates[k + dx + dy * RX] = id
              }
            }
          }
        }
      }
    }
    let ok = g_negotiate(s, work, high, trial, config.passes, config.laminate)
    if !ok {
      continue
    }
    let floor = fixed.length()
    for n in nets {
      for b in n.tree {
        s.emit(n, b)
      }
    }
    let extra = fixed[:floor].to_owned().filter(t => full.contains(t.net))
    let ts = extra + f_canonical(fixed[floor:].to_owned())
    while fixed.length() > floor {
      ignore(fixed.pop())
    }
    let board = {
      ..placed,
      traces: fixed.filter(t => !full.contains(t.net)) + ts,
    }
    let (h, cost, score) = g_grade(s, board, groups, direct, ts) catch {
      e =>
        if split {
          println(e)
          continue
        } else {
          raise e
        }
    }
    println("\{trial} \{cost} \{score}")
    count += 1
    if cost < price {
      best = Some(h)
      price = cost
    }
  }
  println("feasible \{count} / \{config.trial_count}")
  guard best is Some(result) else { fail("Not negotiated") }
  result
}

///|
fn g_negotiate(
  s : SRoute,
  nets : Array[SNet],
  high : Set[String],
  seed : Int32,
  passes : Int32,
  laminate : Bool,
) -> Bool {
  let mut last = ""
  for pass in 0..<passes {
    s.fee = if pass < 35 {
      65 + pass * 13
    } else if pass % 10 == 0 {
      175
    } else {
      780
    }
    for n in nets {
      let ext = high.contains(n.name)
      for b in n.tree {
        s.paint(b, -1)
        s.holes(b, 1)
      }
      for b in n.tree {
        if !b.dirty && s.conflict(b, 0) == 0 {
          continue
        }
        s.holes(b, -1)
        let reverse = if pass < 5 {
          seed % 4 >= 2
        } else {
          (pass + seed) % 2 == 1
        }
        let transfer = if ext { [0, 160, -125, 440][seed / 3 % 4] } else { 40 }
        let access = g_access(b, ext, seed)
        let mut path = s.search(
          n,
          access,
          reverse,
          external=ext,
          transfer~,
          laminate~,
        )
        if path.is_empty() {
          path = s.search(
            n,
            access,
            !reverse,
            external=ext,
            transfer~,
            laminate~,
          )
        }
        if !path.is_empty() {
          b.path = path
        }
        s.holes(b, 1)
      }
      for b in n.tree {
        s.paint(b, 1)
        s.holes(b, -1)
      }
      s.mark_mate(n)
    }
    let failures = []
    let mut total = 0
    let mut missing = false
    for n in nets {
      for b in n.tree {
        s.paint(b, -1)
      }
      for b in n.tree {
        let count = s.conflict(b, 42 + pass)
        b.dirty = count > 0 || b.path.is_empty()
        if b.dirty {
          if b.path.is_empty() {
            missing = true
          }
          failures.push(n.name + "@" + b.pin.address + ":" + count.to_string())
          total += count
        }
      }
      for b in n.tree {
        s.paint(b, 1)
      }
    }
    if failures.is_empty() {
      g_polish(s, nets, high, laminate, seed)
      return true
    }
    last = "\{pass} \{total} \{failures.length()} " + failures.join(" ")
    if pass == 2 && missing {
      break
    }
  }
  println("open \{seed} " + last)
  false
}

///|
fn g_polish(
  s : SRoute,
  nets : Array[SNet],
  high : Set[String],
  laminate : Bool,
  seed : Int32,
) -> Unit {
  for pass in 0..<2 {
    s.fee = if pass == 0 { -2 } else { -3 }
    for n in nets {
      let ext = high.contains(n.name)
      for b in n.tree {
        s.paint(b, -1)
        s.holes(b, 1)
      }
      for b in n.tree {
        s.holes(b, -1)
        if b.path.length() >= 8 {
          let mut best = s_cost(b.path, 0, s.g).0
          for rev in [true, false] {
            let next = s.search(
              n,
              g_access(b, ext, seed),
              rev,
              external=ext,
              laminate~,
            )
            if next.is_empty() {
              continue
            }
            let c = s_cost(next, 0, s.g).0
            if c < best {
              best = c
              b.path = next
            }
          }
        }
        s.holes(b, 1)
      }
      for b in n.tree {
        s.paint(b, 1)
        s.holes(b, -1)
      }
    }
  }
}

///|
fn g_compile(
  profile : Json,
  explore~ : Bool = false,
) -> (Geometry, Json, Array[GBore]) raise {
  let prefix = "public/t2-f/T2."
  let base = i_baseline(prefix)
  let build = @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
  guard build is Object(obj) else { fail("Expected F") }
  let mapping : Map[String, String] = @json.from_json(obj["aliases"])
  let direct = Set::from_iter(mapping.keys())
  let keys = t_channels(base, direct~).keys().collect()
  keys.sort()
  let all = f_groups(keys, direct)
  guard profile is { "regions": raw, .. } && obj["board"] is "T2-F" else {
    fail("Expected Rev F design and G regions")
  }
  let regions : Array[GRegion] = @json.from_json(raw)
  let log : Array[Json] = []
  let mut h = base
  for region in regions {
    let groups = g_group_pick(all, region)
    guard region.trial_count > 0 &&
      region.seed >= 0 &&
      region.passes > 0 &&
      region.roots.all(k => groups.any(b => b.roots.any(n => n.has_prefix(k)))) &&
      region.sites.all(t => h.parts.any(p => p.id == t.id)) else {
      fail("Invalid route or component selection")
    }
    let previous = h
    h = g_run(h, groups, region, direct)
    let nets = groups.map(b => b.nets).flatten()
    fn region_len(board : Geometry) {
      k_sum(
        board.traces.filter(t => {
          nets.contains(t.net) || region.release.any(k => t.net.has_prefix(k))
        }),
      )
    }
    log.push({
      "channels": groups.map(b => b.keys).flatten(),
      "old_mm": region_len(previous),
      "new_mm": region_len(h),
    })
  }
  for
    n in [
      "GMAC1_TXCTL", "GMAC1_TXD0", "B_SWDIO", "RK_RX", "SARADC_VIN0_BOOT", "SARADC_VIN1_RECOVERY",
      "B_NetP13_12", "CAM2_EN", "CAM2_GPIO", "TYPEC0_PWREN", "SSD_CLKREQ_L", "SSD_PERST_L",
      "SSD_WAKE_L", "DEBUG_RX", "DEBUG_TX",
    ] {
    h = g_direct(h, n)
  }
  h = g_compact(h)
  h = e_impedance(
    h,
    sections=["D", "SERVICE", "TX", "TYPEC0_TX1", "DP_TX_AUX"],
    strict=true,
  )
  let spec : @compiler.Spec = @json.from_json(obj["spec"])
  if profile is { "refine": Array(roots), .. } {
    for key in roots {
      guard key is String(root) &&
        all.iter().find_first(b => b.roots.contains(root)) is Some(b) else {
        fail("Unknown tuning section")
      }
      h = g_refine(h, b, direct)
    }
  }
  if profile is { "match": Array(targets), .. } {
    for key in targets {
      guard key is String(root) &&
        all.iter().find_first(b => b.roots.contains(root)) is Some(b) else {
        fail("Unknown impedance section")
      }
      h = g_match(h, root, b, direct)
    }
  }
  if profile is { "repair": Array(changes), .. } {
    for change in changes {
      guard change is { "only": selection, .. } else {
        fail("Missing leg selection")
      }
      let config : GRegion = @json.from_json(change)
      let only : Array[String] = @json.from_json(selection)
      let groups = g_group_pick(all, config)
      guard !groups.is_empty() && config.sites.is_empty() else {
        fail("Invalid repair group")
      }
      h = g_run(
        h,
        groups,
        config,
        direct,
        only~,
        split=true,
        stitch=change is { "stitch": true, .. },
      )
    }
  }
  if profile is { "trim": Array(names), .. } {
    for name in names {
      guard name is String(n) && g_control(n) else { fail("Invalid control") }
      h = g_direct(h, n, saving=true)
    }
  }
  if profile is { "splice": Array(tasks), .. } {
    for task in tasks {
      guard task is String(root) &&
        all.iter().find_first(b => b.roots.contains(root)) is Some(b) else {
        fail("Unknown splice section")
      }
      h = g_splice(h, b, direct)
    }
  }
  if profile is { "finish": Array(targets), .. } {
    for key in targets {
      guard key is String(root) &&
        all.iter().find_first(b => b.roots.contains(root)) is Some(b) else {
        fail("Unknown tuning section")
      }
      h = g_match(h, root, b, direct)
    }
  }
  if profile is { "prune": true, .. } {
    h = g_prune(h)
  }
  if profile is { "late": Array(plan), .. } {
    for step in plan {
      h = g_late(h, step, all, direct)
    }
  }
  let grounded = { ..k_router(h), width: 122000, }
  global_returns(grounded, spec, additional=high_repairs(h))
  h = { ..h, traces: grounded.traces, }
  if profile is { "retire": true, .. } {
    h = g_retire(h, base)
  }
  if profile is { "recover": Array(changes), .. } {
    for step in changes {
      h = g_late(h, step, all, direct)
    }
    h = g_stitch(g_slide(h))
    let rebuild = { ..k_router(h), width: 122000, }
    global_returns(rebuild, spec, additional=high_repairs(h))
    h = g_retire({ ..h, traces: rebuild.traces, }, base)
  }
  if profile is { "phase": Array(roots), .. } {
    for root in roots {
      guard root is String(n) &&
        all.iter().find_first(b => b.roots.contains(n)) is Some(b) &&
        b.keys.length() == 1 else {
        fail("Ambiguous phase adjustment")
      }
      h = g_window(h, b, direct, phase=true)
    }
  }
  if profile is { "auxiliary": nets, .. } {
    h = g_mac(h, @json.from_json(nets))
  }
  let bores = g_bores(h)
  println("blind " + bores.length().to_string())
  let after = e_summary(h, keys, mapping, bores~)
  println(
    "final " +
    k_sum(h.traces).to_string() +
    " " +
    h.traces.filter(t => t.layer == "via").length().to_string() +
    " " +
    h.traces.length().to_string(),
  )
  if explore {
    return (h, after, bores)
  }
  let before = e_summary(base, keys, mapping)
  let model = @compiler.index(h.parts, h.traces, h.planes)
  let changed = model.nets
    .keys()
    .filter(n => {
      h.traces.filter(t => t.net == n) != base.traces.filter(t => t.net == n)
    })
    .collect()
  let moved : Array[Json] = []
  for i, p in h.parts {
    let prior = base.parts[i]
    if p != prior {
      moved.push({
        "id": p.id,
        "from_x": prior.x,
        "from_y": prior.y,
        "x": p.x,
        "y": p.y,
      })
    }
  }
  obj["board"] = "T2-G"
  obj["joint"] = {
    "profile": profile,
    "source": review_hash(prefix + "json"),
    "copper": review_hash(prefix + "copper.json"),
    "parent": obj["compiled"],
    "before": before,
    "after": after,
    "rules": e_rules(),
    "regions": log,
    "moves": moved,
    "parent_uncovered_mm": t_reference(base, prefix + "copper.json").uncovered_mm,
  }
  obj["compiled"] = @json.to_json(@compiler.measure(model, spec))
  obj["rerouted"] = @json.to_json(changed)
  obj["reused"] = @json.to_json(
    model.nets.keys().filter(n => !changed.contains(n)).collect(),
  )
  obj["rails"] = @json.to_json(@compiler.power(spec, model))
  obj["skew"] = @json.to_json(t2_skew(h, mapping))
  g_gate(
    base,
    h,
    @json.from_json(profile),
    spec,
    keys,
    direct,
    before,
    after,
    regions,
  )
  (h, build, bores)
}

///|
fn high_repairs(g : Geometry) -> Set[String] {
  let names = Set([])
  for t in g.traces {
    if t.layer == "via" && s_monitored(t.net) {
      names.insert(t.net)
    }
  }
  names
}

///|
fn g_trial(config : String, out : String) -> Unit raise {
  let raw = @json.parse(@fs.read_file_to_string(config))
  if raw is { "start": String(from), "paths": Array(paths), .. } {
    let g = i_baseline(from)
    guard @json.parse(@fs.read_file_to_string("public/t2-f/T2.compile.json"))
      is { "aliases": aliases, .. } else {
      fail("aliases")
    }
    let mapping : Map[String, String] = @json.from_json(aliases)
    let direct = Set::from_iter(mapping.keys())
    let keys = t_channels(g, direct~).keys().collect()
    keys.sort()
    let all = f_groups(keys, direct)
    for step in paths {
      guard step is { "only": selection, .. } else { fail("which leg") }
      let config : GRegion = @json.from_json(step)
      let only : Array[String] = @json.from_json(selection)
      println("TEST " + config.roots.join("/") + " " + only.join("/"))
      let h = g_late(g, step, all, direct, experiment=true) catch {
        e => {
          println(e)
          continue
        }
      }
      let bores = g_bores(h) catch {
        e => {
          println(e)
          continue
        }
      }
      let stats = e_summary(h, keys, mapping, bores~)
      if stats is Object(o) {
        o.remove("channels")
        o.remove("samples")
        println(@json.to_json(o).stringify())
      }
    }
    return
  }
  let (h, after, _) = g_compile(
    if raw is Array(_) {
      { "regions": raw }
    } else {
      raw
    },
    explore=true,
  )
  @fs.write_string_to_file(out + ".json", @json.to_json(h.traces).stringify())
  @fs.write_string_to_file(
    out + ".parts.json",
    @json.to_json(h.parts).stringify(),
  )
  @fs.write_string_to_file(out + ".summary.json", after.stringify(indent=2))
}

///|
/// Both polarities enter a connector's plated barrels on the same selected foil.
fn g_access(b : SBranch, high : Bool, seed : Int32) -> SBranch {
  if !high || seed % 3 == 0 {
    return b
  }
  fn access(a : RPin) -> RPin {
    if a.hole {
      { ..a, cell: a.cell % RC + RC * (seed % 3 - 1), hole: false, }
    } else {
      a
    }
  }
  { ..b, pin: access(b.pin), to: b.to.map(access), }
}

///|
fn g_late(
  g : Geometry,
  step : Json,
  all : Array[FGroup],
  direct : Set[String],
  experiment~ : Bool = false,
) -> Geometry raise {
  guard step is { "only": selection, .. } else {
    fail("Missing late leg selection")
  }
  let config : GRegion = @json.from_json(step)
  let only : Array[String] = @json.from_json(selection)
  let groups = g_group_pick(all, config)
  guard (
      !groups.is_empty() ||
      (config.roots.is_empty() && !config.release.is_empty())
    ) &&
    (experiment || config.sites.is_empty()) else {
    fail("Invalid late repair group")
  }
  let open = if step is { "clear": window, .. } {
    let dims : Array[Int32] = @json.from_json(window)
    guard dims is [x, y, radius] && radius > 0 && radius <= 12000 else {
      fail("Invalid return search radius")
    }
    let tracks = g.traces.filter(t => {
      if t.net != "GND" ||
        t.layer != "via" ||
        t.width != 400 ||
        (t.x - x).abs() > radius ||
        (t.y - y).abs() > radius {
        return true
      }
      g.traces.any(q => {
        q.net == "GND" &&
        q.layer != "via" &&
        to_segment(q, t.x, t.y) < (q.width / 2 + 240).to_double()
      }) ||
      g.parts.any(p => {
        p.pads.any(a => a.net == "GND" && i_land_gap(p, a, t.x, t.y) < 240)
      })
    })
    println("released \{g.traces.length()-tracks.length()} ground stitches")
    { ..g, traces: tracks, }
  } else {
    g
  }
  let follow = if step is { "follow": Number(v, ..), .. } {
    v.to_int()
  } else {
    0
  }
  let mut h = g_run(
    open,
    groups,
    config,
    direct,
    only~,
    follow~,
    guide=if step is { "guide": raw, .. } { @json.from_json(raw) } else { [] },
    split=true,
    include_straps=step is { "straps": true, .. },
    stitch=step is { "stitch": true, .. },
    depth=step is { "depth": true, .. },
    taps=if step is { "taps": String(policy), .. } { policy } else { "" },
  )
  if step is { "guide": _, .. } {
    h = g_trim_guide(h, only)
  }
  if step is { "window": true, .. } {
    for b in groups {
      h = g_window(h, b, direct)
    }
  }
  if step is { "phase": true, .. } {
    for b in groups {
      h = g_window(h, b, direct, phase=true)
    }
  }
  if step is { "tune": Array(roots), .. } {
    for root in roots {
      guard root is String(n) &&
        groups.iter().find_first(b => b.roots.contains(n)) is Some(b) else {
        fail("Unknown tuning section")
      }
      h = g_match(h, n, b, direct)
    }
  }
  h
}
