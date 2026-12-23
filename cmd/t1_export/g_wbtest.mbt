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
    assert_true(p.skew() <= 0.25 && p.gap() == 0, msg=k)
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
  assert_eq(actual, 0)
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

///|
test "G routes beyond a blind pad while retaining drill clearance" {
  let g = i_baseline("public/t2-g/T2.")
  let via = g.traces.filter(t => t.layer == "via" && t.net == "ETH1_TRX2_N")[0]
  let isolated = { ..via, x: 800, y: 800, u: 800, v: 800, }
  let engine = { ..k_router(g), traces: [], }
  let grid = RGrid::new(engine, split=true)
  let k = r_cell(800, 800, 0)
  let old = [0, 1, 2, 3].map(z => grid.mask[k + z * RC])
  grid.paint(isolated, faces=1)
  assert_true(grid.drill[k] && grid.halves[k] == 3)
  for z in [0, 2] {
    assert_true(grid.mask[k + z * RC] != 0)
  }
  for z in [1, 3] {
    assert_eq(grid.mask[k + z * RC], old[z])
  }
  grid.paint(isolated, faces=2)
  for z in [1, 3] {
    assert_true(grid.mask[k + z * RC] != 0)
  }
}

///|
test "G waypoint paths preserve widths and reject right angle reversals" {
  let t = e_track("A", 0, 0, 800, 0, 125, layer="In2.Cu")
  let a = g_octant(t, (0, 0), (800, 320), true)
  let b = g_octant(t, (0, 0), (800, 320), false)
  assert_eq(a.length(), 2)
  assert_true(a != b && g_smooth(a[0], a[1]) && g_smooth(b[0], b[1]))
  assert_true(
    (a + b).all(q => q.layer == "In2.Cu" && q.width == 125 && q.net == "A"),
  )
  assert_true((k_sum(a) - k_sum(b)).abs() < 0.000001)
  assert_eq(g_octant(t, (0, 0), (0, 0), false).length(), 0)
  assert_false(g_smooth(t, { ..t, x: 800, v: 800, }))
  assert_false(g_smooth(t, { ..t, x: 800, u: 0, }))
}

///|
test "G trims a merged inner waypoint only up to its first branch" {
  let base = i_baseline("public/t2-g/T2.")
  let entry = e_track("A", 34880, 55920, 35040, 56080, 120, layer="In3.Cu")
  let trace = e_track("A", 35040, 56080, 35040, 57120, 120, layer="In3.Cu")
  let tap = e_track("A", 35040, 56800, 34480, 56240, 120, layer="In3.Cu")
  let land = e_track("A", 35040, 57120, 35040, 57120, 400)
  let open = { ..base, traces: [entry, trace, tap], }
  let clipped = g_trim_guide(open, ["A"])
  assert_eq(clipped.traces[1].v, 56800)
  assert_true(g_trim_guide(clipped, ["A"]).traces == clipped.traces)
  let drill = { ..open, traces: open.traces + [land], }
  assert_true(g_trim_guide(drill, ["A"]).traces == drill.traces)
  let other = { ..open, traces: [entry, trace, { ..tap, layer: "In2.Cu", }], }
  assert_true(g_trim_guide(other, ["A"]).traces == other.traces)
}

///|
test "G drill closure retains sampled sections and actual ground returns" {
  let prefix = "public/t2-g/T2."
  let g = i_baseline(prefix)
  let a = RAudit::new(g.parts, Set([]))
  let roots = t_pairs(g.parts)
  a.pairs(g, sections=roots)
  let mut sampled = 0
  for root in roots {
    let z = a.screens[root]
    if z.coupled > 0 {
      sampled += 1
      assert_false(z.outside(), msg=root)
    }
  }
  assert_eq(roots.length(), 54)
  assert_eq(sampled, 51)
  for n in ["SSRX", "SSTX", "USB2_OTG0_D"] {
    assert_true(a.screens[n].coupled == 0)
  }
  let vias = g.traces.filter(t => t.layer == "via")
  for t in vias {
    if roots.any(k => t.net == k + "_P" || t.net == k + "_N") {
      assert_true(
        @opt.reference_gap(t, g.parts, vias).unwrap_or(999.0) <= 1.5,
        msg=t.net,
      )
    }
  }
  for n in ["ETH1_TRX2_N", "TYPEC0_OTG_N", "TYPEC0_OTG_P"] {
    let ts = g.traces.filter(t => t.net == n)
    for line in ts {
      if !["In2.Cu", "In3.Cu"].contains(line.layer) {
        continue
      }
      for (x, y) in [(line.x, line.y), (line.u, line.v)] {
        assert_true(
          ts.any(t => {
            t != line &&
            (t.layer == line.layer || t.layer == "via") &&
            to_segment(t, x, y) < 0.001
          }),
          msg=n,
        )
      }
    }
  }
}

///|
test "G reopens Ethernet branches without moving clocks or exceeding the F transfer count" {
  let f = i_baseline("public/t2-f/T2.")
  let g = i_baseline("public/t2-g/T2.")
  fn monitored(h : Geometry) -> Int32 {
    h.traces.filter(t => t.layer == "via" && s_monitored(t.net)).length()
  }
  assert_eq(monitored(f), 374)
  assert_true(monitored(g) <= monitored(f))
  for
    n in [
      "GMAC1_TXCLK", "GMAC1_RXCLK", "B_NetR57_2", "B_NetR64_2", "GMAC0_RXCLK_M0",
      "GMAC0_TXCLK_M0", "FP10", "CTRL_IN",
    ] {
    assert_false(g_auxiliary(n))
    assert_true(
      g.traces.filter(t => t.net == n) == f.traces.filter(t => t.net == n),
      msg=n,
    )
  }
  fn parallel_skew(h : Geometry) -> Double {
    (k_sum(
      h.traces.filter(t => t.net == "GMAC1_TXCLK" || t.net == "B_NetR57_2"),
    ) -
    k_sum(h.traces.filter(t => t.net == "GMAC1_TXCTL" || t.net == "B_NetR55_2"))).abs()
  }
  assert_true(parallel_skew(g) <= parallel_skew(f))
  for
    n in ["GMAC1_RXD3", "GMAC1_INT", "GMAC0_RESET", "GMAC0_MDC_M0", "NetR55_2"] {
    let original = f.traces.filter(t => t.net == n && t.layer == "via")
    let now = g.traces.filter(t => t.net == n && t.layer == "via")
    assert_true(now.length() < original.length(), msg=n)
    assert_false(g_runs(g, n).is_empty(), msg=n)
  }
}

///|
test "G auxiliary routing rejects differential lines and supply nets" {
  let f = i_baseline("public/t2-f/T2.")
  for n in ["GND", "FP10", "GMAC1_RXCLK", "TYPEC0_RX2_P", "ETH1_TRX2_N"] {
    let denied = try {
      ignore(g_mac(f, [n]))
      false
    } catch {
      _ => true
    }
    assert_true(denied, msg=n)
  }
}
