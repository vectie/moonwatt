///|
test "H replays the published geometry with G provenance, planes, power and function intact" {
  let base = "public/t2-g/T2."
  let prefix = "public/t2-h/T2."
  let (h, report, holes) = h_compile(
    @json.parse(@fs.read_file_to_string("designs/t2-h.json")),
  )
  let g = i_baseline(base)
  let out = i_baseline(prefix)
  assert_true(
    out.parts == h.parts && out.planes == h.planes && out.traces == h.traces,
  )
  assert_true(holes == g_verified_bores(prefix, out))
  assert_true(
    report == @json.parse(@fs.read_file_to_string(prefix + "compile.json")),
  )
  guard report
    is {
      "board": "T2-H",
      "joint": {
        "source": String(src),
        "copper": String(cu),
        "rules": Array(rules),
        "sequence": Array(paths),
        ..
      },
      "spec": raw,
      ..
    } else {
    fail("Missing H lineage")
  }
  assert_eq(src, review_hash(base + "json"))
  assert_eq(cu, review_hash(base + "copper.json"))
  assert_eq(rules.length(), 53)
  assert_eq(paths.length(), 42)
  let cfg : @compiler.Spec = @json.from_json(raw)
  assert_eq(cfg.layers, 6)
  assert_true(h.planes == g.planes)
  for rail in cfg.rails {
    let n = rail.0
    assert_true(
      g.traces.filter(t => t.net == n) == h.traces.filter(t => t.net == n),
      msg=n,
    )
  }
  assert_true(
    h.parts.filter(p => p.id != "C286") == g.parts.filter(p => p.id != "C286"),
  )
  assert_true(
    e_part(g, "C286").pads.map(a => a.net) ==
    e_part(h, "C286").pads.map(a => a.net),
  )
}

///|
test "H checks the compressed foil sequence on the actual 42 terminal witnesses" {
  let g = i_baseline("public/t2-g/T2.")
  let h = i_baseline("public/t2-h/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-h/T2.compare.json"))
    is { "channels": Object(paths), .. } &&
    @json.parse(@fs.read_file_to_string("public/t2-h/T2.compile.json"))
    is { "aliases": raw, .. } else {
    fail("Missing H endpoints")
  }
  let names : Map[String, String] = @json.from_json(raw)
  let direct = Set::from_iter(names.keys())
  let mut diff = 0
  assert_eq(paths.length(), 42)
  for k, legs in paths {
    let (p, n, side) = e_nets(k, direct)
    if h_seq(g, p, side) != h_seq(g, n, side) {
      diff += 1
    }
    let sequence = h_seq(h, p, side)
    assert_eq(sequence, h_seq(h, n, side), msg=k)
    guard legs is Array(rows) && rows.length() == 2 else {
      fail("Missing leg " + k)
    }
    for leg in rows {
      guard leg is { "lines": Array(lines), .. } else { fail("No lines") }
      let mut code = ""
      for line in lines {
        guard line is [String(layer), ..] else { fail("No foil") }
        if layer == "via" {
          continue
        }
        let z = t_layer(layer).to_string()
        if !code.has_suffix(z) {
          code += z
        }
      }
      assert_eq(sequence, code, msg=k)
    }
    let q = e_pair(h, k, direct)
    assert_eq(q.gap(), 0)
    assert_true(q.skew() <= 0.25)
  }
  assert_eq(diff, 13)
}

///|
test "H restores both HDMI loads to within F delay without changing stack timing constants" {
  let h = i_baseline("public/t2-h/T2.")
  let g = i_baseline("public/t2-g/T2.")
  let f = i_baseline("public/t2-f/T2.")
  for key in ["HDMI_TX_D2 + HDMI_TX2", "HDMI_TX_SBD"] {
    let baseline = e_pair(f, key, Set([])).delay()
    assert_true(e_pair(g, key, Set([])).delay() > baseline + 1)
    assert_true(e_pair(h, key, Set([])).delay() < baseline)
  }
}

///|
test "H gains real parallel samples at the same thresholds and preserves prior ones" {
  for name in ["g", "h"] {
    let g = i_baseline("public/t2-" + name + "/T2.")
    let a = RAudit::new(g.parts, Set([]))
    a.pairs(g, bores=g_bores(g))
    assert_eq(a.screens.length(), 54)
    for root, v in a.screens {
      assert_false(v.outside(), msg=root)
      let absent = name == "g" && ["SSRX", "SSTX", "USB2_OTG0_D"].contains(root)
      assert_eq(v.coupled == 0, absent, msg=root)
    }
  }
}

///|
test "H reduces actual split bores, never treats omitted blind drilling as zero residual" {
  let prefix = "public/t2-h/T2."
  let g = i_baseline(prefix)
  let holes = g_verified_bores(prefix, g)
  assert_true(holes.length() < 70)
  assert_true(holes.any(t => t.first == 1 && t.last == 3))
  assert_true(holes.any(t => t.first == 4 && t.last == 6))
  let mut stubs = 0
  for n in t_pairs(g.parts) {
    stubs += t_pair(g, n).stubs
    assert_eq(t_pair(g, n, bores=holes).stubs, 0)
  }
  assert_eq(stubs, holes.length())
  let transfers = g.traces.filter(t => t.layer == "via" && s_monitored(t.net))
  assert_true(transfers.length() <= 374)
  assert_true(
    transfers.all(t => {
      @opt.reference_gap(t, g.parts, g.traces).unwrap_or(999.0) <= 1.5
    }),
  )
  guard @json.parse(@fs.read_file_to_string(prefix + "copper.json"))
    is { "connections": 1678, "attempted": 1678, .. } else {
    fail("Missing filled connections")
  }
}

///|
test "ordered walk permits repeated outer visits but rejects non-manufactured drill spans" {
  for order in ["01", "0101", "0201", "131", "10131", "01020"] {
    assert_true(h_legal(order))
  }
  for order in ["", "03", "12", "23", "00", "01332", "04", "02031", "FF"] {
    assert_false(h_legal(order))
  }
}

///|
test "J33 mounting holes constrain widened H copper even without a pad net" {
  let g = i_baseline("public/t2-h/T2.")
  let n = "TYPEC0_TX2_N"
  let p = e_part(g, "J33")
  let land = p.pads.iter().find_first(a => a.id == "NP1").unwrap()
  let original = g.traces
    .iter()
    .find_first(t => {
      t.net == n && t.layer == "F.Cu" && t.x == 4320 && t.y == 71920
    })
    .unwrap()
  let widened = { ..original, width: 195, }
  fn wall(t : @t1.Track) {
    to_segment(t, land.x, land.y) - (land.drill + t.width).to_double() / 2
  }
  assert_true(wall(widened) < 200)
  let test_board = { ..g, parts: [p], traces: [widened], }
  let result = h_drill_clearance(test_board, Set([n]))
  assert_eq(result.traces[0].width, 180)
  assert_true(result.traces[0] == original && wall(original) >= 203)
  assert_true(h_drill_clearance(result, Set([n])).traces == result.traces)
  let collision = { ..widened, x: 4440, u: 4440, }
  assert_true(
    (Some(h_drill_clearance({ ..test_board, traces: [collision], }, Set([n]))) catch {
      _ => None
    })
    is None,
  )
}

///|
test "H per-net ground projection and drill deltas reconcile to refilled totals" {
  let prefix = "public/t2-h/T2."
  let parent = "public/t2-g/T2."
  let old = t_reference(i_baseline(parent), parent + "copper.json")
  let next = t_reference(i_baseline(prefix), prefix + "copper.json")
  guard @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
    is { "review": { "returns": Array(rows), .. }, .. } else {
    fail("Missing return detail")
  }
  let mut removed = 0
  let mut added = 0
  let mut gain = 0
  let mut loss = 0
  for row in rows {
    guard row
      is {
        "net": String(n),
        "prior_mm": Number(prior, ..),
        "now_mm": Number(now, ..),
        "prior_blind": Number(a, ..),
        "now_blind": Number(b, ..),
        ..
      } else {
      fail("Return detail")
    }
    assert_true((prior - old.by_net.get(n).unwrap_or(0.0)).abs() < 0.00001)
    assert_true((now - next.by_net.get(n).unwrap_or(0.0)).abs() < 0.00001)
    if now > prior {
      loss += 1
    } else if now < prior {
      gain += 1
    }
    removed += (a - b).to_int().max(0)
    added += (b - a).to_int().max(0)
  }
  assert_true(gain > 0 && loss > 0 && next.uncovered_mm < old.uncovered_mm)
  assert_eq(removed, 14)
  assert_eq(added, 8)
}
