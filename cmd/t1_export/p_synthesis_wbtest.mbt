///|
test "P replays the J33 search from O, retains pins, netlist, planes and through drills" {
  let base = i_baseline("public/t2-o/T2.")
  let prefix = "public/t2-p/T2."
  let input = @json.parse(@fs.read_file_to_string("designs/t2-p.json"))
  assert_true(
    input
    is {
      "parent": "T2-O",
      "layers": 6,
      "width_um": 122000,
      "height_um": 111500,
      "steps": [],
      "assembly": "HOLD",
      ..
    },
  )
  let (g, report, drill) = h_compile(input, fan=true, layout=true, respace=true)
  let saved = i_baseline(prefix)
  assert_true(
    g.parts == saved.parts &&
    g.planes == saved.planes &&
    g.traces == saved.traces,
  )
  assert_true(
    report == @json.parse(@fs.read_file_to_string(prefix + "compile.json")),
  )
  guard report
    is {
      "board": "T2-P",
      "joint": {
        "rules": Array(rules),
        "socket": audit,
        "moves": [{ "id": "R309", .. }],
        "corridor": rx,
        "before": old,
        "after": now,
        ..
      },
      ..
    } else {
    fail("Missing P evidence")
  }
  assert_eq(rules.length(), 53)
  assert_true(audit == p_report(base, g))
  n_gate(rx, retain=true)
  p_sections(old, now)
  assert_false(
    try {
      p_sections(now, old)
      true
    } catch {
      _ => false
    },
  )
  assert_true(base.planes == g.planes && g.parts.length() == 607)
  for i, part in base.parts {
    let next = g.parts[i]
    if part != next {
      assert_eq(part.id, "R309")
      assert_true(@opt.place(part, next.x, next.y) == next)
    }
  }
  assert_true(drill.is_empty() && g_verified_bores(prefix, saved).is_empty())
  assert_eq(g.traces.filter(t => t.layer == "via").length(), 1761)
  assert_true(
    @compiler.route_coverage(g.traces).unique_mm <=
    @compiler.route_coverage(base.traces).unique_mm,
  )
  for ext in ["contacts.csv", "bom.csv"] {
    assert_true(
      @fs.read_file_to_string("public/t2-o/T2." + ext).replace_all(
        old="T2-O",
        new="T2-P",
      ) ==
      @fs.read_file_to_string(prefix + ext),
      msg=ext,
    )
  }
}

///|
test "P keeps both legs of all endpoints and reviews all 54 coupled sections" {
  let base = i_baseline("public/t2-o/T2.")
  let g = i_baseline("public/t2-p/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-p/T2.compile.json"))
    is { "aliases": raw, .. } else {
    fail("aliases")
  }
  let aliases : Map[String, String] = @json.from_json(raw)
  let direct = Set::from_iter(aliases.keys())
  let channels = t_channels(g, direct~)
  assert_eq(channels.length(), 42)
  for key in channels.keys() {
    let prev = e_pair(base, key, direct)
    let pair = e_pair(g, key, direct)
    let (p, n, side) = e_nets(key, direct)
    assert_eq(h_seq(g, p, side), h_seq(g, n, side), msg=key)
    assert_true(
      pair.delay() <= prev.delay() + 0.000001 && pair.gap() == 0,
      msg=key,
    )
    for i, leg in pair.legs {
      assert_true(
        leg.mm <= prev.legs[i].mm + 0.000001 && leg.vias <= prev.legs[i].vias,
        msg=key,
      )
    }
  }
}

///|
test "P restores both VBUS distances, checks every other barrel and detects a missing stitch" {
  let g = i_baseline("public/t2-p/T2.")
  let base = i_baseline("public/t2-o/T2.")
  let p = p_distances(g)
  let old = p_distances(base)
  let control = p_distances(i_baseline("public/t2-n/T2."))
  let mut count = 0
  for i, v in p {
    let (x, y, d) = v
    assert_true(d <= old[i].2 + 0.000001 && d <= control[i].2 + 0.000001)
    if old[i].2 > d + 0.000001 {
      count += 1
      let t = o_via("VBUS_TYPEC0", x, y)
      assert_true(
        @opt.nearest_ground(t, g.parts, g.traces) is Some((3520, 67120, _)),
      )
    }
  }
  assert_eq(count, 2)
  let hole = o_via("GND", 3520, 67120)
  let free = { ..g, traces: g.traces.filter(t => t != hole), }
  assert_true(e_clear(free, hole))
  assert_false(e_clear(base, hole))
  assert_false(
    try {
      ignore(p_report(base, free))
      true
    } catch {
      _ => false
    },
  )
  let reversed = { ..g, traces: g.traces.rev(), }
  assert_true(p_distances(reversed) == p)
}

///|
test "P power search follows J33 terminals regardless of branch storage order" {
  let g = i_baseline("public/t2-o/T2.")
  let wires = g.traces.filter(t => t.net == "VBUS_TYPEC0")
  let branch = p_branch(wires, "F.Cu", (6800, 67840), (5520, 67600))
  assert_eq(branch.length(), 3)
  assert_true(
    p_branch(wires.rev(), "F.Cu", (6800, 67840), (5520, 67600)) == branch,
  )
  assert_false(
    try {
      ignore(
        p_branch(
          wires.filter(t => t != branch[1]),
          "F.Cu",
          (6800, 67840),
          (5520, 67600),
        ),
      )
      true
    } catch {
      _ => false
    },
  )
}

///|
test "P checks N, O and P against the ground polygons and preserves all eight K and L targets" {
  let file = "public/t2-p/T2."
  let old = "public/t2-o/T2."
  let records = fan_evidence(i_baseline(old), i_baseline(file), old, file, [])
  assert_true(
    @json.parse(@fs.read_file_to_string(file + "compare.json"))
    is { "review": { "fanout": saved, .. }, .. } &&
    saved == records,
  )
  guard records
    is {
      "recovery": Array(rows),
      "local_growth": [],
      "polygon_growth": [],
      "rx_clipped_mm": [Number(n, ..), Number(o, ..), Number(p, ..)],
      "nets": [{ "net": "TYPEC0_RX1_N", .. }],
      ..
    } else {
    fail("P reference audit")
  }
  assert_true(rows.length() == 8 && rows.all(row => row is { "met": true, .. }))
  assert_true(o > n && p <= n + 0.0000001 && p > 1.8)
  for key in ["polygon_mm", "whole_mm", "whole20_mm"] {
    assert_true(
      records is Object(r) && r[key] is [Number(x, ..), Number(y, ..)] && y < x,
      msg=key,
    )
  }
}
