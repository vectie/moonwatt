///|
fn t2_spec() -> @compiler.Spec raise {
  @json.from_json(@json.parse(@fs.read_file_to_string("designs/t2.json")))
}

///|
fn t2_reject(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "T2 elaborates the physical ELF cells before reusing copper" {
  let s = t2_spec()
  let d = elaborate_t2(s)
  let u = i_baseline("public/t1-u/T1-U.")
  assert_true(
    d.parts == u.parts && d.traces == u.traces && d.planes == u.planes,
  )
  assert_eq(d.pins.length(), 2650)
  assert_eq(d.nets.length(), 424)
  assert_eq(d.parts.filter(p => p.mpn.contains(" / ELF ")).length() > 100, true)
  assert_true(
    t2_reject(() => ignore(@compiler.index(d.parts + [d.parts[0]], [], []))),
  )
  assert_true(t2_reject(() => @compiler.Spec::validate({ ..s, layers: 4, }, d)))
  let f = s.features.copy()
  f["nvme"] = ["J34"]
  assert_true(
    t2_reject(() => @compiler.Spec::validate({ ..s, features: f, }, d)),
  )
  assert_true(
    t2_reject(() => @compiler.Spec::validate({ ..s, movable: ["P1"], }, d)),
  )
}

///|
test "T2 rejects invalid power ordering, excess junction temperature and non-equivalent parts" {
  let s = t2_spec()
  let d = elaborate_t2(s)
  let rails = @compiler.power(s, d)
  assert_eq(rails.length(), 18)
  assert_true(rails[0].ma > 3500 && rails[3].ma < 2000 && rails[4].ma < 2000)
  assert_eq(rails[5].net, "FP10")
  assert_true(
    t2_reject(() => ignore(@compiler.power({ ..s, rails: s.rails.rev(), }, d))),
  )
  assert_true(
    t2_reject(() => ignore(@compiler.power({ ..s, limit_c: 50, }, d))),
  )
  assert_true(
    t2_reject(() => {
      ignore(
        @compiler.select_parts({ ..s, substitutes: { "LP1": ["CFB0"] }, }, d),
      )
    }),
  )
  let ps = @compiler.select_parts(s, d)
  for p in ps {
    if s.substitutes.contains(p.id) {
      assert_eq(p.fit, "HOLD")
      assert_false(p.mpn.has_prefix("TBD"))
    } else {
      assert_true(p == d.by_ref[p.id])
    }
  }
}

///|
test "CAN allocation is bijective within each controller with complete PHY groups" {
  let d = elaborate_t2(t2_spec())
  let order = t2_pin_order(d)
  assert_eq(order.length(), 36)
  assert_true(order[0].1 < order[35].1)
  for (slots, _) in order {
    let a = @compiler.index(@compiler.assign(d.parts, slots), [], [])
    for i in 0..<6 {
      for prefix in ["TX", "RX", "STB"] {
        let n = prefix + i.to_string()
        assert_eq(a.nets[n].length(), d.nets[n].length())
        assert_eq(
          a.nets[n]
          .filter(k => k.has_prefix(if i < 3 { "U20:" } else { "U21:" }))
          .length(),
          1,
        )
      }
    }
  }
  assert_true(
    t2_reject(() => ignore(@compiler.assign(d.parts, [1, 1, 2, 3, 4, 5]))),
  )
  assert_true(
    t2_reject(() => ignore(@compiler.assign(d.parts, [3, 1, 2, 0, 4, 5]))),
  )
}

///|
test "link folding rejects unpaired, unrelated or protected paths and detects a swapped terminal" {
  let s = t2_spec()
  let d = elaborate_t2(s)
  for
    bad in [[["R4", "R5"]], [["R310"]], [["R310", "R311"]], [["R354", "R353"]]] {
    assert_true(
      t2_reject(() => {
        ignore(@compiler.synthesize({ ..s, links: bad, }, d, true))
      }),
    )
  }
  let bad = @compiler.synthesize({ ..s, links: [s.links[0]], }, d, true)
  assert_true(t2_skew(t2_base(d, bad), bad.aliases) > s.max_skew_mm)
  let list = t2_links(s, d, [])
  assert_true(list.removed == ["R312", "R311"])
  let g = t2_base(d, list)
  let a = @compiler.index(g.parts, g.traces, g.planes)
  @compiler.equivalent(d, a, list, [0, 1, 2, 3, 4, 5])
  assert_true(a.by_ref.contains("DT220") && a.by_ref.contains("R4"))
  assert_eq(a.pins["J33:A11"].net, "USB3_OTG0_SSRX2_P")
  a.pins["J33:A11"] = { ..a.pins["J33:A11"], net: "USB3_OTG0_SSRX2_N", }
  assert_true(
    t2_reject(() => @compiler.equivalent(d, a, list, [0, 1, 2, 3, 4, 5])),
  )
}

///|
test "FPGA core profile can be extracted from the frozen Rev U refill" {
  let (margin, _) = t2_pi("public/t1-u/T1-U.")
  assert_true(margin > 0)
}

///|
test "T2 published design reproduces the winning route and its metrics without changing Rev U" {
  let s = t2_spec()
  let d = elaborate_t2(s)
  let g = i_baseline("public/t2/T2.")
  let list = t2_links(s, d, [])
  let initial = t2_base(d, list)
  let signals = []
  for i in 0..<6 {
    for role in ["RX", "TX", "STB"] {
      signals.push(role + i.to_string())
    }
  }
  let r = {
    ..k_router(initial),
    width: s.width,
    height: s.height,
    traces: initial.traces.filter(t => !signals.contains(t.net)),
  }
  assert_true(t2_route(r, signals, 1500, 850) > 0)
  let removed = t2_stitches(r)
  assert_eq(removed.length(), 12)
  assert_true(
    g.traces == r.traces && g.parts == r.parts && g.planes == dense_planes("U"),
  )
  let built = @compiler.index(g.parts, g.traces, g.planes)
  @compiler.equivalent(d, built, list, [0, 1, 2, 3, 4, 5])
  let a = @compiler.measure(d, s)
  let b = @compiler.measure(built, s)
  assert_true(@compiler.improve(a, b, s.weights))
  assert_eq(a.vias - b.vias, 10)
  assert_eq(a.fitted - b.fitted, 2)
  assert_eq(b.segments - a.segments, 62)
  assert_true(a.mm - b.mm > 35 && a.can_mm - b.can_mm > 36)
  assert_eq(a.supply_mm, b.supply_mm)
  assert_true(!@compiler.improve(a, { ..b, vias: a.vias + 1, }, s.weights))
  assert_true(
    !@compiler.improve(a, { ..b, return_risks: a.return_risks + 1, }, s.weights),
  )
  assert_true(!@compiler.improve(a, { ..b, can_mm: a.can_mm + 1, }, s.weights))
  let report = @json.parse(@fs.read_file_to_string("public/t2/T2.compile.json"))
  guard report
    is {
      "baseline": old,
      "compiled": new,
      "slots": slots,
      "rerouted": rerouted,
      "reused": reuse,
      "spec": spec,
      ..
    } else {
    fail("build")
  }
  assert_true(old == @json.to_json(a) && new == @json.to_json(b))
  assert_true(@json.from_json(spec) == s)
  assert_true(
    slots == @json.to_json([0, 1, 2, 3, 4, 5]) &&
    rerouted == @json.to_json(signals),
  )
  let saved : Array[String] = @json.from_json(reuse)
  assert_eq(saved.length(), 401)
  let keep = Set::from_iter(saved.iter())
  assert_true(
    d.traces.filter(t => keep.contains(t.net)) ==
    g.traces.filter(t => keep.contains(t.net)),
  )
  assert_eq(@fs.read_file_to_string("public/t2/T2.pins.csv"), pinmap(g.parts))
  assert_eq(
    @fs.read_file_to_string("public/t2/T2.placement.csv"),
    positions(g.parts),
  )
}

///|
test "T2 independent fill, power feedback, channels, stubs and mechanical checks are complete" {
  let g = i_baseline("public/t2/T2.")
  let src = @json.parse(@fs.read_file_to_string("public/t2/T2.compare.json"))
  let copper = @json.parse(@fs.read_file_to_string("public/t2/T2.copper.json"))
  guard src
    is {
      "channels": Object(channels),
      "rows": Array(rows),
      "review": review,
      "refilled_sha256": sha,
      "build": build,
      ..
    } &&
    copper
    is {
      "connections": 1678,
      "attempted": 1678,
      "partial_nets": 0,
      "nets": Object(nets),
      "refilled_sha256": hash,
      ..
    } else {
    fail("review")
  }
  assert_eq(channels.length(), 42)
  assert_eq(nets.length(), 422)
  assert_true(
    hash == sha &&
    build == @json.parse(@fs.read_file_to_string("public/t2/T2.compile.json")),
  )
  for _, n in nets {
    assert_true(
      n
      is {
        "status": "connected",
        "shorts": 0,
        "islands": 1,
        "unsupported": 0,
        ..
      },
    )
  }
  assert_true(
    review
    is {
      "pi": pi,
      "prior": prior,
      "transitions": 378,
      "stubs": 63,
      "impedance": 15,
      ..
    } &&
    pi == prior,
  )
  assert_eq(
    rows
    .filter(row => row is { "section": "Fit", "state": "Risk", .. })
    .length(),
    0,
  )
  assert_eq(
    rows
    .filter(row => row is { "section": "Interfaces", "state": "Review", .. })
    .length(),
    14,
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t2/drc.json"))
    is {
      "source": "T2.kicad_pcb",
      "unconnected_items": [],
      "violations": [],
      "schematic_parity": [],
      ..
    },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t2/erc.json"))
    is { "source": "T2.kicad_sch", "sheets": [{ "violations": [], .. }], .. },
  )
  let d = elaborate_t2(t2_spec())
  for t in g.traces {
    if t.layer == "via" && t.net != "GND" && !@opt.can_control(t.net) {
      let gap = @opt.reference_gap(t, g.parts, g.traces).unwrap()
      assert_eq(gap, @opt.reference_gap(t, d.parts, d.traces).unwrap())
      if s_monitored(t.net) {
        assert_true(gap <= 1.5)
      }
    }
  }
  assert_true(
    @fs.read_file_to_string("public/t2/NOT_FOR_ORDER.txt").contains(
      "DO NOT FABRICATE",
    ),
  )
}
