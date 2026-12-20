///|
fn l_file(suffix : String) -> String raise {
  @fs.read_file_to_string("public/t1-l/T1-L." + suffix)
}

///|
test "L replays K with identical pad, drill, signal and stack geometry" {
  let k = i_baseline("public/t1-k/T1-K.")
  let g = i_baseline("public/t1-l/T1-L.")
  let l = l_selected(k)
  assert_true(
    g.traces == l.traces && g.parts == l.parts && g.planes == k.planes,
  )
  assert_eq(
    (l.width, l.height, l.parts.length(), net_ids(l.parts).length()),
    (122000, 113000, 251, 122),
  )
  for i, p in l.parts {
    let q = k.parts[i]
    assert_true(p.pads == q.pads && p.footprint == q.footprint && p.id == q.id)
    if p != q {
      assert_true(
        ["CP01", "CFB0", "LP0"].contains(p.id) || p.id.has_prefix("CF0"),
      )
      assert_eq(p.fit, "HOLD")
    }
  }
  let mut changed = 0
  for i, t in l.traces {
    let a = k.traces[i]
    if a != t {
      assert_true(t.layer != "via" && (t.net == "FP10" || t.net == "GND"))
      assert_true(t.width > a.width && { ..t, width: a.width, } == a)
      changed += 1
    }
  }
  assert_eq(changed, 21)
  assert_eq(l.traces.filter(t => t.layer == "via").length(), 497)
  assert_true(j_valid(k, l.parts, l.traces))
  assert_true(
    j_openings(k.parts, k.traces, true) == j_openings(l.parts, l.traces, true),
  )
  assert_eq(k_file("contacts.csv"), l_file("contacts.csv"))
  assert_true(
    l_file("kicad_pcb") ==
    board(l.parts, l.traces, rev="L", width=l.width, height=l.height),
  )
  assert_true(l_file("kicad_sch") == schematic(l.parts, rev="L"))
  assert_true(
    l_file("bom.csv") == bom(l.parts, rev="L", width=l.width, height=l.height),
  )
  assert_true(l_file("pins.csv") == pinmap(l.parts))
  assert_true(l_file("placement.csv") == positions(l.parts))
  assert_true(l_file("kicad_pro") == dense_rules("L"))
  assert_true(l_file("kicad_pcb").contains(k_stack()))
}

///|
test "L reviewed plane contacts and K reference each produce their archived network" {
  guard @json.parse(l_file("compare.json"))
    is {
      "pdn": {
        "mesh": fine,
        "mesh_k": old,
        "k": before,
        "l": after,
        "measured": false,
        ..
      },
      "refilled_sha256": String(sha),
      ..
    } else {
    fail("Missing models")
  }
  for
    (prefix, mesh, model) in [
      ("public/t1-k/T1-K.", old, before),
      ("public/t1-l/T1-L.", fine, after),
    ] {
    let r = k_router(i_baseline(prefix))
    let sheet : @opt.Sheet = @json.from_json(mesh)
    assert_eq((sheet.step_um, sheet.links.length()), (100, 6))
    let p = l_model(r, sheet)
    assert_true(p == @json.from_json(model))
    assert_eq(p.branches.filter(b => b.via_nh > 0).length(), 19)
    let cp = l_cap(r, "CP01")
    let leg = l_out(r, cp, cp.pads[0])
    assert_eq((leg.u, leg.v), (73000, 34550))
    let cf = l_cap(r, "CFB0")
    assert_eq(l_out(r, cf, cf.pads[0]).u, 77400)
  }
  assert_true(
    @json.parse(l_file("copper.json"))
    is {
      "connections": 709,
      "refilled_sha256": String(h),
      "contours": Array(fills),
      ..
    } &&
    h == sha &&
    fills.length() == 11,
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-l/drc.json"))
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  let i = i_review(
    "public/t1-k/T1-K.",
    "public/t1-l/T1-L.",
    j=true,
    k=true,
    l=true,
  )
  assert_true(
    i
    is {
      "after": {
        "fp10_um": 22370,
        "fp18_um": 490,
        "bga": 0,
        "conflicts": [],
        ..
      },
      ..
    },
  )
}

///|
test "L time and mesh convergence, phase, nonideal corners and no-PWM control" {
  guard @json.parse(l_file("compare.json"))
    is {
      "pdn": { "sensitivity": Array(rows), "before": ka, "after": la, .. },
      ..
    } else {
    fail("Missing PDN trials")
  }
  let a : @power.PdnStats = @json.from_json(ka)
  let b : @power.PdnStats = @json.from_json(la)
  assert_true(
    b.dip_mv < a.dip_mv &&
    b.overshoot_mv < a.overshoot_mv &&
    b.ripple_mv < a.ripple_mv * 0.3,
  )
  assert_eq(rows.length(), 20)
  for row in rows {
    guard row is { "id": String(id), "before": x, "after": y, .. } else {
      fail("Missing sensitivity")
    }
    let k : @power.PdnStats = @json.from_json(x)
    let l : @power.PdnStats = @json.from_json(y)
    if ["half-step", "quarter-step", "150um"].contains(id) {
      let tol = if id == "150um" { 0.06 } else { 0.003 }
      for (p, q) in [(a, k), (b, l)] {
        assert_true(
          (p.dip_mv - q.dip_mv).abs() < tol &&
          (p.ripple_mv - q.ripple_mv).abs() < tol,
        )
      }
    }
    if id == "no-pwm" {
      assert_true(k.ripple_mv < 0.001 && l.ripple_mv < 0.001)
    } else {
      assert_true(l.ripple_mv < k.ripple_mv)
    }
    if id == "deep" {
      assert_true(l.dip_mv > 20)
    }
    assert_true(l.dip_mv < k.dip_mv)
  }
}

///|
test "selected L build matches the best eligible trial" {
  guard @json.parse(l_file("search.json"))
    is { "selected": Number(n, ..), "runs": Array(rows), .. } else {
    fail("Missing results")
  }
  assert_eq(rows.length(), 80)
  let valid = rows.filter(r => r is { "eligible": true, .. })
  assert_eq(valid.length(), 16)
  guard rows[n.to_int()]
    is {
      "score": Number(best, ..),
      "bank": String(id),
      "wide": true,
      "lp": true,
      "bulk": true,
      ..
    } else {
    fail("Bad winner")
  }
  for row in valid {
    assert_true(
      row is { "score": Number(v, ..), "nominal_uf": Number(c, ..), .. } &&
      v >= best &&
      c <= 47,
    )
  }
  let r = k_router(i_baseline("public/t1-l/T1-L."))
  assert_eq(l_cap(r, id).value, "100n")
  assert_eq(k_caps(r).filter(b => b.value == "470n").length(), 6)
  assert_eq(l_cap(r, "CFB0").value, "22u")
  assert_eq(l_cap(r, "LP0").value, "2.2uH")
}
