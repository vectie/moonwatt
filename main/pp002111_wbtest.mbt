///|
test "photo selections survive all three pages without a source, probe or robot catalog" {
  let (opened, w) = desk_fixture()
  let elf = read_desk_selection(opened, w)
  assert_true(elf.loaded && elf.desk_net() != "" && !elf.busy)
  let pp = send_desk(elf, Field("desk-board", "pp002111"))
  assert_true(pp.has_board() && pp.is_pp() && !pp.loaded && !pp.has_catalog())
  assert_true(pp.catalog_parts().is_empty() && pp.desk_parts().is_empty())
  assert_eq(pp.desk_title(), "U1")
  let mut page = send_desk(pp, Field("desk-part", "F1:P8"))
  for view in ["copper", "circuit", "board"] {
    page = send_desk(page, Field("desk-page", view))
    assert_eq(page.desk_title(), "F1:P8")
    assert_eq(page.desk.page, view)
    assert_true(!page.busy && page.desk_net() == "" && page.circuit.probe == "")
  }
  let same = send_desk(page, Field("desk-part", "U1:AG27"))
  assert_eq(same.desk_title(), "F1:P8")
  let back = send_desk(page, Field("desk-camera", "bottom"))
  assert_eq(back.desk.side, "back")
  assert_eq(send_desk(back, Field("desk-camera", "iso")).desk.side, "back")
  let focused = send_desk(back, Field("desk-camera", "component"))
  let front = send_desk(focused, Field("desk-part", "U4"))
  assert_eq(front.desk.side, "front")
  assert_eq(front.desk.camera, "component")
  let other = send_desk(front, Field("desk-board", "prx100"))
  assert_true(other.has_catalog() && !other.is_pp())
  assert_eq(other.desk_title(), "PRX100.U7:L17")
  assert_eq(
    send_desk(other, Field("desk-part", "F1:P8")).desk_title(),
    other.desk_title(),
  )
}

///|
test "matching either original image changes only the reference face and local overlay" {
  let m = { ..pcb_initial(), desk: BoardDesk::new("copper"), }
  let pp = m.desk_open("pp002111", pcb_test_emit()).0
  let selected = send_desk(pp, Field("pp-group", "F1"))
  assert_true(selected.desk.pp.detail)
  let lane = send_desk(
    send_desk(selected, Action("pp-opposite")),
    Field("desk-pin", "P8"),
  )
  assert_true(lane.desk.pp.opposite)
  let front = desk_reply(lane, {
    "command": "pp-photo",
    "source": @pp.photo_hash(false),
    "url": "blob:front",
  })
  assert_eq(front.desk_title(), "F1:P8")
  assert_true(front.desk.pp.overlay)
  let back = desk_reply(front, {
    "command": "pp-photo",
    "source": @pp.photo_hash(true),
    "url": "blob:back",
  })
  assert_eq(back.desk_title(), "F3")
  assert_eq(back.desk.pp.front, "blob:front")
  assert_eq(back.desk.pp.back, "blob:back")
  assert_eq(send_desk(back, Field("desk-pin", "S4")).desk_title(), "F3:S4")
  let changed = send_desk(back, Field("desk-board", "s3"))
  assert_true(
    !changed.is_pp() &&
    changed.desk.pp.front == "" &&
    changed.desk.pp.back == "",
  )
}
