///|
fn g_file(ext : String) -> String raise {
  @fs.read_file_to_string("public/t1-g/T1-G." + ext)
}

///|
test "G replays the routed winner from MoonBit and matches the reviewed source files" {
  let g : Geometry = @json.from_json(@json.parse(g_file("json")))
  let ps = @opt.rev_g()
  let w = @opt.D_WIDTH
  let h = @opt.D_HEIGHT
  let ts = route(ps, width=w, height=h, mode=6)
  assert_true(g.traces == ts && ps == g.parts && g.planes == @opt.d_planes())
  assert_true(board(ps, ts, rev="G", width=w, height=h) == g_file("kicad_pcb"))
  assert_true(dense_rules("G") == g_file("kicad_pro"))
  assert_true(schematic(ps, rev="G") == g_file("kicad_sch"))
  assert_true(pinmap(ps) == g_file("pins.csv"))
  assert_true(positions(ps) == g_file("placement.csv"))
  assert_true(bom(ps, rev="G", width=w, height=h) == g_file("bom.csv"))
  let f : Geometry = @json.from_json(@json.parse(f_file("json")))
  let m = @opt.measure(ps, ts, w, h)
  let dr = @opt.drill_stats(ps, ts)
  assert_true(g_eligible(f, ps, ts, m, dr))
  assert_eq([dr.ground, dr.signal, dr.supply, dr.through_smd], [
    284, 49, 183, 171,
  ])
  assert_true(m.power > 225.28 && m.power < 225.29 && m.total < 2936)
  assert_eq(ts.filter(t => t.net == "HOST33" && t.layer != "F.Cu").length(), 0)
  for tag in ["IMU_CS", "AB", "BA", "RK_RX", "TX2", "CAN5_H", "SW0", "RX_P"] {
    assert_false(g_eligible(f, ps, ts.filter(t => t.net != tag), m, dr))
  }
  assert_false(g_eligible(f, ps, ts, { ..m, power: 254.0, }, dr))
  assert_false(g_eligible(f, ps, ts, { ..m, vias: 525, }, dr))
  assert_false(g_eligible(f, ps, ts, m, { ..dr, through_smd: 213, }))
  let altered = ts.map(t => {
    if t.net == "IMU_SCK" && t.layer == "via" {
      { ..t, x: 1000, y: 1000, u: 1000, v: 1000, }
    } else {
      t
    }
  })
  assert_false(g_eligible(f, ps, altered, m, dr))
}

///|
test "G search scores the full supply sweep including deterministic ties" {
  guard @json.parse(g_file("search.json"))
    is { "selected": Number(index, ..), "runs": Array(runs), .. } else {
    fail("G trials")
  }
  assert_eq(index.to_int(), @opt.G_SELECTED)
  let choices = @opt.placements_g()
  assert_eq(choices.length(), runs.length())
  let mut winner = -1
  let mut best = 1.0e8
  for i, item in runs {
    guard item
      is {
        "index": Number(id, ..),
        "cell": cell,
        "eligible": true,
        "metrics": m,
        "drills": d,
        "score": Number(cost, ..),
        ..
      } else {
      fail("Unscored cell")
    }
    assert_eq(i, id.to_int())
    assert_eq(cell, @json.to_json(choices[i]))
    assert_eq(g_score(@json.from_json(m), @json.from_json(d)), cost)
    if cost < best {
      winner = i
      best = cost
    }
  }
  assert_eq(winner, @opt.G_SELECTED)
}

///|
test "G preserves the active banks, socket ground with a shared branch and direct CAN bypass" {
  let g : Geometry = @json.from_json(@json.parse(g_file("json")))
  let f : Geometry = @json.from_json(@json.parse(f_file("json")))
  for n in ["GND", "RT5", "LOGIC33", "AUX5", "FP18", "FP10", "FP33"] {
    fn fixed(t : @t1.Track) -> Bool {
      t.layer == "via" &&
      t.net == n &&
      g.parts.any(p => {
        (p.group == "Buck" || p.id == "U23") && @opt.crosses_land(t, p)
      })
    }
    assert_true(g.traces.filter(fixed) == f.traces.filter(fixed))
  }
  assert_true(
    g.traces.any(t => {
      t.net == "GND" && t.layer == "via" && t.x == 60500 && t.y == 36200
    }),
  )
  assert_true(g.traces.any(t => t.net == "GND" && t.u == 60600 && t.v == 36200))
  for i in 0..<6 {
    let cap = g.parts.iter().find_first(p => p.id == "C\{30+i*2}").unwrap()
    let phy = g.parts.iter().find_first(p => p.id == "U\{10+i}").unwrap()
    assert_false(g.traces.any(t => @opt.crosses_land(t, cap)))
    for j, a in cap.pads {
      let b = phy.pads[2 - j]
      assert_true(
        g.traces.any(t => {
          t.layer == "B.Cu" &&
          t.net == a.net &&
          t.x == b.x &&
          t.y == b.y &&
          t.u == a.x &&
          t.v == a.y
        }),
      )
      assert_true(
        g.traces.any(t => {
          t.layer == "via" && t.net == a.net && t.x == a.x && t.y == a.y - 800
        }),
      )
    }
  }
}

///|
test "G independent refills agree on eight return pairs and the fine and historical sampling intervals" {
  let prefix = "public/t1-g/T1-G."
  let summary = compare_packet(prefix, prefix + "copper.json")
  guard summary is { "metrics": m, "coverage": c, "refilled_sha256": sha, .. } &&
    @json.parse(g_file("compare.json"))
    is {
      "returns_f": rf,
      "returns_g": rg,
      "refilled_sha256": expected,
      "metrics": met,
      "coverage": cov,
      "before": old,
      "after": now,
      ..
    } else {
    fail("G comparison")
  }
  assert_eq(sha, expected)
  assert_eq(m, met)
  assert_eq(c, cov)
  let g : Geometry = @json.from_json(@json.parse(g_file("json")))
  assert_eq(
    @json.to_json(@opt.e_audit(g.parts, g.traces, @json.from_json(c))),
    now,
  )
  guard @json.parse(f_file("compare.json")) is { "after": previous, .. } else {
    fail("F comparison")
  }
  assert_eq(old, previous)
  let rows = review_returns(prefix)
  let prior = review_returns("public/t1-f/T1-F.")
  assert_eq(@json.to_json(prior), rf)
  assert_eq(@json.to_json(rows), rg)
  let mut total = 0
  for i, r in rows {
    assert_eq(r.outside_mm, 0.0)
    assert_eq(r.net, prior[i].net)
    for j, t in r.changes {
      total += 1
      assert_true(t.mm <= 0.8 && t.mm < prior[i].changes[j].mm)
    }
  }
  assert_eq(total, 8)
  for imu in [true, false] {
    fn sum(data : Array[@opt.LocalReturn]) -> Double {
      data
      .filter(r => r.net.has_prefix("IMU") == imu)
      .fold(init=0.0, fn(a, r) { a + r.gap_mm })
    }
    assert_true(sum(rows) < sum(prior))
  }
  assert_true(rows[2].gap_mm > prior[2].gap_mm)
  assert_true(rows[4].gap_mm > prior[4].gap_mm)
}

///|
test "G all 122 nets and ten fills pass copper, ERC, DRC and parity checks" {
  guard @json.parse(g_file("copper.json"))
    is {
      "nets": Object(reports),
      "connections": 709,
      "contours": Array(fills),
      ..
    } else {
    fail("No G copper")
  }
  assert_eq(reports.length(), 122)
  assert_eq(fills.length(), 10)
  for _, net in reports {
    assert_true(
      net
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
    @json.parse(@fs.read_file_to_string("public/t1-g/drc.json"))
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-g/erc.json"))
    is { "sheets": [{ "violations": [], .. }], .. },
  )
}
