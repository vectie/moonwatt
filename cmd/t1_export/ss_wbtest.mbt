///|
test "S applies the DBV land pattern without changing other sites or any pin assignments" {
  let r = i_baseline("public/t2-r/T2.")
  let s = i_baseline("public/t2-s/T2.")
  assert_true(s.parts == ss_parts(r.parts))
  assert_true(
    s.parts.filter(p => p.id != "U215") == r.parts.filter(p => p.id != "U215"),
  )
  let p = e_part(s, "U215")
  assert_true(p.mpn == "TPS2069EDBVR" && p.fit == "HOLD" && p.height == 1250)
  assert_true(
    p.pads.map(t => (t.x - p.x, t.y - p.y)) ==
    [(-1300, 950), (-1300, 0), (-1300, -950), (1300, -950), (1300, 950)],
  )
  for i, t in p.pads {
    let a = e_part(r, "U215").pads[i]
    assert_true(t.id == a.id && t.net == a.net && t.w == 1100 && t.h == 600)
    assert_eq((t.x - p.x).abs() - t.w / 2, (a.x - p.x).abs() - a.w / 2)
  }
  assert_eq(ss_bulk(s.parts), 44.1)
  let flare = s.traces.filter(t => {
    t.net == "VBUS_TYPEC0" && t.layer == "B.Cu" && t.y == 70520
  })
  guard flare is [track] else { fail("Missing rear escape") }
  assert_eq(track.width, 800)
  assert_true(!copper_on_body(p, track, rounded=true))
  let unmoved = {
    ..p,
    y: p.y - 100,
    pads: p.pads.map(a => { ..a, y: a.y - 100, }),
  }
  assert_true(copper_on_body(unmoved, track, rounded=true))
  for id in ["P4", "R301", "R302", "R303", "U215", "C277"] {
    let absent = r.parts.filter(p => p.id != id)
    assert_true((Some(ss_parts(absent)) catch { _ => None }) is None, msg=id)
  }
  let broken = r.parts.map(p => {
    if p.id == "U215" {
      { ..p, pads: p.pads.rev(), }
    } else {
      p
    }
  })
  assert_true((Some(ss_parts(broken)) catch { _ => None }) is None)
  assert_true((Some(ss_parts(s.parts)) catch { _ => None }) is None)
  assert_true(
    (Some(ss_bulk(s.parts.filter(p => p.id != "C279"))) catch { _ => None })
    is None,
  )
}

///|
test "S replays R and freezes the via schedule, layer stack, signals and all J33 neighbours" {
  let r = i_baseline("public/t2-r/T2.")
  let prefix = "public/t2-s/T2."
  let s = i_baseline(prefix)
  let profile = @json.parse(@fs.read_file_to_string("designs/t2-s.json"))
  let (g, build, bores) = h_compile(
    profile,
    fan=true,
    layout=true,
    respace=true,
  )
  assert_true(
    build == @json.parse(@fs.read_file_to_string(prefix + "compile.json")),
  )
  guard build
    is {
      "board": "T2-S",
      "joint": {
        "rules": Array(rules),
        "moves": [{ "id": "U215", "from_y": 73000, "y": 73100, .. }],
        "before": x,
        "after": y,
        "socket": socket,
        "corridor": corridor,
        ..
      },
      ..
    } else {
    fail("Missing S build")
  }
  assert_eq(rules.length(), 53)
  p_sections(x, y)
  n_gate(corridor, retain=true)
  assert_true(socket == p_report(r, s))
  assert_true(
    g.parts == s.parts &&
    g.traces == s.traces &&
    g.planes == r.planes &&
    s.planes == g.planes,
  )
  assert_true(bores.is_empty() && g_verified_bores(prefix, g).is_empty())
  assert_eq(g.traces.filter(t => t.layer == "via").length(), 1761)
  fn frozen(t : @t1.Track) {
    t.layer == "via" || !["GND", "VBUS_TYPEC0", "NetR102_1"].contains(t.net)
  }
  assert_true(s.traces.filter(frozen) == r.traces.filter(frozen))
  assert_true(
    k_sum(s.traces.filter(t => t.net == "NetR102_1")) <=
    k_sum(r.traces.filter(t => t.net == "NetR102_1")),
  )
  assert_true(
    !s.traces.any(t => {
      t.layer == "B.Cu" && copper_on_body(e_part(s, "U215"), t, rounded=true)
    }),
  )
  assert_true(
    k_sum(s.traces) < k_sum(r.traces) && s.traces.length() <= r.traces.length(),
  )
  assert_true(
    @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
    is {
      "attempted": 1678,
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
test "S distinguishes a fixed hot limit, a temperature slope and cooling sensitivity" {
  let z = Array::makei(4, i => {
    Array::makei(4, j => if i == j { 3.0 } else { 1.0 })
  })
  let model = RModel::{ vbus: z, gnd: z, io5: 4, }
  let pins = Array::make(8, 20.0)
  let hot = rr_loop(model, 1.5, 50, pins, switching=true, fixed=true, ron=105)
  let perturbed = rr_loop(
    model,
    1.5,
    50,
    pins,
    switching=true,
    fixed=true,
    ron=105,
    thermal_scale=1.2,
  )
  let typical = rr_loop(model, 1.5, 50, pins, switching=true, ron=70)
  let alt = rr_loop(
    model,
    1.5,
    50,
    pins,
    fixed=true,
    ron=121,
    package_rth=(220.4, 46.9),
    board_only=true,
  )
  assert_true(alt.rise_k[1] > hot.rise_k[1])
  assert_true(
    (Some(rr_loop(model, 1, 25, pins, switching=true, board_only=true)) catch {
      _ => None
    })
    is None,
  )
  assert_eq(hot.mv[1], 157.5)
  assert_eq(hot.losses_mw[1], 236.25)
  assert_true(
    hot.rise_k[1] < perturbed.rise_k[1] && hot.rise_k[1] > typical.rise_k[1],
  )
  assert_true(
    (typical.mv[1] - 1.5 * (70 + (25 + typical.rise_k[1]) * 17 / 60)).abs() <
    0.00001,
  )
  assert_true(
    (Some(rr_loop(model, 1, 25, pins, thermal_scale=0)) catch { _ => None })
    is None,
  )
  assert_true(
    (Some(rr_loop(model, 1, 25, pins, package_rth=(220.4, 46.9))) catch {
      _ => None
    })
    is None,
  )
}

///|
test "S reloads independent refills and reproduces 15 operating points and both B9 grids" {
  let prior = "public/t2-r/T2."
  let prefix = "public/t2-s/T2."
  let r = i_baseline(prior)
  let s = i_baseline(prefix)
  guard @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
    is { "review": { "electrothermal": study, "sharing": sharing, .. }, .. } else {
    fail("Missing loop study")
  }
  assert_true(study == rr_report(r, s, prior, prefix, switching=true))
  assert_true(sharing == q_report(r, s))
  guard study
    is {
      "cases": Array(rows),
      "measured": false,
      "switch_study": {
        "sweep": Array(samples),
        "hot_margin_k": Number(margin, ..),
        ..
      },
      ..
    } else {
    fail("Incomplete S study")
  }
  assert_eq(rows.length(), 15)
  assert_eq(samples.length(), 14)
  assert_true(margin > 16 && margin < 17)
  for row in rows {
    guard row
      is {
        "prior": { "spread_ma": Number(a, ..), .. },
        "now": { "spread_ma": Number(b, ..), .. },
        ..
      } else {
      fail("Bad sweep")
    }
    assert_true(b < a)
  }
  for pitch in [25, 40] {
    // A smaller four-pin spread alone could hide an even larger
    // current loss on B9. Check the actual current at both endpoints.
    let grid = samples.filter(t => {
      t is { "pitch_um": Number(p, ..), .. } && p == pitch.to_double()
    })
    guard grid
      is [
        { "b9_mohm": 10, "b9_ma": [Number(r0, ..), Number(s0, ..)], .. },
        _,
        _,
        { "b9_mohm": 20, "b9_ma": [Number(r1, ..), Number(s1, ..)], .. },
        _,
        _,
        { "b9_mohm": 40, "b9_ma": [Number(r2, ..), Number(s2, ..)], .. },
      ] else {
      fail("Missing B9 endpoints")
    }
    assert_true(s0 - s1 < r0 - r1 && s0 - s2 < r0 - r2)
    assert_true(s0 > s1 && s1 > s2 && s1 < r1)
    guard samples.filter(t => {
        t is { "pitch_um": Number(p, ..), "b9_mohm": 20, .. } &&
        p == pitch.to_double()
      })
      is [
        {
          "spread_ma": [Number(a, ..), Number(b, ..)],
          "ground_ma": [Number(c, ..), Number(d, ..)],
          ..
        },
      ] else {
      fail("Missing B9 perturbation")
    }
    assert_true(b < a && d < c && d < 60)
  }
}
