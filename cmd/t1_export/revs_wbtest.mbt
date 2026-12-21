///|
fn s_data(name : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-s/" + name))
}

///|
test "S preserves every R device, fitted option, side, pad, drill and assignment" {
  let r = i_baseline("public/t1-r/T1-R.")
  let s = i_baseline("public/t1-s/T1-S.")
  assert_eq(s.parts.length(), 609)
  assert_eq(r.parts.length(), s.parts.length())
  let floor = s_floor(r, i_baseline("public/t1-q/T1-Q."))
  assert_true(floor.parts == s.parts)
  for i, p in s.parts {
    assert_true(p == r_move(r.parts[i], p.x, p.y), msg=p.id)
    assert_eq(@opt.rear(r.parts[i]), @opt.rear(p))
  }
  assert_eq(s.planes[0].polygon[2], (121500, 112500))
  assert_true(s.planes == dense_planes("S"))
  for z in r.planes {
    if z.net != "LOGIC33" {
      assert_true(s.planes.contains(z))
    }
  }
  for (n, l) in [("IO33", "In2.Cu"), ("IO5", "In3.Cu")] {
    assert_true(s.planes.any(z => z.net == n && z.layer == l))
  }
  assert_true(
    s.traces.all(t => {
      ["F.Cu", "B.Cu", "In2.Cu", "In3.Cu", "via"].contains(t.layer)
    }),
  )
  let pcb = board(s.parts, s.traces, rev="S", width=122000, height=113000)
  assert_true(pcb.contains("In4.Cu") && !pcb.contains("In5.Cu"))
  assert_true(pcb == @fs.read_file_to_string("public/t1-s/T1-S.kicad_pcb"))
  assert_true(
    schematic(s.parts, rev="S") ==
    @fs.read_file_to_string("public/t1-s/T1-S.kicad_sch"),
  )
  assert_eq(
    k_contacts(s.parts, usb_x=37000),
    @fs.read_file_to_string("public/t1-s/T1-S.contacts.csv"),
  )
  assert_true((Some(k_contacts(s.parts)) catch { _ => None }) is None)
}

///|
test "S refilled copper covers all R branches and every terminal via one island per net" {
  let g = i_baseline("public/t1-s/T1-S.")
  let s = RAudit::new(g.parts, Set([]))
  let gaps : Array[RGap] = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-r/T1-R.gaps.json")),
  )
  assert_eq(gaps.length(), 109)
  guard s_data("T1-S.copper.json")
    is {
      "nets": Object(nets),
      "attempted": 1680,
      "connections": 1680,
      "partial_nets": 0,
      "contours": Array(fills),
      ..
    } else {
    fail("No full readback")
  }
  assert_eq(nets.length(), 424)
  for name, _ in s.hits {
    assert_true(
      nets[name]
      is {
        "status": "connected",
        "islands": 1,
        "shorts": 0,
        "unsupported": 0,
        ..
      },
      msg=name,
    )
  }
  for a in gaps {
    assert_eq(s.pins[a.pin], a.net)
    assert_eq(s.pins[a.to], a.net)
    assert_true(nets[a.net] is { "islands": 1, .. })
  }
  for z in g.planes {
    assert_true(
      fills.any(f => {
        f is { "net": String(n), "layer": String(l), "d": String(path), .. } &&
        n == z.net &&
        l == z.layer &&
        path.length() > 10
      }),
      msg=z.net,
    )
  }
  assert_true(s_data("T1-S.gaps.json") is [])
  assert_true(
    s_data("drc.json")
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    s_data("erc.json") is { "sheets": [{ "violations": [], .. }], .. },
  )
}

///|
test "S clears the same mechanical checks and flags a regression at debug J4" {
  let old = i_baseline("public/t1-r/T1-R.")
  let board = i_baseline("public/t1-s/T1-S.")
  let sites : Array[RSite] = @json.from_json(s_data("T1-S.sites.json"))
  let r = RAudit::new(old.parts, Set([]))
  r.mechanics(
    @json.from_json(
      @json.parse(@fs.read_file_to_string("public/t1-r/T1-R.sites.json")),
    ),
  )
  assert_eq(
    r.rows.filter(x => x is { "section": "Fit", "state": "Risk", .. }).length(),
    11,
  )
  let s = RAudit::new(board.parts, Set([]))
  s.mechanics(sites)
  assert_eq(
    s.rows
    .filter(x => x is { "section": "Fit", "state": "Review", .. })
    .length(),
    26,
  )
  s.parts["J4"] = r.parts["J4"]
  s.rows.clear()
  s.mechanics(sites)
  assert_true(
    s.rows.any(x => x is { "section": "Fit", "at": "J4:1", "state": "Risk", .. }),
  )
}

///|
test "S frontier resets between nets and handles duplicate and saturated costs" {
  let q = SFrontier::new()
  q.reset()
  for (k, c) in [(3, 10), (7, 3100000), (2, 8), (1, 3)] {
    q.push(k, c)
  }
  assert_eq(q.take(), 1)
  assert_eq(q.take(), 2)
  assert_eq(q.take(), 3)
  q.reset()
  assert_eq(q.take(), -1)
  q.push(5, 3000000)
  assert_eq(q.take(), 5)
  assert_eq(q.take(), -1)
  for z in [0, 1, 2, 3] {
    let k = r_cell(109600, 25600, z)
    assert_eq(r_xy(k), (109600, 25600))
    assert_eq(k / RC, z)
  }
  assert_false(s_usable(r_cell(65000, 11000, 2)))
  assert_false(s_usable(r_cell(65000, 11000, 3)))
  assert_true(s_usable(r_cell(65000, 11000, 1)))
  assert_true(s_disk(225).contains(2 + RX))
  assert_false(s_disk(225).contains(2 + 2 * RX))
}

///|
test "S negotiated routes converge and every trim improves aggregate skew" {
  guard s_data("T1-S.search.json") is Array(passes) else {
    fail("Missing history")
  }
  assert_true(passes[0] is { "dirty": Number(d, ..), .. } && d > 0)
  assert_true(
    passes.last() is Some({ "dirty": 0, "missing": 0, "cost": 0, .. }),
  )
  guard s_data("T1-S.finish.json")
    is { "trimmed": Array(edits), "stitches": Number(count, ..), .. } else {
    fail("Missing finish")
  }
  assert_true(count > 0 && edits.length() > 0)
  for row in edits {
    assert_true(
      row is { "before_mm": Number(a, ..), "after_mm": Number(b, ..), .. } &&
      b >= 0 &&
      b < a,
    )
  }
  let (_, r, max_r) = s_transfers(i_baseline("public/t1-r/T1-R."))
  let (_, s, max_s) = s_transfers(i_baseline("public/t1-s/T1-S."))
  assert_true(s < r && max_s < max_r)
}

///|
test "S branch reservation protects through barrels on every layer and releases exactly" {
  let board = Router::{
    width: 122000,
    height: 113000,
    mode: 10,
    parts: [],
    traces: [],
    pads: Map([]),
  }
  let s = SRoute::new(RGrid::new(board))
  let k = r_cell(14560, 14560, 0)
  let pin = RPin::{ address: "A", cell: k, hole: false, }
  let b = SBranch::{
    pin,
    to: Some(pin),
    dirty: false,
    path: [k, k + 1, k + 1 + RC, k + 2 + RC],
  }
  s.paint(b, 1)
  assert_true(s.conflict(b, 5) > 0)
  for z in 0..<4 {
    assert_true(s.use_count[k + 1 + z * RC] > 0)
  }
  assert_true(s.use_count[k + 1 + 4 * RC] > 0)
  assert_eq(s.use_count[k + 1 + 4 * RC + 7], 0)
  s.paint(b, -1)
  assert_eq(s.conflict(b, 0), 0)
  assert_true(s.history[k] > 0)
  for z in 0..<5 {
    assert_eq(s.use_count[k + 1 + z * RC], 0)
  }
  assert_true((s_span(b.path) - 0.16).abs() < 0.00001)
}
