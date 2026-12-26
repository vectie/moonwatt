///|
test "O derives reachable positive and negative timing corrections from lattice parity" {
  assert_eq(o_residuals(0, 0), [0])
  assert_true(o_residuals(1, 0).is_empty())
  for k in [-1749603, 1749603] {
    let shifts = o_residuals(k, 973)
    assert_true(shifts.contains(973) && shifts.contains(-973))
    for s in shifts {
      assert_true(s.abs() <= 973)
      let mut ok = false
      for d in -108..<=108 {
        if (k + s - 113137 * d) % 160000 == 0 {
          ok = true
        }
      }
      assert_true(ok)
    }
  }
}

///|
test "O only takes straight launches and counts two exits per through hole" {
  let a = e_track("n", 0, 0, 640, 0, 140)
  let v = o_via("n", 640, 0)
  let b = e_track("n", 640, 0, 640, 640, 140, layer="F.Cu")
  let (x, y, z) = o_loss([a, v, b])
  assert_true(x < 0.65 && y < 0.65 && (z - 0.621).abs() < 1.0e-8)
  assert_eq(o_loss([a, v]).0, 99)
  assert_eq(o_loss([a, v, { ..b, v: 240, }]).0, 99)
  assert_true(o_join(a, b))
  assert_false(o_join(a, { ..a, x: 640, u: 0, }))
  assert_eq(o_nm([a, b, v]), 1280000)
}

///|
test "O reproduces the archived design without scripted replacements and keeps supply routes fixed" {
  let prefix = "public/t2-o/T2."
  let prior = "public/t2-n/T2."
  let input = @json.parse(@fs.read_file_to_string("designs/t2-o.json"))
  assert_true(
    input
    is {
      "steps": [],
      "parent": "T2-N",
      "layers": 6,
      "width_um": 122000,
      "height_um": 111500,
      ..
    },
  )
  let (g, report, bores) = h_compile(input, fan=true, layout=true, respace=true)
  let saved = i_baseline(prefix)
  let base = i_baseline(prior)
  assert_true(
    saved.parts == g.parts &&
    saved.traces == g.traces &&
    saved.planes == g.planes,
  )
  assert_true(base.parts == g.parts && base.planes == g.planes)
  assert_true(
    report == @json.parse(@fs.read_file_to_string(prefix + "compile.json")),
  )
  guard report
    is {
      "board": "T2-O",
      "joint": {
        "moves": [],
        "rules": Array(rules),
        "corridor": rx,
        "ground": [a, b],
        ..
      },
      "spec": raw,
      ..
    } else {
    fail("Missing synthesis record")
  }
  assert_eq(rules.length(), 53)
  let s : @compiler.Spec = @json.from_json(raw)
  for rail in s.rails {
    assert_true(
      g.traces.filter(t => t.net == rail.0) ==
      base.traces.filter(t => t.net == rail.0),
      msg=rail.0,
    )
  }
  assert_true(bores.is_empty() && g_verified_bores(prefix, g).is_empty())
  assert_eq(g.traces.filter(t => t.layer == "via").length(), 1761)
  assert_true(
    @fs.read_file(prefix + "contacts.csv") ==
    @fs.read_file(prior + "contacts.csv"),
  )
  assert_true(
    @fs.read_file_to_string(prior + "bom.csv").replace_all(
      old="T2-N",
      new="T2-O",
    ) ==
    @fs.read_file_to_string(prefix + "bom.csv"),
  )
  assert_true(a == power_trace(base, "GND") && b == power_trace(g, "GND"))
  guard b
    is {
      "below_200um_mm": Number(narrow, ..),
      "track_sum_mohm": Number(r, ..),
      ..
    } else {
    fail("Ground metrics")
  }
  assert_true(narrow < 15 && r < 970)
  assert_true(rx == n_report(base, g))
  n_gate(rx, retain=true)
  assert_false(
    try {
      n_gate(n_report(g, base), retain=true)
      true
    } catch {
      _ => false
    },
  )
}

///|
test "O controls complete endpoint timing and layer order across all 42 paths" {
  let base = i_baseline("public/t2-n/T2.")
  let g = i_baseline("public/t2-o/T2.")
  let m = i_baseline("public/t2-m/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-o/T2.compile.json"))
    is { "aliases": raw, .. } else {
    fail("aliases")
  }
  let aliases : Map[String, String] = @json.from_json(raw)
  let direct = Set::from_iter(aliases.keys())
  let channels = t_channels(base, direct~)
  assert_eq(channels.length(), 42)
  let mut rx = 0
  for key in channels.keys() {
    let pair = e_pair(g, key, direct)
    let prev = e_pair(base, key, direct)
    let (p, n, side) = e_nets(key, direct)
    assert_eq(h_seq(g, p, side), h_seq(g, n, side), msg=key)
    assert_true(
      pair.gap() == 0 &&
      pair.legs[0].vias <= prev.legs[0].vias &&
      pair.delay() <= prev.delay() + 0.000001,
      msg=key,
    )
    if key.has_prefix("USB3_OTG0_SSRX1") {
      let target = e_pair(m, key, direct)
      for i, t in pair.legs {
        assert_true(t.mm < target.legs[i].mm && t.mm + 2.08 < prev.legs[i].mm)
      }
      assert_true(
        pair.delay() <= target.delay() + 0.000001 && pair.skew() < 0.001,
      )
      rx += 1
    }
  }
  assert_eq(rx, 1)
}

///|
test "O recovers the three pending historical targets without hiding continuous polygon changes" {
  let prefix = "public/t2-o/T2."
  let prior = "public/t2-n/T2."
  let saved = @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
  let rows = fan_evidence(
    i_baseline(prior),
    i_baseline(prefix),
    prior,
    prefix,
    [],
  )
  assert_true(saved is { "review": { "fanout": f, .. }, .. } && f == rows)
  guard rows
    is {
      "nets": Array(targets),
      "recovery": Array(items),
      "local_growth": [],
      "polygon_growth": [
        {
          "net": "TYPEC0_RX1_N",
          "prior_mm": Number(start, ..),
          "now_mm": Number(end, ..),
          ..
        },
      ],
      "polygon_mm": [Number(a, ..), Number(b, ..)],
      ..
    } else {
    fail("Incomplete local comparison")
  }
  assert_true(end > start && end - start < 0.002001 && b < a)
  assert_eq(targets.length(), 3)
  for name in ["HDMI_TX0_N", "HDMI_TX_D2_N", "TYPEC0_OTG_P"] {
    assert_true(
      targets.any(row => row is { "net": String(n), .. } && n == name),
    )
  }
  assert_eq(items.length(), 8)
  for row in items {
    guard row
      is {
        "met": true,
        "target10": Number(x, ..),
        "target20": Number(y, ..),
        "now10": Number(u, ..),
        "now20": Number(v, ..),
        "polygon_base": Number(z, ..),
        "polygon_now": Number(w, ..),
        ..
      } else {
      fail("Incomplete history")
    }
    assert_true(u <= x + 0.000001 && v <= y + 0.000001 && w <= z + 0.001000001)
  }
}

///|
/// A signal-only reference screen does not include the adjacent power
/// transfers. Check the reported barrel distances and replay the local
/// feasibility search without moving footprints, traces or existing vias.
test "O exposes the two J33 power returns and checks spare stitch space" {
  let base = i_baseline("public/t2-n/T2.")
  let board = i_baseline("public/t2-o/T2.")
  let region = e_box(board, 4500, 67240, 4200, 4200)
  for
    (x, y, old, now) in [
      (4720, 67440, 1.242, 1.760),
      (4320, 67040, 0.804, 1.919),
    ] {
    let v = o_via("VBUS_TYPEC0", x, y)
    assert_true(base.traces.contains(v) && board.traces.contains(v))
    let start = @opt.reference_gap(v, base.parts, base.traces).unwrap()
    let end = @opt.reference_gap(v, board.parts, board.traces).unwrap()
    assert_true((start - old).abs() < 0.0005 && (end - now).abs() < 0.0005)
  }
  // Use 10 µm steps, finer than routing pitch, around both VBUS vias.
  let mut nearest = 100.0
  let mut both = 100.0
  for i in 250..<630 {
    for j in 6500..<6900 {
      let t = o_via("GND", i * 10, j * 10)
      let a = @opt.distance(t.x, t.y, 4720, 67440)
      let b = @opt.distance(t.x, t.y, 4320, 67040)
      if b >= nearest && a.max(b) >= both {
        continue
      }
      if !e_clear(region, t) ||
        region.parts.any(p => {
          p.pads.any(pad => i_land_gap(p, pad, t.x, t.y) < 300)
        }) {
        continue
      }
      both = both.min(a.max(b))
      nearest = nearest.min(b)
    }
  }
  assert_true((nearest - 1.420).abs() < 0.0005)
  assert_true((both - 1.848).abs() < 0.0005)
}
