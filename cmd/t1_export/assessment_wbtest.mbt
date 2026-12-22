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
