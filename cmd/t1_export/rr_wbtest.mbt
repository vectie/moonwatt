///|
test "R port reduction retains common copper and absolute terminal loss" {
  let edges : Array[QEdge] = [{ a: 0, b: 6, w: 0.25, }]
  for i in 1..<=4 {
    edges.push({ a: 6, b: i, w: 0.5, })
  }
  let m = QMesh::{ edges, cells: [1, 1, 1, 1, 1, 0, 1], pitch: 25, }
  let z = rr_ports(m)
  for i in 0..<4 {
    for j in 0..<4 {
      assert_true((z[i][j] - (if i == j { 6.0 } else { 4.0 })).abs() < 1.0e-7)
    }
  }
  for k in 0..<4 {
    let c = Array::make(4, 10.0)
    c[k] = 20
    let full = q_load(m, c)
    let reduced = @power.split_contacts(z, c, 1, 1)
    assert_true((reduced.mv - full.drop_mv).abs() < 1.0e-7)
    assert_true((reduced.copper - full.copper_mw).abs() < 1.0e-7)
    for i in 0..<4 {
      assert_true((reduced.amps[i] - full.amperes[i]).abs() < 1.0e-7)
    }
  }
  assert_true(
    (Some(@power.split_contacts(z, [10, 0, 10, 10], 1, 1)) catch { _ => None })
    is None,
  )
}

///|
test "R heat and current balance respond to both polarities, switch and ambient" {
  let z = Array::makei(4, i => {
    Array::makei(4, j => if i == j { 3.0 } else { 1.0 })
  })
  let m = RModel::{ vbus: z, gnd: z, io5: 4, }
  let c = Array::make(8, 10.0)
  let a = rr_loop(m, 1, 25, c)
  assert_true(a.spread_ma < 1.0e-6 && a.iterations > 1 && a.residual_k < 1.0e-6)
  let warm = rr_loop(m, 1, 50, c)
  let peak = rr_loop(m, 1, 25, c, ron=150)
  assert_true(
    warm.mv[1] > a.mv[1] && peak.mv[1] > a.mv[1] && peak.rise_k[2] > a.rise_k[2],
  )
  for i in 0..<8 {
    let skew = c.copy()
    skew[i] = 20
    let b = rr_loop(m, 1.5, 25, skew)
    assert_true((b.supply + b.ground)[i] < 1.5 / 4)
    for leg in [b.supply, b.ground] {
      assert_true((leg.fold(init=0.0, (s, y) => s + y) - 1.5).abs() < 1.0e-8)
    }
    for j, x in b.mv {
      assert_true((x * 1.5 - b.losses_mw[j]).abs() < 1.0e-7)
    }
  }
  assert_true((Some(rr_loop(m, 0, 25, c)) catch { _ => None }) is None)
  assert_true((Some(rr_loop(m, 1, 25, [10])) catch { _ => None }) is None)
}

///|
test "R replays Q without moving pads, vias or signals and keeps drill clearance" {
  let prefix = "public/t2-r/T2."
  let b = i_baseline("public/t2-q/T2.")
  let a = i_baseline(prefix)
  let profile = @json.parse(@fs.read_file_to_string("designs/t2-r.json"))
  let (g, build, bores) = h_compile(
    profile,
    fan=true,
    layout=true,
    respace=true,
  )
  assert_true(
    build == @json.parse(@fs.read_file_to_string(prefix + "compile.json")),
  )
  guard build
    is {
      "board": "T2-R",
      "joint": {
        "rules": Array(rules),
        "moves": [],
        "before": x,
        "after": y,
        "socket": s,
        "corridor": c,
        ..
      },
      ..
    } else {
    fail("R layout replay")
  }
  assert_eq(rules.length(), 53)
  p_sections(x, y)
  n_gate(c, retain=true)
  assert_true(s == p_report(b, g))
  assert_true(
    g.planes == b.planes &&
    a.planes == g.planes &&
    a.parts == g.parts &&
    a.traces == g.traces,
  )
  assert_true(bores.is_empty() && g_verified_bores(prefix, g).is_empty())
  assert_eq(a.traces.filter(t => t.layer == "via").length(), 1761)
  fn frozen(t : @t1.Track) {
    t.layer == "via" || !["GND", "IO5", "VBUS_TYPEC0"].contains(t.net)
  }
  assert_true(a.traces.filter(frozen) == b.traces.filter(frozen))
  assert_true(a.traces.length() < b.traces.length())
  for i, p in b.parts {
    let q = a.parts[i]
    assert_true(
      p.id == q.id &&
      p.pads == q.pads &&
      p.footprint == q.footprint &&
      p.x == q.x &&
      p.y == q.y,
    )
  }
  let hole = e_part(g, "J33").pads
    .iter()
    .find_first(a => a.id == "NP1")
    .unwrap()
  let leg = g.traces
    .iter()
    .find_first(t => t.layer == "F.Cu" && t.x == 5600 && t.y == 72240)
    .unwrap()
  let limit = 2.0 * to_segment(leg, hole.x, hole.y) -
    hole.drill.to_double() -
    400
  assert_true(leg.width.to_double() <= limit && limit < 520.0)
  assert_true(
    @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
    is {
      "connected": 1678,
      "attempted": 1678,
      "faults": 0,
      "review": {
        "stubs": 0,
        "impedance": 0,
        "fanout": { "local_growth": [], "polygon_growth": [], .. },
        ..
      },
      ..
    },
  )
}

///|
test "R selected parts keep gates independent of scope or production approval" {
  let q = i_baseline("public/t2-q/T2.").parts
  let r = rr_parts(q)
  assert_eq(@compiler.assembly_review(r).fitted_tbd, 0)
  assert_eq(r.filter(p => p.fit == "HOLD").length(), 380)
  assert_eq(q.filter(p => p.fit == "HOLD").length(), 382)
  for
    id in [
      "U30", "RP02", "U31", "U215", "J33", "R301", "R302", "R303", "P4", "RP11",
      "RP21", "RP30",
    ] {
    let broken = q.filter(p => p.id != id)
    assert_true((Some(rr_parts(broken)) catch { _ => None }) is None, msg=id)
  }
  for i, p in q {
    if p.fit == "DNP" || p.fit == "BARE" {
      assert_true(p == r[i])
    }
    if p.value != r[i].value {
      assert_true(
        ["RP10", "RP11", "RP20", "RP21", "RP30", "RP31"].contains(p.id),
      )
    }
  }
  assert_eq(rr_requests().length(), 20)
  assert_eq(Set::from_iter(rr_requests().map(t => t.0).iter()).length(), 20)
}

///|
test "R full electrothermal study is reproducible from both refills" {
  let base = "public/t2-q/T2."
  let path = "public/t2-r/T2."
  let b = i_baseline(base)
  let g = i_baseline(path)
  guard @json.parse(@fs.read_file_to_string(path + "compare.json"))
    is { "review": { "electrothermal": study, "sharing": sharing, .. }, .. } else {
    fail("Missing R simulation")
  }
  assert_true(study == rr_report(b, g, base, path))
  assert_true(sharing == q_report(b, g))
  let missing = {
    ..g,
    traces: g.traces.filter(t => {
      !(t.layer == "via" && t.x == 7360 && t.y == 72400)
    }),
  }
  assert_true(
    (Some(rr_ground(missing, path + "copper.json", 80)) catch { _ => None })
    is None,
  )
}
