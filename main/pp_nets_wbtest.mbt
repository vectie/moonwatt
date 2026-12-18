///|
test "pin map follows a candidate across views and hides hypotheses in verified mode" {
  let start = pcb_initial().device_session("pp002111", "copper")
  let rail = send_desk(start, Field("desk-part", "U5:21"))
  assert_eq(pp_case(rail).unwrap().id, "U5.CORE")
  let peer = send_desk(rail, Field("desk-part", "U5:50"))
  assert_eq(pp_case(peer).unwrap().id, "U5.CORE")
  let sheet = send_desk(peer, Field("desk-page", "circuit"))
  assert_eq(pp_pin(sheet), "50")
  let only = send_desk(sheet, Field("pp-mode", "verified"))
  assert_true(pp_case(only) is None)
  assert_eq(send_desk(only, Field("pp-route", "U6.CLK")).reference, "U5")
  let hidden = send_desk(only, Field("desk-page", "copper"))
  assert_true(pp_case(hidden) is None && hidden.pp_visible_estimate() is None)
  let resumed = send_desk(hidden, Field("pp-mode", "pins"))
  assert_eq(pp_case(resumed).unwrap().id, "U5.CORE")
  assert_eq(resumed.pp_visible_estimate().unwrap().number, "50")
  let storage = send_desk(resumed, Field("pp-route", "U6.CLK"))
  assert_eq((storage.desk.side, pp_pin(storage)), ("back", "M6"))
  let host = send_desk(storage, Field("desk-part", "U2"))
  assert_eq(pp_case(host).unwrap().id, "U6.CLK")
  assert_eq(pp_pin(host), "")
  let contact = send_desk(host, Field("desk-part", "J2:B3"))
  assert_eq(pp_case(contact).unwrap().group, "Test pair")
  let open = send_desk(contact, Field("desk-pin", "A3"))
  assert_true(pp_case(open) is None)
  assert_eq(open.desk_title(), "J2:A3")
  assert_true(
    !open.loaded &&
    !open.has_catalog() &&
    open.desk_net() == "" &&
    open.circuit.probe == "",
  )
}

///|
test "every reference candidate can be chosen and never acquires a simulation pin" {
  let start = pcb_initial().device_session("pp002111", "circuit")
  for n in pp_cases {
    let next = start.pp_route(n.id)
    assert_eq(pp_case(next).unwrap().id, n.id)
    assert_eq(next.reference, n.ends[0].owner)
    assert_eq(pp_pin(next), n.ends[0].pin)
    assert_true(
      next.desk_net() == "" && next.net == "" && next.circuit.probe == "",
    )
  }
}

///|
test "opposite-face rail checks keep separate orientation choices" {
  let start = pcb_initial().device_session("pp002111", "copper")
  let tie = start.pp_route("DRAM.VDD2")
  let turned = send_desk(tie, Field("pp-corner", "NE"))
  let other = send_desk(turned, Field("desk-part", "U7:A4"))
  assert_eq(pp_case(other).unwrap().id, "DRAM.VDD2")
  assert_eq(other.desk.pp.at_corner("U3"), "NE")
  assert_eq(other.desk.pp.corner, "SW")
  assert_eq(other.pp_select("U3", "AB4").desk.pp.corner, "NE")
  let unrelated = other.pp_select("U7", "A3")
  assert_eq(pp_case(unrelated).unwrap().id, "U7.VSS")
}
