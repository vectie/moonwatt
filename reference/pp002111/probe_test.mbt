///|
test "surface checks resolve distinct visible points without assigning covered balls" {
  let sites : Map[String, Bool] = Map([])
  for s in @pp002111.probe_sites {
    assert_true(!sites.contains(s.id))
    sites[s.id] = true
    assert_true(
      s.x >= 0 && s.x < 1080 && s.y >= 480 && s.y < 1920 && s.landmark != "",
    )
    for chip in ["U1", "U2", "U3", "U6", "U7"] {
      assert_true(!s.id.has_prefix(chip + ":"))
    }
  }
  for id in ["J1", "J2", "J3", "J4", "F1", "F2", "F3"] {
    let part = @pp002111.part(id).unwrap()
    for p in @pp002111.pads(part) {
      let site = @pp002111.probe_site(id + ":" + p.id).unwrap()
      assert_eq(site.back, part.back)
    }
  }
  let cases = [
    ..@pp002111.inferred_nets, ..@pp002111.test_pairs, ..@pp002111.possible_rail_ties,
  ]
  let ids : Map[String, Bool] = Map([])
  for p in @pp002111.probe_pairs {
    assert_true(!ids.contains(p.id))
    ids[p.id] = true
    assert_true(@pp002111.probe_pair(p.id) == Some(p))
    let (a, b) = p.points()
    assert_true(a != b && p.basis != "" && p.limit != "")
    assert_eq(p.offset() is None, a.back == b.back)
    for id in p.related {
      assert_eq(cases.filter(n => n.id == id).length(), 1)
    }
  }
  for n in cases {
    assert_true(@pp002111.probe_limit(n) != "")
    if n.group is ("LPDDR4" | "eMMC") {
      assert_true(@pp002111.probe_options(n.id).is_empty())
    }
  }
}

///|
test "opposite-face offsets use observed points and retain nearby controls" {
  let pair = @pp002111.probe_pair
  assert_eq(pair("H01").unwrap().offset(), Some((0, -1)))
  assert_eq(pair("H04").unwrap().offset(), Some((3, -2)))
  for (key, ctrl) in [("H01", "H08"), ("H04", "H05")] {
    let p = pair(key).unwrap()
    let c = pair(ctrl).unwrap()
    assert_true(p.a != c.a && p.b == c.b)
    assert_true(p.related.is_empty() && c.related.is_empty())
  }
  assert_true(
    @pp002111.probe_site("R.S2").unwrap().projection().contains("nearest south"),
  )
  assert_eq(pair("V09").unwrap().points().1.x, 913)
  assert_eq(pair("U11").unwrap().points().0.y, 1123)
}

///|
test "cable searches cover all orders in each sampled window without assigning a cable" {
  let scans = @pp002111.probe_pairs.filter(p => p.area == "Cable")
  assert_eq(scans.length(), 144)
  for group in @pp002111.signal_groups {
    for i, corner in @pp002111.corners(group.chip) {
      for window in @pp002111.windows(group.name, corner) {
        if i != 0 {
          assert_true(window.first_check() is None)
          continue
        }
        let first = @pp002111.probe_pair(window.first_check().unwrap()).unwrap()
        assert_eq(first.b, window.connector + ":" + window.contacts[0])
        for contact in window.contacts {
          let checks = scans.filter(p => {
            p.b == window.connector + ":" + contact &&
            p.title.has_prefix(group.name)
          })
          assert_eq(checks.length(), group.numbers.length())
          for p in checks {
            assert_true(p.related.is_empty() && p.a.has_prefix(group.chip))
          }
        }
      }
    }
  }
}

///|
test "worksheet and photo evidence are exported separately from electrical data" {
  let csv = @pp002111.probe_sheet()
  assert_eq(
    csv.split("\r\n").to_array().length(),
    @pp002111.probe_pairs.length() + 2,
  )
  assert_true(csv.contains("lead_ohms,reading_ohms,reverse_ohms,notes"))
  assert_true(
    @pp002111.manifest()
    is {
      "probe_guide": {
        "sites": [_, ..],
        "checks": [_, ..],
        "candidate_access": [_, ..],
        ..
      },
      "verified_nets": [],
      "reference_studies": {
        "h6_ball_assignments": [],
        "connector_assignments": [],
        ..
      },
      ..
    },
  )
}
