///|
test "all module boundary contacts preserve only our carrier pin identities" {
  let contacts = @moonwatt.elf_contacts()
  assert_eq(contacts.length(), 400)
  let unique : Map[String, Unit] = Map([])
  for c in contacts {
    let key = "\{c.carrier}:\{c.number}"
    assert_true(!unique.contains(key))
    unique[key] = ()
    let module_pin = "CORE.J\{c.carrier.replace_all(old="P", new="")}:\{c.number}"
    assert_eq(
      @moonwatt.hardware_pad_net(module_pin),
      @moonwatt.hardware_pad_net(key),
    )
    assert_true(!c.net.has_prefix("ECB."))
  }
  assert_eq(@moonwatt.hardware_component("CORE.J1").unwrap().pins.length(), 100)
  assert_true(
    @moonwatt.hardware_component("CORE.RK3588").unwrap().pins.is_empty(),
  )
}

///|
test "module input is 12 V and blank pads do not invent internal wiring" {
  for n in [91, 93, 95, 97, 98, 99, 100] {
    assert_eq(@moonwatt.hardware_pad_net("CORE.J3:\{n}"), "VCC12V_DCIN")
  }
  assert_eq(@moonwatt.elf_net_role("VCC12V_DCIN"), "12 V module input")
  assert_eq(@moonwatt.elf_net_role("GND"), "Ground")
  assert_eq(@moonwatt.elf_internal_destination(""), "Unknown: no carrier net")
  assert_true(
    @moonwatt.elf_internal_destination("VCC12V_DCIN").contains("never a direct"),
  )
  assert_true(
    !@moonwatt.hardware_electrical_parts([]).any(p => p.id.has_prefix("CORE.")),
  )
}

///|
test "robot profiles share compute while keeping incompatible power and motor buses separate" {
  let e1 = @moonwatt.robot_board_modules("e1")
  let t1 = @moonwatt.robot_board_modules("t1")
  assert_eq(e1[0], t1[0])
  assert_true(e1.any(m => m.connection.contains("existing E1 controller")))
  assert_true(e1.any(m => m.requirement.contains("10.4 V")))
  assert_true(!e1.any(m => m.connection.contains("48 V")))
  assert_true(t1.any(m => m.connection.contains("four CAN-FD")))
  assert_true(t1.any(m => m.requirement.contains("Never feed 48 V")))
}
