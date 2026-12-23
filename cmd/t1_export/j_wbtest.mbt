///|
test "J replays the current I archive without changing the stack, pinout, power or interfaces" {
  let source = "public/t2-i/T2."
  let dest = "public/t2-j/T2."
  let config = @json.parse(@fs.read_file_to_string("designs/t2-j.json"))
  let (g, build, holes) = h_compile(config, fan=true, layout=true)
  let old = i_baseline(source)
  let out = i_baseline(dest)
  assert_true(g.parts == out.parts)
  let moves = []
  for i, p in old.parts {
    let q = g.parts[i]
    if p != q {
      moves.push(q.id)
      assert_true(q == @opt.place(p, q.x, q.y, turns=0))
    }
  }
  assert_true(moves.contains("R309"))
  assert_true(j_clock_error(g) < j_clock_error(old))
  assert_eq(g_runs(g, "GMAC1_TXCTL").length(), 1)
  assert_true(
    g.planes == old.planes && g.planes == out.planes && g.traces == out.traces,
  )
  assert_true(
    build == @json.parse(@fs.read_file_to_string(dest + "compile.json")),
  )
  guard build
    is {
      "board": "T2-J",
      "joint": {
        "source": String(sha),
        "copper": String(cu),
        "rules": Array(rules),
        ..
      },
      "spec": raw,
      ..
    } else {
    fail("Missing I provenance")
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
  assert_true(pcb.contains("(rev \"J\")"))
  assert_eq(pcb.split("(connect_pads yes(clearance 0.11))").count(), 3)
}

///|
test "all 42 J paths preserve layer order and skew, with all impedance samples" {
  let h = i_baseline("public/t2-i/T2.")
  let g = i_baseline("public/t2-j/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-j/T2.compile.json"))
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
    if k.has_prefix("USB3_OTG0_SSTX1") {
      assert_true(q.delay() < 0.099)
    }
    if k == "HDMI_TX_SBD" || k.has_prefix("HDMI_TX_D2") {
      assert_true(q.delay() <= e_pair(h, k, direct).delay())
    }
  }
  assert_true(changed >= 3)
  let audit = RAudit::new(g.parts, Set([]))
  audit.pairs(g, bores=g_bores(g))
  assert_eq(audit.screens.length(), 54)
  assert_true(audit.screens.values().all(v => v.coupled > 0 && !v.outside()))
}

///|
test "each J eliminated blind barrel is reconciled against the physical drill schedule" {
  let parent = i_baseline("public/t2-i/T2.")
  let g = i_baseline("public/t2-j/T2.")
  let bores = g_verified_bores("public/t2-j/T2.", g)
  let old = g_verified_bores("public/t2-i/T2.", parent)
  assert_eq(old.length(), 42)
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
test "J return results use the four I regressions and independent refilled copper at both pitches" {
  let prev = "public/t2-i/T2."
  let dest = "public/t2-j/T2."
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
  assert_eq(rows.length(), 4)
  assert_true(rows.all(n => n is { "trend": "shorter", .. }))
  guard published
    is {
      "previous_nets": Array(prior),
      "clock_match_mm": [Number(a0, ..), Number(b0, ..)],
      "whole_mm": [Number(a1, ..), Number(b1, ..)],
      ..
    } else {
    fail("Missing whole-board checks")
  }
  assert_eq(prior.length(), 19)
  assert_true(a0 > b0 && a1 > b1)
  assert_eq(b0, j_clock_error(g))
  assert_true(worst <= 1.468605)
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
test "J rejects duplicated partial branch requests and keeps untargeted taps" {
  let g = i_baseline("public/t2-i/T2.")
  let keys = ["ETH1_TRX3"]
  guard f_groups(keys, Set([]))
    .iter()
    .find_first(b => b.roots.contains("ETH1_TRX3"))
    is Some(group) else {
    fail("Missing pair")
  }
  let cut : Json = ["ETH1_TRX3_P", 2, "101", 6, true, true, 0, 17]
  let before = g.traces.copy()
  let rejected = Ok(h_group(g, group, [cut, cut], {})) catch { e => Err(e) }
  assert_true(rejected is Err(_))
  assert_true(g.traces == before)
}

///|
test "J placement cannot move a component off the board or detach its power" {
  let g = i_baseline("public/t2-i/T2.")
  assert_true(j_translate(g, e_part(g, "R309"), -30000, 0) is None)
  assert_true(j_translate(g, e_part(g, "J33"), 0, -111500) is None)
  let h = i_baseline("public/t2-j/T2.")
  for p in h.parts {
    let base = e_part(g, p.id)
    assert_eq(p.pads.length(), base.pads.length())
    for k, pad in p.pads {
      assert_eq(pad.id, base.pads[k].id)
      assert_eq(pad.net, base.pads[k].net)
    }
  }
}

///|
test "J rejects an attractive shorter route if it spoils matched clock length" {
  let g = i_baseline("public/t2-i/T2.")
  let bad = { ..g, traces: g.traces.filter(t => t.net != "GMAC1_TXCTL"), }
  assert_true(j_clock_error(bad) > j_clock_error(g))
  let run = g_runs(g, "GMAC1_TXCTL")[0]
  let t = run[0]
  assert_false(j_clean_turns([t, { ..t, x: t.u, y: t.v, u: t.x, v: t.y, }]))
}

///|
test "J Ethernet fanout keeps the clamp connected on each polarity" {
  let g = i_baseline("public/t2-j/T2.")
  for net in ["ETH1_TRX3_P", "ETH1_TRX3_N"] {
    let (a, b) = t_terminals(g, net, "")
    let jack = if a.hole { a } else { b }
    let phy = if a.hole { b } else { a }
    assert_true(jack.address.has_prefix("J31:"))
    assert_true(phy.address.has_prefix("U407:"))
    let clamp = e_part(g, "U408")
    let lands = clamp.pads.filter(p => p.net == net)
    assert_eq(lands.length(), 2)
    for pad in lands {
      let q : RPin = {
        address: "U408:" + pad.id,
        cell: r_cell(pad.x, pad.y, if @opt.rear(clamp) { 1 } else { 0 }),
        hole: false,
      }
      assert_true(t_measure(g.traces, net, jack, q).length > 0)
      assert_true(t_measure(g.traces, net, q, phy).length > 0)
    }
  }
}

///|
test "J BOM keeps the I parts and contacts even when placement changes" {
  let i = "public/t2-i/T2."
  let j = "public/t2-j/T2."
  assert_true(
    @fs.read_file(i + "contacts.csv") == @fs.read_file(j + "contacts.csv"),
  )
  assert_true(
    @fs.read_file_to_string(i + "bom.csv").replace_all(old="T2-I", new="T2-J") ==
    @fs.read_file_to_string(j + "bom.csv"),
  )
}
