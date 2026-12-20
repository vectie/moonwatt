///|
test "strip sheet resistance agrees with the number of squares" {
  let d = "M0 0 1000 0 1000 200 0 200Z"
  let contacts = [[(50, 100)], [(950, 100)]]
  let a = @opt.reduce_sheet(d, (0, 0, 1000, 200), contacts, 100, 100)
  assert_eq(a.area_mm2, 0.2)
  assert_eq(a.links.length(), 1)
  assert_true((a.links[0].2 - 2.0 / 9).abs() < 1.0e-9)
  let b = @opt.reduce_sheet(d, (0, 0, 1000, 200), contacts.rev(), 100, 100)
  assert_true((a.links[0].2 - b.links[0].2).abs() < 1.0e-9)
}

///|
test "a grounded middle terminal screens the outer terminals" {
  let a = @opt.reduce_sheet(
    "M0 0 500 0 500 200 0 200Z",
    (0, 0, 500, 200),
    [[(50, 100)], [(250, 100)], [(450, 100)]],
    100,
    100,
  )
  assert_eq(a.links, [(0, 1, 1.0), (1, 2, 1.0)])
  let b = @opt.reduce_sheet(
    "M0 0 200 0 200 200 0 200Z",
    (0, 0, 200, 200),
    [[(50, 100)], [(150, 100)]],
    100,
    100,
  )
  assert_eq(b.links, [(0, 1, 2.0)])
}

///|
test "refuse to assign a via in a void to nearby copper" {
  let value = Some(
    @opt.reduce_sheet(
      "M0 0 1000 0 1000 200 0 200Z",
      (0, 0, 1000, 400),
      [[(50, 100)], [(950, 350)]],
      100,
      100,
    ),
  ) catch {
    _ => None
  }
  assert_true(value is None)
}
