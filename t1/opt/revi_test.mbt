///|
test "I 0.45 lands keep their 0.20 drill and H ground stack" {
  assert_eq([350, 400, 450, 500].map(@opt.via_drill), [150, 200, 200, 250])
  let i = @opt.i_planes()
  let h = @opt.h_planes()
  assert_eq(i.length(), 11)
  for j, z in i {
    assert_eq((z.net, z.layer), (h[j].net, h[j].layer))
    if z.net == "FP10" || z.net == "FP18" {
      assert_true(z.polygon != h[j].polygon)
    } else {
      assert_true(z == h[j])
    }
  }
}

///|
test "I section scans include cutouts and preserve the H window" {
  assert_eq(
    @opt.fp10_feed("M55000 33000 80000 33000 80000 36000 55000 36000Z"),
    25000,
  )
  assert_eq(
    @opt.fp10_feed(
      "M55000 33000 80000 33000 80000 36000 70000 36000 70000 34000 69000 34000 69000 36000 55000 36000Z",
    ),
    24000,
  )
  let path = "M82000 14300 85000 14300 85000 15550 82000 15550Z"
  assert_eq(@opt.fp18_sections(path), 850)
  assert_eq(@opt.fp18_sections(path, top=14300, bottom=15550), 1250)
}

///|
test "I supply review rejects missing direct FP10 feeds and absent ground copper" {
  let parts = @opt.rev_g()
  assert_true((Some(@opt.core_returns(parts, [])) catch { _ => None }) is None)
  let hole : @t1.Track = {
    net: "FP10",
    layer: "via",
    x: 1000,
    y: 1000,
    u: 1000,
    v: 1000,
    width: 450,
  }
  let r : @opt.CoreReturn = {
    ball: "F11",
    supply: hole,
    ground: { x: 1000, y: 1000, gx: 2000, gy: 1000, mm: 1.0, },
  }
  let good = "M0 0 3000 0 3000 3000 0 3000Z"
  let bad = "M0 0 1500 0 1500 1500 0 1500Z"
  @opt.check_core_pours([r], good, good, good)
  assert_true(
    (Some(@opt.check_core_pours([r], good, good, bad)) catch { _ => None })
    is None,
  )
}
