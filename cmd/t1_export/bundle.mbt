///|
/// One transaction includes both polarities, AC sections and connector forks.
/// Aliased sections do not own any copper.
struct FGroup {
  keys : Array[String]
  roots : Array[String]
  nets : Array[String]
}

///|
fn f_groups(keys : Array[String], direct : Set[String]) -> Array[FGroup] {
  let groups = []
  for key in keys {
    if key.has_suffix(" · B") {
      continue
    }
    let (p, n, side) = e_nets(key, direct)
    let roots = p.map(x => x[:x.length() - 2].to_owned())
    groups.push(FGroup::{
      roots,
      nets: p + n,
      keys: if side == "" {
        [key]
      } else {
        [key, key.replace_all(old=" · A", new=" · B")]
      },
    })
  }
  groups
}

///|
fn f_bank(
  g : Geometry,
  groups : Array[FGroup],
) -> Map[String, Array[@t1.Track]] {
  let bank = Map([])
  for group in groups {
    for n in group.nets {
      bank[n] = g.traces.filter(t => t.net == n)
    }
  }
  bank
}

///|
fn f_variants(
  u : UField,
  root : String,
  bank : Map[String, Array[@t1.Track]],
) -> Array[UChoice] {
  let p = root + "_P"
  let n = root + "_N"
  let old = u.choice(root, bank[p] + bank[n]).unwrap()
  let options = [old]
  fn accept(a : Array[@t1.Track], b : Array[@t1.Track]) -> Unit {
    if a.is_empty() || b.is_empty() {
      return
    }
    let ts = if a[0].net == p { a + b } else { b + a }
    if options.any(c => c.copper == ts) {
      return
    }
    if u.choice(root, ts) is Some(c) &&
      c.stubs <= old.stubs + 1 &&
      c.vias <= old.vias + 1 &&
      c.error() < 24 {
      options.push(c)
    }
  }
  let styles : Array[UStyle] = [
    { via: 1050, stub: 1640, inner: 4, bend: 29, parallel: 2, split: 2, },
    { via: 470, stub: 900, inner: 2, bend: 15, parallel: 4, split: 5, },
    { via: 410, stub: 400, inner: 0, bend: 8, parallel: 0, split: 0, },
    { via: 1600, stub: 2800, inner: 1, bend: 46, parallel: 0, split: 0, },
    { via: 300, stub: 310, inner: 2, bend: 15, parallel: 4, split: 3, },
  ]
  for (one, two) in [(p, n), (n, p)] {
    let id = u.pins[two].id
    u.stamp(bank[one], 1, mate=id)
    let arcs = f_bridges(u, two, bank[two])
    u.stamp(bank[one], -1, mate=id)
    for arc in arcs {
      accept(bank[one], arc)
    }
    for i, style in styles {
      for rev in [false, true] {
        let trunk = (i % 2 == 1) != rev
        u.stamp(bank[one], 1, mate=id)
        let walk = u.walk(two, style, rev, trunk)
        u.stamp(bank[one], -1, mate=id)
        accept(bank[one], walk)
        let lead = u.walk(one, { ..style, split: 0, }, rev, trunk)
        if !lead.is_empty() {
          u.stamp(lead, 1, mate=id)
          let other = u.walk(two, style, !rev, trunk)
          u.stamp(lead, -1, mate=id)
          accept(lead, other)
        }
      }
    }
  }
  options
}

///|
fn f_compile(profile : Json) -> (Geometry, Json) raise {
  let prefix = "public/t2-e/T2."
  let base = i_baseline(prefix)
  let build = @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
  guard build is Object(obj) && build is { "board": "T2-E", .. } else {
    fail("Expected T2-E")
  }
  let mapping : Map[String, String] = @json.from_json(obj["aliases"])
  let direct = Set::from_iter(mapping.keys())
  let keys = t_channels(base, direct~).keys().collect()
  keys.sort()
  let groups = f_groups(keys, direct)
  let bank = f_bank(base, groups)
  let start = f_ground_fanout(base)
  let u = UField::new(start, bank)
  u.engine.bundle = true
  let audit = RAudit::new(base.parts, Set([]), aliases=mapping, removed=[])
  let buses = []
  let mut g = f_bus(
    u, start, groups, bank, direct, audit, "MIPI_DPHY_DSI_TX_", buses,
  )
  guard buses[0] is { "changed": true, .. } else {
    fail("No DSI escape with split returns")
  }
  g = f_bus(u, g, groups, bank, direct, audit, "MIPI_DPHY_CSI0_RX_", buses)
  let rows = []
  let order = groups.copy()
  fn difficulty(b : FGroup) {
    bank[b.nets[0]].length() + bank[b.nets[1]].length()
  }
  order.sort_by((a, b) => difficulty(b).compare(difficulty(a)))
  for group in order {
    let (next, row) = f_run(u, g, group, bank, direct, audit)
    g = next
    let src = base.traces.filter(t => group.nets.contains(t.net))
    let delta = group.nets.any(n => bank[n] != src.filter(t => t.net == n))
    guard row is Object(details) else { fail("Missing trial") }
    details["changed"] = @json.to_json(delta)
    details["via_before"] = @json.to_json(
      src.filter(t => t.layer == "via").length(),
    )
    details["stub_before"] = @json.to_json(
      group.roots.fold(init=0, (count, k) => count + t_pair(base, k).stubs),
    )
    details["mm_before"] = @json.to_json(k_sum(src))
    rows.push(row)
  }
  let before = e_summary(base, keys, mapping)
  let after = e_summary(g, keys, mapping)
  let spec : @compiler.Spec = @json.from_json(obj["spec"])
  if after is Object(summary) {
    println(
      @json.to_json(
        [
          "unequal", "stubs", "impedance", "sum_ps", "spacing_mm", "risk_records",
        ].map(k => summary[k]),
      ).stringify(),
    )
  }
  f_gate(base, g, @json.from_json(profile), spec, keys, direct, before, after)
  let model = @compiler.index(g.parts, g.traces, g.planes)
  let changed = model.nets
    .keys()
    .filter(n => {
      g.traces.filter(t => t.net == n) != base.traces.filter(t => t.net == n)
    })
    .collect()
  obj["board"] = "T2-F"
  obj["joint"] = {
    "buses": buses,
    "parent_uncovered_mm": t_reference(base, prefix + "copper.json").uncovered_mm,
    "profile": profile,
    "parent": obj["compiled"],
    "source": review_hash(prefix + "json"),
    "copper": review_hash(prefix + "copper.json"),
    "rules": e_rules(),
    "before": before,
    "after": after,
    "groups": rows,
  }
  obj["compiled"] = @json.to_json(@compiler.measure(model, spec))
  obj["rerouted"] = @json.to_json(changed)
  obj["reused"] = @json.to_json(
    model.nets.keys().filter(n => !changed.contains(n)).collect(),
  )
  obj["rails"] = @json.to_json(@compiler.power(spec, model))
  obj["skew"] = @json.to_json(t2_skew(g, mapping))
  (g, build)
}

///|
fn compile_bundle(design : String, dir : String) -> Unit raise {
  let (result, build) = f_compile(@json.parse(@fs.read_file_to_string(design)))
  @fs.write_string_to_file(dir + "/T2.compile.json", build.stringify(indent=2))
  t2_export(dir, result, global=true, robust=true, joint=true, bundle=true)
}

///|
fn f_product(
  u : UField,
  group : FGroup,
  bank : Map[String, Array[@t1.Track]],
) -> Array[UChoice] {
  let mut cs = [
    UChoice::{ copper: [], price: 0, stubs: 0, vias: 0, da: 0, db: 0, },
  ]
  for root in group.roots {
    let next = []
    let neighbors = group.nets.filter(n => n != root + "_P" && n != root + "_N")
    for n in neighbors {
      u.stamp(bank[n], 1)
    }
    let pool = f_variants(u, root, bank)
    for n in neighbors {
      u.stamp(bank[n], -1)
    }
    if !neighbors.is_empty() {
      for alt in f_variants(u, root, bank) {
        if !pool.any(c => c.copper == alt.copper) {
          pool.push(alt)
        }
      }
    }
    for ic, c in pool {
      for ia, a in cs {
        if (ia == 0 && ic == 0) ||
          !c.copper.any(t => {
            a.copper.any(q => foreign_touch(t, q, clearance=100))
          }) {
          next.push(UChoice::{
            copper: a.copper + c.copper,
            price: a.price + c.price,
            stubs: a.stubs + c.stubs,
            vias: a.vias + c.vias,
            da: a.da + c.da,
            db: a.db + c.db,
          })
        }
      }
    }
    cs = next
  }
  cs
}

///|
fn f_local(fixed : Geometry, ts : Array[@t1.Track]) -> Geometry {
  let mut x0 = 122000
  let mut y0 = 111500
  let mut x1 = 0
  let mut y1 = 0
  for t in ts {
    x0 = x0.min(t.x).min(t.u)
    y0 = y0.min(t.y).min(t.v)
    x1 = x1.max(t.x).max(t.u)
    y1 = y1.max(t.y).max(t.v)
  }
  e_box(
    fixed,
    (x0 + x1) / 2,
    (y0 + y1) / 2,
    (x1 - x0) / 2 + 6000,
    (y1 - y0) / 2 + 6000,
  )
}

///|
struct FScore {
  gap : Int32
  unequal : Int32
  flags : Int32
  coupled : Double
  spacing : Double
  z : Double
  via_mm : Double
  price : Double
}

///|
fn f_bundle_score(
  g : Geometry,
  c : UChoice,
  group : FGroup,
  direct : Set[String],
  audit : RAudit,
) -> FScore raise {
  let mut gap = 0
  let mut unequal = 0
  let mut delay = 0.0
  for k in group.keys {
    let pair = e_pair(g, k, direct)
    if pair.gap() > 0 {
      unequal += 1
    }
    gap += pair.gap()
    delay += pair.delay()
  }
  audit.pairs(g, sections=group.roots)
  let mut flags = 0
  let mut coupled = 0.0
  let mut spacing = 0.0
  let mut z = 0.0
  for root in group.roots {
    let s = audit.screens[root]
    if s.outside() {
      flags += 1
    }
    coupled += s.coupled
    spacing += s.spacing
    z += s.worst
  }
  let mut via_mm = 0.0
  for t in c.copper {
    if t.layer == "via" {
      via_mm += @opt.reference_gap(t, g.parts, g.traces).unwrap_or(999.0)
    }
  }
  let price = (gap * 42 +
    unequal * 110 +
    flags * 78 +
    c.stubs * 38 +
    c.vias * 16 +
    c.copper.length()).to_double() +
    8.0 * delay +
    5.0 * spacing -
    0.5 * coupled +
    1.5 * z +
    4.0 * k_sum(c.copper) +
    via_mm * 3.0
  { gap, unequal, flags, coupled, spacing, z, via_mm, price, }
}

///|
fn f_run(
  u : UField,
  g : Geometry,
  group : FGroup,
  bank : Map[String, Array[@t1.Track]],
  direct : Set[String],
  audit : RAudit,
) -> (Geometry, Json) raise {
  let fixed = {
    ..g,
    traces: g.traces.filter(t => !group.nets.contains(t.net)),
  }
  for n in group.nets {
    u.stamp(bank[n], -1)
  }
  let choices = f_product(u, group, bank)
  let old = choices.remove(0)
  let before = f_bundle_score(g, old, group, direct, audit)
  let prev = group.keys.map(k => e_pair(g, k, direct))
  let prior = group.roots.map(root => audit.screens[root])
  let clock = e_part(g, "X202")
  let mut best = before
  let mut win = old
  fn rank(c : UChoice) {
    (c.stubs * 51 + c.vias * 24 + c.copper.length()).to_double() +
    c.error() * 16.0 +
    c.price +
    k_sum(c.copper) * 2.0
  }
  choices.sort_by((a, b) => rank(a).compare(rank(b)))
  let mut tries = 0
  let mut fit = 0
  for c in choices {
    let less = c.vias < old.vias || c.stubs < old.stubs

    if c.vias > old.vias ||
      c.stubs > old.stubs ||
      c.error() > 14.0 ||
      k_sum(c.copper) + c.error() >
      k_sum(old.copper) + (if less { 13.0 } else { 0.4 }) ||
      c.copper.any(t => t.y.max(t.v) > 110860 || e_keepout(clock, t, 300)) {
      continue
    }
    let h = { ..g, traces: c.copper, }
    if prev.any(p => e_pair(h, p.name, direct).gap() > p.gap()) {
      continue
    }
    let box = f_local(fixed, c.copper)
    if c.copper.any(t => {
        !old.copper.contains(t) &&
        (
          box.traces.any(q => foreign_touch(q, t, clearance=100)) ||
          box.parts.any(p => copper_on_body(p, t, rounded=true, clearance=100))
        )
      }) {
      continue
    }

    if tries >= 50 {
      break
    }
    tries += 1
    let simple = u.balance(group.roots, c, box.traces)
    let trial = if less && simple.error() > 0.25 && tries <= 14 {
      f_retime(u, group, c)
    } else {
      simple
    }
    if trial.error() > 0.25 {
      continue
    }
    let proposal = { ..g, traces: box.traces + trial.copper, }
    let steer = if less {
      e_delay(proposal, group.keys[0], direct)
    } else {
      proposal
    }
    let tuned = e_impedance(
      { ..box, traces: steer.traces, },
      sections=group.roots,
    )
    let copper = f_canonical(tuned.traces[box.traces.length():].to_owned())
    if copper.filter(f_rt5).any(t => !old.copper.contains(t)) ||
      old.copper.filter(f_rt5).any(t => !copper.contains(t)) {
      continue
    }
    if copper.any(t => e_keepout(clock, t, 300)) {
      continue
    }
    let full = { ..g, traces: fixed.traces + copper, }
    let after = group.keys.map(k => e_pair(full, k, direct))
    if after.any(p => {
        p.skew() > 0.25 ||
        p.delay() > prev.filter(q => q.name == p.name)[0].delay() + 1.0
      }) {
      continue
    }
    let cand = { ..trial, copper, }
    let score = f_bundle_score(full, cand, group, direct, audit)

    fit += 1
    if score.price >= best.price - 0.01 ||
      score.spacing > before.spacing + (if less { 10.0 } else { 0.3 }) ||
      score.flags > before.flags ||
      score.coupled < before.coupled * 0.4 {
      continue
    }
    let mut ok = true
    for i, root in group.roots {
      let q = audit.screens[root]
      if (prior[i].spacing == 0 && q.spacing > 0) ||
        (prior[i].coupled > 0 && q.coupled == 0) ||
        (q.outside() && !prior[i].outside()) {
        ok = false
      }
    }
    if ok {
      best = score
      win = cand
    }
  }
  let changed = win.copper != old.copper
  if changed {
    for n in group.nets {
      bank[n] = win.copper.filter(t => t.net == n)
    }
  }
  for n in group.nets {
    u.stamp(bank[n], 1)
  }
  let key = group.keys[0]
  println(
    "\{key} \{choices.length()}/\{tries}/\{fit} \{if changed {"OK"}else{"--"}} Δvia \{before.gap}→\{best.gap} stub \{old.stubs}→\{win.stubs} Z \{before.flags}→\{best.flags} via \{old.vias}→\{win.vias}",
  )
  let row : Json = {
    "name": key,
    "changed": changed,
    "unequal": best.unequal,
    "z": best.z,
    "via_mm": best.via_mm,
    "candidates": choices.length(),
    "balanced": fit,
    "via_before": old.vias,
    "via_after": win.vias,
    "stub_before": old.stubs,
    "stub_after": win.stubs,
    "mm_before": k_sum(old.copper),
    "mm_after": k_sum(win.copper),
  }
  (if changed { { ..g, traces: fixed.traces + win.copper, } } else { g }, row)
}

///|
/// Keep the pad escapes on a crowded launch. Cut an entire interval of the
/// via chain, then try to bridge its ends on one layer. Both endpoint holes
/// are removed if their incident tracks already use the new layer.
fn f_bridges(
  u : UField,
  name : String,
  src : Array[@t1.Track],
) -> Array[Array[@t1.Track]] {
  let s = u.engine
  let n = u.pins[name]
  let g : Geometry = { parts: s.g.r.parts, traces: src, planes: [], }
  let out = []
  for (cut, a, b) in e_excursions(g, name) {
    let first = cut[0]
    let last = cut.last().unwrap()
    for z in 0..<4 {
      let layer = r_layer(z)
      if last.width == 0 && b != "*" && b != layer {
        continue
      }
      let removed = cut.filter(t => {
        t.width > 0 && (t != first || layer == a) && (t != last || layer == b)
      })
      if !removed.any(t => t.layer == "via") && (z > 1 || cut[1].layer == layer) {
        continue
      }
      let left = src.filter(t => !removed.contains(t))
      let p : RPin = {
        address: name,
        cell: r_cell(first.x, first.y, z),
        hole: false,
      }
      let q : RPin = { ..p, cell: r_cell(last.x, last.y, z), }
      let style : UStyle = {
        via: 0,
        stub: 0,
        inner: 0,
        bend: 15,
        parallel: 1,
        split: 1,
      }
      for rev in [false, true] {
        let path = s.search(n, u_branch(p, q), rev, style~, single_layer=true)
        if path.length() < 2 || path.any(k => k / RC != z) {
          continue
        }
        let ts = left.copy()
        u_emit(path, name, ts)
        if k_sum(ts) < k_sum(src) + 9.0 && !out.contains(ts) {
          out.push(ts)
        }
      }
    }
  }
  out
}

///|
/// Seek a shorter span on the long side before folding the shorter leg.
/// Stamp the whole transaction while moving each span, including all taps.
fn f_retime(u : UField, group : FGroup, c : UChoice) -> UChoice {
  let trial = Map([])
  for name in group.nets {
    trial[name] = c.copper.filter(t => t.net == name)
    u.stamp(trial[name], 1)
  }
  let mut a = c.da
  let mut b = c.db
  for skirt in [0, 36] {
    for root in group.roots {
      for suffix in (if a > 0 { ["_P", "_N"] } else { ["_N", "_P"] }) {
        if a.abs().max(b.abs()) <= 0.20 {
          break
        }
        let (x, y) = u.refine(trial, root + suffix, a, b, skirt)
        a = x
        b = y
      }
    }
  }
  let copper = []
  for name in group.nets {
    copper.append(trial[name])
    u.stamp(trial[name], -1)
  }
  { ..c, copper, da: a, db: b, }
}

///|
/// The two return pins bracketing D1 share a Y-shaped fanout on E.
/// Free the escape channel with separate, straight ground drops.
fn f_ground_fanout(g : Geometry) -> Geometry raise {
  let yoke = g.traces.filter(t => {
    t.net == "GND" &&
    (
      (t.u, t.v) == (11850, 82800) ||
      (t.x == 12950 && t.u == 12450 && (t.y == 82200 || t.y == 83400))
    )
  })
  guard yoke.length() == 5 else { fail("P3 return topology") }
  let fixed = {
    ..g,
    traces: g.traces.filter(t => {
      !yoke.contains(t) && !t.net.has_prefix("MIPI_DPHY_DSI_TX_")
    }),
  }
  let tracks = g.traces.filter(t => !yoke.contains(t))
  for (x, y) in [(12000, 82200), (11150, 83400)] {
    let hole = e_track("GND", x, y, x, y, 450)
    let lead = e_track("GND", 12950, y, x, y, 180, layer="F.Cu")
    guard e_clear(fixed, hole) && e_clear(fixed, lead) else {
      fail("Return clearance \{x}")
    }
    tracks.push(lead)
    tracks.push(hole)
  }
  { ..g, traces: tracks, }
}

///|
/// Trunk attachment can retrace a subset of a longer edge and leave a
/// dangling endpoint inside it. Keep one continuous record of that run.
fn f_canonical(ts : Array[@t1.Track]) -> Array[@t1.Track] {
  let kept = []
  for i, t in ts {
    let mut redundant = false
    if t.layer != "via" {
      for j, q in ts {
        if j == i || q.net != t.net || t.layer != q.layer {
          continue
        }
        if to_segment(q, t.x, t.y) < 0.001 &&
          to_segment(q, t.u, t.v) < 0.001 &&
          (
            j < i ||
            to_segment(t, q.x, q.y) > 0.001 ||
            to_segment(t, q.u, q.v) > 0.001
          ) {
          redundant = true
          break
        }
      }
    }
    if !redundant {
      kept.push(t)
    }
  }
  kept
}

///|
/// Keepout for the narrow RT5 crossing from U12 to C14. A new antipad
/// through In2 can split this pour even with track clearance on all layers.
fn f_rt5(t : @t1.Track) -> Bool {
  (t.layer == "via" || t.layer == "In2.Cu") &&
  t.x.min(t.u) <= 64500 &&
  t.x.max(t.u) >= 52500 &&
  t.y.min(t.v) <= 91000 &&
  t.y.max(t.v) >= 84000
}
