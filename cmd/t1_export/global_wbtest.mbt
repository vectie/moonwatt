///|
test "B is a physical variant, including pad identity on the reversed JST bank" {
  let a = i_baseline("public/t2/T2.")
  let b = i_baseline("public/t2-b/T2.")
  let parent = @compiler.index(a.parts, a.traces, a.planes)
  let model = @compiler.index(b.parts, b.traces, b.planes)
  @compiler.equivalent(
    parent,
    model,
    { parts: a.parts, removed: [], aliases: Map([]), bridges: [], },
    [0, 1, 2, 3, 4, 5],
  )
  assert_eq(model.nets.length(), 422)
  assert_eq(model.pins.length(), 2646)
  assert_eq(model.parts.length(), 607)
  for p in b.parts {
    let old = parent.by_ref[p.id]
    if p.group.has_prefix("CAN") && p.id.has_prefix("J") {
      assert_true(p == @opt.place(old, p.x, p.y, turns=2))
      assert_true(land_name(p) != land_name(old))
    } else {
      assert_true(p == @opt.place(old, p.x, p.y), msg=p.id)
    }
  }
  for refid in ["U23", "U33", "U2", "J40", "U15", "J1", "TP4", "H4"] {
    assert_true(model.by_ref[refid] != parent.by_ref[refid], msg=refid)
  }
  for refid in ["U20", "U21", "U22", "J33", "J39", "P1", "P2", "P3", "P4"] {
    assert_true(model.by_ref[refid] == parent.by_ref[refid], msg=refid)
  }
}

///|
test "B shortens the outline, not the layer stack or supply domain list" {
  let a = i_baseline("public/t2/T2.")
  let b = i_baseline("public/t2-b/T2.")
  let h = b.planes[0].polygon[2].1 + 500
  assert_true(h < 113000)
  assert_eq(b.planes.length(), 13)
  assert_eq(
    b.planes.map(z => (z.net, z.layer)),
    a.planes.map(z => (z.net, z.layer)),
  )
  for z in b.planes {
    assert_true(z.polygon.all(p => p.1 <= h - 500))
  }
  for z in ["CTRL12", "RT5"] {
    assert_true(
      b.planes.filter(p => p.net == z) != a.planes.filter(p => p.net == z),
    )
  }
  assert_true(b.traces.all(t => t.y.max(t.v) + t.width / 2 <= h - 400))
  assert_true(b.parts.all(p => p.y + p.h / 2 <= h))
  assert_true(b.traces.all(t => !["In1.Cu", "In4.Cu"].contains(t.layer)))
  let s = t2_spec()
  let base = @compiler.measure(@compiler.index(a.parts, a.traces, a.planes), s)
  let m = @compiler.measure(@compiler.index(b.parts, b.traces, b.planes), s)
  assert_true(@compiler.improve(base, m, s.weights))
  assert_true(
    m.vias < base.vias &&
    m.segments < base.segments &&
    m.can_mm < base.can_mm &&
    m.return_risks < base.return_risks,
  )
}

///|
test "B checks actual connector access and keeps the fast-pair tracks unchanged" {
  let a = i_baseline("public/t2/T2.")
  let b = i_baseline("public/t2-b/T2.")
  let audit = RAudit::new(b.parts, Set([]))
  audit.mechanics(
    @json.from_json(
      @json.parse(@fs.read_file_to_string("public/t1-u/T1-U.sites.json")),
    ),
  )
  for row in audit.rows {
    assert_false(
      row is { "section": "Fit", "state": "Risk", .. },
      msg=row.stringify(),
    )
  }
  assert_true(
    a.traces.filter(t => s_monitored(t.net)) ==
    b.traces.filter(t => s_monitored(t.net)),
  )
  let fast = t_channels(b, direct=Set(["TYPEC0_RX2_P", "TYPEC0_RX2_N"]))
  assert_eq(fast.length(), 42)
  for _, legs in fast {
    assert_true((legs[0].length - legs[1].length).abs() <= 0.25)
  }
}

///|
test "B legalization checks oblique crossings, same-net drills and opposite faces" {
  let a = @t1.Track::{
    x: 200,
    y: 200,
    u: 2200,
    v: 2200,
    width: 120,
    layer: "F.Cu",
    net: "A",
  }
  let b = { ..a, net: "B", x: 2200, u: 200, }
  assert_true(foreign_touch(a, b))
  assert_false(foreign_touch(a, { ..b, layer: "B.Cu", }))
  let v = { ..a, layer: "via", width: 450, u: 200, v: 200, }
  assert_true(foreign_touch(v, { ..v, x: 710, u: 710, }))
  assert_false(foreign_touch(v, { ..v, x: 800, u: 800, }))
}

///|
test "B placement does not introduce clearance or underside pad collisions between cells" {
  let b = i_baseline("public/t2-b/T2.")
  let a = i_baseline("public/t2/T2.")
  let groups = partition_board(a, global_signals())
  let moved = @compiler.index(b.parts, b.traces, b.planes)
  for name, cell in groups {
    if name == "Fixed" || name == "Input" {
      continue
    }
    let old = cell.parts[0]
    let p = moved.by_ref[old.id]
    let c = cell_move(
      cell,
      p.x - old.x,
      p.y - old.y,
      if name.has_prefix("CAN ") {
        2
      } else {
        0
      },
    )
    assert_true(c.parts.all(q => q == moved.by_ref[q.id]))
    if c.dx != 0 || c.dy != 0 || c.turns != 0 {
      assert_false(cells_clash(c, groups["Fixed"]), msg=name)
    }
  }
}

///|
test "B audit reports every outlying control via and rejects an incorrect outline" {
  let b = i_baseline("public/t2-b/T2.")
  let build = @json.parse(
    @fs.read_file_to_string("public/t2-b/T2.compile.json"),
  )
  let audit = RAudit::new(b.parts, Set([]))
  let spec = t2_spec()
  review_floor(b, audit, build, spec)
  let stats = @compiler.measure(
    @compiler.index(b.parts, b.traces, b.planes),
    spec,
  )
  assert_eq(
    audit.rows.filter(r => r is { "section": "Return", .. }).length(),
    stats.return_risks,
  )
  assert_true(audit.rows.any(r => r is { "section": "Trade-off", .. }))
  assert_true(
    t2_reject(() => {
      review_floor({ ..b, planes: dense_planes("U"), }, audit, build, spec)
    }),
  )
}

///|
test "the complete J1 dogleg clears its own ground contact after folding to In2" {
  let b = i_baseline("public/t2-b/T2.")
  let d = @compiler.index(b.parts, b.traces, b.planes)
  let j = d.by_ref["J1"]
  let ground = j.pads[1]
  let power = j.pads[0]
  assert_true(ground.net == "GND" && power.net == "SOM12" && power.drill > 0)
  let former = @t1.Track::{
    x: power.x,
    y: power.y,
    u: 14940,
    v: power.y,
    width: 620,
    layer: "B.Cu",
    net: power.net,
  }
  assert_true(copper_on_body(j, former))
  assert_false(b.traces.any(t => t.net == "SOM12" && copper_on_body(j, t)))
  let feed = b.traces.filter(t => t.net == "SOM12" && t.y > 103500)
  assert_eq(feed.length(), 2)
  let cap = d.by_ref["C209"].pads[1]
  assert_true(
    feed.any(t => {
      t.layer == "B.Cu" && t.u == cap.x && t.v == cap.y && t.width >= 620
    }),
  )
  assert_true(
    feed.any(t => {
      t.layer == "via" && t.width == 600 && t.x == feed[0].x && t.y == feed[0].y
    }),
  )
}

///|
test "B accepts a ranked layout profile without changing the function or thermal limits" {
  let spec = t2_spec()
  assert_true(floor_budget({ "parent": "T2" }, spec) == spec)
  let trial = floor_budget(
    {
      "ambient_c": 55,
      "weights": { "via": 20, "part": 6, "corner": 0.08, "mm": 1 },
    },
    spec,
  )
  assert_eq(trial.ambient_c, 55)
  assert_eq(trial.weights.via, 20.0)
  assert_eq(trial.features, spec.features)
  assert_eq(trial.limit_c, spec.limit_c)
  let b = i_baseline("public/t2-b/T2.")
  let model = @compiler.index(b.parts, b.traces, b.planes)
  assert_eq(@compiler.power(trial, model).length(), 18)
  assert_true(
    t2_reject(() => {
      ignore(@compiler.power(floor_budget({ "ambient_c": 70 }, spec), model))
    }),
  )
}

///|
test "B review archive, dimensions, copper witness and part files match the submitted geometry" {
  let prefix = "public/t2-b/T2."
  let g = i_baseline(prefix)
  let build = @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
  let data = @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
  let copper = @json.parse(@fs.read_file_to_string(prefix + "copper.json"))
  guard data
    is {
      "build": record,
      "connected": 1678,
      "attempted": 1678,
      "total": 422,
      "refilled_sha256": sha,
      "rows": Array(rows),
      ..
    } else {
    fail("Incomplete review")
  }
  assert_true(record == build)
  assert_true(
    copper is { "refilled_sha256": fingerprint, "nets": Object(reports), .. } &&
    fingerprint == sha &&
    reports.length() == 422 &&
    reports
    .values()
    .all(n => {
      n
      is {
        "status": "connected",
        "shorts": 0,
        "islands": 1,
        "unsupported": 0,
        ..
      }
    }),
  )
  assert_false(rows.any(r => r is { "section": "Fit", "state": "Risk", .. }))
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t2-b/drc.json"))
    is { "unconnected_items": [], "violations": [], "schematic_parity": [], .. },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t2-b/erc.json"))
    is { "sheets": [{ "violations": [], .. }], .. },
  )
  let bill = @fs.read_file_to_string(prefix + "bom.csv")
  assert_true(
    bill.contains("122 x 111.5 x 1.6 mm") &&
    bill.contains("T2-B") &&
    bill.contains("1=L 2=H 3=GND"),
  )
  assert_true(@fs.read_file_to_string(prefix + "pins.csv") == pinmap(g.parts))
  assert_true(
    @fs.read_file_to_string(prefix + "placement.csv") == positions(g.parts),
  )
  assert_true(@fs.path_exists(prefix + "review.zip"))
}
