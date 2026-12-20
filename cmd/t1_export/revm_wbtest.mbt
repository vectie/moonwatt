///|
fn m_file(suffix : String) -> String raise {
  @fs.read_file_to_string("public/t1-m/T1-M." + suffix)
}

///|
test "M limits copper edits to the converter and retains the six layer contract" {
  let l = i_baseline("public/t1-l/T1-L.")
  let g = i_baseline("public/t1-m/T1-M.")
  let r = m_selected(l)
  assert_true(
    g.parts == r.parts && g.traces == r.traces && g.planes == l.planes,
  )
  assert_eq(
    (r.width, r.height, r.parts.length(), net_ids(r.parts).length()),
    (122000, 113000, 252, 122),
  )
  for i, p in l.parts {
    let q = r.parts[i]
    assert_true(q.id == p.id && q.footprint == p.footprint)
    if q.id != "RP01" {
      assert_true(q.pads == p.pads)
    }
    if q != p && q.id != "RP01" {
      assert_eq(q.fit, "HOLD")
    }
  }
  assert_true(
    l.traces.filter(t => t.layer == "via") ==
    r.traces.filter(t => t.layer == "via"),
  )
  for t in l.traces {
    if !r.traces.contains(t) {
      assert_true(
        t.net == "FB0" || t.net == "SW0" || (t.net == "GND" && t.x == 62310),
      )
    }
  }
  assert_true(j_valid(l, r.parts, r.traces))
  assert_true(l_feeds(k_router(l)) == l_feeds(r))
  assert_eq(l_cap(r, "CFF0").pads.map(a => a.net), ["FP10", "FB0"])
  assert_eq(l_cap(r, "RP00").pads.map(a => a.net), ["FP10", "FB0"])
  assert_eq(l_cap(r, "RP01").pads.map(a => a.net), ["GND", "FB0"])
  assert_eq(l_cap(r, "U30").pads[5].net, "FB0")
  assert_eq(l_cap(r, "LP0").pads.map(a => a.net), ["SW0", "FP10"])
  assert_eq(l_cap(r, "CFF0").value, "47p")
  assert_eq(l_cap(r, "CFF0").fit, "HOLD")
}

///|
test "M engineer files replay the exported feedback and bypass population" {
  let r = m_selected(i_baseline("public/t1-l/T1-L."))
  let pcb = m_file("kicad_pcb")
  assert_true(
    pcb == board(r.parts, r.traces, rev="M", width=r.width, height=r.height),
  )
  assert_true(pcb.contains(k_stack()))
  assert_true(m_file("kicad_sch") == schematic(r.parts, rev="M"))
  assert_true(
    m_file("bom.csv") == bom(r.parts, rev="M", width=r.width, height=r.height),
  )
  assert_true(m_file("pins.csv") == pinmap(r.parts))
  assert_true(m_file("placement.csv") == positions(r.parts))
  assert_true(m_file("kicad_pro") == dense_rules("M"))
  assert_true(m_file("contacts.csv") == l_file("contacts.csv"))
  guard @json.parse(m_file("compare.json"))
    is {
      "refilled_sha256": String(sha),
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
    fail("Missing M standard review")
  }
  assert_eq(hits.length(), 9)
  assert_true(
    @json.parse(m_file("copper.json"))
    is {
      "refilled_sha256": String(hash),
      "connections": 711,
      "nets": Object(nets),
      "contours": Array(fills),
      ..
    } &&
    hash == sha &&
    nets.length() == 122 &&
    nets["FB0"] is { "status": "connected", "shorts": 0, .. } &&
    fills.length() == 11,
  )
}

///|
test "M replays archived L physics and wins the heavy load search without shifting a tall peak" {
  guard @json.parse(m_file("compare.json"))
    is {
      "pdn": {
        "mesh": mesh,
        "mesh_l": prior,
        "m": current,
        "l": archived,
        "drive": d,
        "before": a,
        "after": b,
        "band_l": x,
        "band_m": y,
        "measured": false,
        ..
      },
      ..
    } else {
    fail("Missing M physics")
  }
  let g = i_baseline("public/t1-m/T1-M.")
  let p = l_model(k_router(g), @json.from_json(mesh))
  assert_true(p == @json.from_json(current))
  assert_true(mesh == prior)
  assert_true(
    @json.parse(l_file("compare.json")) is { "pdn": { "l": old, .. }, .. } &&
    old == archived,
  )
  let drive : @power.PdnDrive = @json.from_json(d)
  let old : @power.PdnStats = @json.from_json(a)
  let chosen : @power.PdnStats = @json.from_json(b)
  let (_, new) = p.simulate(drive, cff_pf=47)
  assert_true((chosen.overshoot_mv - new.overshoot_mv).abs() < 1.0e-6)
  assert_true(
    old.overshoot_mv > 20 &&
    new.overshoot_mv < 5 &&
    new.dip_mv < old.dip_mv &&
    new.dip_mv > 20 &&
    new.peak_a > old.peak_a,
  )
  let band : @power.PdnBand = @json.from_json(y)
  let baseline : @power.PdnBand = @json.from_json(x)
  assert_true(
    (p.band(drive, cff_pf=47).peak_mohm - band.peak_mohm).abs() < 1.0e-6,
  )
  assert_true(
    baseline.at_237_mohm > 66 &&
    band.at_237_mohm < 2.4 &&
    band.peak_mohm < 8 &&
    band.worst_10m > 20,
  )
  assert_true(
    band.crossings == 1 &&
    band.margin_deg > 60 &&
    band.margin_deg > baseline.margin_deg,
  )
  guard @json.parse(m_file("search.json"))
    is { "runs": Array(rows), "selected": Number(index, ..), .. } else {
    fail("Missing search")
  }
  assert_eq(rows.length(), 70)
  guard rows[index.to_int()]
    is {
      "bank": 3,
      "cff_pf": 47,
      "lp_uh": 1,
      "eligible": true,
      "score": Number(best, ..),
      "stats": stats,
      ..
    } else {
    fail("Wrong population")
  }
  assert_true(stats == b)
  for row in rows {
    if row is { "eligible": true, "score": Number(score, ..), .. } {
      assert_true(score >= best)
    }
  }
}

///|
test "M separates slew, feedback and local storage and preserves the adverse corner" {
  guard @json.parse(m_file("compare.json"))
    is { "pdn": { "sensitivity": Array(trials), .. }, .. } else {
    fail("No sensitivity data")
  }
  assert_eq(trials.length(), 26)
  let mut phases = 0
  for v in trials {
    guard v is { "id": String(id), "after": stats, "band_m": raw, .. } else {
      fail("Invalid trial")
    }
    let s : @power.PdnStats = @json.from_json(stats)
    let z : @power.PdnBand = @json.from_json(raw)
    match id {
      "old-lp" => assert_true(s.overshoot_mv > 20)
      "old-bank" => assert_true(z.at_237_mohm > 60 && s.ripple_mv > 4)
      "no-cff" => assert_true(s.overshoot_mv > 7 && z.margin_deg < 55)
      "combined" =>
        assert_true(s.dip_mv > 30 && s.overshoot_mv > 10 && z.margin_deg < 50)
      "quarter-step" | "half-step" =>
        assert_true((s.overshoot_mv - 4.587).abs() < 0.02)
      "nominal" => assert_true(s.dip_mv < 14 && s.overshoot_mv < 3)
      _ if id.has_prefix("phase-") => {
        phases += 1
        assert_true(s.overshoot_mv < 5.4 && s.peak_a < 1.8)
      }
      _ => ()
    }
  }
  assert_eq(phases, 7)
}
