///|
test "frontier excludes hard failures and missing evidence, preserves tradeoffs" {
  let a : OptionPoint = { name: "A", costs: [1, 2], constraints: [Some(true)], }
  let b = { ..a, name: "B", costs: [2, 1], }
  let points = [
    a,
    b,
    { ..a, costs: [2, 2], },
    { ..a, costs: [0, 0], constraints: [None], },
    { ..a, costs: [0, 0], constraints: [Some(false)], },
    { ..a, costs: [0], },
  ]
  assert_eq(frontier(points, 2).map(p => p.name), ["A", "B"])
  assert_true(!better_vector(a.costs, a.costs))
  assert_true(frontier(points, 3).is_empty())
}

///|
test "a better objective never masks blocked, missing or lost evidence" {
  let a : SheetReview = { board: "A", source: "test", checks: [], }
  let b : SheetReview = { board: "B", source: "test", checks: [], }
  a.add("PI", "voltage", 2, "mV", 4, rule="floor", limit=0)
  b.add("PI", "voltage", -1, "mV", 4, rule="floor", limit=0)
  a.add("fab", "area", 5, "mm²", 3, rule="min")
  b.add("fab", "area", 4, "mm²", 3, rule="min")
  a.add("fab", "DRC", 0, "", 3, rule="gate", limit=0)
  b.missing("fab", "DRC")
  b.add("fab", "shorts", 1, "", 3, rule="gate", limit=0)
  assert_true(
    b.checks[0].state == "review" &&
    b.checks[2].state == "unknown" &&
    b.checks[3].state == "block",
  )
  assert_true(
    delta(a, b)
    is {
      "changes": [
        { "result": "worse", .. },
        { "result": "better", .. },
        { "result": "lost", .. },
        { "result": "new", "state": "block", .. },
      ],
      ..
    },
  )
}

///|
test "D width frontier preserves copper outside the approved nets and ECO" {
  let cfg : RobustSpec = @json.from_json(
    @json.parse(@fs.read_file_to_string("designs/t2-d.json")),
  )
  let base = i_baseline("public/t2-c/T2.")
  let (g, trade) = width_tradeoff(base, cfg)
  let saved = i_baseline("public/t2-d/T2.")
  assert_true(
    g.parts == saved.parts &&
    g.traces == saved.traces &&
    g.planes == saved.planes,
  )
  for id in ["CA6", "CB6"] {
    assert_true(
      g.parts.any(p => {
        p.id == id && p.value == "10u" && p.mpn == "CL21A106KAYNNNE"
      }),
    )
  }
  let file = @json.parse(@fs.read_file_to_string("public/t2-d/T2.compile.json"))
  guard file is { "robust": { "search": search, .. }, .. } else {
    fail("D evidence missing")
  }
  assert_eq(robust_bank(search, cfg), "47+dense")
  assert_eq(robust_frontier(search, cfg).map(p => p.name), ["47+dense"])
  assert_true(
    t2_reject(() => ignore(robust_bank(search, { ..cfg, floor_mv: 1.0, }))),
  )
  assert_true(trade is { "chosen_um": "400", "points": [_, _, _, _, _], .. })
  let exclude = (t : @t1.Track) => {
    !cfg.supplies.contains(t.net) && !["GND", "SOM12", "IO5"].contains(t.net)
  }
  assert_true(g.traces.filter(exclude) == base.traces.filter(exclude))
  assert_true(g.planes == base.planes)
  assert_eq(
    g.parts.filter(p => !base.parts.contains(p)).map(p => p.id).length(),
    5,
  )
  for p in g.parts {
    if p.id == "C211" || p.id == "C222" {
      for t in g.traces {
        if copper_on_body(p, t, rounded=true) {
          fail(p.id + " " + @json.to_json(t).stringify())
        }
      }
    }
  }
  for t in g.traces {
    if !base.traces.contains(t) {
      // Check pad corners against the actual capsule, including C222's
      // diagonal PGND escape. A square expansion double counts clearance.
      for p in g.parts {
        if copper_on_body(p, t, rounded=true) {
          fail(p.id + " " + @json.to_json(t).stringify())
        }
      }
      for s in g.traces {
        if s != t && foreign_touch(t, s) {
          fail(
            @json.to_json(t).stringify() + " vs " + @json.to_json(s).stringify(),
          )
        }
      }
    }
  }
}

///|
test "metric deltas separate evidence from units, noise, thresholds and zero" {
  let a : SheetReview = { board: "C", source: "test", checks: [], }
  let b : SheetReview = { board: "D", source: "test", checks: [], }
  a.missing("thermal", "loss")
  b.add("thermal", "loss", 18, "rails", 4)
  a.add("pi", "stable", 0.767968, "mV", 4, rule="floor", limit=0)
  b.add("pi", "stable", 0.767999, "mV", 4, rule="floor", limit=0)
  a.add("pi", "cross", 0.5000001, "mV", 4, rule="floor", limit=0.5)
  b.add("pi", "cross", 0.4999999, "mV", 4, rule="floor", limit=0.5)
  for
    (key, level, unit) in [
      ("scope", 3, "mm"),
      ("upgrade", 4, "mV"),
      ("drop", 2, "mV"),
    ] {
    a.add("test", key, 0, "mV", 3)
    b.add("test", key, 0, unit, level)
  }
  a.missing("thermal", "old")
  a.add("test", "missing", 0, "mA", 2)
  b.add("test", "new", 2, "pins", 2, rule="gate", limit=0)
  assert_true(
    delta(a, b)
    is {
      "changes": [
        { "result": "available", "after": 18, .. },
        { "result": "worse", "state": "review", "before_state": "pass", .. },
        { "result": "incompatible", "unit": "mm", "before_unit": "mV", .. },
        { "result": "upgraded", .. },
        { "result": "downgraded", .. },
        { "result": "removed", .. },
        { "result": "lost", "before": 0, .. },
        { "result": "new", "state": "block", "after": 2, .. },
      ],
      ..
    },
  )
}

///|
test "missing constraints and duplicate corners cannot qualify a candidate" {
  let partial : OptionPoint = {
    name: "partial",
    costs: [0],
    constraints: [Some(true)],
  }
  let complete : OptionPoint = {
    name: "ok",
    costs: [1],
    constraints: [Some(true), Some(true)],
  }
  assert_eq(frontier([partial, complete], 1, required=2).map(p => p.name), [
    "ok",
  ])
  let a : Json = { "retain": 0.5 }
  let b : Json = { "retain": 0.4 }
  let c : Json = { "retain": 0.35 }
  assert_true(ordered_corners([b, c, a]) == [a, b, c])
  assert_true(t2_reject(() => ignore(ordered_corners([a, a, c]))))
  assert_true(t2_reject(() => ignore(ordered_corners([a, c]))))
}

///|
test "D pin audit reconciles 400 physical contacts and keeps ELF blanks distinct from nets" {
  let prefix = "public/t2-d/T2."
  let g = i_baseline(prefix)
  let d = @compiler.index(g.parts, g.traces, g.planes)
  guard @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
    is { "rows": Array(rows), .. } else {
    fail("No rows")
  }
  let a : SheetReview = { board: "T2-D", source: "test", checks: [], }
  let csv = som_csv(d)
  assert_eq(csv, @fs.read_file_to_string(prefix + "som.csv"))
  assert_eq(csv.split("\n").count(), 402)
  assert_true(csv.contains("\"P3\",\"88\",\"PWRON_L\",\"\",\"\",\"\",\"NC\""))
  let pins = a.som(d, rows)
  assert_eq(pins.length(), 400)
  assert_eq(pins.filter(c => c is { "elf": "", "net": "", .. }).length(), 99)
  assert_eq(pins.filter(c => c is { "net": "", .. }).length(), 154)
  assert_eq(pins.filter(c => c is { "net": "GND", .. }).length(), 100)
  assert_eq(pins.filter(c => c is { "net": "SOM12", .. }).length(), 7)
  assert_true(
    pins[287]
    is {
      "ref": "P3",
      "pin": 88,
      "module": { "signal": "PWRON_L", "ball": "", .. },
      "elf": "",
      "net": "",
      ..
    },
  )
  assert_true(a.checks.all(c => c.state != "block"))
  assert_true(
    a.checks.any(c => c.key.contains("PWRON_L") && c.state == "review"),
  )
  let fewer = rows.filter(r => {
    !(r is { "section": "Pins", "name": "P3:88", .. })
  })
  assert_true(t2_reject(() => ignore(a.som(d, fewer))))
  let pad = d.pins["P1:4"]
  d.pins["P1:4"] = { ..pad, net: "GND", }
  assert_true(t2_reject(() => ignore(a.som(d, rows))))
  let changed = rows.map(r => {
    if r is { "section": "Pins", "name": "P1:4", .. } {
      let replacement : Json = {
        "section": "Pins",
        "name": "P1:4",
        "state": "Rail",
        "net": "GND",
      }
      replacement
    } else {
      r
    }
  })
  ignore(a.som(d, changed))
  assert_true(a.checks.any(c => c.state == "block" && c.key.contains("冲突")))
}
