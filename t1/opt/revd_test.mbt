///|
test "D keeps the socket datum and external interfaces, never a module on a hidden face" {
  let d = @opt.rev_d()
  let b = @t1.carrier()
  assert_eq(d.length(), 251)
  assert_eq(d.filter(p => @opt.rear(p)).length(), 84)
  assert_true(
    @opt.fits(d.filter(p => !@opt.rear(p)), @opt.D_WIDTH, @opt.D_HEIGHT),
  )
  assert_true(
    @opt.fits(
      d.filter(p => @opt.rear(p) || p.pads[0].drill > 0),
      @opt.D_WIDTH,
      @opt.D_HEIGHT,
    ),
  )
  for p in b {
    if ["P1", "P2", "P3", "P4", "J3", "H5", "H6", "H7", "H8"].contains(p.id) {
      assert_true(d.contains(p))
    }
  }
  let ids : Set[String] = Set([])
  for p in d {
    assert_false(ids.contains(p.id))
    ids.insert(p.id)
    assert_false(p.id.has_prefix("M"))
    let pads : Set[String] = Set([])
    for a in p.pads {
      if p.footprint != "ELF_100" {
        assert_false(pads.contains(a.id))
      }
      pads.insert(a.id)
      assert_false(["A33", "B33", "FPGA5", "RADIO5"].contains(a.net))
      assert_true(a.x - a.w / 2 >= 400 && a.x + a.w / 2 <= @opt.D_WIDTH - 400)
      assert_true(a.y - a.h / 2 >= 400 && a.y + a.h / 2 <= @opt.D_HEIGHT - 400)
    }
  }
}

///|
test "D counts every power ball, reserved SPI pad, strap and observer input" {
  let ps = @opt.rev_d()
  let fp = ps.iter().find_first(p => p.id == "U22").unwrap()
  assert_eq(fp.pads.length(), 256)
  for
    (name, count) in [
      ("VCCINT", 7),
      ("VCCBRAM", 2),
      ("VCCAUX", 4),
      ("VCCO_", 22),
      ("VCCADC", 1),
    ] {
    assert_eq(fp.pads.filter(a => a.name.has_prefix(name)).length(), count)
  }
  for
    (id, n) in [
      ("A1", "GND"),
      ("M9", "FP33"),
      ("M10", "GND"),
      ("M11", "FP33"),
      ("E7", "FP33"),
      ("N14", "FP_CLK"),
      ("T7", "OBS_TICK"),
      ("T8", "OBS_A"),
      ("T9", "OBS_B"),
      ("T10", "OBS_CS"),
      ("E8", ""),
      ("F8", "GND"),
    ] {
    assert_true(fp.pads.any(a => a.id == id && a.net == n))
  }
  let esp = ps.iter().find_first(p => p.id == "U23").unwrap()
  assert_eq(esp.pads.length(), 57)
  assert_eq(esp.pads[56].net, "GND")
  assert_eq(esp.pads[28].net, "VDD_SPI")
  for i in 29..<37 {
    assert_eq(esp.pads[i].net, "")
  }
  assert_eq(esp.pads[22].net, "RADIO_RX")
  assert_eq(esp.pads[0].net, "RF_IN")
  for id in ["U20", "U21", "U22", "U23"] {
    let spans = @opt.bypass_spans(ps, id)
    assert_true(spans.length() >= 6)
    assert_true(spans.all(s => s.1 != "" && s.2 < 5.0))
  }
}

///|
test "D owns six independent CAN channels and mirrors once at the back-side PHY" {
  let ps = @opt.rev_d()
  for i in 0..<6 {
    let phy = ps.iter().find_first(p => p.id == "U\{10+i}").unwrap()
    assert_true(@opt.rear(phy))
    assert_true(phy.pads[0].x < phy.x)
    let control = ps.iter().find_first(p => p.id == "U\{20+i/3}").unwrap()
    assert_eq(control.pads.length(), 64)
    assert_eq(control.pads[[45, 34, 56][i % 3]].net, "TX\{i}")
    assert_eq(control.pads[[44, 33, 55][i % 3]].net, "RX\{i}")
    assert_eq(control.pads[37 + i % 3].net, "STB\{i}")
    assert_eq(phy.pads[0].net, "TX\{i}")
    assert_eq(phy.pads[3].net, "RX\{i}")
    assert_eq(phy.pads[4].net, "LOGIC33")
    assert_eq(phy.pads[7].net, "STB\{i}")
    assert_true(
      ps.any(p => {
        p.id == "J\{i+10}" && !@opt.rear(p) && p.pads[0].net == "CAN\{i}_L"
      }),
    )
  }
}

///|
test "D feedback ratios, EN chain, inductor and local PG pull-up share one supply definition" {
  let ps = @opt.rev_d()
  for i, s in @opt.supplies_d() {
    let p = ps.iter().find_first(q => q.id == "U\{30+i}").unwrap()
    assert_eq(p.pads.map(a => a.net), [
      ["AUX5", "PG0", "PG1", "RT5"][i],
      "GND",
      "SW\{i}",
      s.input,
      "PG\{i}",
      "FB\{i}",
    ])
    assert_eq(600 * (s.top + s.bottom) / s.bottom, [1000, 1800, 3300, 3300][i])
    for
      (id, a, b) in [
        ("LP\{i}", "SW\{i}", s.rail),
        ("CP\{i}0", s.input, "GND"),
        ("CP\{i}1", s.rail, "GND"),
        ("RP\{i}0", s.rail, "FB\{i}"),
        ("RP\{i}1", "GND", "FB\{i}"),
        ("RP\{i}2", s.input, "PG\{i}"),
      ] {
      assert_true(
        ps.any(q => q.id == id && q.pads[0].net == a && q.pads[1].net == b),
      )
    }
  }
}

///|
test "D DC model charges each converter once and rejects individual branch overloads" {
  let a = [1000, 100, 300, 0, 50, 0, 500, 1000, 0, 0, 100]
  let b = @opt.budget_d(a).unwrap()
  assert_eq(b.rt, 630.0)
  assert_eq(b.aux, 700.0)
  assert_eq(b.input_w, 18.65)
  assert_true(b.losses_w.abs() < 0.000001 && b.within)
  a[10] = 80
  let c = @opt.budget_d(a).unwrap()
  assert_true(c.losses_w > 0 && c.switched > b.switched && c.within)
  for i in 0..<10 {
    let bad = a.copy()
    bad[i] = 4000
    assert_false(@opt.budget_d(bad).unwrap().within)
  }
  for e in [-1, 0, 101] {
    a[10] = e
    assert_true(@opt.budget_d(a) is None)
  }
  assert_true(@opt.budget_d([]) is None)
}
