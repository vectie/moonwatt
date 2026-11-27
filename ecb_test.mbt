///|
test "ECB source identities retain the actual SoC pads and board-local nets" {
  assert_eq(@moonwatt.ecb_components().length(), 1409)
  assert_eq(
    @moonwatt.hardware_component("ECB.core.U8").unwrap().pins.length(),
    1088,
  )
  assert_eq(
    @moonwatt.hardware_pad_net("ECB.core.BTB_1:8"),
    "ECB.core.VCC_3V3_S3",
  )
  assert_eq(
    @moonwatt.hardware_pad_net("ECB.base.BTB_1:8"),
    "ECB.base.CORE_VCC_3V3_S3",
  )
  assert_eq(@moonwatt.hardware_pad_net("ECB.camera.FPC1:13"), "")
}

///|
test "numbered connectors preserve ground and NC boundaries" {
  let all = @moonwatt.ecb_links().map(l => l.id)
  let wires = @moonwatt.ecb_link_wires(all, [])
  assert_eq(wires.length(), 380)
  for w in wires {
    let a = @moonwatt.hardware_pad_net(w.a)
    let b = @moonwatt.hardware_pad_net(w.b)
    assert_true(a != "" && b != "")
    assert_eq(a.has_suffix(".GND"), b.has_suffix(".GND"))
  }
  assert_true(
    wires.any(w => w.a == "ECB.base.J14:17" && w.b == "ECB.lcd.FPC1:17"),
  )
  assert_true(!wires.any(w => w.a == "ECB.base.J1:13"))
  let edits : Array[@moonwatt.HardwareEdit] = [
    { id: "ECB.base.BTB_1", value: "Component_1", enabled: false, },
  ]
  assert_true(
    !@moonwatt.ecb_link_wires(all, edits).any(w => {
      w.a.has_prefix("ECB.core.BTB_1:")
    }),
  )
}

///|
test "fitting a core connector carries an explicit supply into the core network" {
  let sources : Array[@moonwatt.NetReading] = [
    { net: "ECB.base.GND", volts: Some(0), },
    { net: "ECB.base.VCC4V0_SYS", volts: Some(4), },
  ]
  let unplugged = @moonwatt.solve_electrical(
    @moonwatt.ecb_electrical_parts([], []),
    sources,
    [],
    0,
  )
  assert_eq(@moonwatt.net_voltage(unplugged.nets, "ECB.core.VCC4V0_SYS"), None)
  let joined = @moonwatt.solve_electrical(
    @moonwatt.ecb_electrical_parts([], ["btb1"]),
    sources,
    [],
    0,
  )
  assert_eq(joined.issues, [])
  assert_true(
    (@moonwatt.net_voltage(joined.nets, "ECB.core.VCC4V0_SYS").unwrap() - 4).abs() <
    0.001,
  )
}
