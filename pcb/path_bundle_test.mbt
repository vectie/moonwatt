///|
test "a bundle witnesses connected copper and retains an unconnected pair without inventing a track" {
  let c = copper_fixture(
    (
      #|(footprint "J" (at 10 12) (layer "F.Cu") (property "Reference" "J1")
      #| (pad "1" smd rect (at 0 0) (size 0.5 0.5) (layers "F.Cu") (net "N"))
      #| (pad "2" smd rect (at 3 0) (size 0.5 0.5) (layers "F.Cu") (net "N"))
      #| (pad "3" smd rect (at 6 0) (size 0.5 0.5) (layers "F.Cu") (net "N")))
      #|(segment (start 10 12) (end 13 12) (width 0.2) (layer "F.Cu") (net "N"))
    ),
  )
  let report = c.path_bundle([
    ("N", "J1:1", "J1:2"),
    ("N", "J1:1", "J1:3"),
    ("N", "J1:2", "J1:1"),
  ])
  guard report
    is {
      "paths": {
        "J1:1>J1:2": Array(fwd),
        "J1:2>J1:1": Array(back),
        "J1:1>J1:3": [],
        ..
      },
      "pads": { "J1:2": { "x": 13, "y": 12, .. }, .. },
      "geometry": Object(pieces),
      ..
    } else {
    fail("invalid bundle")
  }
  assert_eq(fwd.length(), 3)
  assert_eq(fwd, back.rev())
  assert_eq(pieces.length(), 3)
}

///|
test "a repeated pad number cannot choose an arbitrary probe location" {
  let c = copper_fixture(
    (
      #|(footprint "J" (at 0 0) (layer "F.Cu") (property "Reference" "J1")
      #| (pad "1" smd rect (at 0 0) (size 0.5 0.5) (layers "F.Cu") (net "N"))
      #| (pad "1" smd rect (at 1 0) (size 0.5 0.5) (layers "F.Cu") (net "N"))
      #| (pad "2" smd rect (at 2 0) (size 0.5 0.5) (layers "F.Cu") (net "N")))
    ),
  )
  assert_true(
    (Some(c.path_bundle([("N", "J1:1", "J1:2")])) catch { _ => None }) is None,
  )
}
