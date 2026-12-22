///|
priv struct Layout {
  cells : Array[Cell]
  h : Int32
  cost : Double
  sites : Int32
}

///|
fn solve_global(
  g : Geometry,
  cfg : GlobalSpec,
  signals : Array[String],
) -> Array[Layout] raise {
  let blocks = partition_board(g, signals)
  let fixed = blocks["Fixed"]
  let order = [
    "Mount", "Probes", "Input", "CAN D", "CAN C", "CAN B", "CAN A", "Rear CAN0",
    "Rear CAN1", "Rear CAN2", "Rear CAN3", "Rear CAN4", "Rear CAN5", "RT5", "LOGIC33",
    "J40", "Radio", "J5", "R7", "R11",
  ]
  guard blocks.length() == order.length() + 1 else { fail("Unexpected cell") }
  let cached : Map[String, Array[Cell]] = Map([])
  let shortlist = []
  for h in cfg.heights {
    let options = order.map(k => {
      if cached.get(k) is Some(r) {
        return r
      }
      let sites = global_sites(blocks[k], fixed, h, cfg)
      if !k.has_prefix("CAN ") && !["Input", "Mount"].contains(k) {
        cached[k] = sites
      }
      sites
    })
    let mut sites = 0
    for cells in options {
      sites += cells.length()
    }
    let weights = options.map(cells => {
      cells.map(c => cell_power_cost(c, fixed, signals))
    })
    let plans = @compiler.floorplan(weights, cfg.beam, (i, a, j, b) => {
      global_pair(options[i][a], options[j][b], signals)
    })
    println(
      "Outline \{h} sites \{@json.to_json(options.map(r=>r.length())).stringify()} survivors \{plans.length()}",
    )
    if plans.is_empty() {
      continue
    }
    let plan = plans[0]
    let cells = plan.picks.mapi((i, k) => options[i][k])
    let cost = plan.cost +
      cfg.area_weight * h.to_double() * cfg.width.to_double() / 1.0e6
    println(
      "  \{cost} \{@json.to_json(cells.map(c=>(c.name,c.dx,c.dy,c.turns))).stringify()}",
    )
    shortlist.push(Layout::{ cells: cells + [fixed], h, cost, sites, })
  }
  shortlist.sort_by((a, b) => a.cost.compare(b.cost))
  shortlist
}

///|
fn global_signals() -> Array[String] {
  let ns = [
    "RADIO_RX", "MON_TX", "OBS_B", "B_EVENT", "HP_L", "HP_R", "NetDT24_2", "LMIC_P",
    "IMU_MISO", "IMU_MOSI", "IMU_SCK", "IMU_CS",
  ]
  for i in 0..<6 {
    for role in ["RX", "TX", "STB"] {
      ns.push(role + i.to_string())
    }
    for role in ["_H", "_L"] {
      ns.push("CAN" + i.to_string() + role)
    }
  }
  ns
}

///|
fn materialize(g : Geometry, plan : Layout) -> Geometry {
  let placed : Map[String, @t1.Part] = Map([])
  let traces = []
  let mut dx = 0
  for c in plan.cells {
    for p in c.parts {
      placed[p.id] = p
    }
    if c.name == "RT5" {
      dx = c.dx
    }
    traces.append(c.tracks)
  }
  {
    parts: g.parts.map(p => placed[p.id]),
    traces,
    planes: global_planes(g, plan.h, dx),
  }
}

///|
fn floor_budget(profile : Json, base : @compiler.Spec) -> @compiler.Spec raise {
  let weights : @compiler.Weights = if profile is { "weights": w, .. } {
    @json.from_json(w)
  } else {
    base.weights
  }
  let ambient_c : Int32 = if profile is { "ambient_c": c, .. } {
    @json.from_json(c)
  } else {
    base.ambient_c
  }
  guard weights.mm > 0 &&
    weights.via > 0 &&
    weights.corner >= 0 &&
    weights.part >= 0 else {
    fail("Invalid routing weights")
  }
  { ..base, weights, ambient_c, }
}

///|
fn compile_global(design : String, dir : String) -> Unit raise {
  let profile = @json.parse(@fs.read_file_to_string(design))
  let cfg : GlobalSpec = @json.from_json(profile)
  guard cfg.parent == "T2" &&
    cfg.width == 122000 &&
    cfg.layers == 6 &&
    cfg.bank_turns.all(turn => turn == 0 || turn == 2) &&
    cfg.area_weight >= 0 &&
    cfg.heights.all(h => h > 0 && h <= 113000) else {
    fail("Invalid T2 floor specification")
  }
  let original = i_baseline("public/t2/T2.")
  let build = @json.parse(@fs.read_file_to_string("public/t2/T2.compile.json"))
  guard build is Object(obj) else { fail("No parent") }
  let spec = floor_budget(profile, @json.from_json(obj["spec"]))
  let aliases : Map[String, String] = @json.from_json(obj["aliases"])
  let parent = @compiler.index(original.parts, original.traces, original.planes)
  let rails = @compiler.power(spec, parent)
  if profile is { "weights": _, .. } || profile is { "ambient_c": _, .. } {
    obj["spec"] = @json.to_json(spec)
    obj["rails"] = @json.to_json(rails)
  }
  let baseline = @compiler.measure(parent, spec)
  let signals = global_signals()
  let shortlist = solve_global(original, cfg, signals)
  let trials : Array[Json] = []
  let mut lowest = 1.0e12
  let mut rebuilt = []
  let mut best : (Geometry, Layout, String, @compiler.Metrics)? = None
  for k, plan in shortlist {
    if k >= 3 {
      break
    }
    let g = materialize(original, plan)
    let (active, taps) = reuse_trunks(g, parent, signals)
    for via in cfg.via_costs {
      let r = {
        ..k_router(g),
        width: cfg.width,
        height: plan.h,
        parts: g.parts,
        traces: g.traces.copy(),
      }
      let name = "\{plan.h} / \{via}"
      let passes = t2_route(r, active, 1500, via, taps~)
      if passes == 0 {
        println(name + " congestion")
        trials.push({
          "name": name,
          "reason": "congestion",
          "sites": plan.sites,
        })
        continue
      }
      global_trim(r)
      global_returns(r, spec)
      let cand = { ..g, traces: r.traces, }
      let result = @compiler.index(cand.parts, cand.traces, cand.planes)
      @compiler.equivalent(
        parent,
        result,
        { parts: parent.parts, aliases: {}, bridges: [], removed: [], },
        [0, 1, 2, 3, 4, 5],
      )
      let m = @compiler.measure(result, spec)
      let skew = t2_skew(cand, aliases)
      let ok = skew <= spec.max_skew_mm &&
        @compiler.improve(baseline, m, spec.weights) &&
        m.segments <= baseline.segments
      let cost = @compiler.score(m, spec.weights) +
        plan.h.to_double() * 0.122 * cfg.area_weight
      println(name + " " + @json.to_json(m).stringify())
      trials.push({
        "name": name,
        "metrics": m,
        "eligible": ok,
        "cost": cost,
        "passes": passes,
        "sites": plan.sites,
        "skew": skew,
      })
      if ok && cost < lowest {
        lowest = cost
        best = Some((cand, plan, name, m))
        rebuilt = active
      }
    }
  }
  guard best is Some((cand, plan, name, m)) else { fail("No eligible route") }
  let moves = cand.parts
    .filter(p => p != parent.by_ref[p.id])
    .map(p => (p.id, p.x, p.y))
  let reused = parent.nets
    .keys()
    .filter(n => {
      !rebuilt.contains(n) &&
      n != "GND" &&
      original.traces.filter(t => t.net == n) ==
      cand.traces.filter(t => t.net == n)
    })
    .collect()
  obj["global"] = {
    "width": cfg.width,
    "height": plan.h,
    "parent": baseline,
    "moves": moves,
    "search": cfg,
    "cells": plan.cells
    .filter(c => c.name != "Fixed")
    .map(c => (c.name, c.dx, c.dy, c.turns, c.parts.map(p => p.id))),
    "outlines": shortlist.map(p => (p.h, p.cost, p.sites)),
  }
  obj["board"] = "T2-B"
  obj["winner"] = @json.to_json(name)
  obj["compiled"] = @json.to_json(m)
  obj["trials"] = @json.to_json(trials)
  obj["rerouted"] = @json.to_json(rebuilt)
  obj["reused"] = @json.to_json(reused)
  obj["pruned_ground"] = []
  obj["skew"] = @json.to_json(t2_skew(cand, aliases))
  println("Selected " + name)
  @fs.write_string_to_file(dir + "/T2.compile.json", build.stringify(indent=2))
  t2_export(dir, cand, global=true)
}

///|
/// A single eastbound branch leaves the audio codec network on each net.
/// Cut it at an existing grid joint and negotiate the new tail to J40.
/// Keep unchanged nets intact when their original path is still clear.
fn reuse_trunks(
  g : Geometry,
  parent : @compiler.Design,
  signals : Array[String],
) -> (Array[String], Map[String, RPin]) {
  let active = []
  let taps : Map[String, RPin] = Map([])
  let moved = g.parts.filter(p => p != parent.by_ref[p.id])
  for n in signals {
    let paths = parent.traces.filter(t => t.net == n)
    let cut = match n {
      "HP_L" => 88080
      "HP_R" => 88880
      "NetDT24_2" => 86640
      "LMIC_P" => 97520
      _ => 0
    }
    let mut keep = paths.filter(t => t.x.max(t.u) <= cut)
    if cut == 0 &&
      !n.has_prefix("CAN") &&
      !@opt.can_control(n) &&
      !moved.any(p => p.pads.any(a => a.net == n)) {
      keep = paths
    }
    if keep.any(t => {
        moved.any(p => copper_on_body(p, t)) ||
        g.traces.any(s => foreign_touch(t, s))
      }) {
      keep = []
    }
    if cut != 0 && !keep.is_empty() {
      let contacts = paths.filter(t => t.u == cut && t.x > cut)
      if contacts is [t] &&
        keep.any(s => s.layer == t.layer && s.x == t.u && s.y == t.v) {
        taps[n] = {
          address: n + " trunk",
          cell: r_cell(t.u, t.v, if t.layer == "F.Cu" { 0 } else { 1 }),
          hole: false,
        }
      } else {
        keep = []
      }
    }
    if keep.length() < paths.length() {
      active.push(n)
    }
    g.traces.append(keep)
  }
  (active, taps)
}
