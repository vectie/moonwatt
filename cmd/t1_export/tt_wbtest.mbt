///|
test "T replays S with one EN terminal change and keeps through drills and signals" {
  let s = i_baseline("public/t2-s/T2.")
  let stem = "public/t2-t/T2."
  let t = i_baseline(stem)
  let profile = @json.parse(@fs.read_file_to_string("designs/t2-t.json"))
  let (g, build, bores) = h_compile(
    profile,
    fan=true,
    layout=true,
    respace=true,
  )
  assert_true(
    build == @json.parse(@fs.read_file_to_string(stem + "compile.json")),
  )
  guard build
    is {
      "board": "T2-T",
      "joint": {
        "rules": Array(rules),
        "moves": [{ "id": "R301", "x": 15328, "y": 63520, .. }],
        "before": x,
        "after": y,
        "socket": socket,
        "corridor": corridor,
        ..
      },
      ..
    } else {
    fail("Unexpected T build")
  }
  assert_eq(rules.length(), 53)
  p_sections(x, y)
  n_gate(corridor, retain=true)
  assert_true(socket == p_report(s, t))
  assert_true(
    g.parts == t.parts &&
    g.traces == t.traces &&
    g.planes == s.planes &&
    g.planes == t.planes,
  )
  assert_true(bores.is_empty() && g_verified_bores(stem, g).is_empty())
  assert_eq(t.traces.filter(v => v.layer == "via").length(), 1761)
  assert_eq(t.parts.length(), 607)
  assert_true(t.parts == tt_parts(s.parts))
  let changes = []
  for i, p in s.parts {
    let next = t.parts[i]
    assert_true(
      p.id == next.id &&
      p.fit == next.fit &&
      p.pads.length() == next.pads.length(),
    )
    for k, pad in p.pads {
      let n = next.pads[k]
      assert_true(pad.id == n.id && pad.drill == n.drill)
      if pad.net != n.net {
        changes.push((p.id, n.id, pad.net, n.net))
      }
    }
  }
  assert_true(changes == [("R301", "1", "IO33", "GND")])
  fn fixed(t : @t1.Track) {
    t.layer == "via" || !["GND", "VBUS_TYPEC0", "IO33"].contains(t.net)
  }
  assert_true(s.traces.filter(fixed) == t.traces.filter(fixed))
  assert_true(
    k_sum(t.traces) < k_sum(s.traces) && t.traces.length() <= s.traces.length(),
  )
  assert_eq(e_part(t, "U215").height, 1450)
  assert_true(
    @json.parse(@fs.read_file_to_string(stem + "compare.json"))
    is {
      "attempted": 1678,
      "connected": 1678,
      "faults": 0,
      "review": {
        "stubs": 0,
        "impedance": 0,
        "fanout": { "local_growth": [], "polygon_growth": [], .. },
        ..
      },
      ..
    },
  )
}

///|
test "T rejects substituted discharge variants, a floating EN, inherited bulk and swapped pins" {
  let s = i_baseline("public/t2-s/T2.")
  let t = i_baseline("public/t2-t/T2.")
  assert_true((Some(tt_port(s.parts)) catch { _ => None }) is None)
  for
    id in [
      "C279", "C280", "C281", "R301", "R303", "R315", "R601", "C601", "U215", "U216",
      "J33", "P4",
    ] {
    assert_true(
      (Some(tt_port(t.parts.filter(p => p.id != id))) catch { _ => None })
      is None,
      msg=id,
    )
  }
  for id in ["J33", "U215", "R301", "C280", "C601"] {
    let bad = t.parts.map(p => {
      if p.id != id {
        p
      } else {
        match id {
          "J33" =>
            {
              ..p,
              pads: p.pads.map(v => {
                if v.id == "A5" {
                  { ..v, net: "TYPEC0_CC2", }
                } else {
                  v
                }
              }),
            }
          "U215" => { ..p, mpn: "SGM2594BDXN5G/TR", }
          _ => e_part(s, id)
        }
      }
    })
    assert_true((Some(tt_port(bad)) catch { _ => None }) is None, msg=id)
  }
  let extra = { ..e_part(t, "C279"), id: "C900", }
  assert_true((Some(tt_port(t.parts + [extra])) catch { _ => None }) is None)
  assert_true((Some(tt_parts(t.parts)) catch { _ => None }) is None)
}

///|
test "T requires stable Rd and a safe bus, isolates a powered peer, and latches faults" {
  let mut state = Reset
  for _ in 0..<200 {
    state = tt_tick(state, false, true, false, 0, false)
  }
  assert_true(state == Reset)
  for _ in 0..<119 {
    state = tt_tick(state, true, true, false, 0, false)
  }
  assert_true(state == Debounce(119))
  assert_true(tt_tick(state, true, true, false, 0.81, false) == Search)
  assert_true(tt_tick(state, true, false, true, 5, false) == Sink)
  assert_true(tt_tick(Sink, true, true, false, 5, false) == Search)
  state = tt_tick(state, true, true, false, 0.8, false)
  assert_true(state == Source)
  assert_true(tt_tick(state, true, true, false, 5, false) == Source)
  assert_true(tt_tick(state, true, true, true, 5, false) == Fault)
  assert_true(tt_tick(state, true, true, false, 5, true) == Fault)
  assert_true(tt_tick(state, true, true, false, 5.6, false) == Fault)
  assert_true(tt_tick(state, false, true, false, 5, false) == Reset)
  state = tt_tick(state, true, false, false, 5, false)
  assert_true(state == Drain(0))
  for _ in 0..<649 {
    state = tt_tick(state, true, true, false, 1, false)
  }
  assert_true(state == Drain(649))
  assert_true(tt_tick(state, true, false, false, 0.8, false) == Search)
  assert_true(tt_tick(state, true, false, false, 0.81, false) == Fault)
  assert_true(tt_tick(Fault, true, true, false, 0, false) == Fault)
}

///|
test "T decay includes the detector, tolerance, leakage and a partner capacitor sensitivity" {
  let c = tt_port(i_baseline("public/t2-t/T2.").parts)
  assert_true(c.cap_uf == 2.1 && c.upper_uf < 2.411 && !c.measured)
  assert_true(c.passive_k > 72.4 && c.leakage_budget_ua > 13)
  assert_true(
    c.low_v < 0.3 &&
    c.high_v > 1.2 &&
    c.decay_ms + 30 < 650 &&
    c.residual_v < 0.8,
  )
  let (fine, v) = tt_decay(c.upper_uf, 3, dt=0.01)
  assert_true(
    (c.decay_ms - fine).abs() < 0.15 && (c.residual_v - v).abs() < 0.001,
  )
  let (clean, _) = tt_decay(c.upper_uf, 0)
  assert_true(clean < fine)
  for (cap, ua) in [(44.1, 0.0), (c.upper_uf, 8.0), (c.upper_uf + 10, 3.0)] {
    let (cross, last) = tt_decay(cap, ua)
    assert_true(cross == 0 && last > 0.8)
  }
  assert_true((Some(tt_decay(0, 0)) catch { _ => None }) is None)
}

///|
test "T thermal link is additional and is not credited to the unassisted port" {
  let z = Array::makei(4, i => {
    Array::makei(4, j => if i == j { 3.0 } else { 1.0 })
  })
  let m = RModel::{ vbus: z, gnd: z, io5: 4, }
  let pins = Array::make(8, 20.0)
  let hot = tt_heat(m, 1.5, 50, pins, hot=true, cooling=1.2)
  let assisted = tt_heat(
    m,
    1.5,
    50,
    pins,
    hot=true,
    cooling=1.2,
    shell_path_kw=100,
  )
  assert_true(
    assisted.rise_k[1] < hot.rise_k[1] && assisted.rise_k[2] < hot.rise_k[2],
  )
  assert_eq(assisted.mv[1], hot.mv[1])
  assert_true(
    (Some(tt_heat(m, 1, 25, pins, shell_path_kw=-1.0)) catch { _ => None })
    is None,
  )
}

///|
test "T recomputes both mesh sweeps and four-contact corners from archived copper" {
  let prior = "public/t2-s/T2."
  let stem = "public/t2-t/T2."
  let s = i_baseline(prior)
  let t = i_baseline(stem)
  guard @json.parse(@fs.read_file_to_string(stem + "compare.json"))
    is { "review": { "electrothermal": study, "sharing": sharing, .. }, .. } else {
    fail("Missing J33 reports")
  }
  assert_true(study == tt_report(s, t, prior, stem))
  assert_true(sharing == q_report(s, t))
  guard study
    is {
      "measured": false,
      "cases": Array(cases),
      "dual_study": {
        "sweep": Array(rows),
        "stress": Array(stress),
        "corners": Array(corners),
        ..
      },
      ..
    } else {
    fail("Missing stress inputs")
  }
  assert_eq(cases.length(), 15)
  assert_eq(rows.length(), 16)
  for k in [0, 8] {
    for j in [0, 3] {
      guard rows[k + j] is { "spread_ma": [Number(a, ..), Number(b, ..)], .. } else {
        fail("Contact samples")
      }
      assert_true(b < a)
    }
  }
  assert_eq(corners.length(), 4)
  assert_eq(stress.length(), 4)
  for i in 0..<4 {
    guard corners[i]
      is { "supply": Number(delta, ..), "pin": Number(max, ..), .. } else {
      fail("Corners")
    }
    assert_true(
      if i == 0 {
        delta < 80 && max < 310
      } else {
        delta > 200 && max > 380
      },
    )
    guard corners[i]
      is {
        "fallback_hot": Number(low, ..),
        "linked_hot": Number(jack, ..),
        "linked_tj": Number(tj, ..),
        "linked_pin": Number(peak, ..),
        "b9_floor": Number(b9, ..),
        ..
      } else {
      fail("Mixed contact temperature")
    }
    assert_true(low < 85 && jack < 85 && tj < 125 && peak < 1000)
    if i == 0 {
      assert_true(b9 > 236 && peak < 460)
    }
    guard stress[i]
      is {
        "shell": Number(shell, ..),
        "sink_hottest": Number(link, ..),
        "max_kw": Number(path, ..),
        "screen_ma": Number(amps, ..),
        ..
      } else {
      fail("Cooling screen")
    }
    assert_true(shell > 85 && link < 85 && path >= 100 && amps < 1500)
  }
  let c = tt_port(t.parts)
  assert_true(c.full_uf > c.upper_uf && c.full_uf < 10 && c.full_ms + 30 < 650)
  assert_true(
    c.max_injection_ua > 3 && c.max_injection_ua < 5 && c.injected_ms + 30 < 650,
  )
  let (fail_time, _) = tt_decay(
    c.full_uf,
    c.max_injection_ua + 0.001,
    temp=true,
  )
  assert_true(fail_time == 0 || fail_time + 30 > 650)
}

///|
test "T proposed detector and bypass parts are package screened and remain on hold" {
  let t = i_baseline("public/t2-t/T2.")
  let review = @compiler.assembly_review(t.parts)
  assert_true(review.missing.is_empty())
  for
    (id, name) in [
      ("R601", "AR02BTC3602"),
      ("R315", "AR02BTC5402"),
      ("C601", "C0402C223K4RACTU"),
      ("C279", "MSASE219SB7105KTNA01"),
      ("C280", "MSASE219SB7105KTNA01"),
    ] {
    let row = review.offers[id]
    assert_eq(row.offer.mpn, name)
    assert_eq(row.action, "Review")
    assert_eq(e_part(t, id).fit, "HOLD")
  }
  let short = t.parts.map(p => {
    if p.id == "C279" {
      { ..p, height: 949, }
    } else {
      p
    }
  })
  assert_eq(@compiler.assembly_review(short).offers["C279"].action, "Height")
}
