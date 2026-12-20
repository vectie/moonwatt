///|
fn o_file(suffix : String) -> String raise {
  @fs.read_file_to_string("public/t1-o/T1-O." + suffix)
}

///|
test "O preserves every pad, plane, drill and trace of N including the RDM0 return" {
  let n = i_baseline("public/t1-n/T1-N.")
  let o = i_baseline("public/t1-o/T1-O.")
  let r = o_selected(n)
  assert_true(
    o.parts == r.parts && o.traces == n.traces && o.planes == n.planes,
  )
  assert_eq(
    (r.width, r.height, r.parts.length(), net_ids(r.parts).length()),
    (122000, 113000, 253, 123),
  )
  assert_eq(o.traces.filter(t => t.layer == "via").length(), 497)
  assert_true(j_valid(n, r.parts, r.traces))
  let mut changes = 0
  for i, p in n.parts {
    let q = o.parts[i]
    assert_true(p == { ..q, value: p.value, mpn: p.mpn, fit: p.fit, })
    if p != q {
      changes += 1
      assert_eq(q.fit, "HOLD")
    }
  }
  assert_eq(changes, 11)
  assert_eq(l_cap(r, "U30").pads.map(a => a.net), [
    "AUX5", "GND", "SW0", "AUX5", "PG0", "FB0",
  ])
  assert_eq(l_cap(r, "RP00").pads.map(a => a.net), ["FP10", "FB0"])
  assert_eq(l_cap(r, "RP01").pads.map(a => a.net), ["GND", "FB0"])
  assert_eq(l_cap(r, "RDM0").pads.map(a => a.net), ["GND", "DAMP0"])
  assert_true(l_cap(r, "U31").pads.any(a => a.net == "PG0"))
}

///|
test "O board, schematic and reviewed copper reproduce the BOM and 6-layer geometry" {
  let r = o_selected(i_baseline("public/t1-n/T1-N."))
  let pcb = o_file("kicad_pcb")
  assert_true(
    pcb == board(r.parts, r.traces, rev="O", width=r.width, height=r.height) &&
    pcb.contains(k_stack()),
  )
  assert_true(o_file("kicad_sch") == schematic(r.parts, rev="O"))
  let list = o_file("bom.csv")
  assert_true(list == bom(r.parts, rev="O", width=r.width, height=r.height))
  assert_true(
    list.contains("screen RP00/RP01") && list.contains("TPS62A02APDDCR"),
  )
  assert_true(o_file("pins.csv") == pinmap(r.parts))
  assert_true(o_file("placement.csv") == positions(r.parts))
  assert_true(o_file("kicad_pro") == dense_rules("O"))
  assert_true(o_file("contacts.csv") == n_file("contacts.csv"))
  guard @json.parse(o_file("compare.json"))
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
    fail("Missing O review")
  }
  assert_eq(hits.length(), 9)
  guard @json.parse(o_file("copper.json"))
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
  for id in ["FP10", "GND", "DAMP0", "FB0", "PG0", "SW0"] {
    assert_true(nets[id] is { "status": "connected", "shorts": 0, .. })
  }
}

///|
test "O search winner is a reproducible population including package ESL and low-band extrema" {
  guard @json.parse(o_file("search.json"))
    is { "selected": Number(index, ..), "runs": Array(rows), .. } else {
    fail("No O search")
  }
  assert_eq(rows.length(), 84)
  guard rows[index.to_int()]
    is {
      "bank": 2,
      "eligible": true,
      "rdm_mohm": 15,
      "cff_pf": 330,
      "interior_peaks": 0,
      "score_mv": Number(best, ..),
      "at_282": Number(at, ..),
      ..
    } else {
    fail("Wrong population")
  }
  assert_eq(rows.filter(x => x is { "eligible": true, .. }).length(), 7)
  for row in rows {
    if row is { "eligible": true, "score_mv": Number(score, ..), .. } {
      assert_true(score >= best)
    }
  }
  guard @json.parse(o_file("compare.json"))
    is {
      "pdn": {
        "mesh": raw,
        "o": model,
        "n": archived,
        "reference_pf": 100,
        "before": a,
        "after": b,
        "measured": false,
        ..
      },
      ..
    } else {
    fail("Missing O model")
  }
  assert_true(
    @json.parse(n_file("compare.json"))
    is { "pdn": { "n": old, "after": prior, .. }, .. } &&
    old == archived &&
    prior == a,
  )
  let r = o_selected(i_baseline("public/t1-n/T1-N."))
  let p = o_model(r, @json.from_json(raw))
  assert_true(p == @json.from_json(model))
  assert_true(p.branches.any(b => b.id == "CP01" && b.esl == 0.7 && b.uf == 4))
  let d = o_drive()
  let (low, z) = p.low_sweep(d, 20, cff_pf=330, regulator=Some(o_regulator()))
  assert_true(
    z.peaks.is_empty() &&
    low.peak_hz == 100000 &&
    (z.milliohms[182] - at).abs() < 0.001,
  )
  let (_, s) = p.simulate(d, cff_pf=330, regulator=Some(o_regulator()))
  let stats : @power.PdnStats = @json.from_json(b)
  assert_true(
    (s.minimum_v - stats.minimum_v).abs() < 1.0e-8 &&
    s.minimum_v > 1 &&
    s.overshoot_mv < 1 &&
    s.ripple_mv < 1,
  )
}

///|
test "O stress extrema include unfavorable cases without treating the assumed delay as measured" {
  guard @json.parse(o_file("compare.json"))
    is {
      "pdn": {
        "paired_corners": Array(corners),
        "envelopes": Array(rows),
        "sensitivity": Array(trials),
        ..
      },
      ..
    } else {
    fail("Missing O stress report")
  }
  assert_eq(rows.length(), 12)
  assert_eq(corners.length(), 8)
  for c in corners {
    assert_true(c is { "in_window": true, "stats": { "samples": 32, .. }, .. })
  }
  for row in rows {
    guard row
      is {
        "id": String(id),
        "stats": {
          "samples": 32,
          "minimum_v": Number(v, ..),
          "maximum_v": Number(hi, ..),
          ..
        },
        "in_window": flag,
        "interior_peaks": Number(peaks, ..),
        ..
      } else {
      fail("Missing phase stats")
    }
    let ok : Bool = @json.from_json(flag)
    assert_eq(ok, v >= 0.98 && hi <= 1.05)
    match id {
      "N" | "N-stress" => assert_true(!ok && v < 0.98)
      "cold-high" => assert_true(!ok && hi > 1.05)
      "O" => assert_true(ok && peaks == 0)
      "equal-delay" => assert_true(ok && peaks > 0)
      "cold-low" => ()
      _ => assert_true(ok)
    }
  }
  assert_true(
    trials.any(row => {
      row
      is { "id": "no-bias", "after": { "minimum_v": Number(v, ..), .. }, .. } &&
      v < 0.98
    }),
  )
  assert_true(
    trials.any(row => {
      row
      is {
        "id": "stress-fine",
        "after": { "minimum_v": Number(v, ..), .. },
        ..
      } &&
      v > 0.995
    }),
  )
}

///|
test "O paired cold and warm retention limits include both sides of the voltage window" {
  guard @json.parse(o_file("compare.json"))
    is { "pdn": { "retention": Array(scan), "envelopes": Array(rows), .. }, .. } else {
    fail("Missing retention scan")
  }
  assert_eq(scan.length(), 9)
  for i, c in [50, 55, 60, 65, 70, 75, 80, 90, 100] {
    guard scan[i] is Object(p) else { fail("Missing row") }
    let percent : Int32 = @json.from_json(p["percent"])
    assert_eq(percent, c)
    let uf : Double = @json.from_json(p["effective_uf"])
    assert_true((uf - 35.42 * c.to_double() / 100).abs() < 1.0e-6)
    for
      (key, id) in [
        ("low", "lower"),
        ("high", "upper"),
        ("cold_low", "paired-low"),
        ("cold_high", "paired-high"),
      ] {
      let result = p[key]
      guard result
        is {
          "samples": 32,
          "minimum_v": Number(v, ..),
          "maximum_v": Number(hi, ..),
          ..
        } else {
        fail("Missing phase sample")
      }
      if c == 75 {
        assert_true(
          rows.any(r => {
            r is { "id": String(label), "stats": data, .. } &&
            label == id &&
            data == result
          }),
        )
      }
      if c >= 75 {
        assert_true(v >= 0.98 && hi <= 1.05)
      }
      if c == 50 && key == "cold_low" {
        assert_true(v < 0.98)
      }
      if c == 50 && key == "high" {
        assert_true(hi > 1.05)
      }
    }
  }
}
