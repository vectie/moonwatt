///|
test "Q replays P including every pad, seven VBUS barrels and all 54 sections" {
  let path = "public/t2-q/T2."
  let parent = "public/t2-p/T2."
  let b = i_baseline(parent)
  let saved = i_baseline(path)
  let input = @json.parse(@fs.read_file_to_string("designs/t2-q.json"))
  assert_true(
    input
    is {
      "parent": "T2-P",
      "layers": 6,
      "width_um": 122000,
      "height_um": 111500,
      "assembly": "HOLD",
      "steps": [],
      ..
    },
  )
  let (g, build, holes) = h_compile(input, fan=true, layout=true, respace=true)
  assert_true(
    build == @json.parse(@fs.read_file_to_string(path + "compile.json")),
  )
  guard build
    is {
      "board": "T2-Q",
      "aliases": raw,
      "joint": {
        "socket": audit,
        "rules": Array(rules),
        "before": prev,
        "after": now,
        "corridor": rx,
        "moves": [{ "id": "R309", .. }],
        ..
      },
      ..
    } else {
    fail("Missing Q review")
  }
  assert_true(
    g.parts == saved.parts &&
    g.traces == saved.traces &&
    g.planes == saved.planes &&
    b.planes == g.planes,
  )
  assert_eq(rules.length(), 53)
  assert_true(holes.is_empty() && g_verified_bores(path, g).is_empty())
  assert_eq(g.traces.filter(t => t.layer == "via").length(), 1761)
  assert_eq(g.parts.length(), b.parts.length())
  assert_eq(g.traces.length(), b.traces.length())
  for i, p in b.parts {
    if p.id == "R309" {
      assert_true(@opt.place(p, p.x, p.y + 72) == g.parts[i])
    } else {
      assert_true(p == g.parts[i])
    }
  }
  for n in ["GND", "VBUS_TYPEC0"] {
    assert_true(
      g.traces.filter(t => t.net == n && t.layer == "via") ==
      b.traces.filter(t => t.net == n && t.layer == "via"),
    )
  }
  assert_true(audit == p_report(b, g))
  assert_true(
    @compiler.route_coverage(g.traces).unique_mm <=
    @compiler.route_coverage(b.traces).unique_mm,
  )
  n_gate(rx, retain=true)
  p_sections(prev, now)
  let aliases : Map[String, String] = @json.from_json(raw)
  let direct = Set::from_iter(aliases.keys())
  let channels = t_channels(g, direct~)
  assert_eq(channels.length(), 42)
  for key in channels.keys() {
    let pair = e_pair(g, key, direct)
    let old = e_pair(b, key, direct)
    assert_true(
      pair.gap() == 0 && pair.delay() <= old.delay() + 1.0e-6,
      msg=key,
    )
    let (p, n, side) = e_nets(key, direct)
    assert_eq(h_seq(g, p, side), h_seq(g, n, side), msg=key)
    for i, leg in pair.legs {
      assert_true(
        leg.mm <= old.legs[i].mm + 1.0e-6 && leg.vias == old.legs[i].vias,
        msg=key,
      )
    }
  }
  for ext in ["contacts.csv", "bom.csv"] {
    assert_eq(
      @fs.read_file_to_string(parent + ext).replace_all(old="T2-P", new="T2-Q"),
      @fs.read_file_to_string(path + ext),
      msg=ext,
    )
  }
}

///|
test "Q sub-cell bends preserve physical vertices and reject a false junction" {
  let g = i_baseline("public/t2-q/T2.")
  let n = "TYPEC0_RX1_N"
  let (a, b) = t_terminals(g, n, "")
  let points = Map([])
  let path = []
  let leg = t_measure(g.traces, n, a, b, witness=path, positions=points)
  assert_true(path.any(i => points[i] == (14800, 65995)))
  assert_true(path.any(i => points[i] == (13680, 64875)))
  assert_true(
    (leg.length - t_leg(i_baseline("public/t2-p/T2."), n, "").length - 0.08).abs() <
    1.0e-6,
  )
  let bad = g.traces.map(t => {
    if t.net == n && t.v == 65995 {
      { ..t, v: t.v + 1, }
    } else {
      t
    }
  })
  assert_true((Some(t_measure(bad, n, a, b)) catch { _ => None }) is None)
}

///|
test "Q refilled ground is retained continuously and both RX1 samples beat O and P" {
  let old = "public/t2-p/T2."
  let path = "public/t2-q/T2."
  let audit = fan_evidence(i_baseline(old), i_baseline(path), old, path, [])
  assert_true(
    @json.parse(@fs.read_file_to_string(path + "compare.json"))
    is { "review": { "fanout": saved, .. }, .. } &&
    saved == audit,
  )
  guard audit
    is {
      "rx_samples": raw,
      "recovery": Array(checks),
      "local_growth": [],
      "polygon_growth": [],
      ..
    } else {
    fail("RX1 comparison")
  }
  let rows : Array[Array[Double]] = @json.from_json(raw)
  assert_eq(rows.length(), 4)
  assert_eq(rows[0][0], rows[0][2])
  assert_true(rows[0][1] - rows[0][2] > 0.1)
  for i in [1, 2] {
    assert_true(rows[i][2] < rows[i][1].min(rows[i][0]))
  }
  assert_eq(rows[3][1], rows[3][2])
  assert_true(checks.length() == 8 && checks.all(r => r is { "met": true, .. }))
}

///|
test "Sheet solver matches four equal 2 mΩ branches and 10 mΩ contacts" {
  let edges : Array[QEdge] = []
  for i in 1..<=4 {
    edges.push({ a: 0, b: i, w: 0.5, })
  }
  let mesh = QMesh::{ edges, cells: [1, 1, 1, 1, 1, 0], pitch: 25, }
  let r = q_load(mesh, [10, 10, 10, 10])
  assert_true(r.amperes.all(i => (i - 0.25).abs() < 1.0e-7))
  assert_true(
    (r.copper_mw - 0.5).abs() < 1.0e-7 && (r.drop_mv - 3.0).abs() < 1.0e-7,
  )
  assert_true(r.rise_k > 0 && r.residual < 1.0e-8)
  let skew = q_load(mesh, [10, 20, 10, 10])
  assert_true(skew.amperes[1] < skew.amperes[0] && skew.drop_mv > r.drop_mv)
  assert_true((Some(q_load(mesh, [10, 0, 10, 10])) catch { _ => None }) is None)
  assert_true(
    (Some(q_load({ ..mesh, edges: [], }, [10, 10, 10, 10])) catch { _ => None })
    is None,
  )
}

///|
test "J33 mesh merges duplicate copper, and replays drop, spread and thermal sensitivities" {
  let g = i_baseline("public/t2-q/T2.")
  let p = i_baseline("public/t2-p/T2.")
  let trunk = g.traces
    .iter()
    .find_first(t => {
      t.net == "VBUS_TYPEC0" &&
      t.layer == "In3.Cu" &&
      t.width == 620 &&
      t.x == 9920
    })
    .unwrap()
  let a = q_mesh(g, 40)
  let b = q_mesh({ ..g, traces: g.traces + [trunk], }, 40)
  assert_eq(a.cells.length(), b.cells.length())
  assert_eq(a.edges.length(), b.edges.length())
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t2-q/T2.compare.json"))
    is { "review": { "sharing": saved, .. }, .. } &&
    saved == q_report(p, g),
  )
  let missing = {
    ..g,
    traces: g.traces.filter(t => !(t.net == "VBUS_TYPEC0" && t.layer == "via")),
  }
  assert_true((Some(q_mesh(missing, 25)) catch { _ => None }) is None)
}
