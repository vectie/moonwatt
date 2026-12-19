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

///|
test "a ground projection measures the union of overlapping fills, excludes other nets and counts one barrel per reference layer" {
  let c = copper_fixture(
    (
      #|(footprint "J" (at 0 2) (layer "F.Cu") (property "Reference" "J1")
      #| (pad "1" smd rect (at 0 0) (size 0.6 0.6) (layers "F.Cu") (net "N"))
      #| (pad "2" smd rect (at 10 0) (size 0.6 0.6) (layers "F.Cu") (net "N")))
      #|(segment (start 0 2) (end 10 2) (width 0.25) (layer "F.Cu") (net "N"))
      #|(via (at 0 4) (size 0.65) (drill 0.35) (layers "F.Cu" "B.Cu") (net "GND"))
      #|(zone (net "GND") (layer "In1.Cu")
      #| (filled_polygon (layer "In1.Cu") (pts (xy 1 1)(xy 4 1)(xy 4 3)(xy 1 3)))
      #| (filled_polygon (layer "In1.Cu") (pts (xy 3 1)(xy 6 1)(xy 6 3)(xy 3 3))))
      #|(zone (net "N") (layer "In1.Cu")
      #| (filled_polygon (layer "In1.Cu") (pts (xy 0 1)(xy 1 1)(xy 1 3)(xy 0 3))))
    ),
  )
  let requests = [("N", "J1:1", "J1:2")]
  let bundle = c.path_bundle(requests, reference=Some(("GND", "In1.Cu")))
  let review = get(bundle, "reference")
  assert_eq(get(review, "barrels"), Json::number(1))
  guard get(review, "tracks") is Object(tracks) &&
    tracks.values().to_array() is [t] else {
    fail("Expected one segment")
  }
  assert_eq(get(t, "length"), Json::number(10))
  assert_eq(get(t, "missing"), Json::number(5))
  assert_true(
    get(t, "gaps") is [{ "x": 0, "u": 1, .. }, { "x": 6, "u": 10, .. }],
  )
  guard get(review, "fills") is Array(ids) &&
    get(bundle, "geometry") is Object(geo) else {
    fail("Missing fills")
  }
  assert_eq(ids.length(), 2)
  assert_eq(geo.length(), 5)
  assert_true(
    (Some(c.path_bundle(requests, reference=Some(("GND", "B.Cu")))) catch {
      _ => None
    })
    is None,
  )
}

///|
test "a thin slot in one stored fill remains visible in both directions" {
  for (x, u) in [(0, 10), (10, 0)] {
    let c = copper_fixture(
      "(segment (start \{x} 2) (end \{u} 2) (width 0.25) (layer \"F.Cu\") (net \"N\"))" +
      (
        #|(footprint "J" (at 0 2) (layer "F.Cu") (property "Reference" "J1")
        #| (pad "1" smd rect (at 0 0) (size 0.6 0.6) (layers "F.Cu") (net "N"))
        #| (pad "2" smd rect (at 10 0) (size 0.6 0.6) (layers "F.Cu") (net "N")))
        #|(zone (net "GND") (layer "In1.Cu")
        #| (filled_polygon (layer "In1.Cu") (pts (xy 0 0)(xy 10 0)(xy 10 4)(xy 5.01 4)(xy 5.01 1)(xy 5 1)(xy 5 4)(xy 0 4))))
      ),
    )
    let b = c.path_bundle(
      [("N", "J1:1", "J1:2")],
      reference=Some(("GND", "In1.Cu")),
    )
    guard get(get(b, "reference"), "tracks") is Object(rows) &&
      rows.values().to_array() is [{ "missing": Number(d, ..), .. }] else {
      fail("Missing projected segment")
    }
    assert_true((d - 0.01).abs() < 1.0e-9)
  }
}
