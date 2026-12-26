///|
test "overlap excludes endpoint-only neighbours, opposite layers and crossing runs" {
  let t = e_track("TYPEC0_RX1_P", 0, 0, 1000, 0, 140, layer="F.Cu")
  let q = e_track("TYPEC0_RX1_N", 1500, 300, 500, 300, 120, layer="F.Cu")
  guard n_overlap(t, q) is Some((a, b, gap)) else { fail("No overlap") }
  assert_eq(a, 0.5)
  assert_eq(b, 1.0)
  assert_eq(gap, 170)
  assert_true(n_overlap(t, { ..q, u: 1000, }) is None)
  assert_true(n_overlap(t, { ..q, layer: "B.Cu", }) is None)
  assert_true(n_overlap(t, { ..q, v: 0, }) is None)
  assert_true(n_overlap(t, { ..q, u: q.x, }) is None)
  assert_true(n_overlap({ ..t, u: 0, }, q) is None)
}

///|
test "projected coupling counts parallel neighbours once even with split and reversed tracks" {
  let t = e_track("TYPEC0_RX1_P", 0, 0, 1000, 0, 150)
  let q = e_track("TYPEC0_RX1_N", 1000, 300, 0, 300, 150)
  let extra = { ..q, net: "HOST0_P", y: 600, v: 600, }
  let other = { ..extra, net: "HOST0_N", x: 750, u: 250, }
  let rows = [
    t,
    { ..q, u: 600, },
    { ..q, x: 600, },
    extra,
    other,
    { ..extra, net: "GND", y: -400, v: -400, },
  ]
  assert_true(
    n_measure(rows, "TYPEC0_RX1")
    is { "paired_mm": 1, "longest_mm": 1, "foreign_mm": 1, "overlaps": 2, .. },
  )
  assert_true(
    n_measure([t, extra], "TYPEC0_RX1")
    is { "paired_mm": 0, "error_ohm": Null, .. },
  )
  let (mm, run) = n_union([(1.0, 2.0), (0.0, 0.5), (0.25, 0.5), (2.0, 4.0)])
  assert_eq(mm, 3.5)
  assert_eq(run, 3)
}

///|
test "diagonal clearance uses normal distance and rejects a remote return on another layer" {
  let a = e_track("TYPEC0_RX1_P", 0, 0, 1000, 1000, 120)
  let b = e_track("TYPEC0_RX1_N", 0, 400, 1000, 1400, 120)
  guard n_overlap(a, b) is Some((l, r, d)) else { fail("diagonal") }
  assert_true((r - l - 0.8 * 2.0.sqrt()).abs() < 0.000001)
  assert_true((d + 120 - 200 * 2.0.sqrt()).abs() < 0.000001)
  assert_true(n_overlap({ ..a, layer: "via", }, { ..b, layer: "via", }) is None)
}

///|
test "N reproduces the archived copper, contacts, six-layer stack, rails and BOM" {
  let prefix = "public/t2-n/T2."
  let prev = "public/t2-m/T2."
  let old = i_baseline(prev)
  let saved = i_baseline(prefix)
  let input = @json.parse(@fs.read_file_to_string("designs/t2-n.json"))
  let (h, report, bores) = h_compile(input, fan=true, layout=true, respace=true)
  assert_true(
    report == @json.parse(@fs.read_file_to_string(prefix + "compile.json")),
  )
  guard report
    is {
      "board": "T2-N",
      "joint": {
        "source": String(src),
        "copper": String(cu),
        "rules": Array(rules),
        "moves": Array(moves),
        "corridor": rx,
        ..
      },
      "spec": raw,
      ..
    } else {
    fail("N record")
  }
  assert_eq(src, review_hash(prev + "json"))
  assert_eq(cu, review_hash(prev + "copper.json"))
  assert_eq(rules.length(), 53)
  assert_eq(moves.length(), 4)
  assert_true(rx == n_report(old, saved))
  n_gate(rx)
  assert_false(
    try {
      n_gate(n_report(saved, old))
      true
    } catch {
      _ => false
    },
  )
  assert_false(
    try {
      n_gate(n_report(saved, saved))
      true
    } catch {
      _ => false
    },
  )
  let spec : @compiler.Spec = @json.from_json(raw)
  assert_eq(spec.layers, 6)
  assert_true(
    saved.parts == h.parts &&
    saved.traces == h.traces &&
    saved.planes == h.planes &&
    old.planes == h.planes,
  )
  assert_true(bores.is_empty() && g_verified_bores(prefix, h).is_empty())
  assert_true(
    @fs.read_file(prev + "contacts.csv") ==
    @fs.read_file(prefix + "contacts.csv"),
  )
  assert_true(
    @fs.read_file_to_string(prev + "bom.csv").replace_all(
      old="T2-M",
      new="T2-N",
    ) ==
    @fs.read_file_to_string(prefix + "bom.csv"),
  )
  assert_true(
    @fs.read_file_to_string(prefix + "kicad_pcb").contains("(rev \"N\")"),
  )
  for r in spec.rails {
    assert_true(
      h.traces.filter(t => t.net == r.0) == old.traces.filter(t => t.net == r.0),
      msg=r.0,
    )
  }
  for i, p in old.parts {
    let q = h.parts[i]
    if ["R309", "R310", "C288", "C289"].contains(p.id) {
      assert_true(
        (p.x, p.y) != (q.x, q.y) && @opt.place(p, q.x, q.y, turns=0) == q,
        msg=p.id,
      )
    } else {
      assert_true(p == q, msg=p.id)
    }
  }
}

///|
test "N checks each terminal sequence on actual foil including the two OTG forks" {
  let g = i_baseline("public/t2-n/T2.")
  let old = i_baseline("public/t2-m/T2.")
  m_check_forks(g)
  guard @json.parse(@fs.read_file_to_string("public/t2-n/T2.compile.json"))
    is { "aliases": raw, .. } else {
    fail("aliases")
  }
  let names : Map[String, String] = @json.from_json(raw)
  let direct = Set::from_iter(names.keys())
  let keys = t_channels(old, direct~)
  assert_eq(keys.length(), 42)
  let mut sum = 0.0
  for key in keys.keys() {
    let previous = e_pair(old, key, direct)
    let next = e_pair(g, key, direct)
    let (p, n, side) = e_nets(key, direct)
    assert_eq(h_seq(g, p, side), h_seq(g, n, side), msg=key)
    assert_true(
      next.gap() == 0 && next.skew() <= 0.25 && next.delay() < 0.48,
      msg=key,
    )
    assert_true(next.legs[0].vias <= previous.legs[0].vias, msg=key)
    if key.has_prefix("USB3_OTG0_SSRX1") {
      assert_true(next.delay() < 0.02 && next.skew() < 0.003)
    } else {
      assert_true(next.delay() <= previous.delay() + 0.000001, msg=key)
    }
    sum += next.delay() - previous.delay()
  }
  assert_true(sum < 0)
}

///|
test "N follows both historical cohorts through independent refills and keeps sampler disagreement visible" {
  let prefix = "public/t2-n/T2."
  let prev = "public/t2-m/T2."
  let g = i_baseline(prefix)
  let m = i_baseline(prev)
  guard @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
    is { "review": { "fanout": saved, .. }, .. } else {
    fail("evidence")
  }
  let checked = fan_evidence(m, g, prev, prefix, [])
  assert_true(saved == checked)
  guard checked
    is {
      "recovery": Array(rows),
      "local_growth": Array(growth),
      "nets": Array(targets),
      ..
    } else {
    fail("recovery")
  }
  assert_eq(rows.length(), 8)
  assert_eq(targets.length(), 4)
  assert_eq(growth.length(), 0)
  let seen = Set([])
  for r in rows {
    guard r
      is {
        "net": String(n),
        "baseline": String(label),
        "polygon_base": Number(a, ..),
        "polygon_now": Number(b, ..),
        "polygon_m": Number(missing, ..),
        "target10": Number(x, ..),
        "target20": Number(y, ..),
        "now10": Number(u, ..),
        "now20": Number(v, ..),
        "met": status,
        ..
      } else {
      fail("incomplete")
    }
    assert_false(seen.contains(n))
    seen.insert(n)
    assert_true(label == "K" || label == "L")
    assert_true(b < missing && b <= a + 0.001, msg=n)
    assert_eq(status is true, u <= x + 0.000001 && v <= y + 0.000001)
  }
  assert_eq(rows.filter(r => r is { "baseline": "K", .. }).length(), 4)
  // A repair relative to L alone could mask an earlier loss. Compare
  // every affected signal separately to K's own board and refill.
  let k = "public/t2-k/T2."
  let original = t_reference(
    i_baseline(k),
    k + "copper.json",
    focus=seen,
    clip=true,
  )
  for row in rows {
    guard row is { "net": String(n), "polygon_now": Number(now, ..), .. } else {
      fail("Missing K target")
    }
    let base = original.by_net[n]
    assert_true(now <= base + 0.001, msg="\{n} K \{base} → N \{now}")
  }
}
