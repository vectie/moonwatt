///|
test "a logical terminal with two lands resolves by digest and exact physical record only" {
  let source =
    #|(kicad_pcb (version 20260206) (layers (0 "F.Cu" signal) (2 "B.Cu" signal))
    #| (footprint "Connector" (at 0 0) (property "Reference" "P18") (property "Value" "J")
    #|  (pad "E1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "GND") (uuid a))
    #|  (pad "E1" smd rect (at 2 0) (size 1 1) (layers "F.Cu") (net "GND") (uuid b))))
  let board = @pcb.Board::parse(source, path="two-lands")
  let copper = @pcb.Copper::new(board)
  let diagram = copper.inspect("GND", "All")
  assert_true(
    diagram
    is {
      "schematic": {
        "result": { "netlist": "", "nodes": [_, _], "nets": [_, _], .. },
        ..
      },
      "route": { "reason": String(_), .. },
      ..
    },
  )
  let hash = get(get(copper.coverage(), "source"), "sha256")
  guard hash is String(digest) else { fail("missing digest") }
  let result = get(
    copper.locate(digest, [{ "uuid": "a" }, { "uuid": "b" }]),
    "result",
  )
  guard get(result, "objects") is Array([a, b]) else { fail("selection") }
  assert_eq(get(a, "pin"), get(b, "pin"))
  let start = get(get(a, "evidence"), "start_utf16")
  assert_true(start != get(get(b, "evidence"), "start_utf16"))
  let picked = copper.locate(digest, [{ "offset": start }])
  assert_true(
    picked is { "result": { "objects": [{ "uuid": "a", .. }], .. }, .. },
  )
  assert_true(
    try {
      ignore(copper.locate("other", [{ "uuid": "a" }]))
      false
    } catch {
      @pcb.Invalid(_) => true
    },
  )
  let duplicate = @pcb.Copper::new(
    @pcb.Board::parse(
      source.replace_all(old="uuid b", new="uuid a"),
      path="duplicate",
    ),
  )
  guard duplicate.coverage() is { "source": { "sha256": String(sha), .. }, .. } else {
    fail("hash")
  }
  let missing = duplicate.locate(sha, [
    { "uuid": "a", "pos": { "x": 0, "y": 0 } },
  ])
  assert_true(
    missing is { "result": { "objects": [{ "resolved": false, .. }], .. }, .. },
  )
}

///|
test "research keys share lookup only and preserve split codes, singles and missing fields" {
  let parts : Array[Json] = ["10K", "10K", ""].map(s => {
    "populate": "assemble",
    "specification": s,
    "source_fields": { "存货编码": "42", "symbol": "R" },
  })
  parts.push({ "populate": "DNP" })
  parts.push({ "populate": "mechanical" })
  assert_true(
    @pcb.research_groups(parts)
    is {
      "placements": 3,
      "split_codes": 1,
      "missing": [2],
      "groups": [{ "indices": [0, 1], .. }, { "indices": [2], .. }],
      ..
    },
  )
}
