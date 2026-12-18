///|
test "all package functions have sources and stay outside both local pad and net lists" {
  let seen : Map[String, Bool] = Map([])
  for pkg in @pp002111.pinouts {
    let body = @pp002111.part(pkg.owner).unwrap()
    assert_true(pkg.condition != "" && !pkg.refs.is_empty())
    for key in pkg.refs {
      assert_true(@pp002111.source(key) is Some(_))
    }
    for pin in pkg.terminals {
      let key = pkg.owner + ":" + pin.number
      assert_true(!seen.contains(key) && pin.number != "" && pin.signal != "")
      assert_true(!@pp002111.pads(body).any(land => land.id == pin.number))
      seen[key] = true
    }
  }
  assert_eq(seen.length(), 1214)
  for
    (owner, num, expected) in [
      ("U1", "W10", "DONE"),
      ("U1", "AE16", "PROGRAM_B"),
      ("U1", "H12", "TCK"),
      ("U4", "5", "PH0 / OSC_IN"),
      ("U4", "6", "PH1 / OSC_OUT"),
      ("U4", "12", "PA2 / USART2_TX"),
      ("U4", "13", "PA3 / USART2_RX"),
      ("U4", "43", "PB7 / I2C1_SDA / USART1_RX"),
      ("U4", "45", "PB8 / I2C1_SCL"),
      ("U5", "18", "XI"),
      ("U5", "19", "XO"),
      ("U5", "11", "USBDM"),
      ("U5", "12", "USBDP"),
      ("U5", "EP", "VSS"),
      ("U6", "M5", "CMD"),
      ("U6", "M6", "CLK"),
      ("U6", "A3", "DAT0"),
      ("U3", "J8", "CK_t_A"),
      ("U7", "P8", "CK_t_B"),
    ] {
    assert_eq(@pp002111.terminal(owner, num).unwrap().signal, expected)
  }
  assert_true(@pp002111.pinout("U2") is None)
  assert_true(@pp002111.pinout("J2") is None)
  assert_true(
    @pp002111.manifest()
    is {
      "verified_nets": [],
      "inferred_circuits": [_, ..],
      "sources": [_, ..],
      "package_pinouts": [_, ..],
      "u3_u7_geometry_only": [_, ..],
      ..
    },
  )
}

///|
test "inferred functions resolve to package pins and only name existing candidate peers" {
  assert_eq(@pp002111.expectations.length(), 30)
  for rule in @pp002111.expectations {
    assert_true(
      !rule.pins.is_empty() && !rule.refs.is_empty() && rule.limit != "",
    )
    for key in rule.refs {
      assert_true(@pp002111.source(key) is Some(_))
    }
    for number in rule.pins {
      assert_true(@pp002111.terminal(rule.owner, number) is Some(_))
    }
    if rule.peer != "" {
      assert_true(
        @pp002111.proposals.any(p => {
          (p.a == rule.owner && p.b == rule.peer) ||
          (p.b == rule.owner && p.a == rule.peer)
        }),
      )
    }
  }
  for link in @pp002111.proposals {
    assert_true(
      link.support
      is ("Comparator" | "Placement" | "Conditional" | "Speculative"),
    )
    for key in link.refs {
      assert_true(@pp002111.source(key) is Some(_))
    }
  }
}

///|
test "counterclockwise QFN numbering and conditional DRAM projections are geometry only" {
  let mcu = @pp002111.estimate("U4", "5", "SE").unwrap()
  let lan = @pp002111.estimate("U5", "18", "NW").unwrap()
  assert_eq((mcu.x, mcu.y), (592, 1119))
  assert_eq((lan.x, lan.y), (819, 1160))
  let rotated = @pp002111.estimate("U5", "18", "NE").unwrap()
  assert_eq((rotated.x, rotated.y), (781, 1064))
  assert_true(@pp002111.estimate("U5", "57", "NW") is None)
  assert_true(@pp002111.estimate("U1", "AG27", "NW") is None)
  assert_true(@pp002111.estimate("U3", "J8", "NW") is None)
  assert_eq(@pp002111.projections().length(), 3990)
  for corner in ["SW", "NE"] {
    let pt = @pp002111.estimate("U3", "J8", corner).unwrap()
    let other = @pp002111.facing(pt).unwrap()
    assert_eq((other.owner, other.number, other.pin_one), ("U7", "P8", corner))
    assert_true(@pp002111.facing(other) == Some(pt))
    assert_true(
      @pp002111.facing(@pp002111.estimate("U3", "T11", corner).unwrap()) is None,
    )
  }
}
