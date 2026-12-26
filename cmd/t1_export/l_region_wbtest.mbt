///|
test "L replay matches the drilled archive, parent, six-layer rails and all contact assignments" {
  let j = "public/t2-k/T2."
  let k = "public/t2-l/T2."
  let base = i_baseline(j)
  let saved = i_baseline(k)
  let profile = @json.parse(@fs.read_file_to_string("designs/t2-l.json"))
  let (h, build, bores) = h_compile(
    profile,
    fan=true,
    layout=true,
    respace=true,
  )
  assert_true(build == @json.parse(@fs.read_file_to_string(k + "compile.json")))
  guard build
    is {
      "board": "T2-L",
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
      assert_true(["R287", "C267", "C268"].contains(q.id))
      assert_true(
        q == @opt.place(p, q.x, q.y, turns=if q.id == "R287" { 2 } else { 0 }),
      )
    }
  }
  for r in spec.rails {
    assert_true(
      h.traces.filter(t => t.net == r.0) ==
      base.traces.filter(t => t.net == r.0),
    )
  }
  assert_true(g_verified_bores(k, h) == bores)
  assert_true(@fs.read_file_to_string(k + "kicad_pcb").contains("(rev \"L\")"))
  assert_true(
    @fs.read_file(j + "contacts.csv") == @fs.read_file(k + "contacts.csv"),
  )
  assert_true(
    @fs.read_file_to_string(j + "bom.csv").replace_all(old="T2-K", new="T2-L") ==
    @fs.read_file_to_string(k + "bom.csv"),
  )
}

///|
test "L removes physical holes, keeps all differential endpoints and accounts for every remaining branch" {
  let j = i_baseline("public/t2-k/T2.")
  let k = i_baseline("public/t2-l/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-l/T2.compile.json"))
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
  assert_eq(g_bores(j).length(), 22)
  assert_eq(blind.length(), 8)
  for n in ["HDMI_TX", "USB3_OTG0_SSRX2", "PCIE20_1_RX", "DP_TX_AUX"] {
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
test "blank routing resolves physical pin nets, visits every pad and rejects detached spurs" {
  let g = i_baseline("public/t2-k/T2.")
  guard @json.parse(@fs.read_file_to_string("designs/t2-l.json"))
    is { "steps": [{ "blank": item, .. }, ..], .. } else {
    fail("No HDMI window")
  }
  let scope : LBlock = @json.from_json(item)
  let (jobs, orders) = l_connect(g, scope)
  assert_eq(jobs.length(), 8)
  assert_eq(orders[("J35:6", "U214:6")], "101")
  let prior = g.traces.copy()
  for
    routes in [
      [["J35:6", "101", "U214:6"]],
      [["J35:6", "101", "U214:7"]],
      [["J35:6", "101", "U214:6"], ["U214:5", "1", "C267:2"]],
      [["J35:6", "101", "U214:6", "1", "J35:6"]],
      [["P1:41", "0101", "C269:1", "1", "C269:2"]],
      [["P1:41", "0201", "C269:1"]],
      [["P1:41", "1", "C269:1"]],
      [["P1:41", "01", "C269:8"]],
    ] {
    let outcome = Ok(l_connect(g, { ..scope, routes, })) catch { e => Err(e) }
    assert_true(outcome is Err(_))
  }
  assert_true(g.traces == prior)
}

///|
test "regional reroute is independent of the removed channel geometry" {
  let g = i_baseline("public/t2-k/T2.")
  guard @json.parse(@fs.read_file_to_string("designs/t2-l.json"))
    is { "steps": [_, _, { "blank": item, .. }], .. } else {
    fail("No Type-C window")
  }
  let scope : LBlock = @json.from_json(item)
  let (jobs, _) = l_connect(g, scope)
  let nets = Set::from_iter(jobs.map(n => n.name).iter())
  assert_eq(nets.length(), 6)
  assert_false(scope.stitch.unwrap_or(true))
  let frame = { ..g, traces: g.traces.filter(t => !nets.contains(t.net)), }
  let profile = @json.parse(
    @fs.read_file_to_string("public/t2-k/T2.compile.json"),
  )
  guard profile is { "aliases": raw, .. } else { fail("Aliases") }
  let mapping : Map[String, String] = @json.from_json(raw)
  let direct = Set::from_iter(mapping.keys())
  let keys = t_channels(g, direct~).keys().collect()
  keys.sort()
  let all = f_groups(keys, direct)
  let candidate = l_blank(frame, scope, all, direct)
  let complete = l_blank(g, scope, all, direct)
  assert_true(candidate.traces == complete.traces)
  assert_true(nets.to_array().all(n => candidate.traces.any(t => t.net == n)))
  assert_false(g_bores(candidate).any(z => nets.contains(z.net)))
  for
    bad in [
      { ..scope, release: ["VCC"], },
      {
        ..scope,
        sites: [{ id: "U214", x: 12000, y: 42000, range: 1000, rotate: 0, }],
      },
      { ..scope, earth: Some([(12960, 73040)]), },
      { ..scope, edge: Some((33, 5600)), },
      { ..scope, edge: Some((35, -80)), },
    ] {
    let outcome = Ok(l_blank(g, bad, all, direct)) catch { e => Err(e) }
    assert_true(outcome is Err(_))
  }
}

///|
test "L publishes fine-pitch exceptions even when aggregate copper and timing improve" {
  guard @json.parse(@fs.read_file_to_string("public/t2-l/T2.compare.json"))
    is {
      "total": 422,
      "attempted": 1678,
      "connected": 1678,
      "gaps": 0,
      "review": {
        "impedance": 0,
        "stubs": 0,
        "transitions": 335,
        "fanout": {
          "upper": 4,
          "lower": 4,
          "whole_mm": [Number(x, ..), Number(y, ..)],
          "whole20_mm": [Number(a, ..), Number(b, ..)],
          "local_growth": Array(rows),
          ..
        },
        ..
      },
      ..
    } else {
    fail("Missing L review")
  }
  assert_true(y < x && b < a)
  assert_eq(rows.length(), 4)
  for n in ["TYPEC0_TX2_N", "TYPEC0_TX2_P", "HDMI_TX0_N", "HDMI_TX_D2_N"] {
    assert_true(
      rows.any(v => {
        v
        is {
          "net": String(name),
          "prior_mm": Number(p, ..),
          "now_mm": Number(q, ..),
          "prior20": Number(r, ..),
          "now20": Number(s, ..),
          ..
        } &&
        name == n &&
        q > p + 0.01 &&
        s > r + 0.01
      }),
    )
  }
}
