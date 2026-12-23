///|
test "F includes every signal exactly once and groups both USB insertions" {
  let e = i_baseline("public/t2-e/T2.")
  let direct : Set[String] = Set(["TYPEC0_RX2_N", "TYPEC0_RX2_P"])
  let keys = t_channels(e, direct~).keys().collect()
  keys.sort()
  let groups = f_groups(keys, direct)
  assert_eq(groups.length(), 40)
  assert_eq(groups.map(b => b.keys).flatten().length(), 42)
  let bank = f_bank(e, groups)
  assert_eq(bank.length(), groups.map(b => b.nets).flatten().length())
  assert_false(bank.contains("TYPEC0_RX2_N"))
  assert_true(bank.contains("USB3_OTG0_SSRX2_N"))
  assert_eq(groups.filter(b => b.keys.length() == 2).length(), 2)
  for b in groups {
    assert_true(b.keys.all(k => keys.contains(k)))
    assert_true(b.nets.all(n => !bank[n].is_empty()))
    for k in b.keys {
      assert_true(
        e_pair(e, k, direct) ==
        e_pair(
          { ..e, traces: e.traces.filter(t => b.nets.contains(t.net)), },
          k,
          direct,
        ),
      )
    }
  }
}

///|
test "F clearance uses the CAD limit and leaves the conservative default intact" {
  let a = e_track("P", 0, 0, 2000, 0, 120)
  let b = e_track("N", 200, 220, 1800, 220, 120)
  assert_true(foreign_touch(a, b))
  assert_false(foreign_touch(a, b, clearance=100))
  assert_true(foreign_touch(a, { ..b, y: 219, v: 219, }, clearance=100))
  assert_true(
    foreign_touch(a, e_track("N", 500, 350, 500, 350, 400), clearance=100),
  )
  assert_false(foreign_touch(a, { ..b, layer: "In2.Cu", }, clearance=100))
}

///|
test "P3 return breakout rejects changed geometry and frees D1 on F.Cu" {
  let e = i_baseline("public/t2-e/T2.")
  let g = f_ground_fanout(e)
  let holes = g.traces.filter(t => t.net == "GND" && t.layer == "via")
  assert_eq(
    holes.length(),
    e.traces.filter(t => t.net == "GND" && t.layer == "via").length() + 1,
  )
  assert_false(holes.any(t => (t.x, t.y) == (11850, 82800)))
  for (x, y) in [(12000, 82200), (11150, 83400)] {
    assert_true(holes.contains(e_track("GND", x, y, x, y, 450)))
    assert_true(
      g.traces.contains(e_track("GND", 12950, y, x, y, 180, layer="F.Cu")),
    )
  }
  assert_true(t2_reject(() => ignore(f_ground_fanout(g))))
  let crossed = {
    ..e,
    traces: e.traces + [e_track("other", 11150, 83400, 11150, 83400, 400)],
  }
  assert_true(t2_reject(() => ignore(f_ground_fanout(crossed))))
}

///|
test "F rebuilds from the E board and the retained hash binds the actual copper" {
  let prefix = "public/t2-f/T2."
  let profile = @json.parse(@fs.read_file_to_string("designs/t2-f.json"))
  let (g, report) = f_compile(profile)
  let board = i_baseline(prefix)
  assert_true(
    g.parts == board.parts &&
    g.traces == board.traces &&
    g.planes == board.planes,
  )
  let build = @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
  assert_true(report == build)
  guard build
    is {
      "board": "T2-F",
      "joint": {
        "source": String(src),
        "copper": String(fill),
        "groups": Array(rows),
        "buses": Array(buses),
        "rules": Array(rules),
        ..
      },
      ..
    } else {
    fail("Missing F evidence")
  }
  assert_eq(rows.length(), 40)
  assert_eq(buses.length(), 2)
  assert_eq(rules.length(), 53)
  assert_eq(src, review_hash("public/t2-e/T2.json"))
  assert_eq(fill, review_hash("public/t2-e/T2.copper.json"))
  assert_true(buses[0] is { "family": "MIPI DSI", "changed": true, .. })
  assert_true(rows.any(x => x is { "changed": false, .. }))
  assert_true(
    rows.any(x => {
      x
      is {
        "name": "MIPI_DPHY_DSI_TX_D2",
        "changed": true,
        "stub_before": 2,
        "stub_after": 0,
        ..
      }
    }),
  )
}

///|
test "F rejects changed supply routes and stale profile inputs" {
  let e = i_baseline("public/t2-e/T2.")
  let f = i_baseline("public/t2-f/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-f/T2.compile.json"))
    is {
      "spec": raw,
      "aliases": aliases,
      "joint": { "profile": profile, "before": before, "after": after, .. },
      ..
    } else {
    fail("F comparison")
  }
  let spec : @compiler.Spec = @json.from_json(raw)
  let names : Map[String, String] = @json.from_json(aliases)
  let cfg : ESpec = @json.from_json(profile)
  let direct = Set::from_iter(names.keys())
  let keys = t_channels(e, direct~).keys().collect()
  keys.sort()
  f_gate(e, f, cfg, spec, keys, direct, before, after)
  for key in keys {
    let prior = e_pair(e, key, direct)
    let current = e_pair(f, key, direct)
    for i in 0..<2 {
      assert_true(current.legs[i].vias <= prior.legs[i].vias, msg=key)
    }
  }
  assert_true(before == e_summary(e, keys, names))
  assert_true(after == e_summary(f, keys, names))
  for
    c in [
      { ..cfg, layers: 4, },
      { ..cfg, parent: "T2-D", },
      { ..cfg, max_stubs: 63, },
      { ..cfg, width_um: 121000, },
      { ..cfg, max_skew_mm: 0.26, },
    ] {
    assert_true(
      t2_reject(() => f_gate(e, f, c, spec, keys, direct, before, after)),
    )
  }
  let extra = {
    ..f,
    traces: f.traces + [e_track("SOM12", 8000, 8000, 8480, 8000, 200)],
  }
  assert_true(
    t2_reject(() => f_gate(e, extra, cfg, spec, keys, direct, before, after)),
  )
  assert_true(
    t2_reject(() => f_gate(e, e, cfg, spec, keys, direct, before, before)),
  )
}

///|
test "F readback and the stub drill list refer to the same final geometry" {
  let prefix = "public/t2-f/T2."
  let g = i_baseline(prefix)
  let e = i_baseline("public/t2-e/T2.")
  guard @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
    is {
      "connected": 1678,
      "attempted": 1678,
      "total": 422,
      "gaps": 0,
      "violations": 0,
      "parity": 0,
      "review": {
        "barrels": Array(rows),
        "stubs": 59,
        "impedance": 10,
        "after_mm": Number(gap, ..),
        "worst_gap": Number(worst, ..),
        ..
      },
      "build": {
        "joint": {
          "after": { "unequal": 18, "via_delta": 39, "clock_hits": 0, .. },
          ..
        },
        ..
      },
      ..
    } else {
    fail("Stale reviewed board")
  }
  assert_true(gap < t_reference(e, "public/t2-e/T2.copper.json").uncovered_mm)
  assert_eq(gap, t_reference(g, prefix + "copper.json").uncovered_mm)
  assert_true(worst <= 1.5)
  let seen = Set([])
  for b in rows {
    guard b
      is {
        "index": Number(id, ..),
        "first": Number(a, ..),
        "last": Number(z, ..),
        "ground_mm": Number(dist, ..),
        ..
      } else {
      fail("Missing barrel fields")
    }
    let i = id.to_int()
    let t = g.traces[i]
    assert_eq(t.layer, "via")
    assert_false(seen.contains(i))
    seen.insert(i)
    assert_eq(t_stub_layers(t, g.traces), (a.to_int(), z.to_int()))
    assert_true(dist <= 1.5 && (a > 1 || z < 6))
  }
  assert_eq(seen.length(), 59)
  let csv = @fs.read_file_to_string(prefix + "stubs.csv")
  assert_eq(csv.split("\n").filter(line => !line.is_empty()).count(), 60)
  for k in ["D0", "D1", "D2", "D3", "CLK"] {
    let pair = e_pair(g, "MIPI_DPHY_DSI_TX_" + k, Set([]))
    assert_true(pair.legs.all(l => l.vias == 1))
    assert_eq(t_pair(g, pair.name).stubs, 0)
  }
}

///|
test "do not leave a dangling reverse retrace at a branch" {
  let line = e_track("HDMI_TX3_P", 12960, 40320, 15280, 40320, 135)
  let back = e_track("HDMI_TX3_P", 15280, 40320, 14000, 40320, 145)
  let tap = e_track("HDMI_TX3_P", 14400, 40400, 14400, 40320, 120)
  let via = e_track("HDMI_TX3_P", 15600, 39680, 15600, 39680, 400)
  let other = { ..back, layer: "F.Cu", }
  let fork = [line, back, tap, via, other]
  let unique = f_canonical(fork)
  assert_true(
    unique == [line, tap, via, other] && f_canonical(unique) == unique,
  )
  assert_eq(
    @compiler.route_coverage(fork).unique_mm,
    @compiler.route_coverage(unique).unique_mm,
  )
  assert_true(f_canonical([back, line]) == [line])
  assert_true(f_canonical([tap, tap]) == [tap])
}

///|
test "RT5 neck between U12 and C14 retains its original antipads" {
  let e = i_baseline("public/t2-e/T2.")
  let f = i_baseline("public/t2-f/T2.")
  let name = "MIPI_DPHY_CSI2_RX_CLK_N"
  assert_true(f_rt5(e_track(name, 58400, 88560, 58400, 88560, 400)))
  assert_false(f_rt5(e_track(name, 58400, 88560, 58800, 88560, 120)))
  assert_true(f.traces.contains(e_track(name, 57680, 88560, 57680, 88560, 400)))
  for t in e.traces.filter(f_rt5) {
    assert_true(f.traces.contains(t))
  }
  for t in f.traces.filter(f_rt5) {
    assert_true(e.traces.contains(t))
  }
}
