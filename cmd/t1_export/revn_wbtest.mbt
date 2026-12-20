///|
fn n_file(suffix : String) -> String raise {
  @fs.read_file_to_string("public/t1-n/T1-N." + suffix)
}

///|
test "N adds one rear return branch with M feeds, signals, planes and drills intact" {
  let m = i_baseline("public/t1-m/T1-M.")
  let n = i_baseline("public/t1-n/T1-N.")
  let r = n_selected(m)
  assert_true(
    n.parts == r.parts && n.traces == r.traces && n.planes == m.planes,
  )
  assert_eq(
    (r.width, r.height, r.parts.length(), net_ids(r.parts).length()),
    (122000, 113000, 253, 123),
  )
  assert_true(l_feeds(k_router(m)) == l_feeds(r))
  assert_true(
    m.traces.filter(t => t.layer == "via") ==
    n.traces.filter(t => t.layer == "via"),
  )
  assert_true(
    m.traces.filter(t => t.net != "GND") ==
    n.traces.filter(t => t.net != "GND" && t.net != "DAMP0"),
  )
  assert_true(
    n.traces.filter(t => t.net == "DAMP0") is [t] &&
    t.layer == "B.Cu" &&
    @opt.length(t) == 0.3,
  )
  assert_true(j_valid(m, n.parts, n.traces, new_branch_mm=0.30))
  assert_eq(l_cap(r, "CFB0").pads.map(a => a.net), ["FP10", "DAMP0"])
  assert_eq(l_cap(r, "RDM0").pads.map(a => a.net), ["GND", "DAMP0"])
  assert_eq(l_cap(r, "CFF0").value, "100p")
  for i, p in m.parts {
    let q = n.parts[i]
    assert_true(q.id == p.id && q.footprint == p.footprint)
    if p.id != "CFB0" {
      assert_true(q.pads == p.pads)
    }
  }
}

///|
test "N review copper and KiCad replay agree on all three nets of the damped branch" {
  let r = n_selected(i_baseline("public/t1-m/T1-M."))
  let pcb = n_file("kicad_pcb")
  assert_true(
    pcb == board(r.parts, r.traces, rev="N", width=r.width, height=r.height) &&
    pcb.contains(k_stack()),
  )
  assert_true(n_file("kicad_sch") == schematic(r.parts, rev="N"))
  assert_true(
    n_file("bom.csv") == bom(r.parts, rev="N", width=r.width, height=r.height),
  )
  assert_true(n_file("pins.csv") == pinmap(r.parts))
  assert_true(n_file("placement.csv") == positions(r.parts))
  assert_true(n_file("kicad_pro") == dense_rules("N"))
  assert_true(n_file("contacts.csv") == m_file("contacts.csv"))
  guard @json.parse(n_file("compare.json"))
    is {
      "refilled_sha256": String(hash),
      "standard": {
        "after": {
          "bga": 0,
          "conflicts": [],
          "openings": { "hits": Array(hits), "exposed": 0, .. },
          ..
        },
        ..
      },
      ..
    } else {
    fail("Missing N review")
  }
  assert_eq(hits.length(), 9)
  guard @json.parse(n_file("copper.json"))
    is {
      "refilled_sha256": String(sha),
      "connections": 712,
      "nets": Object(nets),
      "contours": Array(fills),
      ..
    } else {
    fail("Missing copper")
  }
  assert_true(hash == sha && nets.length() == 123 && fills.length() == 11)
  for id in ["FP10", "GND", "DAMP0", "FB0"] {
    assert_true(nets[id] is { "status": "connected", "shorts": 0, .. })
  }
}

///|
test "N rebuilds the refilled network and holds M at 47 pF" {
  guard @json.parse(n_file("compare.json"))
    is {
      "pdn": {
        "mesh": mesh,
        "n": current,
        "m": prior,
        "before": a,
        "after": b,
        "low_n": raw,
        "drive": d,
        "reference_pf": 47,
        "cff_pf": 100,
        "rdm_mohm": 33,
        "measured": false,
        ..
      },
      ..
    } else {
    fail("No simulation")
  }
  assert_true(
    @json.parse(m_file("compare.json"))
    is { "pdn": { "m": old, "after": stats, .. }, .. } &&
    old == prior &&
    stats == a,
  )
  let n = n_model(
    k_router(i_baseline("public/t1-n/T1-N.")),
    @json.from_json(mesh),
  )
  assert_true(n == @json.from_json(current))
  let drive : @power.PdnDrive = @json.from_json(d)
  let (_, s) = n.simulate(drive, cff_pf=100)
  let stored : @power.PdnStats = @json.from_json(b)
  assert_true(
    (s.dip_mv - stored.dip_mv).abs() < 1.0e-6 &&
    s.dip_mv < 19 &&
    s.ripple_mv < 1.08 &&
    s.overshoot_mv < 1.73,
  )
  assert_true(s.minimum_v < 0.98 && (s.idle_v - s.minimum_v) * 1000 < 20)
  let low : @power.PdnLowBand = @json.from_json(raw)
  assert_true(
    (low.peak_mohm - n.low_band(drive, cff_pf=100).peak_mohm).abs() < 1.0e-6,
  )
  assert_true(
    low.at_270_mohm < 18.74 &&
    low.peak_hz == 282000 &&
    low.peak_mohm < 18.77 &&
    low.excess_mohm > 3,
  )
}

///|
test "N selection and 32 phase envelopes preserve the heavy-load limits" {
  guard @json.parse(n_file("search.json"))
    is { "runs": Array(rows), "selected": Number(index, ..), .. } else {
    fail("Missing population search")
  }
  assert_eq(rows.length(), 42)
  guard rows[index.to_int()]
    is {
      "rdm_mohm": 33,
      "cff_pf": 100,
      "eligible": true,
      "score_mohm": Number(best, ..),
      ..
    } else {
    fail("Unexpected population")
  }
  let eligible = rows.filter(row => row is { "eligible": true, .. })
  assert_eq(eligible.length(), 6)
  for row in eligible {
    assert_true(row is { "score_mohm": Number(z, ..), .. } && z >= best)
  }
  guard @json.parse(n_file("compare.json"))
    is {
      "pdn": {
        "phase_n": central,
        "phase_small_ac": small,
        "sensitivity": Array(trials),
        ..
      },
      ..
    } else {
    fail("No phase results")
  }
  for env in [central, small] {
    assert_true(
      env
      is {
        "samples": 32,
        "dip_mv": Number(dip, ..),
        "overshoot_mv": Number(rise, ..),
        "ripple_mv": Number(ripple, ..),
        ..
      } &&
      dip < 20 &&
      rise < 4.587 &&
      ripple < 1.333,
    )
  }
  assert_eq(trials.length(), 32)
  for row in trials {
    guard row is { "id": String(id), "after": stats, "low_n": z, .. } else {
      fail("Invalid trial")
    }
    let s : @power.PdnStats = @json.from_json(stats)
    let band : @power.PdnLowBand = @json.from_json(z)
    match id {
      "combined" => assert_true(s.dip_mv > 28 && s.overshoot_mv > 9)
      "low-c" => assert_true(s.dip_mv > 20)
      "legacy-caps" =>
        assert_true(s.ripple_mv > 1.333 && band.peak_mohm > 21 && s.dip_mv < 20)
      "small-ac" => assert_true(band.peak_mohm > 20 && s.dip_mv < 20)
      "bypass-r" => assert_true(band.peak_mohm > 19.4 && s.dip_mv > 19.3)
      "cff-only" => assert_true(band.peak_mohm > 22)
      "no-cff" => assert_true(s.dip_mv > 23)
      "half-step" | "quarter-step" =>
        assert_true((s.dip_mv - 18.825).abs() < 0.002)
      _ => ()
    }
  }
}
