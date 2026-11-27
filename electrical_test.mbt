///|
test "voltage divider and component replacement obey Ohm's law" {
  let parts : Array[@moonwatt.ElectricalPart] = [
    { id: "R1", a: "V", b: "OUT", kind: "resistor", value: 1000, },
    { id: "R2", a: "OUT", b: "GND", kind: "resistor", value: 1000, },
  ]
  let sources : Array[@moonwatt.NetReading] = [
    { net: "V", volts: Some(5), },
    { net: "GND", volts: Some(0), },
  ]
  let solved = @moonwatt.solve_electrical(parts, sources, [], 0)
  assert_eq(solved.issues, [])
  assert_true(
    (@moonwatt.net_voltage(solved.nets, "OUT").unwrap() - 2.5).abs() < 1.0e-9,
  )
  assert_true((solved.branches[0].amps.unwrap() - 0.0025).abs() < 1.0e-9)
  let replaced = [parts[0], { ..parts[1], value: 3000, }]
  assert_true(
    (@moonwatt.net_voltage(
      @moonwatt.solve_electrical(replaced, sources, [], 0).nets,
      "OUT",
    ).unwrap() -
    3.75).abs() <
    1.0e-9,
  )
  let removed = @moonwatt.solve_electrical([parts[0]], sources, [], 0)
  assert_eq(@moonwatt.net_voltage(removed.nets, "OUT"), Some(5))
}

///|
test "floating networks remain unknown and conflicting sources fail" {
  let parts : Array[@moonwatt.ElectricalPart] = [
    { id: "R", a: "A", b: "B", kind: "resistor", value: 1000, },
  ]
  let result = @moonwatt.solve_electrical(
    parts,
    [{ net: "GND", volts: Some(0), }],
    [],
    0,
  )
  assert_eq(@moonwatt.net_voltage(result.nets, "A"), None)
  assert_eq(result.branches[0].amps, None)
  let bad = @moonwatt.solve_electrical(
    parts,
    [{ net: "A", volts: Some(0), }, { net: "A", volts: Some(5), }],
    [],
    0,
  )
  assert_true(!bad.issues.is_empty())
}

///|
test "RC transient charges then discharges with the backward Euler solution" {
  let parts : Array[@moonwatt.ElectricalPart] = [
    { id: "R", a: "V", b: "OUT", kind: "resistor", value: 1000, },
    { id: "C", a: "OUT", b: "GND", kind: "capacitor", value: 1.0e-6, },
  ]
  let sources : Array[@moonwatt.NetReading] = [
    { net: "V", volts: Some(5), },
    { net: "GND", volts: Some(0), },
  ]
  let first = @moonwatt.solve_electrical(parts, sources, [], 0.001)
  assert_true(
    (@moonwatt.net_voltage(first.nets, "OUT").unwrap() - 2.5).abs() < 1.0e-9,
  )
  let second = @moonwatt.solve_electrical(parts, sources, first.nets, 0.001)
  assert_true(
    (@moonwatt.net_voltage(second.nets, "OUT").unwrap() - 3.75).abs() < 1.0e-9,
  )
  let off = @moonwatt.solve_electrical(
    parts,
    [{ net: "V", volts: Some(0), }, { net: "GND", volts: Some(0), }],
    second.nets,
    0.001,
  )
  assert_true(
    (@moonwatt.net_voltage(off.nets, "OUT").unwrap() - 1.875).abs() < 1.0e-9,
  )
  assert_true((off.branches[1].amps.unwrap() + 0.001875).abs() < 1.0e-9)
}

///|
test "component values and original PCB nets are available" {
  assert_eq(@moonwatt.electrical_value("4K7", "resistor"), Some(4700))
  assert_true(
    (@moonwatt.electrical_value("100nF", "capacitor").unwrap() - 1.0e-7).abs() <
    1.0e-15,
  )
  assert_eq(@moonwatt.electrical_value("NC", "resistor"), None)
  let header = @moonwatt.hardware_component("P26").unwrap()
  assert_eq(header.pins.length(), 40)
  assert_eq(header.pins[0].net, "VCC_3V3")
  assert_true(@moonwatt.hardware_net_members("VCC_3V3").contains("P26"))
}

///|
test "shorting fixed supply rails is reported instead of a fabricated safe reading" {
  let short : @moonwatt.ElectricalPart = {
    id: "J",
    a: "V",
    b: "GND",
    kind: "resistor",
    value: 0,
  }
  let result = @moonwatt.solve_electrical(
    [short],
    [{ net: "V", volts: Some(3.3), }, { net: "GND", volts: Some(0), }],
    [],
    0,
  )
  assert_true(!result.issues.is_empty())
  assert_eq(@moonwatt.net_voltage(result.nets, "V"), None)
  let chain = [{ ..short, b: "MID", }, { ..short, id: "J2", a: "MID", }]
  let chained = @moonwatt.solve_electrical(
    chain,
    [{ net: "V", volts: Some(3.3), }, { net: "GND", volts: Some(0), }],
    [],
    0,
  )
  assert_true(!chained.issues.is_empty())
  assert_eq(@moonwatt.net_voltage(chained.nets, "V"), None)
}

///|
test "actual R81 and C20 source components form a measurable RC network" {
  let source = @moonwatt.hardware_electrical_parts([])
  let parts = source.filter(p => p.id == "R81" || p.id == "C20")
  assert_eq(parts.length(), 2)
  parts.push({
    id: "J",
    a: "GPIO4_C2--GPIO4_B7--HDMI_SCL",
    b: "SARADC_VIN1_RECOVERY",
    kind: "resistor",
    value: 0,
  })
  let sources : Array[@moonwatt.NetReading] = [
    { net: "VCC_3V3", volts: Some(3.3), },
    { net: "GND", volts: Some(0), },
  ]
  let result = @moonwatt.solve_electrical(parts, sources, [], 0.001)
  assert_true(
    (@moonwatt.net_voltage(result.nets, "SARADC_VIN1_RECOVERY").unwrap() - 1.65).abs() <
    0.000001,
  )
  assert_true(result.branches[0].amps is Some(_))
}

///|
test "bench resistor wiring participates in nodal analysis" {
  let nodes : Array[@moonwatt.Node] = [
    { id: "uno", kind: "uno", },
    { id: "r1", kind: "resistor", },
    { id: "r2", kind: "resistor", },
  ]
  let wires : Array[@moonwatt.Wire] = [
    { a: "r1.B", b: "r2.A", },
    { a: "r2.B", b: "uno.GND", },
  ]
  let parts = @moonwatt.bench_electrical_parts(nodes, wires, [])
  let result = @moonwatt.solve_electrical(
    parts,
    [{ net: "r1.A", volts: Some(5), }, { net: "GND", volts: Some(0), }],
    [],
    0,
  )
  assert_eq(result.issues, [])
  assert_true(
    (@moonwatt.net_voltage(result.nets, "r1.B").unwrap() - 2.5).abs() < 0.00001,
  )
}
