///|
test "nominal units consume the full marking and keep tolerance" {
  for
    (input, n) in [
      ("1K_1%", 1000.0),
      ("44.2K_1%", 44200.0),
      ("2.2Ω_1%", 2.2),
      ("2.2ohm_1%", 2.2),
      ("1mohm_1%", 0.001),
      ("1Mohm_1%", 1000000.0),
      ("2.2M_1%", 2200000.0),
    ] {
    let p = @moonwatt.passive_spec(input, "resistor")
    assert_eq(p.nominal, Some(n))
    assert_eq(p.tolerance, Some(1.0))
  }
  for
    raw in [
      "1m", "4K7K2", "4K7?", "0R_DNP", "NC", "DNP", "1K_100%", "1K_1%_DNP",
    ] {
    assert_eq(@moonwatt.electrical_value(raw, "resistor"), None)
  }
  assert_eq(@moonwatt.electrical_value("1mΩ", "resistor"), Some(0.001))
  assert_eq(@moonwatt.electrical_value("1MΩ", "resistor"), Some(1000000.0))
  assert_eq(@moonwatt.electrical_value("1µF", "capacitor"), Some(1.0e-6))
}

///|
test "all ELF positions accounted for and the unloaded divider is solved" {
  let parts = @moonwatt.hardware_electrical_parts([])
  assert_eq(parts.filter(p => p.kind == "resistor").length(), 173)
  assert_eq(parts.filter(p => p.kind == "capacitor").length(), 143)
  let rows = @moonwatt.elf_components().filter(p => {
    ["resistor", "capacitor"].contains(p.kind) && !p.id.has_prefix("CORE.")
  })
  assert_eq(rows.length(), 329)
  assert_eq(rows.filter(p => p.passive_spec([]).reason == "DNP").length(), 13)
  for row in rows {
    assert_eq(
      row.passive_spec([]).nominal is Some(_),
      parts.any(p => p.id == row.id),
    )
  }
  let solved = @moonwatt.solve_electrical(
    parts,
    [{ net: "VCC_3V3", volts: Some(3.3), }, { net: "GND", volts: Some(0), }],
    [],
    0,
  )
  assert_eq(solved.issues, [])
  assert_true(
    (@moonwatt.net_voltage(solved.nets, "NetR29_2").unwrap() -
    3.3 * 44.2 / 244.2).abs() <
    1.0e-9,
  )
  assert_eq(@moonwatt.net_voltage(solved.nets, "NetC71_2"), Some(3.3))
  let prx = @moonwatt.connected_components("prx100")
  assert_eq(
    prx
    .filter(p => {
      ["resistor", "capacitor"].contains(p.kind) &&
      p.passive_spec([]).reason == "Value unresolved"
    })
    .length(),
    478,
  )
  assert_true(@moonwatt.connected_electrical_parts("s3", []).is_empty())
}
