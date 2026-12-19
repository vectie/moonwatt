///|
fn h_file(ext : String) -> String raise {
  @fs.read_file_to_string("public/t1-h/T1-H." + ext)
}

///|
test "H reproduces the six-layer sources with every G part, pin and signal fixed" {
  let g : Geometry = @json.from_json(@json.parse(g_file("json")))
  let h : Geometry = @json.from_json(@json.parse(h_file("json")))
  let ps = dense_parts("H")
  let width = @opt.D_WIDTH
  let height = @opt.D_HEIGHT
  let ts = route(ps, width~, height~, mode=7)
  assert_true(
    h.parts == g.parts &&
    h.parts == ps &&
    ts == h.traces &&
    h.planes == @opt.h_planes(),
  )
  assert_true(h_valid(g, ts))
  assert_true(board(ps, ts, rev="H", width~, height~) == h_file("kicad_pcb"))
  assert_true(
    !h_file("kicad_pcb").contains("In5.Cu") &&
    h_file("kicad_pcb").contains("B.Paste"),
  )
  assert_true(dense_rules("H") == h_file("kicad_pro"))
  assert_true(schematic(ps, rev="H") == h_file("kicad_sch"))
  assert_true(h_file("placement.csv") == g_file("placement.csv"))
  assert_true(h_file("pins.csv") == g_file("pins.csv"))
  assert_true(bom(ps, rev="H", width~, height~) == h_file("bom.csv"))
  let dr = @opt.drill_stats(ps, ts)
  assert_eq([dr.through_smd, dr.supply, dr.ground, dr.signal, dr.small], [
    123, 185, 284, 49, 0,
  ])
  for n in ["CAN5_L", "RX0", "SSTX_N", "IMU_CS", "AB", "A_TX", "SW0", "HOST33"] {
    assert_false(h_valid(g, ts.filter(t => t.net != n)))
  }
  assert_false(
    h_valid(
      g,
      ts.map(t => {
        if t.layer == "via" && t.net == "GND" {
          { ..t, width: 350, }
        } else {
          t
        }
      }),
    ),
  )
  assert_true(ts.all(t => ["F.Cu", "B.Cu", "via"].contains(t.layer)))
}

///|
test "H search ranks BGA then total pad intersections then length" {
  guard @json.parse(h_file("search.json"))
    is { "runs": Array(runs), "selected": Number(idx, ..), .. } else {
    fail("H trials")
  }
  assert_eq(runs.length(), 8)
  assert_eq(idx.to_int(), H_SELECTED)
  let mut best = (1000, 1000, 1.0e6)
  let mut pick = -1
  for i, r in runs {
    guard r
      is {
        "bga": Number(n, ..),
        "metrics": { "total": Number(l, ..), .. },
        "eligible": true,
        "drills": { "through_smd": Number(d, ..), .. },
        ..
      } else {
      fail("Bad H trial")
    }
    let score = (n.to_int(), d.to_int(), l)
    if score < best {
      best = score
      pick = i
    }
  }
  assert_eq(pick, H_SELECTED)
  assert_eq(best.0, 31)
}

///|
test "H uploaded comparison is tied to the refill and the preserved G return geometry" {
  let base = "public/t1-g/T1-G."
  let path = "public/t1-h/T1-H."
  guard @json.parse(h_file("compare.json"))
    is {
      "fabrication": fab,
      "returns_h": rh,
      "returns_g": rg,
      "coverage": c,
      "refilled_sha256": String(sha),
      "metrics": m,
      "before": prior,
      ..
    } else {
    fail("H review")
  }
  guard @json.parse(g_file("compare.json"))
    is { "coverage": old, "returns_g": sites, "after": prev, .. } else {
    fail("G review")
  }
  assert_eq(c, old)
  assert_eq(prev, prior)
  assert_eq(rg, sites)
  assert_eq(rg, rh)
  assert_eq(@json.to_json(review_returns(path)), rh)
  assert_eq(fab, h_fabrication(path, base))
  guard compare_packet(path, path + "copper.json")
    is {
      "refilled_sha256": String(actual),
      "coverage": new,
      "metrics": met,
      ..
    } else {
    fail("Audit")
  }
  assert_eq(sha, actual)
  assert_eq(m, met)
  assert_eq(c, new)
  guard fab
    is {
      "escapes": Array(escapes),
      "fixed_450": Array(conflicts),
      "fp18_section_um": 390,
      ..
    } else {
    fail("G8 section")
  }
  assert_eq(escapes.length(), 19)
  assert_eq(conflicts.length(), 14)
}

///|
test "H front dogbones keep their entire annulus clear of rear lands and neighbouring balls" {
  let h : Geometry = @json.from_json(@json.parse(h_file("json")))
  let g : Geometry = @json.from_json(@json.parse(g_file("json")))
  let chip = h.parts.iter().find_first(p => p.id == "U22").unwrap()
  let old = @opt.ball_holes(chip, g.traces)
  let now = @opt.ball_holes(chip, h.traces)
  assert_eq((old.length(), now.length()), (50, 31))
  let mut found = 0
  for a in chip.pads {
    if !old.contains(a.id) || now.contains(a.id) {
      continue
    }
    guard h.traces
      .iter()
      .find_first(t => {
        t.layer == "F.Cu" && t.net == a.net && t.x == a.x && t.y == a.y
      })
      is Some(s) else {
      fail(a.id)
    }
    let r : Router = {
      parts: h.parts,
      width: @opt.D_WIDTH,
      height: @opt.D_HEIGHT,
      mode: 7,
      pads: Map([]),
      traces: h.traces.filter(t => {
        !(t.layer == "via" && t.x == s.u && t.y == s.v)
      }),
    }
    assert_eq(r.traces.length(), h.traces.length() - 1)
    assert_true(h_clear(r, a.net, "via", s.u, s.v, 200))
    assert_false(h_clear(r, a.net, "via", a.x, a.y, 200))
    found += 1
  }
  assert_eq(found, 19)
}

///|
test "H ERC DRC parity 122 copper nets and 709 connection paths" {
  guard @json.parse(h_file("copper.json"))
    is {
      "nets": Object(nets),
      "connections": 709,
      "contours": Array(fills),
      ..
    } else {
    fail("H copper")
  }
  assert_eq(nets.length(), 122)
  assert_eq(fills.length(), 11)
  for _, n in nets {
    assert_true(
      n
      is {
        "shorts": 0,
        "status": "connected",
        "unsupported": 0,
        "islands": 1,
        ..
      },
    )
  }
  for z in @opt.h_planes() {
    assert_true(
      fills.any(f => {
        f is { "layer": String(l), "net": String(n), "d": String(d), .. } &&
        l == z.layer &&
        n == z.net &&
        d.length() > 5
      }),
    )
  }
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-h/drc.json"))
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-h/erc.json"))
    is { "sheets": [{ "violations": [], .. }], .. },
  )
}
