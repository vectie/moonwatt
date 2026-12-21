///|
fn u_record(name : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-u/" + name))
}

///|
test "U locks placement, functions, stack, planes and all non-pair copper to T" {
  let t = i_baseline("public/t1-t/T1-T.")
  let u = i_baseline("public/t1-u/T1-U.")
  assert_true(u.parts == t.parts)
  assert_true(u.planes == t.planes && u.planes == dense_planes("U"))
  assert_eq(u.parts.length(), 609)
  assert_eq(net_ids(u.parts).length(), 424)
  let bank = Set([])
  for root in t_pairs(t.parts) {
    bank.insert(root + "_P")
    bank.insert(root + "_N")
  }
  assert_eq(bank.length(), 110)
  let fixed = t.traces.filter(x => !bank.contains(x.net))
  assert_true(fixed == u.traces.filter(x => !bank.contains(x.net)))
  assert_eq(fixed.filter(x => x.layer == "via" && x.net == "GND").length(), 736)
  let pcb = board(u.parts, u.traces, rev="U", width=122000, height=113000)
  assert_true(pcb.contains("In4.Cu") && !pcb.contains("In5.Cu"))
  assert_true(pcb == @fs.read_file_to_string("public/t1-u/T1-U.kicad_pcb"))
  assert_true(
    schematic(u.parts, rev="U") ==
    @fs.read_file_to_string("public/t1-u/T1-U.kicad_sch"),
  )
  assert_true(
    @fs.read_file_to_string("public/t1-t/T1-T.bom.csv").replace_all(
      old="T1-T",
      new="T1-U",
    ) ==
    @fs.read_file_to_string("public/t1-u/T1-U.bom.csv"),
  )
  for ext in ["pins.csv", "contacts.csv", "placement.csv"] {
    assert_true(
      @fs.read_file("public/t1-t/T1-T." + ext) ==
      @fs.read_file("public/t1-u/T1-U." + ext),
      msg=ext,
    )
  }
}

///|
test "U independently walks both orientations and every series section without swapping endpoints" {
  let t = i_baseline("public/t1-t/T1-T.")
  let u = i_baseline("public/t1-u/T1-U.")
  let old = t_channels(t)
  let now = t_channels(u)
  assert_eq(now.length(), 42)
  let mut previous = 0
  let mut total = 0.0
  let mut worst = 0.0
  for key, legs in now {
    let prev = old[key]
    assert_eq(legs.length(), 2)
    for i, leg in legs {
      assert_eq((leg.first, leg.last), (prev[i].first, prev[i].last))
      assert_true(leg.length > 0)
    }
    let a = (prev[0].length - prev[1].length).abs()
    let b = (legs[0].length - legs[1].length).abs()
    if a > 0.25 {
      previous += 1
    }
    assert_true(b <= a + 0.00001 && b <= 0.25, msg=key)
    total += b
    worst = worst.max(b)
  }
  assert_eq(previous, 34)
  assert_true(worst <= 0.16 && total < 1.7)
  let r = RAudit::new(u.parts, Set([]))
  r.u_results("public/t1-u/T1-U.", t, u)
  assert_eq(
    r.rows
    .filter(x => x is { "section": "Search", "state": "Review", .. })
    .length(),
    42,
  )
  guard u_record("T1-U.compare.json") is { "channels": paths, .. } else {
    fail("No paths")
  }
  assert_true(paths == u_witnesses(u))
}

///|
test "U preserves the return bound, screens spacing, stubs and unsampled impedance" {
  let t = i_baseline("public/t1-t/T1-T.")
  let u = i_baseline("public/t1-u/T1-U.")
  let (_, _, old) = s_transfers(t)
  let (count, risks, worst) = s_transfers(u)
  assert_eq((count, risks), (378, 0))
  assert_true(worst <= old && worst <= 1.5)
  let mut holes = 0
  for root in t_pairs(t.parts) {
    let a = t_pair(t, root)
    let b = t_pair(u, root)
    assert_true(b.stubs <= a.stubs, msg=root)
    holes += b.stubs
  }
  assert_eq(holes, 63)
  let report = RAudit::new(u.parts, Set([]))
  report.pairs(u, reasons=true)
  for
    (reason, expected) in [
      ("no outer coupling", 4),
      ("ΔZ >", 15),
      ("return >", 0),
    ] {
    assert_eq(
      report.rows
      .filter(z => z is { "info": String(msg), .. } && msg.contains(reason))
      .length(),
      expected,
      msg=reason,
    )
  }
}

///|
test "U paired corridor rejects collisions between series sections, including drill shadows" {
  let a = @t1.Track::{
    net: "D_P",
    layer: "F.Cu",
    width: 120,
    x: 1600,
    y: 3200,
    u: 4800,
    v: 3200,
  }
  let cross = { ..a, net: "D_N", x: 3200, u: 3200, y: 1600, v: 4800, }
  assert_true(u_overlap([a], [cross]))
  assert_false(u_overlap([a], [{ ..cross, layer: "B.Cu", }]))
  let via = { ..cross, layer: "via", y: 3520, v: 3520, width: 400, }
  assert_true(u_overlap([via], [a]) && u_overlap([a], [via]))
  assert_false(u_overlap([a], [{ ..via, y: 3600, v: 3600, }]))
  let k = r_cell(1600, 3200, 0)
  assert_false(u_smooth([k, k + 1, k]))
  assert_false(u_smooth([k, k + 1, k + 1 + RX]))
  let path = [k, k + 1, k + 2, k + 3 + RX, k + 4 + 2 * RX]
  assert_true(u_smooth(path))
  let out = []
  u_emit(path, "D_P", out)
  assert_eq(out.length(), 2)
  assert_eq(u_cells(out[0]), [k, k + 1, k + 2])
  assert_eq(u_cells(out[1]), [k + 2, k + 3 + RX, k + 4 + 2 * RX])
}

///|
test "U refilled board has one connected island per net and no dangling tracks" {
  let u = i_baseline("public/t1-u/T1-U.")
  guard u_record("T1-U.copper.json")
    is {
      "nets": Object(nets),
      "attempted": 1680,
      "connections": 1680,
      "partial_nets": 0,
      ..
    } else {
    fail("No full copper readback")
  }
  assert_eq(nets.length(), 424)
  for n, _ in net_ids(u.parts) {
    assert_true(
      nets[n]
      is {
        "status": "connected",
        "islands": 1,
        "shorts": 0,
        "unsupported": 0,
        ..
      },
      msg=n,
    )
  }
  assert_true(u_record("T1-U.gaps.json") is [])
  assert_true(
    u_record("drc.json")
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    u_record("erc.json") is { "sheets": [{ "violations": [], .. }], .. },
  )
  let ground = t_reference(u, "public/t1-u/T1-U.copper.json")
  assert_true(ground.uncovered_mm > 0 && ground.uncovered_mm < ground.signal_mm)
  let stems = Set([])
  for root in t_pairs(u.parts) {
    stems.insert(root + "_P")
    stems.insert(root + "_N")
  }
  let seen = Set([])
  for track in u.traces {
    if !stems.contains(track.net) || track.layer == "via" {
      continue
    }
    let cells = u_cells(track)
    for i in 1..<cells.length() {
      let a = cells[i - 1]
      let b = cells[i]
      let edge = (a.min(b), a.max(b))
      assert_false(seen.contains(edge), msg=track.net)
      seen.insert(edge)
    }
  }
}

///|
test "U samples count only common projection, ignore GND and avoid duplicate edges" {
  let a = @t1.Track::{
    net: "D_P",
    layer: "F.Cu",
    width: 120,
    x: 1600,
    y: 3200,
    u: 4800,
    v: 3200,
  }
  let b = { ..a, net: "D_N", x: 5600, u: 4000, y: 3520, v: 3520, }
  let same = u_sample(
    [a, b, { ..a, x: 4800, u: 1600, }, { ..b, net: "GND", y: 2960, v: 2960, }],
    "D",
  )
  assert_true(
    (same.matched - 1.6).abs() < 0.00001 && (same.outer - 4.8).abs() < 0.00001,
  )
  assert_eq(same.close, 0.0)
  let offset = { ..b, x: 4800, u: 5600, }
  let near = u_sample(
    [a, offset, { ..a, net: "CLK", y: 2880, v: 2880, u: 2400, }],
    "D",
  )
  assert_eq(near.matched, 0.0)
  assert_true((near.close - 0.8).abs() < 0.00001)
  let other = u_sample([a, { ..b, layer: "B.Cu", }], "D")
  assert_eq(other.matched, 0.0)
  let vertical = u_sample(
    [{ ..a, u: a.x, v: 4800, }, { ..b, x: 1920, u: 1920, y: 4000, v: 3200, }],
    "D",
  )
  assert_true((vertical.matched - 1.6).abs() < 0.00001)
}

///|
test "U reports losses of sampling coverage alongside improvements in exposure" {
  let t = i_baseline("public/t1-t/T1-T.")
  let u = i_baseline("public/t1-u/T1-U.")
  let before = USamples::empty()
  let after = USamples::empty()
  let missing = []
  for root in t_pairs(u.parts) {
    let a = u_sample(t.traces, root)
    let b = u_sample(u.traces, root)
    before.accumulate(a)
    after.accumulate(b)
    assert_true(
      b.outside <= b.matched && b.matched <= b.outer && b.close <= b.outer,
    )
    if b.matched == 0 {
      missing.push(root)
    }
  }
  assert_eq(missing.length(), 5)
  for name in ["SSRX", "SSTX", "HDMI_TX2", "USB2_OTG0_D", "USB3_OTG0_SSTX1"] {
    assert_true(missing.contains(name), msg=name)
  }
  assert_true(after.outside < before.outside && after.close < before.close)
  assert_true(after.outer - after.matched > before.outer - before.matched)
  assert_true(after.outside / after.matched < before.outside / before.matched)
  let coverage = u_coverage(before, after)
  guard u_record("T1-U.compare.json") is { "rows": Array(rows), .. } else {
    fail("No report")
  }
  assert_true(
    rows.any(row => {
      row is { "name": "Outer grid samples", "info": String(info), .. } &&
      info == coverage
    }),
  )
}

///|
test "U shortest path follows a trunk, counts only used barrel depth and rejects a displaced run" {
  let a = @t1.Track::{
    net: "D_P",
    layer: "F.Cu",
    width: 120,
    x: 1600,
    y: 3200,
    u: 4800,
    v: 3200,
  }
  let arm = { ..a, x: 3200, u: 3200, v: 5520, }
  let hole = { ..a, layer: "via", x: a.u, width: 400, }
  let dest = { ..a, layer: "In2.Cu", x: a.u, u: 6400, }
  let start = RPin::{ address: "a", cell: r_cell(1600, 3200, 0), hole: false, }
  let end = RPin::{ address: "b", cell: r_cell(6400, 3200, 2), hole: false, }
  let path = []
  let walk = t_measure([a, hole, arm, dest], "D_P", start, end, witness=path)
  assert_true((walk.length - 5.53).abs() < 0.00001)
  assert_eq(path[0], start.cell)
  assert_eq(path.last().unwrap(), end.cell)
  assert_false(path.contains(r_cell(3200, 3280, 0)))
  for
    shifted in [
      { ..dest, x: 4880, },
      { ..dest, x: 4810, },
      { ..dest, net: "D_N", },
    ] {
    assert_true(
      (Some(t_measure([a, hole, arm, shifted], "D_P", start, end)) catch {
        _ => None
      })
      is None,
    )
  }
}
