///|
fn f_file(suffix : String) -> String raise {
  @fs.read_file_to_string("public/t1-f/T1-F." + suffix)
}

///|
test "F exporter replays the independently checked design and all footprint shapes" {
  let g : Geometry = @json.from_json(@json.parse(f_file("json")))
  let w = @opt.D_WIDTH
  let h = @opt.D_HEIGHT
  let ps = @opt.rev_f()
  let ts = route(ps, width=w, height=h, mode=5)
  assert_true(g.parts == ps && g.traces == ts && g.planes == @opt.d_planes())
  assert_true(board(ps, ts, rev="F", width=w, height=h) == f_file("kicad_pcb"))
  assert_true(schematic(ps, rev="F") == f_file("kicad_sch"))
  assert_true(dense_rules("F") == f_file("kicad_pro"))
  assert_true(bom(ps, rev="F", width=w, height=h) == f_file("bom.csv"))
  assert_true(positions(ps) == f_file("placement.csv"))
  assert_true(pinmap(ps) == f_file("pins.csv"))
  fn shape(text : String) -> Array[String] {
    text
    .split("\n")
    .filter(s => !s.has_prefix("(property "))
    .map(s => s.to_owned())
    .to_array()
  }
  for i, p in ps {
    let module_text = @fs.read_file_to_string(
      "public/t1-f/T1.pretty/" + land_name(p) + ".kicad_mod",
    )
    assert_true(shape(module_text) == shape(footprint(p, i, Map([]), true)))
  }
}

///|
test "F ranking compares every group with E, excludes regressions and reproduces the minimum" {
  let e : Geometry = @json.from_json(@json.parse(e_file("json")))
  let g : Geometry = @json.from_json(@json.parse(f_file("json")))
  let m = @opt.measure(g.parts, g.traces, @opt.D_WIDTH, @opt.D_HEIGHT)
  let dr = @opt.drill_stats(g.parts, g.traces)
  let links = @opt.link_lengths(g.traces)
  let best = f_score(m, dr, links)
  assert_true(f_eligible(e, m, g.traces, dr, links))
  for i in 0..<3 {
    let bad = links.copy()
    bad[i] = @opt.link_lengths(e.traces)[i]
    assert_false(f_eligible(e, m, g.traces, dr, bad))
  }
  assert_false(f_eligible(e, { ..m, vias: 554, }, g.traces, dr, links))
  assert_false(f_eligible(e, m, g.traces, { ..dr, through_smd: 323, }, links))
  assert_false(f_eligible(e, m, g.traces, { ..dr, can_changes: 5, }, links))
  assert_false(f_eligible(e, { ..m, can_io: 467.0, }, g.traces, dr, links))
  assert_false(f_eligible(e, { ..m, largest_gap: 1.91, }, g.traces, dr, links))
  for net in ["AB", "IMU_CS", "A_RX", "CAN5_H", "D_P", "SW3", "TX5", "FB1"] {
    assert_false(
      f_eligible(e, m, g.traces.filter(t => t.net != net), dr, links),
    )
  }
  guard @json.parse(f_file("search.json"))
    is { "runs": Array(runs), "selected": Number(n, ..), .. } else {
    fail("F search")
  }
  assert_eq(n.to_int(), @opt.F_SELECTED)
  let options = @opt.placements_f()
  assert_eq(options.length(), runs.length())
  for i, row in runs {
    guard row
      is {
        "index": Number(k, ..),
        "trial": t,
        "eligible": true,
        "metrics": metrics,
        "drills": counts,
        "links_mm": lengths,
        "score": Number(s, ..),
        ..
      } else {
      fail("Missing full trial")
    }
    assert_eq(k.to_int(), i)
    assert_eq(t, @json.to_json(options[i]))
    let met : @opt.Metrics = @json.from_json(metrics)
    let via : @opt.DrillStats = @json.from_json(counts)
    let spans : Array[Double] = @json.from_json(lengths)
    assert_eq(f_score(met, via, spans), s)
    assert_true(s >= best)
    if i == @opt.F_SELECTED {
      assert_true(met == m && via == dr && spans == links)
    }
  }
}

///|
test "F via offsets leave shared, thermal, buck and return barrels in place" {
  let template = @opt.rev_f()[0]
  let pad : @t1.Pad = {
    id: "1",
    name: "GND",
    net: "GND",
    x: 10000,
    y: 10000,
    w: 500,
    h: 500,
    drill: 0,
  }
  let cap = {
    ..template,
    footprint: "0402",
    group: "Rear FPGA bypass",
    pads: [pad],
  }
  let v : @t1.Track = {
    net: "GND",
    layer: "via",
    x: 10000,
    y: 10000,
    u: 10000,
    v: 10000,
    width: 400,
  }
  fn fixture(parts, traces) -> Router {
    {
      parts,
      traces,
      width: @opt.D_WIDTH,
      height: @opt.D_HEIGHT,
      mode: 5,
      pads: Map([]),
    }
  }
  let r = fixture([cap], [v])
  r.relieve_lands()
  assert_eq(r.traces.length(), 2)
  assert_eq(@opt.drill_stats([cap], r.traces).through_smd, 0)
  let stub = r.traces[1]
  assert_eq(stub.layer, "B.Cu")
  assert_eq([stub.x, stub.y, stub.u, stub.v], [
    v.x,
    v.y,
    r.traces[0].x,
    r.traces[0].y,
  ])
  assert_true(@opt.length(stub) < 0.86)
  for
    locked in [
      fixture([cap, cap], [v]),
      fixture([{ ..cap, footprint: "QFN56_EP", }], [v]),
      fixture([{ ..cap, group: "Buck", }], [v]),
      fixture([cap], [v, { ..v, net: "AB", x: 11600, u: 11600, }]),
      fixture([cap], [v, { ..v, layer: "F.Cu", u: 11400, }]),
    ] {
    let before = locked.traces.copy()
    locked.relieve_lands()
    assert_true(locked.traces == before)
  }
}

///|
test "F transfer preference includes PTH ground and ignores a nearby unrelated supply" {
  let g : Geometry = @json.from_json(@json.parse(f_file("json")))
  let chip = g.parts.iter().find_first(p => p.id == "J5").unwrap()
  let r : Router = {
    parts: [chip],
    width: @opt.D_WIDTH,
    height: @opt.D_HEIGHT,
    traces: [],
    pads: Map([]),
    mode: 5,
  }
  let field = r.transfer_cost()
  let gnd = chip.pads[5]
  let vcc = chip.pads[0]
  let x = near(gnd.x)
  let y = near(gnd.y)
  assert_true(field[index(x, y, 0)] < field[index(x + 7, y, 0)])
  assert_true(
    field[index(x + 7, y, 0)] < field[index(near(vcc.x), near(vcc.y), 0)],
  )
  assert_eq({ ..r, mode: 4, }.transfer_cost().length(), 0)
}

///|
test "F rechecks E and F measurements against their own independent refills and preserves local banks" {
  guard @json.parse(f_file("compare.json"))
    is { "before": prior, "after": now, .. } else {
    fail("F changes")
  }
  let mut gap = 0.0
  for
    (base, summary, published) in [
      ("public/t1-e/T1-E.", e_file("compare.json"), prior),
      ("public/t1-f/T1-F.", f_file("compare.json"), now),
    ] {
    guard compare_packet(base, base + "copper.json")
      is {
        "metrics": met,
        "coverage": cov,
        "refilled_sha256": String(hash),
        ..
      } &&
      @json.parse(summary)
      is {
        "metrics": saved,
        "coverage": coverage,
        "refilled_sha256": String(expected),
        ..
      } else {
      fail("Incomplete metrics")
    }
    let g : Geometry = @json.from_json(
      @json.parse(@fs.read_file_to_string(base + "json")),
    )
    let m : @opt.Metrics = @json.from_json(met)
    let c : @opt.Coverage = @json.from_json(cov)
    let audit = @opt.e_audit(g.parts, g.traces, c)
    assert_eq(hash, expected)
    assert_true(m == @json.from_json(saved) && c == @json.from_json(coverage))
    assert_true(audit == @json.from_json(published))
    if base.contains("t1-e") {
      gap = c.uncovered_mm / c.signal_mm
      continue
    }
    assert_eq(m.vias, 525)
    assert_eq(m.transitions, 49)
    assert_eq(audit.drills.through_smd, 213)
    assert_true(m.largest_gap < 1.85 && m.remote == 0 && m.can_io < 439)
    assert_true(c.uncovered_mm < 63.0 && c.uncovered_mm / c.signal_mm < gap)
    assert_eq(audit.logic.filter(a => a.vias > 0).map(a => a.net), [
      "STB2", "STB5",
    ])
    assert_true(audit.logic.fold(init=0.0, fn(x, a) { x + a.gap_mm }) < 2.34)
    assert_true(audit.switch_mm.all(x => x > 1.88 && x < 1.89))
    for i in 0..<4 {
      let pad = g.parts.iter().find_first(p => p.id == "LP\{i}").unwrap().pads[1]
      for dy in [-800, 0, 800] {
        assert_true(
          g.traces.any(t => {
            t.net == pad.net &&
            t.layer == "via" &&
            t.x == pad.x &&
            t.y == pad.y + dy
          }),
        )
      }
    }
    let ep = g.parts.iter().find_first(p => p.id == "U23").unwrap().pads[56]
    assert_eq(
      g.traces
      .filter(t => {
        t.layer == "via" &&
        t.net == "GND" &&
        (t.x - ep.x).abs() <= 1200 &&
        (t.y - ep.y).abs() <= 1200
      })
      .length(),
      9,
    )
  }
}

///|
test "F reviewed copper connects every active net with no shorts or parity issues" {
  guard @json.parse(f_file("copper.json"))
    is {
      "nets": Object(reports),
      "connections": 709,
      "contours": Array(fills),
      ..
    } else {
    fail("F copper")
  }
  assert_eq(reports.length(), 122)
  assert_eq(fills.length(), 10)
  for _, r in reports {
    assert_true(
      r
      is {
        "islands": 1,
        "shorts": 0,
        "status": "connected",
        "unsupported": 0,
        ..
      },
    )
  }
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-f/drc.json"))
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-f/erc.json"))
    is { "sheets": [{ "violations": [], .. }], .. },
  )
}
