///|
test "G replays the F revision and never loses an endpoint or a rail" {
  let prefix = "public/t2-g/T2."
  let f = "public/t2-f/T2."
  let raw = @json.parse(@fs.read_file_to_string("designs/t2-g.json"))
  let (g, build, bores) = g_compile(raw)
  let published = i_baseline(prefix)
  let parent = i_baseline(f)
  assert_true(
    published.parts == g.parts &&
    published.traces == g.traces &&
    published.planes == g.planes,
  )
  assert_true(
    build == @json.parse(@fs.read_file_to_string(prefix + "compile.json")),
  )
  assert_true(bores == g_verified_bores(prefix, g))
  guard build
    is {
      "board": "T2-G",
      "joint": {
        "source": String(source),
        "copper": String(copper),
        "moves": Array(moves),
        "rules": Array(rules),
        "after": after,
        ..
      },
      "spec": spec,
      "aliases": aliases,
      ..
    } else {
    fail("Missing G provenance")
  }
  assert_eq(source, review_hash(f + "json"))
  assert_eq(copper, review_hash(f + "copper.json"))
  assert_eq(rules.length(), 53)
  let cfg : @compiler.Spec = @json.from_json(spec)
  assert_eq(cfg.layers, 6)
  assert_true(parent.planes == g.planes)
  for r in cfg.rails {
    assert_true(
      g.traces.filter(t => t.net == r.0) ==
      parent.traces.filter(t => t.net == r.0),
      msg=r.0,
    )
  }
  for id in ["J38", "U209", "C8", "R356"] {
    assert_true(moves.any(x => x is { "id": String(n), .. } && n == id))
  }
  for
    id in [
      "C211", "C222", "LM1", "C209", "X202", "U203", "U204", "CFB0", "CP01",
    ] {
    assert_true(e_part(g, id) == e_part(parent, id))
  }
  let mapping : Map[String, String] = @json.from_json(aliases)
  let direct = Set::from_iter(mapping.keys())
  let keys = t_channels(g, direct~).keys().collect()
  keys.sort()
  assert_eq(keys.length(), 42)
  assert_true(e_summary(g, keys, mapping, bores~) == after)
  for k in keys {
    let p = e_pair(g, k, direct)
    assert_true(
      p.skew() <= 0.25 && p.gap() <= e_pair(parent, k, direct).gap(),
      msg=k,
    )
  }
}

///|
test "G only credits copper in actual disjoint drill spans" {
  let prefix = "public/t2-g/T2."
  let g = i_baseline(prefix)
  let bores = g_verified_bores(prefix, g)
  assert_true(!bores.is_empty())
  for b in bores {
    let t = g.traces[b.index]
    assert_true(t.net == b.net && t.x == b.x && t.y == b.y && t.layer == "via")
    let span = t_stub_layers(t, g.traces)
    assert_true(span == (1, 3) || span == (4, 6))
    assert_true(g_landed(t, bores, span))
    assert_false(g_landed(t, [], span))
    assert_false(g_landed(t, [{ ..b, x: b.x + 80, }], span))
    assert_false(g_landed(t, [{ ..b, net: "GND", }], span))
  }
  let keys = t_pairs(g.parts)
  let normal = keys.fold(init=0, (a, n) => a + t_pair(g, n).stubs)
  let actual = keys.fold(init=0, (a, n) => a + t_pair(g, n, bores~).stubs)
  assert_eq(normal - actual, bores.length())
  let raw = @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
  guard raw
    is {
      "connected": Number(n, ..),
      "attempted": Number(m, ..),
      "violations": 0,
      "parity": 0,
      "review": {
        "stubs": Number(count, ..),
        "barrels": Array(open),
        "worst_gap": Number(w, ..),
        "after_mm": Number(gap, ..),
        ..
      },
      ..
    } else {
    fail("Incomplete physical checks")
  }
  assert_true(
    m == 1678 &&
    n == m &&
    w <= 1.5 &&
    gap <=
    t_reference(i_baseline("public/t2-f/T2."), "public/t2-f/T2.copper.json").uncovered_mm +
    0.001,
  )
  assert_eq(count.to_int(), actual)
  assert_eq(open.length(), actual)
  assert_eq(
    @fs.read_file_to_string(prefix + "stubs.csv").trim().split("\n").count(),
    actual + 1,
  )
  for row in open {
    guard row is { "index": Number(i, ..), .. } else {
      fail("Missing stub location")
    }
    assert_false(bores.any(b => b.index == i.to_int()))
  }
}

///|
test "G keeps Type C branches together and D never releases DP by accident" {
  let raw = @json.parse(@fs.read_file_to_string("designs/t2-g.json"))
  guard raw is { "regions": Array(regions), .. } else {
    fail("Missing regions")
  }
  let region : GRegion = @json.from_json(regions[0])
  let groups = f_groups(
    [
      "D", "DP_TX_AUX + TYPEC0_AUX", "USB2_OTG0_D + TYPEC0_OTG · A", "USB2_OTG0_D + TYPEC0_OTG · B",
    ],
    Set([]),
  )
  assert_eq(g_group_pick(groups, { ..region, roots: ["D"], }).length(), 1)
  let usb = g_group_pick(groups, { ..region, roots: ["TYPEC0_OTG"], })
  assert_eq(usb.length(), 1)
  assert_eq(usb[0].keys.length(), 2)
  assert_eq(usb[0].nets.length(), 4)
  for
    n in [
      "GND", "IO33", "FP10", "CAN0_H", "VCC1V8_CAM", "RF_IN", "NetL2_1", "CAM1_MCLK",
    ] {
    assert_false(g_control(n))
  }
}

///|
test "G bore verification fails when a blind schedule is replaced with through holes" {
  let prefix = "public/t2-g/T2."
  let g = i_baseline(prefix)
  let p = prefix + "kicad_pcb"
  let schedule = g_verified_bores(prefix, g)
  assert_true(
    try {
      g_drill_check(g, [], p)
      false
    } catch {
      _ => true
    },
  )
  let broken = schedule.copy()
  broken[0] = { ..broken[0], index: 0, }
  assert_true(
    try {
      g_drill_check(g, broken, p)
      false
    } catch {
      _ => true
    },
  )
}

///|
test "G paired entry uses a real connector pad without adding a compensating hole" {
  let pin : RPin = {
    address: "J:1",
    cell: r_cell(16000, 19000, 0),
    hole: true,
  }
  let mate : RPin = {
    address: "D:2",
    cell: r_cell(17600, 20100, 1),
    hole: false,
  }
  let branch = u_branch(pin, mate)
  for z in 0..<2 {
    let locked = g_access(branch, true, z + 1)
    assert_false(locked.pin.hole)
    assert_eq(locked.pin.cell / RC, z)
    assert_eq(locked.pin.cell % RC, pin.cell)
    assert_eq(locked.to.unwrap().cell, mate.cell)
  }
  assert_true(g_access(branch, false, 1).pin.hole)
  assert_true(g_access(branch, true, 0).pin.hole)
}

///|
test "G width and elbow tuning leaves clearance to the other polarity's via" {
  let g = i_baseline("public/t2-g/T2.")
  let copper = g.traces.filter(t => t.net == "TX_P" || t.net == "TX_N")
  let holes = copper.filter(t => t.layer == "via")
  assert_true(!holes.is_empty())
  for h in holes {
    assert_false(
      copper.any(t => t.layer != "via" && foreign_touch(t, h, clearance=100)),
    )
  }
  let p = @t1.Track::{
    net: "TX_P",
    layer: "via",
    x: 57200,
    y: 52000,
    u: 57200,
    v: 52000,
    width: 400,
  }
  let n = @t1.Track::{
    net: "TX_N",
    layer: "F.Cu",
    x: 57440,
    y: 52880,
    u: 57440,
    v: 48080,
    width: 165,
  }
  assert_true(foreign_touch(p, n, clearance=100))
  let m = RAudit::new(g.parts, Set([]))
  m.pairs(g, sections=["TX", "SERVICE", "DP_TX_AUX"])
  for root in ["TX", "SERVICE", "DP_TX_AUX"] {
    assert_true(m.screens[root].coupled > 0 && !m.screens[root].outside())
  }
}

///|
test "G split raster keeps the inner and outer exclusions on their own halves" {
  let g = i_baseline("public/t2-g/T2.")
  let grid = RGrid::new(
    { ..k_router(g), traces: [], width: 122000, },
    split=true,
  )
  let k = r_cell(57200, 52000, 0)
  let t = @t1.Track::{
    net: "TX_P",
    layer: "F.Cu",
    x: 57200,
    y: 52000,
    u: 57200,
    v: 52080,
    width: 120,
  }
  grid.halves[k] = 0
  grid.paint(t)
  grid.paint({ ..t, layer: "In2.Cu", })
  assert_eq(grid.halves[k], 1)
  grid.paint({ ..t, layer: "In3.Cu", })
  assert_eq(grid.halves[k], 3)
  grid.halves[k] = 0
  grid.paint({ ..t, layer: "B.Cu", })
  assert_eq(grid.halves[k], 2)
  grid.paint({ ..t, layer: "via", v: t.y, width: 400, })
  assert_eq(grid.halves[k], 3)
}

///|
test "G partitions multi-drop controls at the middle of a track and preserves an explicit branch" {
  let g = i_baseline("public/t2-g/T2.")
  let a = @t1.Track::{
    net: "D",
    layer: "F.Cu",
    x: 800,
    y: 800,
    u: 1600,
    v: 800,
    width: 120,
  }
  let b = { ..a, x: 1200, u: 1200, v: 1600, }
  let t = { ..g, parts: [], traces: [a, b], }
  let paths = g_runs(t, "D")
  assert_eq(paths.length(), 3)
  assert_true(
    paths.all(p => {
      p.length() == 1 &&
      ((p[0].x, p[0].y) == (1200, 800) || (p[0].u, p[0].v) == (1200, 800))
    }),
  )
  assert_true((k_sum(paths.flatten()) - 1.6).abs() < 0.00001)
  assert_true(g_runs({ ..t, traces: [{ ..a, y: 801, }, b], }, "D").is_empty())
}

///|
test "G never treats a missing impedance sample as a match" {
  let prefix = "public/t2-g/T2."
  let build = @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
  guard build
    is {
      "joint": {
        "before": { "samples": Array(initial), .. },
        "after": {
          "samples": Array(latest),
          "impedance": 0,
          "channels": Array(rows),
          ..
        },
        ..
      },
      ..
    } else {
    fail("Missing Rev G model")
  }
  assert_eq(rows.length(), 42)
  assert_eq(latest.length(), initial.length())
  for s in initial {
    guard s is { "root": String(root), "coupled": Number(mm, ..), .. } else {
      fail("Bad sample")
    }
    guard latest
      .iter()
      .find_first(z => z is { "root": String(id), .. } && root == id)
      is Some(
        {
          "coupled": Number(size, ..),
          "target": Number(goal, ..),
          "error": Number(err, ..),
          ..
        },
      ) else {
      fail(root)
    }
    if size == 0 {
      assert_true(mm == 0, msg=root)
    } else {
      assert_true(err <= goal * 0.1, msg=root)
    }
  }
  for root in ["SSRX", "SSTX", "USB2_OTG0_D"] {
    assert_true(
      latest.any(x => x is { "root": String(n), "coupled": 0, .. } && n == root),
      msg=root,
    )
  }
}

///|
test "G shortening still respects the NPTH drill clearance on both faces" {
  let g = i_baseline("public/t2-g/T2.")
  let h = e_part(g, "H5").pads[0]
  assert_eq(h.drill, 2200)
  let bus = g.traces.filter(t => t.net == "HDMI_SDA" && t.layer != "via")
  assert_false(bus.is_empty())
  for t in bus {
    assert_true(
      to_segment(t, h.x, h.y) >= (t.width + h.drill).to_double() / 2 + 200,
    )
  }
}

///|
test "G a nearby remote trace cannot force a split via through the other half" {
  let base = i_baseline("public/t2-g/T2.")
  let h = @t1.Track::{
    net: "S",
    layer: "via",
    x: 13840,
    y: 67520,
    u: 13840,
    v: 67520,
    width: 400,
  }
  let top = { ..h, layer: "F.Cu", u: 14000, v: 67680, width: 120, }
  let inner = { ..top, layer: "In2.Cu", u: 14480, v: 68160, }
  let remote = { ..top, layer: "B.Cu", x: 14320, y: 67680, u: 13680, v: 67040, }
  let g = { ..base, traces: [h, top, inner, remote], }
  let bores = g_drill_plan(g, Set(["S"]))
  assert_true(bores is [{ first: 1, last: 3, .. }])
  let crossing = { ..remote, y: 68000, v: 67360, }
  assert_true(
    g_drill_plan({ ..g, traces: [h, top, inner, crossing], }, Set(["S"])).is_empty(),
  )
  let through = { ..top, layer: "B.Cu", }
  assert_true(
    g_drill_plan({ ..g, traces: [h, top, inner, through], }, Set(["S"])).is_empty(),
  )
}
