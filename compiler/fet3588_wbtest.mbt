///|
test "FET3588-C tables cover all connector contacts without inventing ball, anchor or net assignments" {
  assert_eq(fet_pins.length(), 400)
  let balls = Set([])
  for port in ["P1", "P2", "P3", "P4"] {
    for i in 1..<=100 {
      let p = fet_contact(port + ":" + i.to_string()).unwrap()
      assert_true(p.signal != "")
      assert_true(["", "1.8V", "3.3V"].contains(p.voltage))
      if p.ball != "" {
        assert_false(balls.contains(p.ball))
        balls.insert(p.ball)
      }
    }
    assert_true(fet_contact(port + ":101") is None)
  }
  assert_true(
    fet_idle("P1:4", "", "")
    is Some({ signal: "HDMI_RX_CLKN", ball: "AF5", .. }),
  )
  assert_true(fet_idle("P1:4", "ELF", "") is None)
  assert_true(fet_idle("P1:4", "", "GND") is None)
  assert_true(
    fet_contact("P3:88") is Some({ signal: "PWRON_L", ball: "", voltage: "", }),
  )
  assert_true(
    fet_contact("P1:32") is Some({ signal: "SARADC_VIN2", voltage: "1.8V", .. }),
  )
  assert_true(fet_contact("P2:83") is Some({ signal: "PCIE20_2_REFCLKP", .. }))
  assert_true(
    fet_contact("P4:98") is Some({ signal: "MIPI_CSI0_RX_CLK1N", .. }),
  )
  assert_true(fet_contact("P4:100") is Some({ signal: "GND", .. }))
  assert_true(fet_contact("P3:100") is Some({ signal: "VCC_DCIN", .. }))
  assert_true(fet_contact("J1:4") is None)
}
