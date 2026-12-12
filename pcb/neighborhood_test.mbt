///|
test "local circuit walks copper islands and retains both ends of a comparison" {
  for connected in [true, false] {
    let report = reconstructed_source(connected).neighborhood(["J1", "J2"])
    guard get(get(report, "result"), "columns") is [left, right] else {
      fail("two columns")
    }
    for (col, expected) in [(left, "J2"), (right, "J1")] {
      guard col
        is {
          "pins": [{ "groups": [{ "neighbors": Array(others), .. }], .. }],
          ..
        } else {
        fail("one physical island per selected pin")
      }
      if connected {
        assert_true(
          others is [{ "reference": String(other), "evidence": _, .. }] &&
          other == expected,
        )
      } else {
        assert_true(others.is_empty())
      }
    }
  }
}

///|
test "a high pin count expands by physical pad and leaves the other lands folded" {
  let pins = StringBuilder()
  for i in 0..<9 {
    pins.write_string(
      "(pad \"1\" smd rect (at \{i*2} 0) (size 1 1) (layers \"F.Cu\") (net \"N\")) ",
    )
  }
  let c = copper_fixture(
    "(footprint \"F\" (at 20 30) (layer \"F.Cu\") (property \"Reference\" \"J1\") \{pins.to_string()})",
  )
  let report = c.neighborhood(["J1"])
  guard report
    is { "result": { "columns": [{ "pins": Array(pads), .. }], .. }, .. } else {
    fail("pins")
  }
  assert_true(pads.all(p => p is { "folded": true, "groups": [], .. }))
  let second = int(get(pads[1], "offset"))
  let expanded = c.neighborhood(["J1"], expanded=[second])
  guard expanded
    is { "result": { "columns": [{ "pins": Array(rows), .. }], .. }, .. } else {
    fail("pins")
  }
  assert_true(rows[0] is { "folded": true, .. })
  assert_true(
    rows[1] is { "folded": false, "groups": [{ "neighbors": [], .. }], .. },
  )
  assert_true((Some(c.neighborhood(["J9"])) catch { _ => None }) is None)
}
