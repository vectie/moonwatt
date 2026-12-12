///|
test "ELF picks use a recognized digest, never an ECB or different file" {
  let m = pcb_lab_entry("P26", "8")
  assert_eq(m.net, "UART6--UART9--TX")
  assert_eq(m.lab_pin, "8")
  let (other, _) = pcb_after_load(
    { ..m, catalog: { "source": { "sha256": "different" } }, },
    pcb_test_emit(),
  )
  assert_false(other.busy)
  assert_eq(other.lab_pin, "")
  assert_eq(pcb_lab_entry("ECB.core.U8", "8").lab_pin, "")
}

///|
test "isolated resistor uses the lab solver and distinguishes floating from low" {
  let s = Study::new()
  let high = pcb_resistor(s, "10K").unwrap()
  guard @lab.net_voltage(high.nets, "node") is Some(v) else { fail("missing") }
  assert_true((v - 3.3).abs() < 0.00001)
  let low = pcb_resistor({ ..s, load: "low", }, "10K").unwrap()
  assert_true((low.branches[0].amps.unwrap().abs() - 0.00033).abs() < 1.0e-10)
  let removed = pcb_resistor({ ..s, load: "removed", }, "10K").unwrap()
  assert_true(@lab.net_voltage(removed.nets, "node") is None)
  assert_true(pcb_resistor({ ..s, resistance: "bad", }, "10K") is None)
}
