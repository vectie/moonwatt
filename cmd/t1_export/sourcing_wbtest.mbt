///|
test "D sites and group exports are complete, disjoint from DNP and reproducible" {
  let parts = i_baseline("public/t2-d/T2.").parts
  let before = @json.to_json(parts)
  let r = @compiler.assembly_review(parts)
  assert_eq(parts.length(), 607)
  assert_eq(parts.filter(p => p.fit == "HOLD").length(), 382)
  assert_eq(r.hold_specs, 270)
  assert_eq(r.fitted_tbd, 82)
  assert_eq(r.dnp_tbd, 3)
  assert_true(r.missing.is_empty())
  assert_eq(r.offers.length(), 352)
  for p in parts {
    if p.fit == "DNP" || p.fit == "BARE" {
      assert_false(r.offers.contains(p.id))
    }
    if p.mpn.contains("TBD") && p.fit != "DNP" {
      assert_true(r.offers.contains(p.id))
    }
  }
  let groups = source_groups(r)
  assert_eq(groups.length(), 56)
  let seen = Map([])
  for key, ids in groups {
    for id in ids {
      let o = r.offers[id]
      assert_eq(o.id, id)
      assert_false(seen.contains(id))
      seen[id] = true
      assert_eq(o.offer.mpn, key)
      assert_eq(o.value, r.offers[ids[0]].value)
      assert_eq(o.package_name, r.offers[ids[0]].package_name)
      assert_true(o.offer.url.has_prefix("https://"))
    }
  }
  assert_eq(seen.length(), r.offers.length())
  let (sites, offers) = sourcing_csv(parts)
  assert_true(sites == @fs.read_file_to_string("public/t2-d/T2.sourcing.csv"))
  assert_true(
    offers == @fs.read_file_to_string("public/t2-d/T2.candidates.csv"),
  )
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "t2_d_assembly": receipt, .. } else {
    fail("Missing population evidence")
  }
  assert_true(assembly_summary(parts) == receipt)
  assert_true(before == @json.to_json(parts))
}

///|
test "An open RF series element blocks assembly even for two connected nets" {
  let parts = i_baseline("public/t2-d/T2.").parts
  let radio = parts.filter(p => ["U23", "J6", "LM1"].contains(p.id))
  let r = @compiler.assembly_review(radio)
  assert_eq(r.rf, "Open")
  assert_eq(r.action("LM1", "DNP"), "RF SERIES OPEN")
  let sheet : SheetReview = { board: "D", source: "test", checks: [], }
  sheet.population(parts)
  assert_true(
    sheet.checks.any(x => x.state == "block" && x.key.contains("LM1")),
  )
  assert_true(
    sheet.checks.any(x => x.state == "unknown" && x.key.contains("射频")),
  )
  let no_link = radio.filter(p => p.id != "LM1")
  assert_eq(@compiler.assembly_review(no_link).rf, "Unknown")
  let tune = radio.map(p => { ..p, fit: "FIT", })
  assert_eq(@compiler.assembly_review(tune).rf, "Unknown")
  let trial = tune.map(p => {
    if p.id == "LM1" {
      { ..p, value: "trial", mpn: "test link", }
    } else {
      p
    }
  })
  assert_eq(@compiler.assembly_review(trial).rf, "Unknown")
  let matched = trial.map(p => {
    if p.id == "J6" {
      { ..p, mpn: "test jack", }
    } else {
      p
    }
  })
  assert_eq(@compiler.assembly_review(matched).rf, "Populated")
  let wrong = matched.map(p => if p.id == "J6" { { ..p, pads: [], } } else { p })
  assert_eq(@compiler.assembly_review(wrong).rf, "Unknown")
}

///|
test "Voltage and land checks use rail, pitch and dimensions instead of reference prefix" {
  let parts = i_baseline("public/t2-d/T2.").parts
  let r = @compiler.assembly_review(parts)
  for id in ["C209", "C210", "C211"] {
    assert_true(r.offers[id].offer.rating.has_prefix("25V"))
  }
  assert_eq(r.offers["C209"].action, "Height")
  assert_eq(r.offers["C203"].offer.mpn, "CL21A226KPCLRNC")
  for id in ["R356", "R358"] {
    assert_eq(r.offers[id].value, "100nF")
    assert_eq(r.offers[id].action, "Land")
  }
  let c = parts.filter(p => p.id == "C209")[0]
  let a = c.pads[0]
  let b = c.pads[1]
  for pad in [{ ..a, w: a.w + 1, }, { ..a, x: a.x + 1, }, { ..a, drill: 100, }] {
    let bad = @compiler.assembly_review([{ ..c, pads: [pad, b], }])
    assert_true(bad.offers.is_empty())
    assert_eq(bad.missing, ["C209"])
  }
  let low = @compiler.assembly_review([{ ..c, value: "10uF", }])
  assert_eq(low.action("C209", "HOLD"), "Unresolved")
  let flipped = @compiler.assembly_review([{ ..c, pads: [b, a], height: 1450, }])
  assert_eq(flipped.offers[c.id].action, "Review")
}

///|
test "Divider selection preserves all three ratios and never substitutes one arm" {
  let parts = i_baseline("public/t2-d/T2.").parts
  let r = @compiler.assembly_review(parts)
  assert_eq(r.pairs.length(), 3)
  for pair in r.pairs {
    let fp = pair.rail == "FP18"
    assert_eq(pair.top_k * 30, pair.bottom_k * (if fp { 60 } else { 135 }))
    assert_true((pair.nominal - (if fp { 1.8 } else { 3.3 })).abs() < 0.000001)
    assert_true(
      pair.low < pair.nominal * 0.98 && pair.high > pair.nominal * 1.02,
    )
    for id in [pair.upper, pair.lower] {
      assert_eq(r.offers[id].action, "Pair")
    }
  }
  let subset = parts.filter(p => ["U31", "RP10", "RP11"].contains(p.id))
  let reversed = subset.map(p => {
    if p.id == "RP11" {
      { ..p, pads: [p.pads[1], p.pads[0]], }
    } else {
      p
    }
  })
  assert_eq(@compiler.assembly_review(reversed).pairs.length(), 1)
  for
    bad in [
      subset.filter(p => p.id != "U31"),
      subset.map(p => if p.id == "U31" { { ..p, pads: [], } } else { p }),
      subset.map(p => if p.id == "RP10" { { ..p, value: "36000R", } } else { p }),
      subset.map(p => {
        if p.id == "RP11" {
          { ..p, pads: [p.pads[0], { ..p.pads[1], net: "FB2", }], }
        } else {
          p
        }
      }),
    ] {
    let res = @compiler.assembly_review(bad)
    assert_true(res.pairs.is_empty() && res.offers.is_empty())
    assert_eq(res.missing.length(), 2)
  }
}

///|
test "Clock pin names alone cannot qualify a 3.3 V oscillator" {
  let parts = i_baseline("public/t2-d/T2.").parts
  let p = parts.filter(x => x.id == "YF")[0]
  let bad = {
    ..p,
    pads: p.pads.map(pin => {
      if pin.net == "FP33" {
        { ..pin, net: "FP18", }
      } else {
        pin
      }
    }),
  }
  assert_eq(@compiler.assembly_review([bad]).missing, ["YF"])
  assert_eq(@compiler.assembly_review([p]).offers["YF"].action, "Clock")
}

///|
test "D antenna copper has a reversed duplicate, independent of RF assembly" {
  let g = i_baseline("public/t2-d/T2.")
  let all = @compiler.route_coverage(g.traces)
  let rf = @compiler.route_coverage(g.traces.filter(t => t.net == "RF_OUT"))
  assert_eq(rf.duplicate_records, 1)
  assert_eq(all.duplicate_records, 21)
  // Besides the reversed diagonal, the 102.6–102.8 mm branch is wholly
  // contained in the 102.6–103.8 mm horizontal segment at y=17.4 mm.
  let repeated = 0.4 * 2.0.sqrt() + 0.2
  assert_true((rf.overlap_mm - repeated).abs() < 0.000001)
  assert_true((rf.unique_mm - (4.0 + 1.6 * 2.0.sqrt())).abs() < 0.000001)
  assert_true((all.by_net["RF_OUT"] - rf.unique_mm).abs() < 0.000001)
  assert_true(
    (all.unique_mm + all.overlap_mm - k_sum(g.traces)).abs() < 0.000001,
  )
}
