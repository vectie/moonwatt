///|
fn e_file(suffix : String) -> String raise {
  @fs.read_file_to_string("public/t1-e/T1-E." + suffix)
}

///|
test "E independently replays the two-sided board, footprint library, schematic and manufacturing tables" {
  let g : Geometry = @json.from_json(@json.parse(e_file("json")))
  let ps = @opt.rev_e()
  let w = @opt.D_WIDTH
  let h = @opt.D_HEIGHT
  let ts = route(ps, width=w, height=h, mode=4)
  assert_true(ps == g.parts && ts == g.traces && g.planes == @opt.d_planes())
  assert_true(board(ps, ts, rev="E", width=w, height=h) == e_file("kicad_pcb"))
  assert_true(schematic(ps, rev="E") == e_file("kicad_sch"))
  assert_true(dense_rules("E") == e_file("kicad_pro"))
  assert_true(dense_rules("D") == d_file("kicad_pro"))
  assert_true(positions(ps) == e_file("placement.csv"))
  assert_true(pinmap(ps) == e_file("pins.csv"))
  assert_true(bom(ps, rev="E", width=w, height=h) == e_file("bom.csv"))
  fn shape(text : String) -> Array[String] {
    text
    .split("\n")
    .filter(s => !s.has_prefix("(property "))
    .map(s => s.to_owned())
    .to_array()
  }
  for i, p in ps {
    let lib = @fs.read_file_to_string(
      "public/t1-e/T1.pretty/" + land_name(p) + ".kicad_mod",
    )
    assert_true(shape(lib) == shape(footprint(p, i, Map([]), true)))
  }
}

///|
test "E candidate is the minimum feasible score, excluding incomplete and out of envelope routes" {
  let g : Geometry = @json.from_json(@json.parse(e_file("json")))
  let m = @opt.measure(g.parts, g.traces, @opt.D_WIDTH, @opt.D_HEIGHT)
  let drills = @opt.drill_stats(g.parts, g.traces)
  guard @json.parse(e_file("search.json"))
    is { "runs": Array(runs), "selected": Number(k, ..), .. } else {
    fail("No E search")
  }
  assert_eq(k.to_int(), @opt.E_SELECTED)
  let options = @opt.placements_e()
  assert_eq(runs.length(), 24)
  assert_eq(options.length(), runs.length())
  let mut valid = 0
  let mut routed = 0
  for i, r in runs {
    guard r is { "trial": t, "index": Number(idx, ..), .. } else {
      fail("Missing placement")
    }
    assert_eq(idx.to_int(), i)
    assert_true(options[i] == @json.from_json(t))
    if r
      is {
        "metrics": met,
        "drills": counts,
        "score": Number(s, ..),
        "eligible": flag,
        ..
      } {
      let ok = flag is true
      routed += 1
      let stats : @opt.Metrics = @json.from_json(met)
      let vias : @opt.DrillStats = @json.from_json(counts)
      assert_eq(e_score(stats, vias), s)
      if ok {
        valid += 1
        assert_true(e_score(m, drills) <= s)
      }
      if i == @opt.E_SELECTED {
        assert_true(stats == m && vias == drills && ok)
      }
    } else {
      assert_true(i != @opt.E_SELECTED)
    }
  }
  assert_eq(routed, 8)
  assert_eq(valid, 6)
  assert_eq(m.area, 13786)
  assert_true(e_eligible(m, g.traces))
  assert_false(e_eligible({ ..m, largest_gap: 2.01, }, g.traces))
  assert_false(e_eligible({ ..m, decoupling: 23.13, }, g.traces))
  assert_false(e_eligible(m, g.traces.filter(t => t.net != "FB0")))
  let spur = { ..g.traces[0], net: "TX0", layer: "via", }
  assert_false(e_eligible(m, [..g.traces, spur]))
}

///|
test "E protects fast loops, six PHY bypass pairs, ESP32 thermal grid and buck output current paths" {
  let g : Geometry = @json.from_json(@json.parse(e_file("json")))
  let d : Geometry = @json.from_json(@json.parse(d_file("json")))
  let ts = g.traces
  for i in 0..<4 {
    let n = "SW\{i}"
    let lines = ts.filter(t => t.net == n)
    assert_true(lines == d.traces.filter(t => t.net == n))
    assert_true(lines.all(t => t.layer == "F.Cu" && t.width >= 400))
    let pad = g.parts.iter().find_first(p => p.id == "LP\{i}").unwrap().pads[1]
    for dy in [-800, 0, 800] {
      assert_true(
        ts.any(t => {
          t.net == pad.net &&
          t.layer == "via" &&
          t.x == pad.x &&
          t.y == pad.y + dy
        }),
      )
    }
  }
  for n in ["A_HSE", "B_HSE"] {
    assert_true(ts.filter(t => t.net == n).all(t => t.layer == "B.Cu"))
  }
  for i in 0..<6 {
    let phy = g.parts.iter().find_first(p => p.id == "U\{10+i}").unwrap()
    for pad in phy.pads {
      if !["RT5", "LOGIC33", "GND"].contains(pad.net) {
        continue
      }
      assert_true(
        ts.any(t => {
          t.net == pad.net &&
          t.layer == "B.Cu" &&
          t.width == 300 &&
          t.x == pad.x &&
          t.y == pad.y &&
          g.parts.any(p => {
            p.group == phy.group &&
            p.id.has_prefix("C") &&
            p.pads.any(a => a.net == t.net && a.x == t.u && a.y == t.v)
          })
        }),
      )
    }
  }
  let ep = g.parts.iter().find_first(p => p.id == "U23").unwrap().pads[56]
  for dx in [-1200, 0, 1200] {
    for dy in [-1200, 0, 1200] {
      assert_true(
        ts.any(t => {
          t.net == "GND" &&
          t.layer == "via" &&
          t.x == ep.x + dx &&
          t.y == ep.y + dy
        }),
      )
    }
  }
  for
    n in [
      "SSRX_N", "SSRX_P", "SSTX_N", "SSTX_P", "RX_P", "TX_P", "RX_N", "TX_N", "D_N",
      "D_P",
    ] {
    assert_true(
      ts.filter(t => t.net == n && t.layer != "via") ==
      d.traces.filter(t => t.net == n && t.layer != "via"),
    )
  }
}

///|
test "E published D and E deltas are reproducible from two independent ground refills" {
  let report = @json.parse(e_file("compare.json"))
  guard report
    is {
      "before": prior,
      "after": final_audit,
      "refilled_sha256": String(hash),
      ..
    } else {
    fail("No E audit")
  }
  for
    (prefix, published, audit) in [
      ("public/t1-d/T1-D.", @json.parse(d_file("compare.json")), prior),
      ("public/t1-e/T1-E.", report, final_audit),
    ] {
    let calculated = compare_packet(prefix, prefix + "copper.json")
    guard calculated
      is { "metrics": m, "coverage": c, "refilled_sha256": String(a), .. } &&
      published
      is { "metrics": om, "coverage": oc, "refilled_sha256": String(b), .. } else {
      fail("Missing metrics")
    }
    assert_eq(a, b)
    let metrics : @opt.Metrics = @json.from_json(m)
    let coverage : @opt.Coverage = @json.from_json(c)
    assert_true(metrics == @json.from_json(om))
    assert_true(coverage == @json.from_json(oc))
    let g : Geometry = @json.from_json(
      @json.parse(@fs.read_file_to_string(prefix + "json")),
    )
    let result = @opt.e_audit(g.parts, g.traces, coverage)
    assert_true(result == @json.from_json(audit))
    assert_eq(result.logic.length(), 18)
    if a == hash {
      assert_eq(metrics.vias, 554)
      assert_eq(result.drills.through_smd, 323)
      assert_eq(result.drills.small, 0)
      assert_true(g.traces.all(t => t.layer != "via" || t.width == 400))
      assert_true(metrics.largest_gap < 1.90 && metrics.can_io < 467)
      assert_true(coverage.uncovered_mm / coverage.signal_mm < 0.0272)
      assert_true(coverage.by_net["CAN5_H"] > 4.0)
      let gap = result.logic.fold(init=0.0, fn(v, r) { v + r.gap_mm })
      assert_true(gap > 2.34 && gap < 2.35)
      for row in result.logic {
        if ["STB2", "STB5"].contains(row.net) {
          assert_eq(row.vias, 2)
        } else {
          assert_eq(row.vias, 0)
          assert_eq(row.gap_mm, 0.0)
          assert_true(
            g.traces.filter(t => t.net == row.net).all(t => t.layer == "B.Cu"),
          )
        }
      }
    } else {
      assert_eq(metrics.vias, 619)
    }
  }
}

///|
test "E board refill has 122 connected nets, all 709 paths, no shorts or schematic mismatches" {
  guard @json.parse(e_file("copper.json"))
    is {
      "nets": Object(nets),
      "connections": 709,
      "contours": Array(fills),
      ..
    } else {
    fail("Missing copper")
  }
  assert_eq(fills.length(), 10)
  assert_eq(nets.length(), 122)
  for _, r in nets {
    assert_true(
      r
      is {
        "shorts": 0,
        "status": "connected",
        "islands": 1,
        "unsupported": 0,
        ..
      },
    )
  }
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-e/drc.json"))
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-e/erc.json"))
    is { "sheets": [{ "violations": [], .. }], .. },
  )
}
