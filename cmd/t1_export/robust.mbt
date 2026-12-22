///|
#derive(FromJson)
struct RobustSpec {
  parent : String
  floor_mv : Double
  floor_deg : Double
  widths_um : Array[Int32]
  supplies : Array[String]
  clearance_um : Int32
  assembly : String
}

///|
/// Only three identified BOM edits qualify. The label, pad dimensions,
/// original damping branch and all terminal nets must remain intact.
fn robust_parts(parts : Array[@t1.Part]) -> Array[@t1.Part] raise {
  parts.map(p => {
    if !["CFB0", "CF05", "CF06"].contains(p.id) {
      return p
    }
    let bulk = p.id == "CFB0"
    guard p.fit == "HOLD" &&
      p.footprint == (if bulk { "0805" } else { "0402" }) &&
      p.value ==
      (if bulk { "10u" } else if p.id == "CF05" { "4.7u" } else { "2.2u" }) else {
      fail("Unapproved substitution " + p.id)
    }
    {
      ..p,
      value: if bulk {
        "47u"
      } else {
        "10u"
      },
      mpn: if bulk {
        "GRM21BR60J476ME15L"
      } else {
        "CL05A106MP5NUNC"
      },
    }
  })
}

///|
fn robust_bank(search : Json, cfg : RobustSpec) -> String raise {
  guard search is { "front": Array(rows), "cases": Array(cases), .. } else {
    fail("Missing frontier")
  }
  let mut best = ""
  let mut smallest = 1000.0
  for row in rows {
    guard row
      is {
        "name": String(label),
        "costs": [_, _, _, _, _, _, Number(uf, ..)],
        ..
      } &&
      cases.iter().find_first(r => r is { "name": String(n), .. } && n == label)
      is Some({ "cases": Array(cs), .. }) &&
      cs.length() == 3 else {
      fail("Incomplete corner coverage")
    }
    if cs.all(c => {
        c
        is {
          "margin_mv": Number(m, ..),
          "phase_deg": Number(p, ..),
          "voltage_masks_outside": 0,
          "loop_masks_outside": 0,
          ..
        } &&
        m >= cfg.floor_mv &&
        p >= cfg.floor_deg
      }) &&
      uf < smallest {
      best = label
      smallest = uf
    }
  }
  guard best == "47+dense" else {
    fail("No approved D BOM for selection " + best)
  }
  best
}

///|
fn robust_layout(base : Geometry, cfg : RobustSpec) -> Geometry raise {
  let parts = robust_parts(base.parts).map(p => {
    match p.id {
      "C211" => @opt.place(p, 20160, 93600)
      "C222" => @opt.place(p, 31000, 96500)
      _ => p
    }
  })
  let ts = base.traces.filter(t => {
    !(t.net == "GND" &&
    ((t.x == 20320 && t.y == 101760) || (t.x == 25440 && t.y == 97360)))
  })
  fn wire(
    net : String,
    x : Int32,
    y : Int32,
    u : Int32,
    v : Int32,
    w : Int32,
  ) -> Unit {
    ts.push({
      net,
      layer: if x == u && y == v {
        "via"
      } else {
        "B.Cu"
      },
      x,
      y,
      u,
      v,
      width: w,
    })
  }
  wire("SOM12", 19652, 93600, 19760, 94720, 240)
  wire("GND", 20668, 93600, 20480, 94720, 240)
  wire("GND", 31000, 95992, 31920, 97040, 240)
  wire("IO5", 31000, 97008, 31000, 97680, 300)
  wire("IO5", 31000, 97680, 31000, 97680, 400)
  for i, t in ts {
    if t.layer == "via" || !cfg.supplies.contains(t.net) {
      continue
    }
    for w in cfg.widths_um {
      if ts[i].width >= w {
        continue
      }
      let next = { ..t, width: w, }
      if !parts.any(p => copper_on_body(p, next, clearance=cfg.clearance_um)) &&
        !ts.any(s => foreign_touch(next, s)) {
        ts[i] = next
      }
    }
  }
  for p in parts {
    if p.id == "C211" || p.id == "C222" {
      guard !ts.any(t => copper_on_body(p, t, rounded=true)) else {
        fail("Relocated land conflict " + p.id)
      }
    }
  }
  for t in ts {
    if !base.traces.contains(t) {
      guard !parts.any(p => copper_on_body(p, t, rounded=true)) &&
        !ts.any(s => s != t && foreign_touch(t, s)) else {
        fail("D clearance " + @json.to_json(t).stringify())
      }
    }
  }
  { parts, traces: ts, planes: base.planes, }
}

///|
fn compile_robust(design : String, dir : String) -> Unit raise {
  let profile = @json.parse(@fs.read_file_to_string(design))
  let cfg : RobustSpec = @json.from_json(profile)
  guard cfg.parent == "T2-C" &&
    cfg.assembly == "HOLD" &&
    cfg.floor_mv >= 0.5 &&
    cfg.floor_deg >= 45 &&
    cfg.clearance_um >= 110 &&
    cfg.widths_um.all(w => w >= 200 && w <= 400) else {
    fail("Invalid D profile")
  }
  let prefix = "public/t2-c/T2."
  let base = i_baseline(prefix)
  let search = bank_search(prefix)
  let choice = robust_bank(search, cfg)
  let (result, _) = width_tradeoff(base, cfg)
  let build = @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
  guard build is Object(obj) && build is { "board": "T2-C", .. } else {
    fail("Wrong parent")
  }
  let spec : @compiler.Spec = @json.from_json(obj["spec"])
  let model = @compiler.index(result.parts, result.traces, result.planes)
  let mapping : Map[String, String] = @json.from_json(obj["aliases"])
  let changed = model.nets
    .keys()
    .filter(n => {
      result.traces.filter(t => t.net == n) !=
      base.traces.filter(t => t.net == n)
    })
    .collect()
  let reused = model.nets.keys().filter(n => !changed.contains(n)).collect()
  let prior = obj["compiled"]
  let stats = @compiler.measure(model, spec)
  obj["board"] = "T2-D"
  obj["winner"] = @json.to_json(choice)
  obj["compiled"] = @json.to_json(stats)
  obj["robust"] = { "profile": profile, "search": search, "parent": prior }
  obj["rerouted"] = @json.to_json(changed)
  obj["reused"] = @json.to_json(reused)
  obj["skew"] = @json.to_json(t2_skew(result, mapping))
  obj["trials"] = []
  @fs.write_string_to_file(dir + "/T2.compile.json", build.stringify(indent=2))
  t2_export(dir, result, global=true, robust=true)
}
