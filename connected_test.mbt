///|
test "PRX100 source recovers every component pin and all 676 FPGA balls without foreign nets" {
  let parts = @moonwatt.prx100_components()
  assert_eq(parts.length(), 936)
  let seen : Map[String, Unit] = Map([])
  let mut pins = 0
  for c in parts {
    assert_true(!seen.contains(c.id))
    seen[c.id] = ()
    for p in c.pins {
      pins += 1
      assert_true(p.net.has_prefix("PRX100."))
    }
  }
  assert_eq(pins, 3424)
  assert_eq(
    @moonwatt.hardware_component("PRX100.U7").unwrap().pins.length(),
    676,
  )
  assert_eq(@moonwatt.hardware_pad_net("PRX100.U7:L17"), "PRX100.TTL_TX")
  assert_eq(@moonwatt.hardware_pad_net("PRX100.U2:26"), "PRX100.TTL_TX")
  assert_eq(@moonwatt.hardware_pad_net("PRX100.U7:L18"), "PRX100.TTL_RX")
  assert_eq(@moonwatt.hardware_pad_net("PRX100.U7:D18"), "PRX100.C10_50MCLK")
}

///|
test "S3 header contacts match the photographed 44-pin arrangement without claiming clone internals" {
  let left = @moonwatt.hardware_component("S3.J1").unwrap()
  let right = @moonwatt.hardware_component("S3.J3").unwrap()
  assert_eq(left.pins.length(), 22)
  assert_eq(right.pins.length(), 22)
  assert_eq(@moonwatt.hardware_pad_net("S3.J1:1"), "S3.VCC_3V3")
  assert_eq(@moonwatt.hardware_pad_net("S3.J1:21"), "S3.VCC_5V")
  assert_eq(@moonwatt.hardware_pad_net("S3.MODULE:VCC_5V"), "")
  assert_eq(@moonwatt.hardware_pad_net("S3.J3:19"), "S3.GPIO20")
  assert_eq(@moonwatt.hardware_pad_net("S3.J3:20"), "S3.GPIO19")
  assert_eq(@moonwatt.hardware_pad_net("S3.J3:2"), "S3.GPIO43")
  assert_true(@moonwatt.hardware_component("S3.RGB").unwrap().pins.is_empty())
  assert_true(
    @moonwatt.hardware_component("S3.USB_UART").unwrap().pins.is_empty(),
  )
}

///|
test "unresolved passive values do not become guessed electrical branches" {
  let parts = @moonwatt.connected_electrical_parts("prx100", [])
  assert_true(parts.any(p => p.id == "PRX100.R9" && p.value == 27))
  assert_true(!parts.any(p => p.id == "PRX100.R433"))
  let edited = @moonwatt.connected_electrical_parts("prx100", [
    { id: "PRX100.R433", value: "4K7", enabled: true, },
  ])
  assert_true(edited.any(p => p.id == "PRX100.R433" && p.value == 4700))
  assert_true(@moonwatt.connected_electrical_parts("s3", []).is_empty())
}

///|
test "PRX markings include reviewed feedback and bypass parts and exclude starred options" {
  let usable = @moonwatt.connected_electrical_parts("prx100", [])
  assert_eq(usable.filter(c => c.kind == "capacitor").length(), 249)
  assert_eq(usable.filter(c => c.kind == "resistor").length(), 15)
  assert_true(!usable.any(c => ["PRX100.C19", "PRX100.C22"].contains(c.id)))
  assert_true(usable.any(c => c.id == "PRX100.R448" && c.value == 2670))
  assert_true(
    @moonwatt.hardware_component("PRX100.J9").unwrap().value.contains("35"),
  )
  assert_true(
    @moonwatt.hardware_component("PRX100.J10").unwrap().value.contains("34"),
  )
}
