///|
fn lookup(id : String) -> @t1.Part {
  @t1.carrier().iter().find_first(p => p.id == id).unwrap()
}

///|
fn lands(id : String) -> Array[String] {
  lookup(id).pads.map(a => a.net)
}

///|
test "carrier datum retains all 416 actual ELF socket lands and all grounds" {
  let net = Map([])
  let ps = @t1.carrier()
  for p in ps {
    guard p.footprint == "ELF_100" else { continue }
    let source = @lab.hardware_component(p.id).unwrap()
    assert_eq(p.pads.length(), 104)
    let (x, y) = match p.id {
      "P1" => (15000, 46000)
      "P2" => (58000, 46000)
      "P3" => (14500, 80000)
      _ => (58500, 80000)
    }
    for i, pin in source.pins {
      let a = p.pads[i]
      assert_eq(a.id, pin.number)
      assert_eq(a.x, x - (pin.y * 1000).round().to_int())
      assert_eq(a.y, y + (pin.x * 1000).round().to_int())
      assert_eq(a.net == "GND", pin.net == "GND")
      assert_eq(a.net == "SOM12", pin.net == "VCC12V_DCIN")
      if i >= 100 {
        assert_eq(a.net, "")
        assert_eq((a.w, a.h), (500, 1000))
      } else {
        assert_eq((a.w, a.h), (700, 200))
      }
      net[a.net] = net.get(a.net).unwrap_or(0) + 1
    }
  }
  assert_eq(net["GND"], 100)
  assert_eq(net["SOM12"], 7)
  assert_eq(net["RK_TX"], 1)
  assert_eq(net["RK_RX"], 1)
}

///|
test "each load, test pad and connector is unambiguous and every net has a peer" {
  let ids : Set[String] = Set([])
  let nets : Map[String, Int32] = Map([])
  let ps = @t1.carrier()
  assert_eq(ps.length(), 123)
  for i, p in ps {
    assert_false(ids.contains(p.id))
    ids.insert(p.id)
    assert_true(
      p.x >= p.w / 2 &&
      p.y >= p.h / 2 &&
      p.x + p.w / 2 <= @t1.WIDTH &&
      p.y + p.h / 2 <= @t1.HEIGHT,
    )
    for j in 0..<i {
      let b = ps[j]
      assert_true(
        2 * (p.x - b.x).abs() > p.w + b.w || 2 * (p.y - b.y).abs() > p.h + b.h,
      )
    }
    let numbers : Set[String] = Set([])
    for a in p.pads {
      assert_false(numbers.contains(a.id))
      numbers.insert(a.id)
      assert_true(a.w > 0 && a.h > 0 && a.drill >= 0)
      if a.net != "" {
        nets[a.net] = nets.get(a.net).unwrap_or(0) + 1
      }
    }
  }
  assert_eq(nets.length(), 81)
  for _, count in nets {
    assert_true(count >= 2)
  }
  assert_eq(ps.filter(p => p.fit == "DNP").map(p => p.id), ["R32", "R35"])
  assert_eq(ps.filter(p => p.fit == "HOLD").map(p => p.id), [
    "P1", "P2", "P3", "P4", "J3",
  ])
}

///|
test "R03 trunk identities, split-middle pairs and standby bias remain independent" {
  let joints = []
  let ps = @t1.carrier()
  for i, bus in @t1.trunks() {
    joints.append(bus.first)
    joints.append(bus.other)
    let g = "CAN\{i}"
    let split = i == 2 || i == 5
    let vio = if i < 3 { "A33" } else { "B33" }
    assert_eq(bus.other.is_empty(), !split)
    assert_eq(
      bus.first.length() + bus.other.length(),
      if split {
        4
      } else {
        5
      },
    )
    assert_eq(lands("U\{10+i}"), [
      "TX\{i}",
      "GND",
      "RT5",
      "RX\{i}",
      vio,
      g + "_L",
      g + "_H",
      "STB\{i}",
    ])
    assert_eq(lands("R\{i+20}"), [vio, "STB\{i}"])
    assert_eq(lands("R\{i+30}"), [g + "_L", g + "_H"])
    assert_eq(lookup("R\{i+30}").fit, if split { "DNP" } else { "FIT" })
    let ports = ps.filter(p => p.group == g && p.id.has_prefix("J"))
    assert_eq(ports.length(), if split { 2 } else { 1 })
    for p in ports {
      assert_eq(p.pads.map(a => a.net), [g + "_L", g + "_H", "GND"])
    }
    let m = if i < 3 { lookup("M1") } else { lookup("M2") }
    for
      (fn_name, num) in [
        ("TX", [22, 1, 31]),
        ("RX", [23, 0, 30]),
        ("STB", [2, 3, 4]),
      ] {
      assert_true(
        m.pads.any(a => {
          a.name == "D\{num[i%3]}" && a.net == fn_name + i.to_string()
        }),
      )
    }
  }
  joints.sort()
  assert_eq(joints, Array::makei(28, i => i))
}

///|
test "host queue and observer interfaces cannot join bus pairs by net name" {
  assert_eq(lands("U3"), ["VIO", "GND", "RK_TX", "A_RX", "VIO", "A33"])
  assert_eq(lands("U4"), ["VIO", "GND", "RK_RX", "A_TX", "GND", "A33"])
  assert_false(@t1.carrier().any(p => p.id == "R3"))
  assert_eq(lands("R4"), ["VIO", "HOST33"])
  assert_eq(lands("R14"), ["CARRIER_EN", "IO_EN"])
  assert_eq(lands("U5"), ["RT5", "GND", "IO_EN", "", "HOST33"])
  assert_eq(lands("M3").filter(n => n != ""), ["RADIO5", "GND", "RADIO_RX"])
  assert_eq(lands("M4").filter(n => n != ""), [
    "FPGA5", "GND", "OBS_TICK", "OBS_A", "OBS_B", "OBS_CS",
  ])
  assert_eq(lands("J5"), [
    "A33", "IMU_SCK", "IMU_MISO", "IMU_MOSI", "IMU_CS", "GND",
  ])
  assert_eq(lands("J4"), ["DEBUG_TX", "DEBUG_RX", "", "GND"])
  for i in 0..<4 {
    assert_eq(lands("R\{9+i}")[1], ["TICK", "A_EVENT", "B_EVENT", "IMU_CS"][i])
  }
}

///|
test "separate logic inputs and diode directions keep positive rails distinct" {
  assert_eq(lands("J1"), ["SOM12", "GND"])
  assert_eq(lands("J2"), ["CTRL_IN", "GND"])
  assert_eq(lands("U6"), ["CTRL_IN", "GND", "CARRIER_EN", "SLEW", "", "CTRL12"])
  assert_eq(lands("R13"), ["CARRIER_EN", "GND"])
  assert_eq(lands("C22"), ["SLEW", "GND"])
  assert_eq(lands("U1"), ["CTRL12", "GND", "AUX5"])
  assert_eq(lands("U2"), ["CTRL12", "GND", "RT5"])
  assert_eq(lands("D1"), ["RADIO5", "AUX5"])
  assert_eq(lands("D2"), ["FPGA5", "FPGA_FEED"])
  assert_eq(lands("F1"), ["VBUS", "AUX5"])
  assert_eq(lands("C21"), ["VBUS", "GND"])
  assert_false(lands("M1").contains("B33"))
  assert_false(lands("M2").contains("A33"))
  assert_eq(@t1.planes().map(z => z.net), [
    "GND", "GND", "SOM12", "CTRL12", "AUX5", "RT5",
  ])
}

///|
test "power budget at nominal limits, overload and invalid data" {
  fn sizing(a : Int32, b : Int32, e : Int32) -> @t1.Budget? {
    @t1.budget(
      som_ma=3000,
      controller_ma=a,
      phy_ma=100,
      imu_ma=100,
      radio_ma=b,
      fpga_ma=550,
      usb_ma=500,
      efficiency=e,
    )
  }
  let base = sizing(350, 500, 88).unwrap()
  assert_eq(base.rt_ma, 1400)
  assert_eq(base.aux_ma, 1550)
  assert_eq(base.margin_ma, 450)
  assert_true((base.watts - base.switch_w - 52.761363636).abs() < 0.000001)
  assert_true(base.junction_c > 80 && base.junction_c < 82)
  assert_true(base.switch_ma > 1410 && base.switch_ma < 1420)
  assert_true((base.loss_w - base.watts + 50.75).abs() < 0.000001)
  assert_false(sizing(650, 950, 88).unwrap().within)
  assert_true(sizing(650, 950, 100).unwrap().within)
  assert_false(sizing(651, 950, 88).unwrap().within)
  assert_false(sizing(350, 951, 88).unwrap().within)
  assert_true(sizing(0, 0, 0) is None)
  assert_true(sizing(-1, 0, 88) is None)
  assert_true(sizing(350, 500, 101) is None)
}
