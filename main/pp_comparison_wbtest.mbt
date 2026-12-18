///|
test "switch studies, select a photo site and follow a device requirement without adding wiring" {
  let start = pcb_initial().device_session("pp002111", "circuit")
  let h6 = send_desk(start, Field("pp-compare", "H6"))
  assert_eq(h6.reference, "U2")
  assert_true(pp_case(h6) is None)
  let pmic = send_desk(h6, Field("pp-compare", "F3"))
  let turned = send_desk(pmic, Field("pp-fit", "SE"))
  let land = send_desk(turned, Field("desk-pin", "E12"))
  assert_eq(land.desk.pp.fit().pins[0].land, land.desk.pin)
  let back = send_desk(land, Action("pp-locate"))
  assert_eq(
    (back.desk.page, back.desk.side, back.desk.pp.mode),
    ("copper", "back", "F3"),
  )
  let ports = send_desk(back, Field("pp-compare", "Ports"))
  let changed = send_desk(ports, Field("pp-source-corner", "SE"))
  let mcu = send_desk(changed, Field("pp-bundle", "MCU USART1"))
  let region = send_desk(mcu, Field("pp-group", "J2"))
  assert_eq(
    (region.reference, pp_pin(region), region.desk.pp.mode),
    ("J2", "", "Ports"),
  )
  let contact = send_desk(region, Field("desk-part", "J2:B3"))
  assert_eq(contact.desk.pp.mode, "Ports")
  assert_eq(contact.desk.pp.at_corner("U5"), "SE")
  assert_eq(contact.desk.pp.corner, "")
  assert_eq(contact.desk.pp.signals().chip, "U4")
  assert_true(
    pp_case(contact) is None &&
    contact.desk_net() == "" &&
    contact.circuit.probe == "",
  )
  let hidden = send_desk(contact, Field("pp-mode", "verified"))
  assert_true(!hidden.desk.pp.comparing() && pp_case(hidden) is None)
  let rails = send_desk(hidden, Field("pp-compare", "Rails"))
  let pll = send_desk(rails, Field("pp-route", "U5.VDDPLL"))
  assert_eq(
    (pp_pin(pll), pll.desk.pp.mode, pll.desk.pp.corner),
    ("10", "pins", "SE"),
  )
  assert_true(pll.desk_net() == "" && pll.circuit.probe == "")
  let review = send_desk(pll, Field("pp-compare", "Rails"))
  assert_true(review.pp_visible_estimate() is None)
  let core = send_desk(review, Field("pp-route", "U1.CORE-BRAM"))
  let bram = send_desk(core, Field("desk-part", "U1:N13"))
  assert_eq(pp_case(bram).unwrap().id, "U1.CORE-BRAM")
  assert_eq(bram.pp_visible_estimate().unwrap().number, "N13")
}
