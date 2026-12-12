///|
test "100 ns grounded capacitor step converges and a new time window preserves the time constant" {
  let parts : Array[@lab.ElectricalPart] = [
    { id: "R", a: "rail", b: "probe", kind: "resistor", value: 1000, },
    { id: "C", a: "ground", b: "probe", kind: "capacitor", value: 1.0e-10, },
  ]
  let sources : Array[@lab.NetReading] = [
    { net: "ground", volts: Some(0.0), },
    { net: "rail", volts: Some(3.3), },
  ]
  let mut error = 1.0
  for scale in ["1", "10", "100"] {
    let settings = Map([("node-resolution", scale), ("node-window", "5")])
    let r = rc_response(parts, sources, settings)
    assert_eq(time_label(pn(r, "tau")), "100 ns")
    assert_true((pn(r, "analytic") - 2.08599784413424).abs() < 1.0e-9)
    if scale == "1" {
      assert_true((pn(r, "at_tau") - 1.65).abs() < 1.0e-9)
    }
    assert_true(pn(r, "error_volts") < error)
    error = pn(r, "error_volts")
    settings["node-window"] = "1"
    assert_eq(
      pn(rc_response(parts, sources, settings), "at_tau"),
      pn(r, "at_tau"),
    )
  }
  assert_true(error < 0.007)
  assert_true(rc_response(parts, [sources[1]], Map([])) == @json.null)
}

///|
test "changing RC sampling interval resets the trace and leaves the millisecond default" {
  let base = initial()
  let stepped = update(Hardware("step", ""), base)
  assert_eq(stepped.hardware_time, 0.001)
  let changed = update(Hardware("interval", "1 ns"), stepped)
  assert_eq(changed.hardware_time, 0.0)
  assert_true(
    changed.hardware_samples.is_empty() &&
    changed.hardware_report.nets.is_empty(),
  )
  let fast = update(Hardware("step", ""), changed)
  assert_eq(fast.hardware_time, 1.0e-9)
  assert_eq(time_label(fast.hardware_time), "1 ns")
}
