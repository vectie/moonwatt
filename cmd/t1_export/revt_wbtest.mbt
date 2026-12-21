///|
fn t_record(name : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-t/" + name))
}

///|
test "T preserves S pin assignments, placement, planes and layer stack exactly" {
  let s = i_baseline("public/t1-s/T1-S.")
  let t = i_baseline("public/t1-t/T1-T.")
  assert_true(t.parts == s.parts)
  assert_true(t.planes == s.planes && t.planes == dense_planes("T"))
  assert_eq(t.planes[0].polygon[2], (121500, 112500))
  assert_eq(t.parts.length(), 609)
  assert_eq(net_ids(t.parts).length(), 424)
  assert_eq(t_pairs(t.parts).length(), 55)
  assert_true(t.traces.all(q => q.layer == "via" || t_layer(q.layer) >= 0))
  let pcb = board(t.parts, t.traces, rev="T", width=122000, height=113000)
  assert_true(pcb.contains("In4.Cu") && !pcb.contains("In5.Cu"))
  assert_true(pcb == @fs.read_file_to_string("public/t1-t/T1-T.kicad_pcb"))
  assert_true(
    schematic(t.parts, rev="T") ==
    @fs.read_file_to_string("public/t1-t/T1-T.kicad_sch"),
  )
  for ext in ["pins.csv", "contacts.csv", "placement.csv"] {
    assert_true(
      @fs.read_file("public/t1-s/T1-S." + ext) ==
      @fs.read_file("public/t1-t/T1-T." + ext),
    )
  }
}

///|
test "T checks all transfers on each rerouted net including both original S risk clusters" {
  let s = i_baseline("public/t1-s/T1-S.")
  let t = i_baseline("public/t1-t/T1-T.")
  let (a, risks, _) = s_transfers(s)
  assert_eq((a, risks), (373, 84))
  let (b, remaining, worst) = s_transfers(t)
  assert_true(b > 0 && remaining == 0 && worst <= 1.5)
  let mut checked = 0
  for x in s.traces {
    if x.layer != "via" ||
      !s_monitored(x.net) ||
      @opt.reference_gap(x, s.parts, s.traces).unwrap() <= 1.5 {
      continue
    }
    checked += 1
    for via in @opt.transfers(t.parts, t.traces, x.net) {
      assert_true(via.mm <= 1.5, msg=x.net)
    }
  }
  assert_eq(checked, 84)
  let before = s.traces.filter(x => x.layer == "via" && x.net == "GND")
  let after = t.traces.filter(x => x.layer == "via" && x.net == "GND")
  assert_true(before.all(x => after.contains(x)))
  assert_eq(after.length() - before.length(), 74)
}

///|
test "T ground reserve mask handles edges, exact radius and out-of-grid centres" {
  let allowed = FixedArray::make(RC, false)
  t_cover(allowed, 10020, 10000)
  assert_true(allowed[r_cell(11520, 10000, 0)])
  assert_false(allowed[r_cell(11520, 10080, 0)])
  assert_false(allowed[r_cell(11600, 10000, 0)])
  t_cover(allowed, 20, 20)
  assert_true(allowed[0])
  assert_false(allowed[RX - 1])
}

///|
test "T compensation uses 45 degree bends and rejects copper crossing its interior" {
  for
    (x, y) in [(0, 4800), (4800, 0), (4800, 4800), (-4800, 4800), (4800, -4800)] {
    let a = @t1.Track::{
      net: "D_P",
      layer: "F.Cu",
      x: 10000,
      y: 10000,
      u: 10000 + x,
      v: 10000 + y,
      width: 120,
    }
    for side in [1, -1] {
      let path = t_lobe(a, 10, side, 8, 5)
      let last = path.last().unwrap()
      assert_eq((path[0].x, path[0].y, last.u, last.v), (a.x, a.y, a.u, a.v))
      assert_true(k_sum(path) > @opt.length(a))
      for i, t in path {
        let dx = t.u - t.x
        let dy = t.v - t.y
        assert_true(dx == 0 || dy == 0 || dx.abs() == dy.abs())
        if i > 0 {
          let q = path[i - 1]
          assert_eq((q.u, q.v), (t.x, t.y))
          assert_true(dx * (q.u - q.x) + dy * (q.v - q.y) > 0)
        }
      }
      let r = Router::{
        mode: 10,
        width: 122000,
        height: 113000,
        pads: Map([]),
        parts: [],
        traces: [a],
      }
      assert_true(t_room(r, 0, path))
      let at = (path[2].x, path[2].y)
      r.line("D_N", "via", at, at, 400)
      assert_false(t_room(r, 0, path))
    }
  }
}

///|
test "T distinguishes a full barrel from a one-end or two-end stub and validates the tuning metric" {
  let via = @t1.Track::{
    net: "TX_P",
    layer: "via",
    x: 1000,
    y: 1000,
    u: 1000,
    v: 1000,
    width: 400,
  }
  let top = { ..via, layer: "F.Cu", u: 1800, width: 120, }
  let back = { ..top, layer: "B.Cu", }
  let l3 = { ..top, layer: "In2.Cu", }
  let l4 = { ..top, layer: "In3.Cu", }
  assert_eq(t_stub_layers(via, [top, back]), (1, 6))
  assert_eq(t_stub_layers(via, [top, l4]), (1, 4))
  assert_eq(t_stub_layers(via, [l3, l4]), (3, 4))
  assert_eq(t_stub_layers(via, [l3, back, { ..top, net: "TX_N", }]), (3, 6))
  assert_true((Some(t_stub_layers(via, [via])) catch { _ => None }) is None)
  assert_eq(t_goal("PCIE20_1_TX"), 85)
  assert_eq(t_goal("TX"), 90)
  assert_eq(t_goal("MIPI_DPHY_CSI0_RX_CLK"), 100)
  assert_true(t_z(160, 160.0) < t_z(120, 160.0))
  assert_true(t_z(120, 160.0) < t_z(120, 300.0))
}

///|
test "T all 55 paired groups are compared against S under unchanged criteria" {
  let s = i_baseline("public/t1-s/T1-S.")
  let t = i_baseline("public/t1-t/T1-T.")
  let mut before = 0.0
  let mut after = 0.0
  let mut stubs = 0
  let mut failures = 0
  for root in t_pairs(t.parts) {
    let a = t_pair(s, root)
    let b = t_pair(t, root)
    assert_true(b.n > 0 && b.p > 0)
    before += (a.p - a.n).abs()
    after += (b.p - b.n).abs()
    stubs += b.stubs
    if (b.p - b.n).abs() > 0.25 {
      failures += 1
    }
  }
  assert_true(after < before * 0.5)
  assert_eq(stubs, 67)
  assert_true(failures < 35)
  let report = RAudit::new(t.parts, Set([]))
  report.pairs(t, reasons=true)
  for
    (reason, expected) in [
      ("skew >", 21),
      ("stub >", 22),
      ("3W spacing", 50),
      ("no outer coupling", 2),
      ("ΔZ >", 19),
      ("return >", 0),
    ] {
    let count = report.rows
      .filter(z => z is { "info": String(msg), .. } && msg.contains(reason))
      .length()
    assert_eq(count, expected, msg=reason)
  }
  guard t_record("T1-T.tuning.json")
    is { "corrections": Array(rows), "widths": Number(w, ..), .. } else {
    fail("Missing corrections")
  }
  assert_true(w > 0 && rows.length() > 0)
  for row in rows {
    assert_true(
      row is { "after_mm": Number(a, ..), "before_mm": Number(b, ..), .. } &&
      a < b,
    )
  }
}

///|
test "T preserves 424 single islands and 1680 physical witnesses under independent refill" {
  let g = i_baseline("public/t1-t/T1-T.")
  guard t_record("T1-T.copper.json")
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
  for n, _ in net_ids(g.parts) {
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
  assert_true(t_record("T1-T.gaps.json") is [])
  assert_true(
    t_record("drc.json")
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    t_record("erc.json") is { "sheets": [{ "violations": [], .. }], .. },
  )
  let cover = t_reference(g, "public/t1-t/T1-T.copper.json")
  assert_true(cover.uncovered_mm > 0 && cover.uncovered_mm < cover.signal_mm)
  let stubs = @fs.read_file_to_string("public/t1-t/T1-T.stubs.csv")
  assert_eq(stubs.split("Through via / HOLD").count(), 68)
}

///|
test "T spacing search distinguishes plated holes and simultaneous pad clearance" {
  let p = @t1.Track::{
    net: "D_P",
    layer: "F.Cu",
    x: 2000,
    y: 3000,
    u: 4000,
    v: 3000,
    width: 120,
  }
  let r = Router::{
    mode: 10,
    width: 122000,
    height: 113000,
    pads: Map([]),
    parts: [],
    traces: [p],
  }
  r.line("D_N", "B.Cu", (3000, 3000), (3500, 3000), 120)
  assert_true(t_limit(r, p, "D_N").0 >= 200)
  r.line("GND", "via", (3000, 3370), (3000, 3370), 400)
  let width = t_limit(r, p, "D_N").0
  assert_true(width >= 120 && width <= 140)
  r.line("CLK", "F.Cu", (2000, 2700), (4000, 2700), 120)
  assert_true(t_limit(r, p, "D_N").1 < 360)
}
