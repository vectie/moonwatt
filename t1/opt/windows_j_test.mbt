///|
test "U23 mask and stencil retain separate chamfered openings around thermal vias" {
  for paste in [false, true] {
    let windows = @opt.ep_windows(paste)
    assert_eq(windows.length(), 16)
    let mut twice = 0
    for opening in windows {
      assert_eq(opening.length(), 8)
      for i, a in opening {
        let b = opening[(i + 1) % 8]
        twice += a.0 * b.1 - a.1 * b.0
        assert_true(a.0.abs() <= 2325 && a.1.abs() <= 2325)
      }
    }
    assert_eq(twice / 2, if paste { 14000000 } else { 15640000 })
  }
}
