///|
test "reachability and every contact survive a truncated or empty report sample" {
  let b = StringBuilder()
  let header =
    #|(kicad_pcb (version 20260206) (layers (0 "F.Cu" signal))
    #|(footprint "J" (at 0 0) (property "Reference" "J1")
    #| (pad "1" smd rect (at 0 0) (size 0.4 0.4) (layers "F.Cu") (net "LINK"))
    #| (pad "2" smd rect (at 1002 0) (size 0.4 0.4) (layers "F.Cu") (net "LINK")))
  b.write_string(header)
  for i in 0..<1002 {
    b.write_string(
      "(segment (start \{i} 0) (end \{i+1} 0) (width 0.1) (layer \"F.Cu\") (net \"LINK\"))",
    )
  }
  b.write_string(")")
  let c = Copper::new(Board::parse(b.to_string(), path="chain"))
  for limit in [0, 1000, 2000] {
    let paths = ContactGraph::new()
    let report = c.scan_contacts("LINK", Some(paths), report_limit=limit)
    let route = c.walk(paths, c.schematic_from("LINK", report), -1, -1)
    guard route is { "steps": Array(steps), "reachable": [_, _], .. } else {
      fail("Missing walk")
    }
    assert_eq(steps.length(), 1004)
    for i in 1..<steps.length() {
      guard steps[i]
        is {
          "contact": {
            "a": { "id": Number(a, ..), .. },
            "b": { "id": Number(b, ..), .. },
            "witness_mm": [_, _],
            ..
          },
          ..
        } else {
        fail("Missing contact")
      }
      let u = number_property(property(steps[i - 1], "region"), "id")
      let v = number_property(property(steps[i], "region"), "id")
      assert_true((a == u && b == v) || (a == v && b == u))
    }
  }
}
