///|
test "Q local escapes preserve all other traces, pours and U22 returns" {
  let p = i_baseline("public/t1-p/T1-P.")
  let g = i_baseline("public/t1-q/T1-Q.")
  let r = q_selected(p)
  assert_true(
    g.planes == p.planes && r.parts == g.parts && r.traces == g.traces,
  )
  assert_eq((r.width, r.height, r.parts.length()), (122000, 113000, 253))
  assert_eq(r.traces.filter(t => t.layer == "via").length(), 495)
  for i, a in p.parts {
    let b = g.parts[i]
    if a.id != "U30" && a.id != "CP00" {
      assert_true(a == { ..b, mpn: a.mpn, value: a.value, fit: a.fit, })
    }
  }
  let outside = fn(t : @t1.Track) {
    !["AUX5", "GND", "PG0", "SW0", "FB0"].contains(t.net) ||
    t.x < 63000 ||
    t.x > 69000 ||
    t.y < 31000 ||
    t.y > 37000
  }
  assert_true(p.traces.filter(outside) == g.traces.filter(outside))
  assert_true(@opt.link_lengths(g.traces) == @opt.link_lengths(p.traces))
  assert_true(j_valid(p, r.parts, r.traces, new_branch_mm=12))
}

///|
test "Q pin numbers follow DRL0008A and keep the PG sequencer" {
  let r = k_router(i_baseline("public/t1-q/T1-Q."))
  let u = l_cap(r, "U30")
  assert_eq(u.footprint, "DRL8")
  assert_true(
    u.pads.map(a => a.name) ==
    ["VIN", "EN", "MODE/SYNC", "COMP/FSET", "FB", "PG", "SW", "GND"],
  )
  assert_true(
    u.pads.map(a => a.net) ==
    ["AUX5", "AUX5", "AUX5", "GND", "FB0", "PG0", "SW0", "GND"],
  )
  for i, a in u.pads {
    assert_eq((a.id, a.w, a.h), ((i + 1).to_string(), 670, 300))
    assert_eq(a.x, if i < 4 { 65160 } else { 66640 })
    assert_eq(a.y, 34350 + 500 * i.min(7 - i))
  }
  assert_eq(l_cap(r, "U31").pads[0].net, "PG0")
  assert_eq(l_cap(r, "TP_PG0").pads[0].net, "PG0")
  assert_eq(l_cap(r, "CP00").pads[0].net, "AUX5")
  assert_true(
    !@fs.read_file_to_string("public/t1-q/T1-Q.bom.csv").contains("screen RP00"),
  )
}

///|
test "Q extracted copper, startup extremes and independent clock sweeps agree" {
  let path = "public/t1-q/T1-Q."
  let _ = i_review("public/t1-p/T1-P.", path, j=true, k=true, q=true)
  let r = k_router(i_baseline(path))
  let q = q_model(r, l_sheet(r, path, 100))
  guard @json.parse(@fs.read_file_to_string(path + "compare.json"))
    is {
      "pdn": {
        "q": model,
        "measured": false,
        "release": "HOLD",
        "startup": starts,
        "cold": Array(rows),
        "checks": Array(checks),
        "corners": Array(corners),
        ..
      },
      ..
    } else {
    fail("Q data")
  }
  assert_true(q == @json.from_json(model))
  assert_eq(rows.length(), 48)
  let seen : Set[(Int32, Double)] = Set([])
  for x in rows {
    guard x
      is {
        "mask": Number(m, ..),
        "clock": Number(f, ..),
        "low": { "samples": 32, "minimum_v": Number(lo, ..), .. },
        "high": { "samples": 32, "maximum_v": Number(hi, ..), .. },
        "band": { "crossings": 1, "margin_deg": Number(pm, ..), .. },
        "margin_mv": Number(mv, ..),
        ..
      } else {
      fail("Q row")
    }
    assert_true(lo >= 0.98 && hi <= 1.05 && mv > 0 && pm > 45)
    assert_true((mv - 1000.0 * (lo - 0.98).min(1.05 - hi)).abs() < 1.0e-6)
    seen.insert((m.to_int(), f))
  }
  for mask in 0..<16 {
    for f in [2.025, 2.25, 2.475] {
      assert_true(seen.contains((mask, f)))
    }
  }
  let ramps : Array[@power.BuckStart] = @json.from_json(starts)
  assert_eq(ramps.length(), 30)
  assert_eq(ramps.filter(x => x.total_uf == 114).length(), 6)
  assert_true(
    ramps.all(x => {
      x.cap_ok &&
      !x.limited &&
      x.peak_a < 1.84 &&
      x.pg_us >= 935 &&
      x.pg_us <= 2320
    }),
  )
  assert_true(
    checks.any(x => {
      x is { "id": "delay-2000", "margin_mv": Number(v, ..), .. } && v < 0
    }),
  )
  assert_eq(corners.length(), 16)
  assert_true(
    corners.all(x => x is { "margin_mv": Number(v, ..), .. } && v > 0),
  )
  guard @json.parse(@fs.read_file_to_string(path + "search.json"))
    is { "selected": Number(index, ..), "runs": Array(options), .. } else {
    fail("No sweep")
  }
  assert_eq(options.length(), 9)
  assert_true(options[index.to_int()] is { "pf": 680, "eligible": true, .. })
  assert_true(options.any(o => o is { "pf": 820, "eligible": false, .. }))
}

///|
test "Q stays regulated at sustained 1.4 A and under both clock extremes" {
  let path = "public/t1-q/T1-Q."
  let r = k_router(i_baseline(path))
  let q = q_model(r, l_sheet(r, path, 100))
  for sign in [-1.0, 1.0] {
    for clock in [2.025, 2.475] {
      let regulator = Some(q_limit(sign, clock~))
      let d = { ..p_stress(), idle: 1.4, }
      let (_, a) = q.simulate(d, cff_pf=680, regulator~, rate=1200)
      assert_true(a.minimum_v >= 0.98 && a.maximum_v <= 1.05 && a.peak_a < 2.0)
      assert_true((a.effective_uf - 37.9).abs() < 1.0e-8)
      for mask in [6, 11] {
        for samples in [1200, 2400] {
          let (_, b) = q.simulate(
            { ..q_mixed(mask), phase: 0.78125, },
            cff_pf=680,
            regulator~,
            rate=samples,
          )
          assert_true(b.minimum_v >= 0.98 && b.maximum_v <= 1.05)
        }
      }
    }
  }
}

///|
test "Q clock extremes can be replayed at one exact trigger phase" {
  guard @json.parse(@fs.read_file_to_string("public/t1-q/T1-Q.compare.json"))
    is { "pdn": { "q": data, .. }, .. } else {
    fail("Q report")
  }
  let q : @power.Pdn = @json.from_json(data)
  let mut high = 0.0
  let mut worst = 0
  for i in 0..<32 {
    let (_, s) = q.simulate(
      { ..q_mixed(6), phase: i.to_double() / 32, },
      regulator=Some(q_limit(1, clock=2.475)),
      cff_pf=680,
      rate=1200,
    )
    if s.maximum_v > high {
      high = s.maximum_v
      worst = i
    }
  }
  assert_eq(worst, 20)
  assert_true(high > 1.0494 && high < 1.0495)
}
