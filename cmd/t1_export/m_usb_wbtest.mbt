///|
test "same-net DRC cannot see a wide short between parallel USB fork arms" {
  let a = e_track("TYPEC0_OTG_N", 7680, 69600, 6880, 69600, 120)
  let b = e_track(a.net, 7120, 69680, 8240, 69680, 120)
  assert_true(m_bridge(a, b) && m_bridge(b, a))
  assert_false(m_bridge(a, { ..b, layer: "F.Cu", }))
  assert_false(m_bridge(a, { ..b, y: 69760, v: 69760, }))
  assert_false(m_bridge(a, { ..b, x: 7680, }))
  let d = e_track(a.net, 0, 0, 480, 480, 120)
  assert_true(m_bridge(d, e_track(a.net, 0, 160, 480, 640, 120)))
  assert_false(m_bridge(d, e_track(a.net, 0, 240, 480, 720, 120)))
  let g = i_baseline("public/t2-m/T2.")
  m_check_forks(g)
  let invalid = [(0, 0), (201, 0)]
  assert_true(
    (Some(m_splice(g, a.net, "F.Cu", [(0, 0), (160, 0)], invalid, 120)) catch {
      _ => None
    })
    is None,
  )
  assert_true(
    (Some(
      m_splice(g, a.net, "B.Cu", [(0, 0), (160, 0)], [(0, 0), (160, 0)], 120),
    ) catch {
      _ => None
    })
    is None,
  )
}

///|
test "M replay matches the drilled archive, parent, six-layer rails and all contact assignments" {
  let j = "public/t2-l/T2."
  let k = "public/t2-m/T2."
  let base = i_baseline(j)
  let saved = i_baseline(k)
  let profile = @json.parse(@fs.read_file_to_string("designs/t2-m.json"))
  let (h, build, bores) = h_compile(
    profile,
    fan=true,
    layout=true,
    respace=true,
  )
  assert_true(build == @json.parse(@fs.read_file_to_string(k + "compile.json")))
  guard build
    is {
      "board": "T2-M",
      "joint": {
        "source": String(src),
        "copper": String(cu),
        "rules": Array(rules),
        ..
      },
      "spec": raw,
      ..
    } else {
    fail("Missing provenance")
  }
  assert_eq(src, review_hash(j + "json"))
  assert_eq(cu, review_hash(j + "copper.json"))
  assert_eq(rules.length(), 53)
  let spec : @compiler.Spec = @json.from_json(raw)
  assert_eq(spec.layers, 6)
  assert_true(h.planes == base.planes && h.planes == saved.planes)
  assert_true(h.parts == saved.parts && h.traces == saved.traces)
  assert_true(h.parts == base.parts)
  assert_true(bores.is_empty())
  for r in spec.rails {
    assert_true(
      h.traces.filter(t => t.net == r.0) ==
      base.traces.filter(t => t.net == r.0),
    )
  }
  assert_true(g_verified_bores(k, h) == bores)
  assert_true(@fs.read_file_to_string(k + "kicad_pcb").contains("(rev \"M\")"))
  assert_true(
    @fs.read_file(j + "contacts.csv") == @fs.read_file(k + "contacts.csv"),
  )
  assert_true(
    @fs.read_file_to_string(j + "bom.csv").replace_all(old="T2-L", new="T2-M") ==
    @fs.read_file_to_string(k + "bom.csv"),
  )
}

///|
test "M removes physical holes, keeps all differential endpoints and accounts for every remaining branch" {
  let j = i_baseline("public/t2-l/T2.")
  let k = i_baseline("public/t2-m/T2.")
  guard @json.parse(@fs.read_file_to_string("public/t2-m/T2.compile.json"))
    is { "aliases": raw, .. } else {
    fail("aliases")
  }
  let mapping : Map[String, String] = @json.from_json(raw)
  let direct = Set::from_iter(mapping.keys())
  let keys = t_channels(j, direct~)
  assert_eq(keys.length(), 42)
  let mut timing = 0.0
  let mut improved = 0
  for key in keys.keys() {
    let p = e_pair(j, key, direct)
    let q = e_pair(k, key, direct)
    let (a, b, side) = e_nets(key, direct)
    assert_eq(h_seq(k, a, side), h_seq(k, b, side), msg=key)
    assert_true(
      q.gap() == 0 && q.skew() <= 0.25 && q.delay() <= p.delay() + 0.000001,
      msg=key,
    )
    if q.delay() + 0.000001 < p.delay() {
      improved += 1
    }
    timing += p.delay() - q.delay()
  }
  assert_eq(improved, 5)
  assert_true(timing > 4.5)
  let blind = g_bores(k)
  assert_eq(g_bores(j).length(), 8)
  assert_eq(blind.length(), 0)
  for
    n in [
      "USB3_OTG0_SSRX1_N", "USB3_OTG0_SSRX1_P", "TYPEC0_OTG_N", "TYPEC0_OTG_P",
    ] {
    assert_eq(g_bores(j).filter(t => t.net == n).length(), 2)
    assert_true(k.traces.any(t => t.net == n && t.layer == "via"))
  }
  assert_eq(
    t_pairs(k.parts).fold(init=0, (s, n) => s + t_pair(k, n).stubs),
    blind.length(),
  )
  assert_true(
    k.traces.filter(t => t.layer == "via").length() <
    j.traces.filter(t => t.layer == "via").length(),
  )
  assert_true(
    @compiler.route_coverage(k.traces).unique_mm <
    @compiler.route_coverage(j.traces).unique_mm,
  )
}

///|
test "M uses the fine-pitch L regression cohort and forbids duplicate evidence" {
  let doc = @json.parse(@fs.read_file_to_string("public/t2-l/T2.compare.json"))
  let affected = fan_regressions(doc)
  assert_eq(affected.length(), 4)
  for net in ["HDMI_TX0_N", "HDMI_TX_D2_N", "TYPEC0_TX2_P", "TYPEC0_TX2_N"] {
    assert_true(affected.contains(net))
  }
  guard doc
    is { "review": { "fanout": { "local_growth": Array(growth), .. }, .. }, .. } else {
    fail("Missing L findings")
  }
  growth.push(growth[0])
  assert_true((Some(fan_regressions(doc)) catch { _ => None }) is None)
}

///|
test "a retained control tap cannot capture an unrelated ESD contact" {
  let g = i_baseline("public/t2-l/T2.")
  let (shared, captured) = m_branch(
    g,
    ("U216:1", "DT219:2"),
    Some((10080, 68000)),
  )
  assert_true(shared.all(t => t.net == "TYPEC0_CC2"))
  assert_true(captured.contains("U216:1") && !captured.contains("J33:B5"))
  assert_true(
    (Some(m_branch(g, ("U216:1", "DT218:2"), None)) catch { _ => None }) is None,
  )
  assert_true(
    (Some(m_branch(g, ("U216:1", "DT219:2"), Some((0, 0)))) catch { _ => None })
    is None,
  )
}

///|
test "M corridors preserve octilinear length and expose partial parallel overlap" {
  let t = @t1.Track::{
    net: "D_P",
    layer: "B.Cu",
    x: 0,
    y: 0,
    u: 2000,
    v: 0,
    width: 120,
  }
  let adj = { ..t, net: "USB", x: 1600, y: 240, v: 240, }
  let (spot, overlap) = m_parallel(t, [adj], "D_N")
  assert_eq(spot, 0.0)
  assert_true((overlap - 0.4).abs() < 0.000001)
  assert_true(m_parallel(t, [adj], "USB") == (0.0, 0.0))
  for end in [(800, 480), (-960, 320), (240, -320), (-480, -480), (0, 320)] {
    let candidates = m_shapes(t, end)
    assert_false(candidates.is_empty())
    for lines in candidates {
      assert_true(
        (k_sum(lines) - k_sum(g_octant(t, (0, 0), end, true))).abs() < 0.000001,
      )
      assert_true(lines.all(s => @opt.length(s) > 0.0))
    }
  }
}

///|
test "M reloads its own fill, resolves L flags and reports any new ones at both pitches" {
  let j = "public/t2-l/T2."
  let k = "public/t2-m/T2."
  let g = i_baseline(k)
  let before = i_baseline(j)
  guard @json.parse(@fs.read_file_to_string(k + "compare.json"))
    is {
      "total": 422,
      "attempted": 1678,
      "connected": 1678,
      "gaps": 0,
      "review": {
        "impedance": 0,
        "stubs": 0,
        "transitions": 331,
        "fanout": report,
        ..
      },
      ..
    } else {
    fail("Missing M copper review")
  }
  guard report
    is {
      "upper": 0,
      "lower": 0,
      "nets": Array(rows),
      "whole_mm": [Number(a, ..), Number(b, ..)],
      "whole20_mm": [Number(c, ..), Number(d, ..)],
      ..
    } else {
    fail("Blind spans or missing fill checks")
  }
  assert_true(b < a && d < c)
  assert_eq(rows.length(), 4)
  assert_true(rows.all(r => r is { "trend": "shorter", .. }))
  assert_true(fan_evidence(before, g, j, k, []) == report)
  let taps = g.traces.filter(t => t.layer == "via")
  assert_true(
    taps.all(t => {
      !s_monitored(t.net) ||
      @opt.reference_gap(t, g.parts, taps).unwrap_or(99) <= 1.467106
    }),
  )
  assert_true(taps.any(t => t.net == "GND" && t.x == 9210 && t.y == 71000))
}

///|
test "M includes all prior sections and measures nearby nets on both sides of a width edit" {
  guard @json.parse(@fs.read_file_to_string("public/t2-m/T2.compile.json"))
    is {
      "joint": {
        "parent_blind": 8,
        "blind": 0,
        "before": {
          "samples": Array(l),
          "spacing_mm": Number(a, ..),
          "worst_ps": Number(delay, ..),
          ..
        },
        "after": {
          "samples": Array(m),
          "spacing_mm": Number(b, ..),
          "worst_ps": Number(now, ..),
          ..
        },
        ..
      },
      ..
    } else {
    fail("Missing M SI data")
  }
  assert_true(b < a && now < delay)
  fn peaks(
    entries : Array[Json],
  ) -> (Set[String], Double, Double, Double, Double) raise {
    let seen = Set([])
    let mut sum = 0.0
    let mut worst = 0.0
    let mut coupled = 0.0
    let mut usb = 0.0
    let mut count = 0
    for entry in entries {
      guard entry
        is {
          "root": String(n),
          "target": Number(z, ..),
          "coupled": Number(mm, ..),
          "error": Number(e, ..),
          ..
        } &&
        !seen.contains(n) &&
        mm > 0 &&
        e <= 0.1 * z else {
        fail("Invalid section")
      }
      seen.insert(n)
      sum += e
      coupled += mm
      if n.has_prefix("TYPEC0_") ||
        n.has_prefix("USB3_OTG0_") ||
        n == "USB2_OTG0_D" ||
        n == "DP_TX_AUX" {
        worst = worst.max(e)
        usb += e
        count += 1
      }
    }
    assert_eq(count, 11)
    (seen, sum, worst, coupled, usb)
  }
  let (o, s, x, cl, u) = peaks(l)
  let (p, t, y, cm, v) = peaks(m)
  assert_eq(o.length(), 54)
  assert_true(o == p && t < s && y < x && cm >= cl && v < u)
}

///|
test "M virtual taps must end on a physical junction or a contact" {
  let h = i_baseline("public/t2-m/T2.")
  for n in ["TYPEC0_AUX_N", "USB2_OTG0_D_N", "TYPEC0_TX2_N"] {
    let wires = h.traces.filter(t => t.net == n)
    for i, t in wires {
      if t.layer == "via" {
        continue
      }
      for (x, y) in [(t.x, t.y), (t.u, t.v)] {
        let pad = h.parts.any(p => {
          p.pads.any(a => {
            a.net == n &&
            (a.drill > 0 || @opt.rear(p) == (t.layer == "B.Cu")) &&
            i_land_gap(p, a, x, y) <= 0
          })
        })
        let mut joint = false
        for j, q in wires {
          if i != j &&
            (q.layer == t.layer || q.layer == "via") &&
            to_segment(q, x, y) < 1 {
            joint = true
          }
        }
        assert_true(joint || pad, msg=n + " " + pos(x, y))
      }
    }
  }
}
