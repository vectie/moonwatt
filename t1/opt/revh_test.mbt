///|
test "H packs nine separate power regions between the adjacent ground layers" {
  let zones = @opt.h_planes()
  assert_eq(zones.length(), 11)
  assert_eq(zones.map(z => z.net), [
    "GND", "GND", "SOM12", "CTRL12", "VIO", "FP33", "AUX5", "RT5", "FP10", "FP18",
    "LOGIC33",
  ])
  assert_eq(zones[0].layer, "In1.Cu")
  assert_eq(zones[1].layer, "In4.Cu")
  assert_true(
    zones[0].polygon == zones[1].polygon &&
    zones[0].polygon == @opt.d_planes()[0].polygon,
  )
  for z in zones {
    assert_true(
      z.polygon.all(p => {
        p.0 >= 500 && p.0 <= 121500 && p.1 >= 500 && p.1 <= 112500
      }),
    )
    if z.net != "GND" {
      assert_true(["In2.Cu", "In3.Cu"].contains(z.layer))
    }
  }
  assert_eq(@opt.d_planes()[1].layer, "In6.Cu")
}

///|
test "H differentiates plated annulus clearance from circular drill intrusion" {
  let ps = @opt.rev_g()
  let fp = ps.iter().find_first(p => p.id == "U22").unwrap()
  let a = fp.pads[0]
  let v : @t1.Track = {
    net: "OBS_TICK",
    layer: "via",
    x: a.x - 510,
    y: a.y,
    u: a.x - 510,
    v: a.y,
    width: 400,
  }
  assert_true(@opt.fixed_conflicts([fp], [v], 400).is_empty())
  let conflicts = @opt.fixed_conflicts([fp], [v], 450)
  assert_eq(conflicts.length(), 1)
  assert_eq((conflicts[0].pad, conflicts[0].gap_um), ("U22:A1", 75))
  assert_true(@opt.ball_holes(fp, [v]).is_empty())
  assert_true(@opt.ball_holes(fp, [{ ..v, x: a.x - 310, }]).is_empty())
  assert_true(@opt.ball_holes(fp, [{ ..v, x: a.x - 309, }]).contains("A1"))
  assert_true(
    @opt.fixed_conflicts([fp], [{ ..v, net: "GND", }], 450).is_empty(),
  )
  assert_true(
    @opt.fixed_conflicts([fp], [{ ..v, layer: "F.Cu", }], 450).is_empty(),
  )
}

///|
test "G8 section audit cannot count a void or sum disconnected spans" {
  assert_eq(
    @opt.fp18_sections("M82000 14000 85000 14000 85000 16000 82000 16000Z"),
    850,
  )
  assert_eq(
    @opt.fp18_sections("M82000 14000 83000 14000 83000 16000 82000 16000Z"),
    0,
  )
  assert_eq(
    @opt.fp18_sections(
      "M82000 14000 85000 14000 85000 16000 82000 16000 82000 15000 84500 15000 84500 14800 82000 14800Z",
    ),
    350,
  )
}
