///|
test "reference meshes and local contacts occupy the correct faces without electrical nets" {
  let model = photo_reference()
  run(model, "updateWorldMatrix", [v(true), v(true)])
  let info = data(model)
  let components = p(info, "components")
  for part in @pp.parts {
    let object = p(components, part.id)
    assert_true(present(object))
    assert_eq(s(data(object), "component"), part.id)
    assert_eq(n(position(object), "y") < 0, part.back)
    for pad in @pp.pads(part) {
      let point = c(info, "padPosition", [v(part.id + ":" + pad.id)])
      let (x, z) = pp_at(part.back, (pad.x, pad.y))
      assert_true(
        present(point) &&
        (n(point, "x") - x).abs() < 0.00001 &&
        (n(point, "z") - z).abs() < 0.00001,
      )
      assert_eq(n(point, "y") < 0, part.back)
    }
  }
  assert_true(!present(c(info, "padPosition", [v("U1:A1")])))
  assert_true(items(c(info, "netPads", [v("eMMC")])).is_empty())
}
