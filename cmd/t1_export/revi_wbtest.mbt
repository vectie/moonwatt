///|
fn i_file(ext : String) -> String raise {
  @fs.read_file_to_string("public/t1-i/T1-I." + ext)
}

///|
test "I replays H and reproduces six layer PCB, pad and pin records" {
  let h = i_baseline("public/t1-h/T1-H.")
  let i = i_baseline("public/t1-i/T1-I.")
  let width = @opt.D_WIDTH
  let height = @opt.D_HEIGHT
  assert_true(i.parts == h.parts && i.parts == dense_parts("I"))
  assert_eq(i.parts.length(), 251)
  assert_true(i.planes == @opt.i_planes())
  let ts = route(i.parts, width~, height~, mode=8)
  assert_true(ts == i.traces && ts == i_trial(h.parts, h.traces, 50, true))
  assert_true(i_valid(h, ts))
  for net in ["SSTX_N", "CAN5_H", "SW0", "A_TX", "HOST33"] {
    assert_false(i_valid(h, ts.filter(t => t.net != net)))
  }
  let pcb = i_file("kicad_pcb")
  assert_true(pcb == board(i.parts, ts, rev="I", width~, height~))
  assert_false(pcb.contains("In5.Cu"))
  assert_true(i_file("kicad_pro") == dense_rules("I"))
  assert_true(i_file("kicad_sch") == schematic(i.parts, rev="I"))
  assert_true(i_file("pins.csv") == h_file("pins.csv"))
  assert_true(i_file("placement.csv") == h_file("placement.csv"))
  assert_true(i_file("bom.csv") == bom(i.parts, rev="I", width~, height~))
  assert_true(
    i_file("bom.csv").contains(
      "6-layer epoxy filled and capped vias 0.20 drill / 0.45 land mm",
    ),
  )
  assert_false(i_file("bom.csv").contains("8-layer"))
  assert_true(
    @json.parse(i_file("search.json"))
    is { "selected": 3, "runs": Array(runs), .. } &&
    runs.length() == 8,
  )
}

///|
test "I checks both faces, vias at 550 um and trace centreline clearance" {
  let h = i_baseline("public/t1-h/T1-H.")
  let i = i_baseline("public/t1-i/T1-I.")
  let collisions = i_conflicts(h.parts, h.traces)
  assert_eq(collisions.length(), 42)
  assert_eq(@opt.fixed_conflicts(h.parts, h.traces, 450).length(), 14)
  assert_true(collisions.any(c => c.net == "IMU_CS" && c.gap_um == 50))
  assert_true(collisions.any(c => c.pad == "U20:39" && c.gap_um == 85))
  assert_true(collisions.any(c => c.pad == "U23:48" && c.gap_um == 75))
  assert_true(i_conflicts(i.parts, i.traces).is_empty())
  let t : @t1.Track = {
    net: "A",
    x: 0,
    y: 0,
    u: 0,
    v: 0,
    width: 450,
    layer: "via",
  }
  let s = { ..t, net: "B", x: 550, u: 550, }
  assert_eq(i_conflicts([], [t, s]).length(), 0)
  assert_eq(i_conflicts([], [t, { ..s, x: 549, u: 549, }])[0].gap_um, 99)
  let line = {
    ..s,
    layer: "B.Cu",
    x: -500,
    u: 500,
    y: 384,
    v: 384,
    width: 120,
  }
  assert_eq(i_conflicts([], [t, line])[0].gap_um, 99)
  assert_true(i_conflicts([], [t, { ..line, y: 385, v: 385, }]).is_empty())
}

///|
test "I preserves thermal and switching vias while removing 20 SMD intersections" {
  let i = i_baseline("public/t1-i/T1-I.")
  let dr = @opt.drill_stats(i.parts, i.traces)
  assert_eq([dr.ground, dr.signal, dr.supply, dr.through_smd, dr.can_changes], [
    284, 47, 185, 103, 4,
  ])
  let vias = i.traces.filter(t => t.layer == "via")
  assert_eq(vias.length(), 516)
  assert_true(vias.all(t => t.width == 450 && @opt.via_drill(t.width) == 200))
  for p in i.parts {
    let n = vias.filter(t => @opt.crosses_land(t, p)).length()
    if p.id == "U22" {
      assert_eq(n, 27)
    }
    if p.id == "U23" {
      assert_eq(n, 9)
    }
    if p.id.has_prefix("LP") {
      assert_eq(n, 3)
    }
  }
  assert_true(vias.all(t => !["ESP_BOOT", "ESP_EN"].contains(t.net)))
  let radio = @opt.transfers(i.parts, i.traces, "RADIO_RX")
  assert_eq(radio.length(), 2)
  assert_true(radio.all(t => t.mm == 0.75))
}

///|
test "I independent ERC, DRC, parity and physical connectivity match the reported pours" {
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-i/drc.json"))
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-i/erc.json"))
    is { "sheets": [{ "violations": [], .. }], .. },
  )
  guard @json.parse(i_file("copper.json"))
    is {
      "connections": 709,
      "contours": Array(fills),
      "nets": Object(nets),
      "refilled_sha256": hash,
      ..
    } else {
    fail("I copper")
  }
  assert_eq(fills.length(), 11)
  assert_eq(nets.length(), 122)
  for _, net in nets {
    assert_true(
      net
      is {
        "shorts": 0,
        "unsupported": 0,
        "islands": 1,
        "status": "connected",
        ..
      },
    )
  }
  guard @json.parse(i_file("compare.json"))
    is {
      "refilled_sha256": same,
      "standard": report,
      "returns_i": rows,
      "coverage": coverage,
      ..
    } else {
    fail("I report")
  }
  assert_true(hash == same)
  assert_true(report == i_review("public/t1-h/T1-H.", "public/t1-i/T1-I."))
  let gaps : @opt.Coverage = @json.from_json(coverage)
  assert_true(gaps.uncovered_mm < 61.81 && gaps.signal_mm < 2418.0)
  let local_sites = review_returns("public/t1-i/T1-I.")
  assert_true(@json.to_json(local_sites) == rows)
  assert_true(
    local_sites.all(r => r.outside_mm == 0.0 && r.changes.all(t => t.mm <= 0.8)),
  )
}
