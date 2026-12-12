///|
test "selected track on a non-ELF branch can leave a redundant route intact" {
  let body =
    #|(footprint "H" (at 0 0) (property "Reference" "J")
    #| (pad "1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "SENSE"))
    #| (pad "2" smd rect (at 4 0) (size 1 1) (layers "F.Cu") (net "SENSE")))
    #|(segment (start 0 0) (end 4 0) (width 0.1) (layer "F.Cu") (net "SENSE"))
    #|(segment (start 0 0) (end 2 3) (width 0.1) (layer "F.Cu") (net "SENSE"))
    #|(segment (start 2 3) (end 4 0) (width 0.1) (layer "F.Cu") (net "SENSE"))
  let c = copper_fixture(body)
  let analysis = c.inspect("SENSE", "All")
  guard analysis
    is {
      "route": {
        "steps": [
          _,
          {
            "region": {
              "kind": "segment",
              "evidence": { "start_utf16": Number(offset, ..), .. },
              ..
            },
            ..
          },
          _,
        ],
        ..
      },
      ..
    } else {
    fail("Expected direct route")
  }
  let result = c.experiment("SENSE", "segment", offset.to_int())
  assert_true(
    result
    is {
      "result": {
        "before": "connected",
        "after": "connected",
        "edit": { "removed": { "start_utf16": Number(x, ..), .. }, .. },
        ..
      },
      ..
    } &&
    x == offset,
  )
  assert_eq(c.inspect("SENSE", "All"), analysis)
  for
    (net, kind, target) in [
      ("SENSE", "via", offset.to_int()),
      ("OTHER", "segment", offset.to_int()),
      ("SENSE", "segment", offset.to_int() + 1),
    ] {
    assert_true(
      try {
        ignore(c.experiment(net, kind, target))
        false
      } catch {
        _ => true
      },
    )
  }
}
