///|
test "probe guide keeps both local images, view and measurements separate from the pin map" {
  let start = pcb_initial().device_session("pp002111", "circuit")
  let usb = start.pp_route("U5.USBDM")
  assert_eq(pp_suggest(usb), "U11")
  let guide = send_desk(usb, Field("pp-check", "H01"))
  let front = guide.pp_attach({
    "source": @pp.photo_hash(false),
    "url": "blob:front",
  })
  let both = front.pp_attach({
    "source": @pp.photo_hash(true),
    "url": "blob:back",
  })
  assert_eq(
    (both.desk.pp.front, both.desk.pp.back),
    ("blob:front", "blob:back"),
  )
  let copper = send_desk(both, Action("pp-locate"))
  assert_eq(
    (copper.desk.page, copper.desk.pp.mode, copper.desk.pp.guide.key),
    ("copper", "probe", "H01"),
  )
  assert_eq(copper.reference, "U5")
  assert_true(pp_case(copper) is None && copper.pp_visible_estimate() is None)
  let zoom = send_desk(copper, Field("pp-probe-zoom", "Region"))
  let a = send_desk(zoom, Field("pp-a", "R.S1"))
  let b = send_desk(a, Field("pp-b", "J1:C7"))
  let p = b.desk.pp.guide.pair()
  assert_eq((p.id, p.a, p.b), ("Custom", "R.S1", "J1:C7"))
  assert_true(p.related.is_empty())
  assert_true(send_desk(b, Field("pp-b", p.a)).desk.pp.guide.pair() == p)
  let reset = send_desk(b, Field("pp-check", "H01"))
  assert_eq(reset.desk.pp.guide.pair().id, "H01")
  assert_eq(reset.desk.pp.guide.zoom, "Region")
  let only = send_desk(reset, Field("pp-mode", "verified"))
  assert_true(!only.desk.pp.comparing() && pp_case(only) is None)
  assert_true(only.circuit.probe == "" && only.desk_net() == "")
  assert_eq(
    pp_case(send_desk(only, Field("pp-mode", "pins"))).unwrap().id,
    "U5.USBDM",
  )
}

///|
test "connector study opens the first check for its selected window or the local tail" {
  let start = pcb_initial().device_session("pp002111", "copper")
  let ports = send_desk(start, Field("pp-compare", "Ports"))
  let group = send_desk(ports, Field("pp-bundle", "Upstream USB"))
  let selected = send_desk(group, Field("pp-group", "J2"))
  let key = pp_suggest(selected)
  let pair = @pp.probe_pair(key).unwrap()
  assert_true(
    pair.area == "Cable" && pair.a == "U5.W11" && pair.b.has_prefix("J2:"),
  )
  let other = send_desk(selected, Field("pp-source-corner", "SE"))
  assert_eq(@pp.probe_pair(pp_suggest(other)).unwrap().area, "Ports")
  let land = send_desk(selected, Field("desk-part", "J2:A5"))
  assert_eq(pp_suggest(land), "J2.A5")
  for p in @pp.probe_pairs {
    let model = send_desk(start, Field("pp-check", p.id))
    assert_true(model.desk.pp.guide.pair() == p)
    assert_true(
      pp_case(model) is None &&
      model.desk_net() == "" &&
      model.circuit.probe == "",
    )
  }
}
