///|
test "sheet retains repeated terminal offsets and separate drill contours" {
  let body =
    #|(gr_rect (start 0 0) (end 8 6) (layer "Edge.Cuts"))
    #|(footprint "J" (at 0 0) (layer "F.Cu") (property "Reference" "J1")
    #| (pad "1" smd rect (at 1 2) (size 1 1) (layers "F.Cu") (net "S"))
    #| (pad "1" smd rect (at 3 2) (size 1 1) (layers "F.Cu") (net "S")))
    #|(via (at 3 4) (size 0.6) (drill 0.3) (layers "F.Cu" "B.Cu") (net "S"))
  let c = copper_fixture(body)
  let sheet = c.inspection_sheet()
  guard sheet is { "regions": Array(regions), "outline": String(edge), .. } else {
    fail("Missing drawing")
  }
  assert_true(edge.has_prefix("M0 0H8V6"))
  let mut pads = 0
  let mut vias = 0
  let offsets : Set[Int32] = Set([])
  for row in regions {
    match row {
      {
        "kind": "pad",
        "pin": "1",
        "ref": "J1",
        "offset": Number(offset, ..),
        "layer": "F.Cu",
        ..
      } => {
        offsets.insert(offset.to_int())
        pads += 1
      }
      { "kind": "via", "d": String(d), .. } => {
        assert_eq(d.split("M").to_array().length(), 3)
        vias += 1
      }
      _ => fail("Unexpected region")
    }
  }
  assert_eq((pads, offsets.length(), vias), (2, 2, 4))
}

///|
test "sheet preserves true centerline width and does not invent a same-net link" {
  let body =
    #|(segment (start 1 2) (end 5 7) (width 0.16) (layer "B.Cu") (net "A"))
    #|(segment (start 3 4) (end 7 1) (width 0.27) (layer "F.Cu") (net "A"))
  let c = copper_fixture(body)
  let sheet = c.inspection_sheet()
  guard sheet is { "regions": Array(regions), .. } else {
    fail("Missing drawing")
  }
  assert_eq(regions.length(), 2)
  assert_true(
    regions.any(r => {
      r
      is { "x": 1, "y": 2, "u": 5, "v": 7, "width": 0.16, "layer": "B.Cu", .. }
    }),
  )
  assert_true(
    regions.any(r => r is { "net": "A", "width": 0.27, "layer": "F.Cu", .. }),
  )
}
