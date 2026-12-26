///|
test "K replay matches the drilled archive, parent, six-layer rails and all contact assignments" {
  let j = "public/t2-j/T2."
  let k = "public/t2-k/T2."
  let base = i_baseline(j)
  let saved = i_baseline(k)
  let profile = @json.parse(@fs.read_file_to_string("designs/t2-k.json"))
  let (h, build, bores) = h_compile(
    profile,
    fan=true,
    layout=true,
    respace=true,
  )
  assert_true(build == @json.parse(@fs.read_file_to_string(k + "compile.json")))
  guard build
    is {
      "board": "T2-K",
      "joint": {
        "source": String(src),
        "copper": String(cu),
        "rules": Array(rules),
        ..
      },
      "spec": raw,
      ..
    } else {
    fail("Missing provenance")
  }
  assert_eq(src, review_hash(j + "json"))
  assert_eq(cu, review_hash(j + "copper.json"))
  assert_eq(rules.length(), 53)
  let spec : @compiler.Spec = @json.from_json(raw)
  assert_eq(spec.layers, 6)
  assert_true(h.planes == base.planes && h.planes == saved.planes)
  assert_true(h.parts == saved.parts && h.traces == saved.traces)
  for i, p in base.parts {
    let q = h.parts[i]
    if p != q {
      assert_true(["C263", "C264"].contains(q.id))
      assert_true(q == @opt.place(p, q.x, q.y, turns=2))
    }
  }
  for r in spec.rails {
    assert_true(
      h.traces.filter(t => t.net == r.0) ==
      base.traces.filter(t => t.net == r.0),
    )
  }
  assert_true(g_verified_bores(k, h) == bores)
  assert_true(@fs.read_file_to_string(k + "kicad_pcb").contains("(rev \"K\")"))
  assert_true(
    @fs.read_file(j + "contacts.csv") == @fs.read_file(k + "contacts.csv"),
  )
  assert_true(
    @fs.read_file_to_string(j + "bom.csv").replace_all(old="T2-J", new="T2-K") ==
    @fs.read_file_to_string(k + "bom.csv"),
  )
}

///|
test "K removes physical holes, keeps all differential endpoints and accounts for every remaining branch" {
  let j = i_baseline("public/t2-j/T2.")
  let k = i_baseline("public/t2-k/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-k/T2.compile.json"))
    is { "aliases": raw, .. } else {
    fail("aliases")
  }
  let mapping : Map[String, String] = @json.from_json(raw)
  let direct = Set::from_iter(mapping.keys())
  let keys = t_channels(j, direct~)
  assert_eq(keys.length(), 42)
  let mut timing = 0.0
  for key in keys.keys() {
    let p = e_pair(j, key, direct)
    let q = e_pair(k, key, direct)
    let (a, b, side) = e_nets(key, direct)
    assert_eq(h_seq(k, a, side), h_seq(k, b, side), msg=key)
    assert_true(
      q.gap() == 0 && q.skew() <= 0.25 && q.delay() <= p.delay() + 1.0,
      msg=key,
    )
    timing += p.delay() - q.delay()
  }
  assert_true(timing > 0)
  let blind = g_bores(k)
  assert_eq(g_bores(j).length(), 34)
  assert_eq(blind.length(), 22)
  for n in ["PCIE20_1_RX", "DP_TX_AUX"] {
    assert_false(blind.any(t => t.net.has_prefix(n)))
  }
  assert_eq(
    t_pairs(k.parts).fold(init=0, (s, n) => s + t_pair(k, n).stubs),
    blind.length(),
  )
  assert_true(
    k.traces.filter(t => t.layer == "via").length() <
    j.traces.filter(t => t.layer == "via").length(),
  )
  assert_true(
    @compiler.route_coverage(k.traces).unique_mm <
    @compiler.route_coverage(j.traces).unique_mm,
  )
}

///|
test "A split P2 return reconnects every leg and cannot release a signal barrel" {
  let g = i_baseline("public/t2-j/T2.")
  let (opened, leads) = k_release(g, 60650, 50000)
  assert_eq(leads.length(), 2)
  assert_false(
    opened.traces.any(t => t.layer == "via" && t.x == 60650 && t.y == 50000),
  )
  let h = k_close(opened, leads)
  for p in leads {
    assert_true(
      h.traces.any(t => {
        t.net == "GND" && t.layer == p.layer && t.x == p.x && t.y == p.y
      }),
    )
  }
  let pin = g_bores(g)[0]
  let refused = try {
    ignore(k_release(g, pin.x, pin.y))
    false
  } catch {
    _ => true
  }
  assert_true(refused)
}

///|
test "Sector movement retains SSD mounting registration and connector edges" {
  let g = i_baseline("public/t2-j/T2.")
  assert_true(k_sector(g, ["J39"], 160, 0) is None)
  assert_true(k_sector(g, ["J35"], 80, 0) is None)
  assert_true(k_sector(g, ["J33"], 0, 120000) is None)
  assert_true(k_sector(g, ["J33", "J33"], 0, 80) is None)
  let jack = e_part(g, "J39")
  let mount = e_part(g, "H30")
  let land = jack.pads[2]
  let layer = if @opt.rear(jack) { "B.Cu" } else { "F.Cu" }
  let lead : @t1.Track = {
    layer,
    net: land.net,
    x: land.x,
    y: land.y,
    u: land.x + 2200,
    v: land.y,
    width: 100,
  }
  let fixture = { ..g, parts: [jack, mount], traces: [lead], }
  guard k_sector(fixture, ["J39", "H30"], 0, 160) is Some(moved) else {
    fail("Free edge blocked")
  }
  assert_eq(moved.parts[0].pads[2].y, land.y + 160)
  assert_eq(moved.parts[1].y, mount.y + 160)
  assert_eq(moved.traces[0].y, land.y + 160)
  assert_eq(moved.traces.last().unwrap().v, lead.v)
  assert_eq(moved.traces.last().unwrap().u, lead.u)
}

///|
test "K remeasures eight J regressions and the earlier four against both ground foils" {
  let j = "public/t2-j/T2."
  let k = "public/t2-k/T2."
  let h = i_baseline(j)
  let g = i_baseline(k)
  let fresh = fan_evidence(h, g, j, k, g_bores(g))
  guard @json.parse(@fs.read_file_to_string(k + "compare.json"))
    is {
      "review": {
        "fanout": saved,
        "stubs": 0,
        "worst_gap": Number(worst, ..),
        ..
      },
      ..
    } &&
    fresh
    is {
      "nets": Array(rows),
      "conflicts": Array(conflicts),
      "previous_nets": Array(earlier),
      "whole_mm": [Number(a, ..), Number(b, ..)],
      "clock_match_mm": [Number(x, ..), Number(y, ..)],
      "upper": 8,
      "lower": 14,
      "unrerouted_stubs": 22,
      ..
    } else {
    fail("missing reference data")
  }
  assert_true(fresh == saved)
  assert_eq(rows.length(), 8)
  assert_eq(rows.filter(r => r is { "trend": "shorter", .. }).length(), 5)
  assert_false(rows.any(r => r is { "trend": "longer", .. }))
  assert_eq(earlier.length(), 4)
  for n in earlier {
    guard n is { "prior_mm": Number(p, ..), "now_mm": Number(q, ..), .. } else {
      fail("Missing prior gap")
    }
    assert_true(q - p < 0.01)
  }
  assert_eq(conflicts.length(), 16)
  assert_true(worst <= 1.5 && b < a - 7.0 && y <= x)
  let focus = fan_regressions(
    @json.parse(@fs.read_file_to_string(k + "compare.json")),
  )
  assert_eq(focus.length(), 4)
  for pitch in [10, 20] {
    let previous = t_reference(h, j + "copper.json", pitch_um=pitch, focus~)
    let current = t_reference(g, k + "copper.json", pitch_um=pitch, focus~)
    for n in focus {
      let delta = current.by_net[n] - previous.by_net[n]
      assert_true(
        delta <= 0.01,
        msg="\{n} gap grew \{delta} mm at \{pitch} µm pitch",
      )
    }
  }
}
