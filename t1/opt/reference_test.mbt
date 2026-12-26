///|
test "clipped coverage includes horizontal sides, repeated vertices and cuts" {
  let index = @opt.FillIndex::new(
    "M0 0 4000 0 4000 500 4000 1500 6000 1500 6000 500 4000 500 4000 0 10000 0 10000 2000 0 2000Z",
  )
  for
    (a, b, c, d, expected) in [
      (0, 1000, 10000, 1000, 2.0),
      (5000, 0, 5000, 2000, 1.0),
      (4000, 0, 6000, 2000, 2.0.sqrt()),
      (3000, 0, 3000, 2000, 0.0),
      (3990, 1000, 4003, 1000, 0.003),
      (1000, 1000, 1000, 1000, 0.0),
    ] {
    for
      t in [trace("RX1", "F.Cu", a, b, c, d), trace("RX1", "F.Cu", c, d, a, b)] {
      assert_true((index.uncovered(t) - expected).abs() < 0.0000001)
    }
  }
}

///|
test "an unsampled clearance remains visible in centreline intersections" {
  let d = "M0 0 490 0 490 100 490 800 493 800 493 100 490 100 490 0 1000 0 1000 1000 0 1000Z"
  let line = trace("RX1", "B.Cu", 0, 400, 1000, 400)
  assert_eq(@opt.coverage([line], d, d, pitch_um=10).uncovered_mm, 0.0)
  assert_true(
    (@opt.FillIndex::new(d).uncovered(line) - 0.003).abs() < 0.0000001,
  )
}
