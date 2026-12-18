///|
test "FGG676 and memory grids follow their separate ball maps" {
  for (id, count) in [("U1", 676), ("U3", 200), ("U6", 33), ("U7", 200)] {
    assert_eq(@pp002111.pinout(id).unwrap().terminals.length(), count)
  }
  for
    (id, pin, expected) in [
      ("U1", "A1", "VCCO_35"),
      ("U1", "AF26", "VCCO_12"),
      ("U1", "J11", "VCCINT"),
      ("U3", "G11", "NC"),
      ("U3", "T11", "RESET_n"),
      ("U3", "AB5", "VSS"),
      ("U3", "A5", "ZQ0"),
      ("U7", "R11", "CA4_B"),
      ("U7", "D10", "DQS1_t_A"),
      ("U7", "AA9", "DQ15_B"),
    ] {
    assert_eq(@pp002111.terminal(id, pin).unwrap().signal, expected)
  }
  for pin in ["J6", "J7", "L1", "M12"] {
    assert_true(@pp002111.terminal("U3", pin) is None)
  }
  let a = @pp002111.estimate("U1", "A1", "NW").unwrap()
  let b = @pp002111.estimate("U1", "A1", "SE").unwrap()
  assert_eq((a.x + b.x, a.y + b.y), (614, 2982))
  assert_true(a.x < 110 && a.y < 1300)
  let dat = @pp002111.estimate("U6", "A3", "SW").unwrap()
  assert_eq((dat.x, dat.y), (392, 1081))
}

///|
test "conditional package nodes form a partition with the open list and never assign a connector" {
  let ids : Map[String, Bool] = Map([])
  let owners : Map[String, String] = Map([])
  for n in @pp002111.inferred_nets {
    assert_true(
      !ids.contains(n.id) &&
      n.ends.length() >= 2 &&
      n.check != "" &&
      n.basis != "",
    )
    ids[n.id] = true
    for source_id in n.refs {
      assert_true(@pp002111.source(source_id) is Some(_))
    }
    for e in n.ends {
      if e.kind == "unlocated" {
        assert_true(e.pin == "" && e.position("") is None)
        continue
      }
      assert_eq(e.kind, "package")
      assert_eq(@pp002111.terminal(e.owner, e.pin).unwrap().signal, e.signal)
      assert_true(!owners.contains(e.key()) && e.position("") is Some(_))
      assert_true(
        !e.owner.has_prefix("J") && e.signal != "DNU" && e.signal != "NC",
      )
      owners[e.key()] = n.id
    }
  }
  for
    (id, pins) in [
      ("U5.CORE", ["U5:21", "U5:50"]),
      ("U5.VDDPLL", ["U5:10"]),
      ("U5.VDDUSBPLL", ["U5:17"]),
      ("U5.VDD33IO", ["U5:49", "U5:25", "U5:35", "U5:48", "U5:51", "U5:52"]),
      ("U5.VSS", ["U5:13", "U5:33", "U5:EP"]),
      ("U6.VCC", ["U6:E6", "U6:F5", "U6:J10", "U6:K9"]),
      ("U6.VCCQ", ["U6:C6", "U6:M4", "U6:N4", "U6:P3", "U6:P5"]),
    ] {
    for pin in pins {
      assert_eq(owners[pin], id)
    }
  }
  for
    (a, b) in [
      ("U5:18", "U5:19"),
      ("U5:11", "U5:12"),
      ("U5:8", "U5:16"),
      ("U3:J8", "U7:P8"),
      ("U3:D3", "U3:E3"),
      ("U6:M5", "U6:M6"),
      ("U1:A1", "U1:AF26"),
    ] {
    assert_true(owners[a] != owners[b])
  }
  for e in @pp002111.unresolved() {
    assert_true(!owners.contains(e.key()))
    owners[e.key()] = "open"
  }
  assert_eq(owners.length(), 1214 + 264)
  for pkg in @pp002111.pinouts {
    for t in pkg.terminals {
      assert_true(owners.contains(pkg.owner + ":" + t.number))
    }
  }
  for (id, count) in [("J1", 30), ("J2", 30), ("J3", 25), ("J4", 8)] {
    let pads = @pp002111.pads(@pp002111.part(id).unwrap())
    assert_eq(pads.length(), count)
    for p in pads {
      assert_eq(owners[id + ":" + p.id], "open")
    }
  }
  for p in @pp002111.test_pairs {
    assert_true(!ids.contains(p.id))
    ids[p.id] = true
    assert_eq(p.group, "Test pair")
    assert_eq(owners[p.ends[0].key()], "open")
    assert_eq(p.ends[1].kind, "search area")
    assert_true(p.ends[0].site is Some(_) && p.ends[1].site is Some(_))
  }
  assert_true(
    @pp002111.manifest()
    is {
      "inferred_nets": [_, ..],
      "geometric_test_pairs": [_, ..],
      "unassigned_terminals": [_, ..],
      "verified_nets": [],
      ..
    },
  )
}

///|
test "cross-face checks relate two distinct local rails without changing their membership" {
  assert_eq(@pp002111.possible_rail_ties.length(), 9)
  for tie in @pp002111.possible_rail_ties {
    assert_eq(tie.ends.length(), 2)
    let a = tie.ends[0]
    let b = tie.ends[1]
    assert_true(a.key() != b.key() && a.pin != "" && b.pin != "")
    if tie.id == "U1.CORE-BRAM" {
      assert_eq((a.signal, b.signal), ("VCCINT", "VCCBRAM"))
    } else {
      assert_true(a.owner != b.owner)
    }
    let rails = @pp002111.inferred_nets.filter(n => {
      n.group == "Rail" && n.ends.any(e => e == a || e == b)
    })
    assert_eq(rails.length(), 2)
    if tie.id.has_prefix("DRAM.") {
      assert_eq(a.signal, b.signal)
      let f = @pp002111.estimate(a.owner, a.pin, "SW").unwrap()
      let (x, y) = b.position("SW").unwrap()
      assert_true(
        (f.opposite_px.0 - x).abs() <= 3 && (f.opposite_px.1 - y).abs() <= 3,
      )
    }
  }
  let csv = @pp002111.pin_table()
  assert_eq(csv.trim().split("\r\n").to_array().length(), 1479)
  assert_true(
    csv.contains("J2.B3 / J2 tail 3?") && csv.contains("DRAM.VDD2 / U7:A4"),
  )
  assert_true(csv.contains("\"U5:17\",\"front\",\"package\",\"VDDUSBPLL\""))
}
