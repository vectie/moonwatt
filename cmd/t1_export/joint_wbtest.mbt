///|
test "E compiler repeats the archived search against D and binds all 53 decisions" {
  let profile = @json.parse(@fs.read_file_to_string("designs/t2-e.json"))
  let (g, build) = e_compile(profile)
  let saved = i_baseline("public/t2-e/T2.")
  assert_true(
    saved.parts == g.parts &&
    saved.traces == g.traces &&
    saved.planes == g.planes,
  )
  assert_true(
    build == @json.parse(@fs.read_file_to_string("public/t2-e/T2.compile.json")),
  )
  guard build
    is {
      "board": "T2-E",
      "joint": { "rules": Array(rules), "before": before, "after": after, .. },
      ..
    } else {
    fail("Missing E")
  }
  assert_eq(rules.length(), 53)
  assert_true(
    rules[28] is { "id": 29, "mode": "search", "object": "clock", .. },
  )
  assert_true(
    rules[51] is { "id": 52, "mode": "offboard", "object": "DDR", .. },
  )
  assert_true(before is { "unequal": 21, "impedance": 15, "stubs": 63, .. })
  assert_true(
    after
    is { "unequal": 20, "impedance": 13, "stubs": 63, "clock_hits": 0, .. },
  )
}

///|
test "E refuses changed assembly, false profiles and lost D bypass geometry" {
  let d = i_baseline("public/t2-d/T2.")
  let e = i_baseline("public/t2-e/T2.")
  let cfg : ESpec = @json.from_json(
    @json.parse(@fs.read_file_to_string("designs/t2-e.json")),
  )
  guard @json.parse(@fs.read_file_to_string("public/t2-e/T2.compile.json"))
    is { "spec": spec, .. } else {
    fail("No specification")
  }
  let s : @compiler.Spec = @json.from_json(spec)
  e_gate(d, e, cfg, s)
  assert_eq(@compiler.assembly_review(d.parts).rf, "Open")
  assert_eq(@compiler.assembly_review(e.parts).rf, "Populated")
  for id in ["C209", "X202", "LM1", "J6"] {
    let h = e_install(e, [e_part(d, id)], e.traces)
    assert_true(t2_reject(() => e_gate(d, h, cfg, s)))
  }
  let c = e_part(e, "C211")
  let moved = e_install(e, [@opt.place(c, c.x + 200, c.y)], e.traces)
  assert_true(t2_reject(() => e_gate(d, moved, cfg, s)))
  for
    other in [
      { ..cfg, layers: 4, },
      { ..cfg, oscillator_mv: 3300, },
      { ..cfg, max_skew_mm: 0.26, },
      { ..cfg, min_reserve_um: 151, },
      { ..cfg, max_switch_area_mm2: 5.5, },
    ] {
    assert_true(t2_reject(() => e_gate(d, e, other, s)))
  }
}

///|
test "E clock and switch node checks use actual pads, traces and via diameters" {
  let d = i_baseline("public/t2-d/T2.")
  let g = i_baseline("public/t2-e/T2.")
  let p = e_part(g, "X202")
  assert_true(!g.traces.any(t => e_keepout(p, t, 300)))
  let x = p.x + p.w / 2 + 490
  assert_true(
    e_keepout(p, e_track("MIPI_DPHY_DSI_TX_D1_N", x, p.y, x, p.y, 400), 300),
  )
  assert_true(
    g.traces.any(t => {
      t.net == "VCC1V8_CAM" &&
      t.layer == "B.Cu" &&
      (t.x, t.y) == e_pad(p, 3) &&
      (t.u, t.v) == e_pad(e_part(g, "C256"), 1)
    }),
  )
  assert_true(e_area(d) > 8.1 && e_area(g) < 6.0)
  assert_true(e_spans(g)[0] < 3.61 && e_spans(g)[1] < 4)
}

///|
test "E has the same 42 endpoint pairs including both Type-C orientations, with no extra vias per leg" {
  let old = i_baseline("public/t2-d/T2.")
  let g = i_baseline("public/t2-e/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-e/T2.compare.json"))
    is {
      "build": {
        "aliases": mapping,
        "joint": { "after": { "channels": raw, .. }, .. },
        ..
      },
      "review": { "impedance": 13, "stubs": 63, "transitions": 377, .. },
      "connected": 1678,
      "attempted": 1678,
      "faults": 0,
      "violations": 0,
      "parity": 0,
      "unwired": 0,
      ..
    } else {
    fail("Incomplete review")
  }
  let aliases : Map[String, String] = @json.from_json(mapping)
  let direct = Set::from_iter(aliases.keys())
  let pairs : Array[EPair] = @json.from_json(raw)
  let prev = t_channels(old, direct~)
  let current = t_channels(g, direct~)
  assert_eq(pairs.length(), 42)
  assert_eq(current.length(), prev.length())
  for p in pairs {
    let key = p.name
    let a = e_pair(old, key, direct)
    assert_true(
      p == e_pair(g, key, direct) && p.skew() <= 0.25 && p.gap() <= a.gap(),
    )
    for i, l in p.legs {
      assert_true(l.vias <= a.legs[i].vias && l.mm == current[key][i].length)
      assert_eq(prev[key][i].first, current[key][i].first)
      assert_eq(prev[key][i].last, current[key][i].last)
    }
  }
}

///|
test "one outer to inner transition uses the actual depth, not a full through barrel" {
  let p = e_part(i_baseline("public/t2-e/T2."), "X202")
  let pad = p.pads[0]
  let a = { ..pad, x: 800, y: 800, net: "S_P", id: "1", }
  let b = { ..a, x: 2400, id: "2", drill: 400, }
  let h : Geometry = {
    parts: [{ ..p, pads: [a, b], }],
    planes: [],
    traces: [
      e_track("S_P", 800, 800, 1600, 800, 120),
      e_track("S_P", 1600, 800, 1600, 800, 400),
      e_track("S_P", 1600, 800, 2400, 800, 120, layer="In2.Cu"),
    ],
  }
  let l = e_leg(h, ["S_P"], "")
  assert_eq(l.vias, 1)
  assert_true((l.mm - 2.47).abs() < 0.00001)
  assert_true(
    (l.ps - (0.8 * 3.15.sqrt() + 1.67 * 4.1.sqrt()) / 0.299792458).abs() <
    0.00001,
  )
}

///|
test "E keeps each coupled section observable and controls neighbouring exposure" {
  let d = i_baseline("public/t2-d/T2.")
  let e = i_baseline("public/t2-e/T2.")
  let before = RAudit::new(d.parts, Set([]))
  let after = RAudit::new(e.parts, Set([]))
  before.pairs(d, reasons=true)
  after.pairs(e, reasons=true)
  assert_eq(after.screens.length(), before.screens.length())
  for name, a in before.screens {
    let b = after.screens[name]
    assert_true(a.coupled <= 0 || b.coupled > 0)
    assert_true(b.worst <= a.worst + 0.001)
    assert_true(a.spacing > 0 || b.spacing == 0)
  }
  assert_false(after.screens["S_PCIE_RX"].outside())
  assert_false(after.screens["USB3_OTG0_SSRX2"].outside())
  assert_true(after.screens["S_PCIE_TX"].outside())
  assert_eq(after.screens["MIPI_DPHY_DSI_TX_D3"].spacing, 0)
}

///|
test "D and E preserve the same board envelope, baseline power network and manufacturing hold" {
  let d = i_baseline("public/t2-d/T2.")
  let e = i_baseline("public/t2-e/T2.")
  assert_eq(d.parts.length(), e.parts.length())
  for i, p in e.parts {
    let prev = d.parts[i]
    assert_eq(p.id, prev.id)
    assert_eq(@opt.rear(p), @opt.rear(prev))
    assert_eq(
      p.pads.map(q => (q.id, q.net, q.drill)),
      prev.pads.map(q => (q.id, q.net, q.drill)),
    )
    if !["X202", "C256", "L201", "L202", "C215", "C209", "J6", "LM1"].contains(
        p.id,
      ) {
      assert_true(p == prev)
    }
  }
  for net in ["FP10", "FP18", "FP33"] {
    assert_true(
      e.traces.filter(t => t.net == net) == d.traces.filter(t => t.net == net),
    )
  }
  assert_true(
    @fs.read_file_to_string("public/t2-e/NOT_FOR_ORDER.txt").contains(
      "DO NOT FABRICATE",
    ),
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t2-e/drc.json"))
    is { "violations": [], "schematic_parity": [], "unconnected_items": [], .. },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t2-e/erc.json"))
    is { "sheets": [{ "violations": [], .. }], .. },
  )
}

///|
test "E via budget includes both polarities and actual used barrel depth" {
  let g = i_baseline("public/t2-e/T2.")
  let sideband = e_pair(g, "HDMI_TX_SBD", Set([]))
  assert_eq(sideband.legs.map(l => l.vias), [2, 2])
  assert_true(sideband.delay() > 3.5 && sideband.delay() < 3.6)
  let host = e_pair(g, "HOST0", Set([]))
  assert_eq(host.legs.map(l => l.vias), [2, 7])
  assert_true(host.skew() <= 0.25)
  let v = host.legs[0]
  let equal : EPair = {
    name: "counterexample",
    legs: [v, { ..v, ps: v.ps + 7.0, }],
  }
  assert_eq(equal.skew(), 0)
  assert_eq(equal.delay(), 7)
}
