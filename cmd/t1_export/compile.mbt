///|
/// Elaborate the core and ELF cells again. Match every package and
/// terminal before bringing in any immutable routing from the cache.
fn elaborate_t2(spec : @compiler.Spec) -> @compiler.Design raise {
  let q = i_baseline("public/t1-q/T1-Q.")
  let floor = r_floor(
    q,
    @json.from_json(
      @json.parse(
        @fs.read_file_to_string("web/elf-placements.json").replace_all(
          old="\"ref\":",
          new="\"source_id\":",
        ),
      ),
    ),
  )
  r_thermal(floor.r)
  let planes = dense_planes("U")
  let r = s_floor({ parts: floor.r.parts, traces: floor.r.traces, planes, }, q)
  let u = i_baseline("public/t1-u/T1-U.")
  guard r.parts.length() == u.parts.length() && planes == u.planes else {
    fail("Incompatible placement cache")
  }
  for i, p in r.parts {
    guard p == u.parts[i] else {
      fail("Module mismatch " + p.id + " vs " + u.parts[i].id)
    }
  }
  let d = @compiler.index(r.parts, u.traces, planes)
  spec.validate(d)
  d
}

///|
fn t2_skew(g : Geometry, aliases : Map[String, String]) -> Double raise {
  let channels = t_channels(g, direct=Set::from_iter(aliases.keys()))
  guard channels.length() == 42 else { fail("Incomplete high speed interface") }
  let mut worst = 0.0
  for _, legs in channels {
    worst = worst.max((legs[0].length - legs[1].length).abs())
  }
  worst
}

///|
fn t2_base(d : @compiler.Design, netlist : @compiler.Netlist) -> Geometry {
  let traces = d.traces.map(t => {
    ..t,
    net: netlist.aliases.get(t.net).unwrap_or(t.net),
  })
  { parts: netlist.parts, traces: traces + netlist.bridges, planes: d.planes, }
}

///|
fn t2_turns(g : Geometry, list : @compiler.Netlist) -> Bool {
  for b in list.bridges {
    for t in g.traces {
      if t.layer != "B.Cu" || t.net != b.net || t == b {
        continue
      }
      for (x, u) in [(b.x, b.u), (b.u, b.x)] {
        if (t.x == x && t.y == b.y && (t.u - x) * (u - x) > 0) ||
          (t.u == x && t.v == b.y && (t.x - x) * (u - x) > 0) {
          return false
        }
      }
    }
  }
  true
}

///|
fn t2_links(
  spec : @compiler.Spec,
  d : @compiler.Design,
  log : Array[Json],
) -> @compiler.Netlist raise {
  let groups = []
  let mut current = @compiler.synthesize(spec, d, false)
  for pair in spec.links {
    let next = @compiler.synthesize(
      { ..spec, links: groups + [pair], },
      d,
      true,
    )
    let g = t2_base(d, next)
    let skew = t2_skew(g, next.aliases)
    let smooth = t2_turns(g, next)
    let ok = skew <= spec.max_skew_mm && smooth
    log.push({
      "pair": pair,
      "worst_mm": skew,
      "no_backtrack": smooth,
      "direct": ok,
    })
    if ok {
      groups.push(pair)
      current = next
    }
  }
  println("Link decisions " + @json.to_json(log).stringify())
  current
}

///|
fn compile_t2(design : String, dir : String) -> Unit raise {
  let spec : @compiler.Spec = @json.from_json(
    @json.parse(@fs.read_file_to_string(design)),
  )
  let d = elaborate_t2(spec)
  let rails = @compiler.power(spec, d)
  println("Supply domains \{rails.length()} in \{dir}")
  let log = []
  let links = t2_links(spec, d, log)
  let baseline = @compiler.measure(d, spec)
  let order = t2_pin_order(d)
  let identity = [0, 1, 2, 3, 4, 5]
  println(
    "CAN \{@json.to_json(order[0]).stringify()} · Rev U \{@json.to_json(baseline).stringify()}",
  )
  let mut best = baseline
  let mut winner : Geometry? = None
  let mut picked = identity
  let mut chosen = ""
  let mut rebuilt = []
  let mut pruned = []
  let trials : Array[Json] = []
  for
    (name, mode, radius, can, penalty) in [
      ("reuse", 0, 0, false, 0),
      ("control", 0, 1500, true, 0),
      ("compact", 1, 1500, false, 500),
      ("balanced", 2, 1500, true, 600),
      ("local", 1, 1500, true, 800),
      ("return", 2, 1500, false, 500),
      ("bus", 3, 1500, true, 850),
      ("fixed", 4, 1500, true, 850),
    ] {
    let slots = if can && mode != 4 { order[0].0 } else { identity }
    let g = t2_base(d, links)
    let names = if radius == 0 || mode >= 3 {
      []
    } else {
      spec.signals.filter(n => {
        mode != 1 ||
        spec.movable.any(id => d.by_ref[id].pads.any(a => a.net == n))
      })
    }
    if can {
      for i in 0..<6 {
        for role in ["RX", "TX", "STB"] {
          names.push(role + i.to_string())
        }
      }
    }
    let r = {
      ..k_router(g),
      width: spec.width,
      height: spec.height,
      parts: @compiler.assign(g.parts, slots),
      traces: g.traces.filter(t => !names.contains(t.net)),
    }
    let sites = if mode > 0 && mode < 3 {
      t2_place(spec, d, r, mode)
    } else {
      0
    }
    let passes = if radius == 0 {
      0
    } else {
      t2_route(r, names, radius, penalty)
    }
    if passes == 0 && radius > 0 {
      trials.push({ "name": name, "reason": "congestion", "sites": sites })
      println(name + " rejected")
      continue
    }
    let removed = if radius > 0 { t2_stitches(r) } else { [] }
    let result = @compiler.index(r.parts, r.traces, d.planes)
    @compiler.equivalent(d, result, links, slots)
    let cand : Geometry = {
      parts: r.parts,
      traces: r.traces,
      planes: d.planes,
    }
    let skew = t2_skew(cand, links.aliases)
    let m = @compiler.measure(result, spec)
    let ok = skew <= spec.max_skew_mm &&
      @compiler.improve(baseline, m, spec.weights)
    let cost = @compiler.score(m, spec.weights)
    let moves = r.parts
      .filter(p => spec.movable.contains(p.id) && p != d.by_ref[p.id])
      .map(p => (p.id, p.x, p.y))
    println(
      name +
      " " +
      @json.to_json(m).stringify() +
      " " +
      @json.to_json(moves).stringify(),
    )
    trials.push({
      "name": name,
      "metrics": m,
      "cost": cost,
      "eligible": ok,
      "skew": skew,
      "passes": passes,
      "sites": sites,
      "moves": moves,
      "slots": slots,
      "via_penalty": penalty,
      "radius_um": radius,
      "pruned": removed.length(),
      "signals": names,
    })
    if ok && cost < @compiler.score(best, spec.weights) {
      best = m
      winner = Some(cand)
      chosen = name
      picked = slots
      rebuilt = names
      pruned = removed
    }
  }
  guard winner is Some(g) else {
    fail("No improvement meeting design constraints")
  }
  println("Selected " + chosen)
  let copied = d.nets
    .keys()
    .filter(n => {
      n != "GND" &&
      !rebuilt.contains(n) &&
      !links.aliases.contains(n) &&
      !links.bridges.any(b => b.net == n)
    })
    .collect()
  let report : Json = {
    "board": "T2",
    "baseline": baseline,
    "compiled": best,
    "winner": chosen,
    "trials": trials,
    "spec": spec,
    "rails": rails,
    "can": order,
    "slots": picked,
    "links": log,
    "aliases": links.aliases,
    "removed": links.removed,
    "rerouted": rebuilt,
    "reused": copied,
    "pruned_ground": pruned,
    "skew": t2_skew(g, links.aliases),
  }
  @fs.write_string_to_file(dir + "/T2.compile.json", report.stringify(indent=2))
  t2_export(dir, g)
}

///|
fn t2_export(
  dir : String,
  g : Geometry,
  global~ : Bool = false,
  tree~ : Bool = false,
  robust~ : Bool = false,
  bundle~ : Bool = false,
  bores? : Array[GBore],
  ordered~ : Bool = false,
  layout~ : Bool = false,
  respace~ : Bool = false,
  islands~ : Bool = false,
  usb~ : Bool = false,
  dual~ : Bool = false,
  switching~ : Bool = false,
  balance~ : Bool = false,
  share~ : Bool = false,
  socket~ : Bool = false,
  auto~ : Bool = false,
  corridor~ : Bool = false,
  fan~ : Bool = false,
  joint~ : Bool = false,
) -> Unit raise {
  let ps = g.parts
  let rev = "U"
  let width = 122000
  let height = g.planes[0].polygon[2].1 + 500
  fn write(ext : String, data : String) -> Unit raise {
    @fs.write_string_to_file(
      dir + "/T2." + ext,
      data
      .replace_all(old="T1-U", new="T2")
      .replace_all(
        old="T1 / U",
        new=if dual {
          "T2 / T"
        } else if switching {
          "T2 / S"
        } else if balance {
          "T2 / R"
        } else if share {
          "T2 / Q"
        } else if socket {
          "T2 / P"
        } else if auto {
          "T2 / O"
        } else if corridor {
          "T2 / N"
        } else if usb {
          "T2 / M"
        } else if islands {
          "T2 / L"
        } else if respace {
          "T2 / K"
        } else if layout {
          "T2 / J"
        } else if fan {
          "T2 / I"
        } else if ordered {
          "T2 / H"
        } else if bores is Some(_) {
          "T2 / G"
        } else if bundle {
          "T2 / F"
        } else if joint {
          "T2 / E"
        } else if robust {
          "T2 / D"
        } else if tree {
          "T2 / C"
        } else if global {
          "T2 / B"
        } else {
          "T2"
        },
      )
      .replace_all(old="T1 Compute", new="T2 Compute")
      .replace_all(
        old="(rev \"U\")",
        new=if dual {
          "(rev \"T\")"
        } else if switching {
          "(rev \"S\")"
        } else if balance {
          "(rev \"R\")"
        } else if share {
          "(rev \"Q\")"
        } else if socket {
          "(rev \"P\")"
        } else if auto {
          "(rev \"O\")"
        } else if corridor {
          "(rev \"N\")"
        } else if usb {
          "(rev \"M\")"
        } else if islands {
          "(rev \"L\")"
        } else if respace {
          "(rev \"K\")"
        } else if layout {
          "(rev \"J\")"
        } else if fan {
          "(rev \"I\")"
        } else if ordered {
          "(rev \"H\")"
        } else if bores is Some(_) {
          "(rev \"G\")"
        } else if bundle {
          "(rev \"F\")"
        } else if joint {
          "(rev \"E\")"
        } else if robust {
          "(rev \"D\")"
        } else if tree {
          "(rev \"C\")"
        } else if global {
          "(rev \"B\")"
        } else {
          "(rev \"T2\")"
        },
      ),
    )
  }
  write("kicad_pro", dense_rules(rev))
  let assembly = bom(ps, rev~, width~, height~)
  write(
    "bom.csv",
    if global {
      assembly.replace_all(
        old="T1-U",
        new=if dual {
          "T2-T"
        } else if switching {
          "T2-S"
        } else if balance {
          "T2-R"
        } else if share {
          "T2-Q"
        } else if socket {
          "T2-P"
        } else if auto {
          "T2-O"
        } else if corridor {
          "T2-N"
        } else if usb {
          "T2-M"
        } else if islands {
          "T2-L"
        } else if respace {
          "T2-K"
        } else if layout {
          "T2-J"
        } else if fan {
          "T2-I"
        } else if ordered {
          "T2-H"
        } else if bores is Some(_) {
          "T2-G"
        } else if bundle {
          "T2-F"
        } else if joint {
          "T2-E"
        } else if robust {
          "T2-D"
        } else if tree {
          "T2-C"
        } else {
          "T2-B"
        },
      )
    } else {
      assembly
    },
  )
  write("pins.csv", pinmap(ps))
  write("placement.csv", positions(ps))
  write("contacts.csv", k_contacts(ps, usb_x=37000))
  write("kicad_sch", schematic(ps, rev~))
  libraries(dir, ps, rev~)
  write(
    "kicad_pcb",
    board(
      ps,
      g.traces,
      rev~,
      width~,
      height~,
      planes=g.planes,
      ground_gap=if fan { 110 } else { 0 },
      drill_spans=g_drill_map(bores.unwrap_or([])),
    ),
  )
  let packet : Json = {
    "parts": ps,
    "traces": g.traces,
    "planes": g.planes,
    "buses": @t1.trunks(),
  }
  if bores is Some(entries) && packet is Object(data) {
    data["bores"] = @json.to_json(entries)
  }
  write("json", packet.stringify())
  @fs.write_string_to_file(
    dir + "/NOT_FOR_ORDER.txt",
    "T2 engineering review only. DO NOT FABRICATE OR POWER.\nDerived from T1 Rev U and ELF library cells. Shared T1 library identifiers retained.\nHOLD candidates require part and footprint review. No hardware qualification, controlled impedance, mechanical, regulatory, power or thermal sign-off.\n",
  )
}
