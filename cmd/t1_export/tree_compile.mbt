///|
#derive(FromJson)
struct TreeSpec {
  parent : String
  layers : Int32
  return_um : Int32
  via_costs : Array[Int32]
  reach_um : Int32
  families : Array[String]
}

///|
/// Preserve both the width budget and the ground reference of every
/// new transition. An unsuccessful experiment leaves its old copper intact.
fn tree_candidate(
  r : Router,
  name : String,
  cfg : TreeSpec,
  cost : Int32,
) -> Bool raise {
  let before = r.traces.filter(t => t.net == name)
  let kept = r.traces.filter(t => t.net != name)
  let next = { ..r, traces: kept, }
  let grid = RGrid::new(next)
  let mask = FixedArray::make(RC, false)
  for t in kept {
    if t.layer == "via" && t.net == "GND" {
      t_cover(mask, t.x, t.y, radius=cfg.return_um)
    }
  }
  for p in r.parts {
    for a in p.pads {
      if a.net == "GND" && a.drill > 0 {
        t_cover(mask, a.x, a.y, radius=cfg.return_um)
      }
    }
  }
  for k in 0..<RC {
    if !mask[k] {
      grid.drill[k] = true
    }
    if k / RX * RS > r.height - 640 {
      for z in 0..<4 {
        grid.block(k + z * RC, -1)
      }
    }
  }
  let job = t2_jobs(grid, [name])[0]
  let engine = SRoute::new(grid)
  engine.extra_via = cost
  engine.fee = -1
  let size = kept.length()
  let branches = engine.legalize(job, true)
  if branches.any(b => b.path.is_empty()) {
    return false
  }
  let diameter = before.fold(init=400, fn(d, t) {
    if t.layer == "via" {
      d.max(t.width)
    } else {
      d
    }
  })
  for i in size..<kept.length() {
    let t = kept[i]
    if t.layer == "via" {
      kept[i] = { ..t, width: diameter, }
    }
  }
  global_trim(next, reach=cfg.reach_um, only=name)
  let new = kept.filter(t => t.net == name)
  let holes = new.filter(t => t.layer == "via")
  let count = before.filter(t => t.layer == "via").length()
  if holes.length() > count ||
    new.length() - holes.length() > before.length() - count ||
    k_sum(new) > k_sum(before) + 0.00001 ||
    (
      holes.length() == count &&
      new.length() == before.length() &&
      k_sum(new) + 0.01 >= k_sum(before)
    ) ||
    new.any(t => {
      r.parts.any(p => copper_on_body(p, t)) ||
      kept.any(b => b != t && foreign_touch(t, b))
    }) ||
    holes.any(t => {
      @opt.reference_gap(t, r.parts, kept).unwrap_or(999.0) >
      cfg.return_um.to_double() / 1000
    }) {
    return false
  }
  r.traces.retain(t => t.net != name)
  r.traces.append(new)
  true
}

///|
fn compile_tree(design : String, dir : String) -> Unit raise {
  let profile = @json.parse(@fs.read_file_to_string(design))
  let cfg : TreeSpec = @json.from_json(profile)
  guard cfg.parent == "T2-B" &&
    cfg.layers == 6 &&
    cfg.return_um > 0 &&
    cfg.return_um <= 1500 else {
    fail("Invalid tree specification")
  }
  let original = i_baseline("public/t2-b/T2.")
  let build = @json.parse(
    @fs.read_file_to_string("public/t2-b/T2.compile.json"),
  )
  guard build is Object(obj) else { fail("No parent") }
  let spec : @compiler.Spec = @json.from_json(obj["spec"])
  let aliases : Map[String, String] = @json.from_json(obj["aliases"])
  let parent = @compiler.index(original.parts, original.traces, original.planes)
  let baseline = @compiler.measure(parent, spec)
  let r = {
    ..k_router(original),
    width: 122000,
    height: 111500,
    traces: original.traces.copy(),
  }
  let active = parent.nets
    .keys()
    .filter(n => {
      cfg.families.any(f => n.has_prefix(f)) &&
      !s_monitored(n) &&
      @opt.is_signal(n) &&
      !n.has_suffix("_P") &&
      !n.has_suffix("_N") &&
      !n.has_suffix("MCLK") &&
      !n.has_prefix("HDMI_eARC") &&
      !n.has_prefix("TYPEC0_TX") &&
      !original.planes.any(p => p.net == n) &&
      !spec.rails.any(a => a.0 == n) &&
      original.traces
      .filter(t => t.net == n)
      .all(t => {
        if t.layer == "via" {
          t.width == 400 || t.width == 450
        } else {
          t.width == 120
        }
      })
    })
    .collect()
  active.sort()
  let trials : Array[Json] = []
  let mut winner = ""
  let mut moved = 0
  let mut accepted = 0
  for cost in cfg.via_costs {
    for n in active {
      if tree_candidate(r, n, cfg, cost) {
        accepted += 1
      }
    }
    moved += tree_vias(r, active, cfg)
    let name = "Tree +\{cost}"
    let m = @compiler.measure(
      @compiler.index(r.parts, r.traces, original.planes),
      spec,
    )
    let eligible = @compiler.improve(baseline, m, spec.weights)
    if eligible {
      winner = name
    }
    trials.push({
      "name": name,
      "sites": active.length(),
      "passes": 1,
      "metrics": m,
      "eligible": eligible,
      "cost": @compiler.score(m, spec.weights),
    })
    println(name + " " + @json.to_json(m).stringify())
  }
  let cand = { ..original, traces: r.traces, }
  let result = @compiler.index(cand.parts, cand.traces, cand.planes)
  @compiler.equivalent(
    parent,
    result,
    { parts: parent.parts, aliases: {}, bridges: [], removed: [], },
    [0, 1, 2, 3, 4, 5],
  )
  let m = @compiler.measure(result, spec)
  let skew = t2_skew(cand, aliases)
  guard @compiler.improve(baseline, m, spec.weights) &&
    m.segments <= baseline.segments &&
    skew <= spec.max_skew_mm else {
    fail("No eligible tree refinement")
  }
  let rebuilt = active.filter(n => {
    original.traces.filter(t => t.net == n) != r.traces.filter(t => t.net == n)
  })
  let kept = parent.nets
    .keys()
    .filter(n => !rebuilt.contains(n) && n != "GND")
    .collect()
  obj["tree"] = {
    "profile": profile,
    "parent": baseline,
    "accepted": accepted,
    "via_moves": moved,
    "experiment": @json.parse(
      @fs.read_file_to_string("designs/elf-experiment.json"),
    ),
  }
  obj["board"] = "T2-C"
  obj["winner"] = @json.to_json(winner)
  obj["compiled"] = @json.to_json(m)
  obj["trials"] = @json.to_json(trials)
  obj["rerouted"] = @json.to_json(rebuilt)
  obj["reused"] = @json.to_json(kept)
  obj["skew"] = @json.to_json(skew)
  @fs.write_string_to_file(dir + "/T2.compile.json", build.stringify(indent=2))
  @fs.write_string_to_file(
    dir + "/ELF.experiment.json",
    @fs.read_file_to_string("designs/elf-experiment.json"),
  )
  t2_export(dir, cand, global=true, tree=true)
}
