///|
fn d_file(suffix : String) -> String raise {
  @fs.read_file_to_string("public/t1-d/T1-D." + suffix)
}

///|
test "D replay matches published dual-sided geometry, libraries, netlist, BOM and assembly coordinates" {
  let g : Geometry = @json.from_json(@json.parse(d_file("json")))
  let w = @opt.D_WIDTH
  let h = @opt.D_HEIGHT
  let ps = @opt.rev_d()
  let ts = route(ps, width=w, height=h, mode=3)
  assert_true(g.parts == ps && g.traces == ts && g.planes == @opt.d_planes())
  assert_true(board(ps, ts, rev="D", width=w, height=h) == d_file("kicad_pcb"))
  assert_true(schematic(ps, rev="D") == d_file("kicad_sch"))
  assert_true(positions(ps) == d_file("placement.csv"))
  assert_true(pinmap(ps) == d_file("pins.csv"))
  let parts = bom(ps, rev="D", width=w, height=h)
  assert_true(parts == d_file("bom.csv"))
  assert_false(parts.contains("Teensy") || parts.contains("JLC06161H"))
  assert_true(d_file("placement.csv").contains("\"Bottom\""))
  for i, p in ps {
    let mod = @fs.read_file_to_string(
      "public/t1-d/T1.pretty/" + land_name(p) + ".kicad_mod",
    )
    fn geometry(text : String) -> Array[String] {
      text
      .split("\n")
      .filter(s => !s.has_prefix("(property "))
      .map(s => s.to_owned())
      .to_array()
    }
    assert_eq(geometry(mod), geometry(footprint(p, i, Map([]), true)))
  }
}

///|
test "D reviewed solution is the minimum balanced score over feasible placements and has measured route statistics" {
  let g : Geometry = @json.from_json(@json.parse(d_file("json")))
  let m = @opt.measure(g.parts, g.traces, @opt.D_WIDTH, @opt.D_HEIGHT)
  guard @json.parse(d_file("search.json"))
    is { "runs": Array(runs), "selected": Number(k, ..), .. } else {
    fail("No trials")
  }
  assert_eq(k.to_int(), @opt.D_SELECTED)
  assert_eq(runs.length(), @opt.placements_d().length())
  assert_eq(m.area, 13786)
  assert_eq(m.vias, 619)
  assert_eq(m.remote, 0)
  assert_eq(m.transitions, 75)
  let score = @opt.rank(m, "balanced")
  for i, r in runs {
    if r is { "metrics": measured, "score": Number(v, ..), .. } {
      let metrics : @opt.Metrics = @json.from_json(measured)
      assert_eq(v, @opt.rank(metrics, "balanced"))
      assert_true(score <= v)
      if i == @opt.D_SELECTED {
        assert_true(metrics == m)
      }
    } else {
      assert_true(i != @opt.D_SELECTED)
    }
  }
  let published = @json.parse(d_file("compare.json"))
  guard published is { "metrics": metrics, "refilled_sha256": String(hash), .. } else {
    fail("No measure")
  }
  let stats : @opt.Metrics = @json.from_json(metrics)
  assert_true(stats == m)
  guard @json.parse(d_file("copper.json"))
    is {
      "nets": Object(reports),
      "connections": 709,
      "contours": Array(fills),
      "refilled_sha256": String(actual),
      ..
    } else {
    fail("Missing audit")
  }
  assert_eq(actual, hash)
  assert_eq(fills.length(), 10)
  assert_eq(reports.length(), 122)
  for _, r in reports {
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
    @json.parse(@fs.read_file_to_string("public/t1-d/drc.json"))
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-d/erc.json"))
    is { "sheets": [{ "violations": [], .. }], .. },
  )
}

///|
test "D keeps fast loops short, with nine EP vias and unbroken USB launch identity" {
  let g : Geometry = @json.from_json(@json.parse(d_file("json")))
  let c : Geometry = @json.from_json(c_data("T1-C.json"))
  for
    n in [
      "SW0", "SW1", "SW2", "SW3", "FB0", "FB1", "FB2", "FB3", "A_HSE", "B_HSE", "FP_CLK",
      "XP", "XN", "RF_IN", "RF_OUT",
    ] {
    let ts = g.traces.filter(t => t.net == n)
    assert_true(ts.length() > 0 && ts.all(t => t.layer == "F.Cu"))
    let l = ts.fold(init=0.0, fn(v, t) { v + @opt.length(t) })
    if n.has_prefix("SW") {
      assert_true(l < 2 && ts.all(t => t.width >= 400))
    }
    if n.has_prefix("FB") {
      assert_true(l < 3.5)
    }
    if n.has_suffix("_HSE") {
      assert_true(l < 2.5)
    }
  }
  let ep = g.traces.filter(t => {
    t.net == "GND" &&
    t.layer == "via" &&
    (t.x - 109000).abs() <= 1200 &&
    (t.y - 21600).abs() <= 1200
  })
  assert_eq(ep.length(), 9)
  for
    n in [
      "SSRX_N", "SSRX_P", "SSTX_N", "SSTX_P", "RX_P", "TX_P", "RX_N", "TX_N", "D_N",
      "D_P",
    ] {
    let base = c.traces.filter(t => t.net == n && t.layer != "via")
    assert_true(base == g.traces.filter(t => t.net == n && t.layer != "via"))
  }
}
