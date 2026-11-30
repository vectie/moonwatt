///|
fn get(value : Json, key : String) -> Json raise {
  guard value is Object(map) else { fail("Expected object: \{key}") }
  map.get(key).unwrap_or_else(() => fail("Missing key: \{key}"))
}

///|
fn array(value : Json) -> Array[Json] raise {
  guard value is Array(items) else { fail("Expected array") }
  items
}

///|
fn int(value : Json) -> Int32 raise {
  guard value is Number(n, ..) else { fail("Expected number") }
  n.to_int()
}

///|
fn fixture() -> String {
  let source =
    #|; synthetic board, authored for regression; not an ELF design
    #|(kicad_pcb (version 20260206) (generator "moonwatt-test")
    #| (layers (0 "F.Cu" signal) (2 "B.Cu" signal))
    #| (footprint "Test:Header" (layer "B.Cu") (at 10 20 90)
    #|  (property "Reference" "J1") (property "Value" "电源😀")
    #|  (pad "1" thru_hole circle (at 1 2 30) (size 1 1) (drill 0.5)
    #|   (layers "*.Cu" "*.Mask") (net "3V3"))
    #|  (pad "1" smd rect (at 3 4) (size 1 2) (layers "B.Cu") (net "3V3"))
    #|  (pad "2" np_thru_hole circle (at 0 0) (size 1 1) (drill 1) (layers "*.Cu")))
    #| (segment (start 12 19) (end 14 17) (width 0.25) (layer "B.Cu") (net "3V3"))
    #| (via (at 14 17) (size 0.6) (drill 0.3) (layers "F.Cu" "B.Cu") (net "3V3"))
    #| (arc (start 14 17) (mid 15 18) (end 16 17) (width 0.2) (layer "F.Cu") (net "3V3"))
    #| (zone (net "3V3") (layer "F.Cu") (polygon (pts (xy 10 10) (xy 20 10) (xy 20 20)))))
  source
}

///|
test "exact millimetres preserve signs and nanometres; unsupported precision fails" {
  assert_eq(@pcb.millimetres_to_nm("121.001105"), 121001105L)
  assert_eq(@pcb.millimetres_to_nm("-0.000001"), -1L)
  assert_eq(@pcb.millimetres_to_nm("+2.5400000"), 2540000L)
  assert_eq(@pcb.millimetres_to_nm("000.1"), 100000L)
  for
    invalid in [
      "", ".", "1e-3", "NaN", "0.0000001", "1_000", "99999999999999999999",
    ] {
    let rejected = try {
      ignore(@pcb.millimetres_to_nm(invalid))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
}

///|
test "backside pad anchors rotate once; pad angle is already in board frame" {
  let board = @pcb.Board::parse(fixture(), path="synthetic")
  let result = get(board.component("J1"), "result")
  let pads = array(get(result, "pads"))
  let anchor = get(pads[0], "board_anchor")
  assert_true(get(anchor, "x_nm") is String("12000000"))
  assert_true(get(anchor, "y_nm") is String("19000000"))
  assert_eq(int(get(pads[0], "board_angle_degrees")), 30)
  assert_eq(int(get(pads[1], "board_angle_degrees")), 0)
  assert_true(get(pads[2], "net") is Null)
  assert_true(get(result, "value") is String("电源😀"))
}

///|
test "declared nets retain routed copper without claiming electrical continuity" {
  let board = @pcb.Board::parse(fixture(), path="synthetic")
  let result = get(board.net("3V3", limit=1), "result")
  assert_eq(int(get(result, "total_pads")), 2)
  assert_eq(int(get(result, "total_copper_items")), 4)
  assert_eq(array(get(result, "pads")).length(), 1)
  assert_eq(int(get(result, "next_pad_offset")), 1)
  assert_eq(int(get(result, "next_copper_offset")), 1)
  assert_true(get(result, "physical_continuity") is String("not_evaluated"))
  let last = get(board.net("3V3", offset=3, limit=1), "result")
  assert_true(get(last, "next_pad_offset") is Null)
  assert_true(get(last, "next_copper_offset") is Null)
  assert_true(get(array(get(last, "copper"))[0], "kind") is String("zone"))
}

///|
test "legacy numeric net codes are resolved, not confused with newer numeric names" {
  let old = @pcb.Board::parse(
    "(kicad_pcb (version 20240108) (net 1 \"SIG\") (segment (net 1)))",
    path="legacy",
  )
  assert_eq(int(get(get(old.net("SIG"), "result"), "total_copper_items")), 1)
  let new = @pcb.Board::parse(
    "(kicad_pcb (version 20260206) (segment (net \"1\")))",
    path="new",
  )
  assert_eq(int(get(get(new.net("1"), "result"), "total_copper_items")), 1)
  for
    bad in [
      "(kicad_pcb (version 20240108) (segment (net 9)))", "(kicad_pcb (version 20240108) (net 1 \"SIG\") (footprint \"F\" (pad \"1\" smd rect (net 1 \"WRONG\"))))",
    ] {
    let rejected = try {
      ignore(@pcb.Board::parse(bad, path="bad").summary())
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
}

///|
test "malformed, trailing and too deeply nested input fails with a location" {
  for
    bad in [
      "", "(kicad_pcb", "(kicad_pcb))", "(kicad_pcb) extra", "(kicad_pcb (version 20260206) (x \"unterminated))",
      "(not_pcb (version 20260206))", "(kicad_pcb (version 20990101))",
    ] {
    let rejected = try {
      ignore(@pcb.Board::parse(bad, path="bad"))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
  let nested = StringBuilder()
  for _ in 0..<130 {
    nested.write_string("(")
  }
  for _ in 0..<130 {
    nested.write_string(")")
  }
  assert_true(
    try {
      ignore(@pcb.Board::parse(nested.to_string(), path="bad"))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "source spans round trip original Unicode text and comments; pages are bounded" {
  let board = @pcb.Board::parse(fixture(), path="synthetic")
  let result = get(board.component("J1", limit=1), "result")
  let p = array(get(result, "pads"))[0]
  let span = get(p, "evidence")
  let evidence = get(
    board.evidence(
      int(get(span, "start_utf16")),
      int(get(span, "end_utf16_exclusive")),
    ),
    "result",
  )
  guard get(evidence, "text") is String(text) else {
    fail("Missing source text")
  }
  assert_true(text.has_prefix("(pad \"1\" thru_hole circle"))
  assert_true(text.has_suffix("(net \"3V3\"))"))
  assert_true(
    try {
      ignore(board.component("J1", limit=101))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(board.evidence(-1, 5))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(board.net(""))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(board.search(""))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "ambiguous references do not silently select a footprint" {
  let source = "(kicad_pcb (version 20260206) (footprint \"F\" (property \"Reference\" \"J1\")) (footprint \"G\" (property \"Reference\" \"J1\")))"
  let board = @pcb.Board::parse(source, path="ambiguous")
  assert_true(
    try {
      ignore(board.component("J1"))
      false
    } catch {
      _ => true
    },
  )
  assert_eq(
    array(get(get(board.summary(), "result"), "duplicate_references")).length(),
    1,
  )
}

///|
test "all cardinal rotations and arbitrary rotations use the board Y-down frame" {
  for
    (degrees, x, y) in [
      (0, "11000000", "22000000"),
      (90, "12000000", "19000000"),
      (180, "9000000", "18000000"),
      (270, "8000000", "21000000"),
      (-90, "8000000", "21000000"),
      (45, "12121320", "20707107"),
    ] {
    let source = "(kicad_pcb (version 20260206) (footprint \"F\" (at 10 20 \{degrees}) (property \"Reference\" \"P\") (pad \"1\" smd rect (at 1 2) (size 1 1))))"
    let component = get(
      @pcb.Board::parse(source, path="rotated").component("P"),
      "result",
    )
    let anchor = get(array(get(component, "pads"))[0], "board_anchor")
    assert_eq(get(anchor, "x_nm"), Json::string(x))
    assert_eq(get(anchor, "y_nm"), Json::string(y))
  }
}

///|
test "evidence chunks never split a Unicode surrogate pair" {
  let prefix = "(kicad_pcb (version 20260206) (note \""
  let source = prefix + "😀\"))"
  let board = @pcb.Board::parse(source, path="unicode")
  assert_true(
    try {
      ignore(board.evidence(prefix.length() + 1, prefix.length() + 2))
      false
    } catch {
      _ => true
    },
  )
  let evidence = get(
    board.evidence(prefix.length(), prefix.length() + 2),
    "result",
  )
  assert_true(get(evidence, "text") is String("😀"))
}

///|
test "BOM, CRLF and escaped strings preserve source identity and diagnostic spans" {
  let source = "\u{feff}; comment\r\n(kicad_pcb (version 20260206)\r\n(footprint \"Demo\\\\Part\" (at 0 0) (property \"Reference\" \"J\\\"1\") (property \"Value\" \"😀\\tvalue\")))"
  let board = @pcb.Board::parse(source, path="bom-crlf")
  let result = get(board.component("J\"1"), "result")
  assert_true(get(result, "value") is String("😀\tvalue"))
  assert_true(get(result, "footprint") is String("Demo\\Part"))
  let span = get(result, "evidence")
  assert_eq(int(get(span, "line")), 3)
  let original = get(board.evidence(0, source.length()), "result")
  assert_eq(get(original, "text"), Json::string(source))
}
