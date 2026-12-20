///|
fn p_file(suffix : String) -> String raise {
  @fs.read_file_to_string("public/t1-p/T1-P." + suffix)
}

///|
test "P has the exact O drill, layer, pad, plane and trace inputs" {
  let o = i_baseline("public/t1-o/T1-O.")
  let g = i_baseline("public/t1-p/T1-P.")
  let p = k_router(g)
  assert_true(
    p.parts == p_selected(o).parts &&
    p.traces == o.traces &&
    g.planes == o.planes,
  )
  assert_eq(
    (p.width, p.height, p.traces.length(), p.parts.length()),
    (122000, 113000, 1786, 253),
  )
  assert_true(j_valid(o, p.parts, p.traces))
  assert_eq(p.traces.filter(t => t.layer == "via").length(), 497)
  let changed = []
  for i, q in p.parts {
    let a = o.parts[i]
    assert_true(q == { ..a, value: q.value, mpn: q.mpn, fit: q.fit, })
    if a != q {
      assert_eq(q.fit, "HOLD")
      changed.push(q.id)
    }
  }
  assert_eq(changed.length(), 11)
  assert_true(changed.contains("U22") && !changed.contains("U30"))
  let pcb = p_file("kicad_pcb")
  assert_true(
    pcb.contains(k_stack()) &&
    pcb == board(p.parts, p.traces, rev="P", width=p.width, height=p.height),
  )
  assert_true(p_file("kicad_sch") == schematic(p.parts, rev="P"))
  assert_true(p_file("kicad_pro") == dense_rules("P"))
  assert_true(
    p_file("pins.csv") == pinmap(p.parts) &&
    p_file("contacts.csv") == o_file("contacts.csv"),
  )
  assert_true(p_file("placement.csv") == positions(p.parts))
  let list = p_file("bom.csv")
  assert_true(list == bom(p.parts, rev="P", width=p.width, height=p.height))
  for
    part in [
      "XC7A35T-1FTG256I", "CL05A106MP5NUNC", "GRM1555C1H821FA01D", "WFCP0402R0330FE66",
      "TPS62A02APDDCR", "screen RP00/RP01",
    ] {
    assert_true(list.contains(part))
  }
}

///|
test "P refilled geometry and source sheet reproduce the selected physical bank" {
  guard @json.parse(p_file("compare.json"))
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
      "pdn": {
        "mesh": mesh,
        "o": prior,
        "p": model,
        "measured": false,
        "release": "HOLD",
        "nominal_uf": 114,
        "vendor_max_uf": 47,
        ..
      },
      ..
    } else {
    fail("Missing P study")
  }
  assert_eq(hits.length(), 9)
  guard @json.parse(p_file("copper.json"))
    is {
      "refilled_sha256": String(sha),
      "connections": 712,
      "nets": Object(nets),
      "contours": Array(fills),
      ..
    } else {
    fail("No reviewed copper")
  }
  assert_true(hash == sha && nets.length() == 123 && fills.length() == 11)
  for id in ["FP10", "FB0", "DAMP0", "GND", "PG0", "SW0"] {
    assert_true(nets[id] is { "status": "connected", "shorts": 0, .. })
  }
  let old : @power.Pdn = @json.from_json(prior)
  let p = p_model(
    k_router(i_baseline("public/t1-p/T1-P.")),
    @json.from_json(mesh),
  )
  assert_true(
    p == @json.from_json(model) && p == p_bank(old, 4).bulk_resistor(15, 33),
  )
  assert_eq(
    p.branches
    .filter(b => b.id.has_prefix("CF0") && b.uf == 6 && b.esl == 0.4)
    .length(),
    7,
  )
  assert_true(
    p.branches.any(b => {
      b.id == "CFB0" && b.uf == 16 && b.esl == 0.7 && b.mohm > 33
    }),
  )
  assert_true(p_partial(p, true).branches.filter(b => b.uf == 3).length() == 7)
  assert_true(p_partial(p, false).branches.filter(b => b.uf == 8).length() == 2)
}

///|
test "P search keeps low capacity failures and ranks the eligible choices by cold headroom" {
  guard @json.parse(p_file("search.json"))
    is { "selected": Number(index, ..), "runs": Array(rows), .. } else {
    fail("P trials")
  }
  assert_eq(rows.length(), 75)
  guard rows[index.to_int()]
    is {
      "bank": 4,
      "eligible": true,
      "over_47uf": true,
      "rdm_mohm": 33,
      "cff_pf": 820,
      "margin_mv": Number(best, ..),
      ..
    } else {
    fail("P winner")
  }
  for row in rows {
    if row is { "eligible": true, "margin_mv": Number(m, ..), .. } {
      assert_true(m > 0 && m <= best)
    }
    if row is { "over_47uf": false, .. } {
      assert_true(row is { "eligible": false, .. })
    }
  }
  assert_true(best > 1 && rows.any(r => r is { "over_47uf": false, .. }))
}

///|
test "P stress and response grid includes unscreened cold corners and real failures" {
  guard @json.parse(p_file("compare.json"))
    is {
      "pdn": {
        "o": prior,
        "p": model,
        "envelopes": Array(rows),
        "delay_scan": Array(scan),
        "corners": Array(corners),
        "checks": Array(checks),
        ..
      },
      ..
    } else {
    fail("Missing P report")
  }
  let o : @power.Pdn = @json.from_json(prior)
  let p : @power.Pdn = @json.from_json(model)
  assert_eq(scan.length(), 21)
  assert_eq(corners.length(), 12)
  for i, r in scan {
    guard r
      is {
        "ns": Number(delay, ..),
        "percent": Number(c, ..),
        "low": lo,
        "high": hi,
        "margin_mv": Number(m, ..),
        ..
      } else {
      fail("Missing grid value")
    }
    guard lo is { "samples": 32, "minimum_v": Number(a, ..), .. } else {
      fail("low")
    }
    guard hi is { "samples": 32, "maximum_v": Number(b, ..), .. } else {
      fail("high")
    }
    assert_eq(
      (delay.to_int(), c.to_int()),
      ([500, 800, 1000, 1200, 1400, 1600, 2000][i / 3], [50, 75, 100][i % 3]),
    )
    assert_true((m - (a - 0.98).min(1.05 - b) * 1000).abs() < 1.0e-8)
    if delay <= 1600 {
      assert_true(m > 0)
    }
  }
  assert_true(checks.any(c => c is { "margin_mv": Number(m, ..), .. } && m < 0))
  for row in rows {
    guard row
      is {
        "id": String(id),
        "in_window": flag,
        "stats": {
          "samples": 32,
          "minimum_v": Number(lo, ..),
          "maximum_v": Number(hi, ..),
          ..
        },
        ..
      } else {
      fail("P phase bounds")
    }
    assert_true((lo >= 0.98 && hi <= 1.05) == @json.from_json(flag))
    if id.has_prefix("P") {
      assert_true(lo >= 0.98 && hi <= 1.05)
    }
    if id == "O-paired−" {
      assert_true(lo < 0.98)
    }
    if id == "O-paired+" {
      assert_true(hi > 1.05)
    }
  }
  for sign in [-1.0, 1] {
    let regulator = Some(o_limit(sign, cold=true))
    let (_, a) = o.simulate(p_stress(), cff_pf=330, regulator~, rate=1200)
    let (capture, b) = p.simulate(p_stress(), cff_pf=820, regulator~, rate=1200)
    assert_true(capture.signals["U22 FP10"].all(v => v >= 0.98 && v <= 1.05))
    assert_true(a.minimum_v < 0.98 || a.maximum_v > 1.05)
    assert_true(
      b.overshoot_mv < a.overshoot_mv &&
      b.ripple_mv < a.ripple_mv &&
      b.effective_uf == 37,
    )
  }
}

///|
test "P mixed parasitics require the BOM ratio screen and tolerance corners stay in limits" {
  guard @json.parse(p_file("compare.json"))
    is {
      "pdn": { "mixed": Array(rows), "corners": Array(corners), "p": data, .. },
      ..
    } else {
    fail("Missing mixed study")
  }
  let p : @power.Pdn = @json.from_json(data)
  assert_eq(rows.length(), 32)
  let failed = []
  for i, r in rows {
    guard r
      is {
        "mask": Number(m, ..),
        "paired": pair,
        "margin_mv": Number(mv, ..),
        "low": { "samples": 32, "minimum_v": Number(lo, ..), .. },
        "high": { "samples": 32, "maximum_v": Number(hi, ..), .. },
        ..
      } else {
      fail("Missing phases")
    }
    let screened : Bool = @json.from_json(pair)
    assert_eq((m.to_int(), screened), (i / 2, i % 2 == 1))
    assert_true((mv - (lo - 0.98).min(1.05 - hi) * 1000).abs() < 1.0e-8)
    if screened {
      assert_true(mv > 0.4)
    } else if mv < 0 {
      failed.push(m.to_int())
    }
  }
  assert_eq(failed, [6, 14])
  assert_true(
    corners.all(c => c is { "margin_mv": Number(mv, ..), .. } && mv > 1),
  )
  let d = { ..p_stress(), plane: 1, esr: 1, }
  for paired in [false, true] {
    for rate in [600, 1200, 2400] {
      let (_, s) = p.simulate(
        d,
        rate~,
        cff_pf=820,
        regulator=Some(o_limit(1, cold=true, paired~)),
      )
      assert_eq(s.maximum_v < 1.05, paired)
    }
  }
}

///|
test "P 20 MHz harmonic comparison reproduces the band-limited scope" {
  guard @json.parse(p_file("compare.json"))
    is { "pdn": { "o": od, "p": pd, .. }, .. } else {
    fail("P")
  }
  let o : @power.Pdn = @json.from_json(od)
  let p : @power.Pdn = @json.from_json(pd)
  let r = o_regulator()
  for
    (d, expected) in [
      (p_drive(), 0.561080),
      ({ ..p_drive(), retain: 0.5, }, 0.497233),
      (p_stress(), 0.630590),
      ({ ..p_stress(), esr: 1, plane: 1, }, 0.799902),
    ] {
    let value = p.pwm_ripple_mv(d, r, 820)
    assert_true(
      value < o.pwm_ripple_mv(d, r, 330) && (value - expected).abs() < 0.00001,
    )
  }
}
