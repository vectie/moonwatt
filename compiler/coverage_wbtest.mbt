///|
test "Copper lengths account for repeated, reversed, nested and touching lines" {
  let base : @t1.Track = {
    net: "RF_OUT",
    layer: "F.Cu",
    x: -1000,
    y: 500,
    u: 1000,
    v: 500,
    width: 120,
  }
  let reverse = { ..base, x: 1000, u: -1000, }
  let input = [
    base,
    reverse,
    base,
    { ..base, x: 0, u: 400, width: 200, },
    { ..base, x: 500, u: 1500, },
    { ..base, x: 1500, u: 3000, },
    { ..base, x: 5000, u: 6000, },
    { ..base, x: 500, u: 500, },
    { ..base, layer: "via", },
  ]
  let c = route_coverage(input)
  assert_eq(c.duplicate_records, 2)
  assert_eq(c.unique_mm, 5.0)
  assert_true((c.overlap_mm - 4.9).abs() < 0.000001)
  assert_eq(c.by_net["RF_OUT"], 5.0)
  assert_eq(route_coverage([]).unique_mm, 0.0)
}

///|
test "Centreline union separates layers, offsets, intersections and other nets" {
  let t : @t1.Track = {
    net: "P",
    layer: "F.Cu",
    x: 0,
    y: 0,
    u: 3000,
    v: 4000,
    width: 155,
  }
  let points = [
    t,
    { ..t, x: 4500, y: 6000, u: 1500, v: 2000, },
    { ..t, x: 1, u: 3001, },
    { ..t, layer: "B.Cu", },
    { ..t, net: "N", },
    { ..t, x: 1500, u: 1500, },
    { ..t, x: 1500, u: 1500, y: 3000, v: 1000, },
  ]
  for ts in [points, points.rev()] {
    let c = route_coverage(ts)
    assert_eq(c.duplicate_records, 0)
    assert_eq(c.by_net["N"], 5.0)
    assert_eq(c.by_net["P"], 21.5)
    assert_eq(c.unique_mm, 26.5)
    assert_eq(c.overlap_mm, 4.5)
  }
}
