///|
test "I replays the current H archive without changing the stack, parts, power or interfaces" {
  let source = "public/t2-h/T2."
  let dest = "public/t2-i/T2."
  let config = @json.parse(@fs.read_file_to_string("designs/t2-i.json"))
  let (g, build, holes) = h_compile(config, fan=true)
  let old = i_baseline(source)
  let out = i_baseline(dest)
  assert_true(g.parts == old.parts && g.parts == out.parts)
  assert_true(
    g.planes == old.planes && g.planes == out.planes && g.traces == out.traces,
  )
  assert_true(
    build == @json.parse(@fs.read_file_to_string(dest + "compile.json")),
  )
  guard build
    is {
      "board": "T2-I",
      "joint": {
        "source": String(sha),
        "copper": String(cu),
        "rules": Array(rules),
        ..
      },
      "spec": raw,
      ..
    } else {
    fail("Missing H provenance")
  }
  assert_eq(sha, review_hash(source + "json"))
  assert_eq(cu, review_hash(source + "copper.json"))
  assert_eq(rules.length(), 53)
  let spec : @compiler.Spec = @json.from_json(raw)
  assert_eq(spec.layers, 6)
  for r in spec.rails {
    assert_true(
      g.traces.filter(t => t.net == r.0) == old.traces.filter(t => t.net == r.0),
    )
  }
  assert_true(g_verified_bores(dest, g) == holes)
  let pcb = @fs.read_file_to_string(dest + "kicad_pcb")
  assert_true(pcb.contains("(rev \"I\")"))
  assert_eq(pcb.split("(connect_pads yes(clearance 0.11))").count(), 3)
}

///|
test "PTH visit enumeration only assigns reachable outer foils" {
  assert_true(fan_orders(0, 0, 4) == ["0", "010", "01010"])
  assert_true(fan_orders(1, 0, 4) == ["10", "1010"])
  assert_true(fan_orders(2, 1, 6).is_empty())
  assert_true(fan_orders(1, 0, 0).is_empty())
  for start in 0..<=1 {
    for stop in 0..<=1 {
      for order in fan_orders(start, stop, 6) {
        assert_true(h_legal(order))
        assert_true(!order.contains("2") && !order.contains("3"))
      }
    }
  }
}

///|
test "all 42 I paths preserve layer order and skew, with all impedance samples" {
  let h = i_baseline("public/t2-h/T2.")
  let g = i_baseline("public/t2-i/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-i/T2.compile.json"))
    is { "aliases": raw, .. } else {
    fail("Aliases")
  }
  let names : Map[String, String] = @json.from_json(raw)
  let direct = Set::from_iter(names.keys())
  let keys = t_channels(h, direct~)
  assert_eq(keys.length(), 42)
  let mut changed = 0
  for k in keys.keys() {
    let (p, n, side) = e_nets(k, direct)
    let path = h_seq(g, p, side)
    assert_eq(path, h_seq(g, n, side), msg=k)
    if h_seq(h, p, side) != path {
      changed += 1
    }
    let q = e_pair(g, k, direct)
    assert_eq(q.gap(), 0)
    assert_true(
      q.skew() <= 0.25 && q.delay() <= e_pair(h, k, direct).delay() + 1.0,
      msg=k,
    )
    if k == "HDMI_TX_SBD" || k.has_prefix("HDMI_TX_D2") {
      assert_true(q.delay() <= e_pair(h, k, direct).delay())
    }
  }
  assert_true(changed >= 5)
  let audit = RAudit::new(g.parts, Set([]))
  audit.pairs(g, bores=g_bores(g))
  assert_eq(audit.screens.length(), 54)
  assert_true(audit.screens.values().all(v => v.coupled > 0 && !v.outside()))
}

///|
test "each eliminated blind barrel is reconciled against the physical drill schedule" {
  let parent = i_baseline("public/t2-h/T2.")
  let g = i_baseline("public/t2-i/T2.")
  let bores = g_verified_bores("public/t2-i/T2.", g)
  let old = g_verified_bores("public/t2-h/T2.", parent)
  assert_eq(old.length(), 64)
  assert_true(bores.length() < old.length())
  let mut full = 0
  for key in t_pairs(g.parts) {
    assert_eq(t_pair(g, key, bores~).stubs, 0, msg=key)
    full += t_pair(g, key).stubs
  }
  assert_eq(full, bores.length())
  let active = Set::from_iter(bores.map(b => b.net).iter())
  for v in old {
    if active.contains(v.net) {
      continue
    }
    for t in g.traces {
      if t.net == v.net && t.layer == "via" {
        assert_true(t_stub_layers(t, g.traces) == (1, 6))
      }
    }
  }
}

///|
test "I return results use the 19 H regressions and independent refilled copper at both pitches" {
  let prev = "public/t2-h/T2."
  let dest = "public/t2-i/T2."
  let h = i_baseline(prev)
  let g = i_baseline(dest)
  let result = fan_evidence(h, g, prev, dest, g_bores(g))
  guard @json.parse(@fs.read_file_to_string(dest + "compare.json"))
    is {
      "review": {
        "fanout": published,
        "stubs": 0,
        "worst_gap": Number(worst, ..),
        ..
      },
      ..
    } &&
    published is { "nets": Array(rows), .. } else {
    fail("Missing physical comparison")
  }
  assert_true(result == published)
  assert_eq(rows.length(), 19)
  assert_true(worst <= 1.494524)
  let a = t_reference(h, prev + "copper.json")
  let b = t_reference(g, dest + "copper.json")
  assert_true(b.uncovered_mm < a.uncovered_mm)
  for t in h.traces {
    if t.layer == "via" && t.net != "GND" && !@opt.is_signal(t.net) {
      assert_true(g.traces.contains(t))
      assert_true(
        @opt.reference_gap(t, g.parts, g.traces).unwrap() <=
        @opt.reference_gap(t, h.parts, h.traces).unwrap() + 0.000001,
        msg=t.net,
      )
    }
  }
}

///|
test "I counterfactual conflicts see the remote foil only and link to the physical via" {
  let board = i_baseline("public/t2-i/T2.")
  let bores = g_bores(board)
  let conflicts = fan_conflicts(board, bores)
  assert_true(conflicts.length() > 0 && conflicts.length() < bores.length())
  for row in conflicts {
    guard row
      is {
        "via": Number(index, ..),
        "net": String(n),
        "x": Number(x, ..),
        "y": Number(y, ..),
        "other": String(reason),
        ..
      } else {
      fail("Unlinked counterfactual")
    }
    let t = board.traces[index.to_int()]
    assert_true(
      t.layer == "via" &&
      n == t.net &&
      t.x == x.to_int() &&
      t.y == y.to_int() &&
      reason != "",
    )
  }
  let b = bores[0]
  let t = board.traces[b.index]
  let mate = {
    ..t,
    net: "foreign",
    layer: if b.first == 1 {
      "F.Cu"
    } else {
      "B.Cu"
    },
    u: t.x + 800,
    width: 120,
  }
  let sample = { ..board, parts: [], traces: [t, mate], }
  let chosen = [{ ..b, index: 0, }]
  assert_true(fan_conflicts(sample, chosen).is_empty())
  let far = { ..mate, layer: if b.first == 1 { "In3.Cu" } else { "In2.Cu" }, }
  assert_eq(fan_conflicts({ ..sample, traces: [t, far], }, chosen).length(), 1)
  assert_eq(
    fan_conflicts({ ..sample, traces: [t, { ..far, net: t.net, }], }, chosen).length(),
    0,
  )
}
