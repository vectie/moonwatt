///|
test "F3 rotations are exclusive permutations of observed pads, never package terminals" {
  assert_true(@pp002111.pinout("F3") is None)
  let pads = @pp002111.pads(@pp002111.part("F3").unwrap())
  assert_eq(pads.length(), 49)
  for i, fit in @pp002111.f3_fits {
    assert_eq(fit.pins.length(), 49)
    assert_eq(fit.pins[0].land, ["W1", "N12", "E12", "S1"][i])
    assert_eq(fit.pins[24].signal, "VP4")
    for pad in pads {
      assert_eq(fit.pins.filter(v => v.land == pad.id).length(), 1)
      assert_true(@pp002111.terminal("F3", pad.id) is None)
    }
    for g in @pp002111.f3_groups {
      for num in g.numbers {
        assert_eq(fit.pins.filter(v => v.number == num).length(), 1)
      }
    }
    assert_eq(fit.checks.length(), 4)
    for c in fit.checks {
      assert_eq(fit.checks.filter(other => other.area == c.area).length(), 1)
      for site in c.land.split("+") {
        assert_eq(
          @pp002111.f3_lookup(fit.corner, site.to_owned()).unwrap().signal,
          c.signal,
        )
      }
    }
    assert_eq(@pp002111.f3_lookup(fit.corner, "centre").unwrap().number, "EP")
  }
  assert_eq(@pp002111.f3_lookup("NW", "S12").unwrap().signal, "SCL")
  assert_true(@pp002111.f3_lookup("SW", "S13") is None)
}

///|
test "connector search compares contiguous windows on one face and one row" {
  for g in @pp002111.signal_groups {
    for n in g.numbers {
      assert_true(@pp002111.terminal(g.chip, n) is Some(_))
    }
    for corner in @pp002111.corners(g.chip) {
      let windows = @pp002111.windows(g.name, corner)
      assert_eq(windows.length(), 4)
      let mut previous = 0
      for w in windows {
        assert_true(w.distance >= previous)
        previous = w.distance
        assert_eq(
          windows.filter(other => other.connector == w.connector).length(),
          1,
        )
        assert_eq(w.contacts.length(), g.numbers.length())
        let pads = @pp002111.pads(@pp002111.part(w.connector).unwrap())
        let mut index = -1
        for i, p in pads {
          if p.id == w.contacts[0] {
            index = i
          }
        }
        assert_true(index >= 0)
        for i, id in w.contacts {
          assert_eq(pads[index + i].id, id)
          assert_eq(id.has_prefix("A"), w.contacts[0].has_prefix("A"))
        }
      }
    }
  }
  assert_true(@pp002111.windows("Ethernet PHY", "").is_empty())
}

///|
test "comparator signals cannot resolve H6 balls, power inputs or verified nets" {
  assert_true(@pp002111.pinout("U2") is None)
  let cases = @pp002111.inferred_nets
  assert_eq(@pp002111.h6_groups.map(g => g.candidate_ids.length()), [
    11, 64, 64, 2,
  ])
  for g in @pp002111.h6_groups {
    for id in g.candidate_ids {
      let n = cases.filter(item => item.id == id)[0]
      let e = n.ends.filter(e => e.owner == "U2")[0]
      assert_true(
        e.pin == "" && e.kind == "unlocated" && e.position("") is None,
      )
    }
  }
  for n in cases {
    if n.group == "Rail" && !n.id.has_suffix(".VSS") && n.id != "U1.GND" {
      assert_eq(
        @pp002111.rail_constraints.filter(r => r.nodes.contains(n.id)).length(),
        1,
      )
    }
  }
  for r in @pp002111.rail_constraints {
    for id in r.nodes {
      assert_eq(
        cases.filter(item => item.id == id && item.group == "Rail").length(),
        1,
      )
    }
  }
  for
    refs in [
      ..@pp002111.h6_groups.map(g => g.refs),
      ..@pp002111.signal_groups.map(g => g.refs),
      ..@pp002111.rail_constraints.map(g => g.refs),
    ] {
    for id in refs {
      assert_true(@pp002111.source(id) is Some(_))
    }
  }
  assert_true(
    @pp002111.manifest()
    is {
      "reference_studies": {
        "h6_ball_assignments": [],
        "connector_assignments": [],
        "f3_rotations": [_, _, _, _],
        ..
      },
      "verified_nets": [],
      ..
    },
  )
}

///|
test "LAN9500A filters split three supply branches and Ethernet legs have no remote contact" {
  for
    (bead, a, b) in [
      ("?FB_PLL", "U5.CORE", "U5.VDDPLL"),
      ("?FB_USB", "U5.CORE", "U5.VDDUSBPLL"),
      ("?FB_ANA", "U5.VDD33A", "U5.VDD33IO"),
    ] {
    let nodes = @pp002111.inferred_nets
      .filter(n => n.ends.any(e => e.owner == bead))
      .map(n => n.id)
    assert_true(nodes.length() == 2 && nodes.contains(a) && nodes.contains(b))
  }
  let legs = @pp002111.inferred_nets.filter(n => n.group == "Ethernet")
  assert_eq(legs.length(), 4)
  for leg in legs {
    assert_true(
      leg.ends[0].owner == "U5" &&
      leg.ends[1].pin == "" &&
      leg.ends[1].kind == "unlocated",
    )
  }
}
