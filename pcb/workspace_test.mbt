///|
test "warm routes retain only the chosen graph and cuts preserve later UTF16 pad offsets" {
  let c = copper_fixture(
    (
      #|(segment (start 0 0) (end 4 0) (width 0.1) (layer "F.Cu") (net "N"))
      #|(segment (start 0 0) (end 2 3) (width 0.1) (layer "F.Cu") (net "N"))
      #|(segment (start 2 3) (end 4 0) (width 0.1) (layer "F.Cu") (net "N"))
      #|(segment (start 2 0) (end 2 -2) (width 0.1) (layer "F.Cu") (net "N"))
      #|(segment (start 10 0) (end 14 0) (width 0.1) (layer "F.Cu") (net "B"))
      #|(footprint "F" (at 0 0) (property "Reference" "J1")
      #| (pad "1" smd rect (at 0 0) (size 0.4 0.4) (layers "F.Cu") (net "N"))
      #| (pad "2" smd rect (at 4 0) (size 0.4 0.4) (layers "F.Cu") (net "N"))
      #| (pad "2" smd rect (at 2 -2) (size 0.4 0.4) (layers "F.Cu") (net "N")))
    ),
  )
  let w = c.workspace()
  let cold = w.select("N", "All")
  guard cold
    is {
      "route": {
        "endpoints": { "start": Number(a, ..), "end": Number(b, ..), .. },
        "steps": [
          _,
          {
            "region": { "evidence": { "start_utf16": Number(x, ..), .. }, .. },
            ..
          },
          _,
        ],
        ..
      },
      ..
    } else {
    fail("expected shortcut")
  }
  let start = a.to_int()
  let finish = b.to_int()
  let trial = w.experiment("N", "segment", x.to_int(), start, finish)
  assert_true(
    trial
    is {
      "result": {
        "after": "disconnected",
        "pair": {
          "after": "connected",
          "no_longer_reached": [{ "pin": "2", .. }],
          ..
        },
        "route": { "steps": [_, _, _, _], .. },
        ..
      },
      ..
    },
  )
  for _ in 0..<10 {
    let warm = w.select(
      "N",
      "All",
      start~,
      finish~,
      retain_drawing=true,
      retain_report=true,
    )
    assert_true(
      warm is { "report": Null, "svg": Null, "schematic": Null, "scans": 1, .. },
    )
    assert_eq(get(warm, "route"), get(cold, "route"))
  }
  assert_true(w.select("N", "B.Cu") is { "scans": 1, .. })
  assert_eq(w.diagram("N"), c.schematic("N"))
  assert_true(w.select("B", "All") is { "scans": 2, .. })
  assert_true(w.select("N", "All") is { "scans": 3, .. })
}

///|
test "unmodeled contacts prevent a definite open in a copy" {
  let c = copper_fixture(
    (
      #|(segment (start 0 0) (end 4 0) (width 0.1) (layer "F.Cu") (net "N"))
      #|(via (at 0 0) (size 0.6) (drill 0.3) (layers "Unknown" "Other") (net "N"))
      #|(footprint "F" (at 0 0) (property "Reference" "J1")
      #| (pad "1" smd rect (at 0 0) (size 0.4 0.4) (layers "F.Cu") (net "N"))
      #| (pad "2" smd rect (at 4 0) (size 0.4 0.4) (layers "F.Cu") (net "N")))
    ),
  )
  let w = c.workspace()
  guard w.select("N", "All")
    is {
      "route": {
        "endpoints": { "start": Number(a, ..), "end": Number(b, ..), .. },
        "steps": [
          _,
          {
            "region": { "evidence": { "start_utf16": Number(x, ..), .. }, .. },
            ..
          },
          _,
        ],
        ..
      },
      ..
    } else {
    fail("route")
  }
  assert_true(
    w.experiment("N", "segment", x.to_int(), a.to_int(), b.to_int())
    is { "result": { "pair": { "after": "indeterminate", .. }, .. }, .. },
  )
}

///|
test "a compact large-net walk keeps exact land evidence and restores drawing on demand" {
  let pads = StringBuilder()
  for i in 0..<51 {
    pads.write_string(
      "(pad \"\{i+1}\" smd rect (at \{i} 0) (size 0.4 0.4) (layers \"F.Cu\") (net \"N\"))\n",
    )
  }
  let c = copper_fixture(
    "(segment (start 0 0) (end 50 0) (width 0.1) (layer \"F.Cu\") (net \"N\"))\n" +
    "(footprint \"F\" (at 0 0) (property \"Reference\" \"J1\")\n" +
    pads.to_string() +
    ")",
  )
  let w = c.workspace()
  let overview = w.select("N", "All", defer_route=true, defer_board=true)
  guard overview is { "svg": Null, "overview": String(svg), .. } else {
    fail("expected a deferred copper drawing")
  }
  assert_true(svg.contains("data-pcb-offset") && svg.contains("F.Cu"))
  let small = w.select("N", "All", defer_route=true)
  assert_eq(get(small, "svg"), Json::string(c.view_svg("N", "All")))
  assert_eq(get(small, "route"), get(overview, "route"))
  let full = w.select("N", "All", retain_report=true, retain_drawing=true)
  guard small is { "route": { "svg": "", "steps": [_, _, _], .. }, .. } &&
    full is { "scans": 1, "route": { "svg": String(svg), .. }, .. } &&
    svg != "" else {
    fail("expected a compact path and a full drawing")
  }
  for field in ["endpoints", "steps", "reachable"] {
    assert_eq(get(get(small, "route"), field), get(get(full, "route"), field))
  }
}

///|
test "circuit workspace indexes shared membership once and retains independent split terminals" {
  let c = copper_fixture(
    (
      #|(footprint "R" (at 0 0) (property "Reference" "R1") (property "Value" "1K")
      #| (pad "1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "T"))
      #| (pad "2" smd rect (at 4 0) (size 1 1) (layers "F.Cu") (net "N")))
      #|(footprint "R" (at 0 3) (property "Reference" "R2") (property "Value" "2K")
      #| (pad "1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "T"))
      #| (pad "2" smd rect (at 4 0) (size 1 1) (layers "F.Cu") (net "N")))
      #|(segment (start 0 0) (end 0 3) (width 0.2) (layer "F.Cu") (net "T"))
    ),
  )
  let w = c.workspace()
  let refs = ["R1", "R2"]
  assert_eq(w.circuit(refs, compact=false), c.neighborhood(refs))
  guard w.circuit(refs)
    is {
      "result": {
        "columns": [
          {
            "pins": [
              {
                "offset": Number(offset, ..),
                "groups": [{ "shared": a, .. }],
                ..
              },
              _,
            ],
            ..
          },
          { "pins": [{ "groups": [{ "shared": b, .. }], .. }, _], .. },
        ],
        ..
      },
      ..
    } &&
    a == b else {
    fail("shared physical membership")
  }
  assert_true(
    w.circuit(refs, probe=offset.to_int())
    is {
      "result": {
        "model": { "links": [{ "to": left, .. }, { "to": right, .. }], .. },
        ..
      },
      ..
    } &&
    left != right,
  )
}

///|
test "single layer backdrop shares the net drawing frame and adds no selectable or export contacts" {
  let c = copper_fixture(
    (
      #|(gr_line (start -8 -2) (end 10 -2) (layer "Edge.Cuts"))
      #|(gr_arc (start 10 -2) (mid 11 -1) (end 10 0) (layer "Edge.Cuts"))
      #|(segment (start 0 0) (end 5 0) (width 0.2) (layer "F.Cu") (net "N"))
      #|(segment (start 0 1) (end 5 1) (width 0.2) (layer "B.Cu") (net "B"))
    ),
  )
  let top = c.backdrop("F.Cu")
  let all = c.backdrop("All")
  let download = c.view_svg("N", "All")
  assert_true(
    top.contains("viewBox=\"-11 ") && download.contains("viewBox=\"-11 "),
  )
  assert_true(top.contains("A1 1"))
  assert_true(all.length() > top.length())
  assert_false(
    all.contains("data-pcb-offset") || download.contains("mw-context"),
  )
}
