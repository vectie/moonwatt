///|
fn copper_fixture(body : String) -> @pcb.Copper raise {
  @pcb.Copper::new(
    @pcb.Board::parse(
      "(kicad_pcb (version 20260206) (layers (0 \"F.Cu\" signal) (4 \"In1.Cu\" signal) (6 \"In2.Cu\" signal) (2 \"B.Cu\" signal)) \{body})",
      path="authored-copper-fixture",
    ),
  )
}

///|
fn status(copper : @pcb.Copper, net~ : String = "N") -> String raise {
  guard get(get(copper.continuity(net), "result"), "status") is String(s) else {
    fail("status")
  }
  s
}

///|
test "equal labels and disconnected traces never create geometry edges" {
  let c = copper_fixture(
    "(segment (start 0 0) (end 1 0) (width 0.2) (layer \"F.Cu\") (net \"N\")) (segment (start 2 0) (end 3 0) (width 0.2) (layer \"F.Cu\") (net \"N\"))",
  )
  assert_eq(status(c), "disconnected")
  assert_eq(int(get(get(c.continuity("N"), "result"), "island_count")), 2)
}

///|
test "track intersections conduct on one layer and remain isolated across layers" {
  for (layer, expected) in [("F.Cu", "connected"), ("B.Cu", "disconnected")] {
    let c = copper_fixture(
      "(segment (start 0 0) (end 2 0) (width 0.2) (layer \"F.Cu\") (net \"N\")) (segment (start 1 -1) (end 1 1) (width 0.2) (layer \"\{layer}\") (net \"N\"))",
    )
    assert_eq(status(c), expected)
  }
}

///|
test "plated via spans the copper stack and creates witnessed layer edges" {
  let c = copper_fixture(
    "(segment (start 0 0) (end 1 0) (width 0.2) (layer \"F.Cu\") (net \"N\")) (segment (start 1 0) (end 2 0) (width 0.2) (layer \"B.Cu\") (net \"N\")) (via (at 1 0) (size 0.6) (drill 0.3) (layers \"F.Cu\" \"B.Cu\") (net \"N\"))",
  )
  assert_eq(status(c), "connected")
  assert_true(c.continuity("N").stringify().contains("plated_barrel"))
}

///|
test "blind vias do not jump beyond their declared layer interval" {
  let c = copper_fixture(
    "(segment (start 0 0) (end 1 0) (width 0.2) (layer \"B.Cu\") (net \"N\")) (via blind (at 1 0) (size 0.6) (drill 0.3) (layers \"F.Cu\" \"In1.Cu\") (net \"N\"))",
  )
  assert_eq(status(c), "disconnected")
}

///|
test "NPTH does not bridge layers and drill voids never conduct" {
  let c = copper_fixture(
    "(footprint \"F\" (at 0 0) (property \"Reference\" \"H1\") (pad \"1\" np_thru_hole circle (at 0 0) (size 3 3) (drill 2) (layers \"F.Cu\" \"B.Cu\") (net \"N\")))",
  )
  assert_eq(status(c), "disconnected")
  let hole = copper_fixture(
    "(footprint \"F\" (at 0 0) (property \"Reference\" \"H1\") (pad \"1\" np_thru_hole circle (at 0 0) (size 3 3) (drill 2) (layers \"F.Cu\") (net \"N\"))) (segment (start -0.2 0) (end 0.2 0) (width 0.1) (layer \"F.Cu\") (net \"N\"))",
  )
  assert_eq(status(hole), "disconnected")
}

///|
test "copper contacts pad area even when the trace misses the pad anchor" {
  let c = copper_fixture(
    "(footprint \"F\" (at 10 20 90) (layer \"B.Cu\") (property \"Reference\" \"P1\") (pad \"1\" smd rect (at 1 2 0) (size 2 1) (layers \"B.Cu\") (net \"N\"))) (segment (start 12.9 19) (end 14 19) (width 0.2) (layer \"B.Cu\") (net \"N\"))",
  )
  assert_eq(status(c), "connected")
}

///|
test "custom pad primitives connect geometrically, without implicit pad-number joins" {
  let c = copper_fixture(
    "(footprint \"F\" (at 0 0) (property \"Reference\" \"P1\") (pad \"1\" smd custom (at 0 0) (size 0.1 0.1) (layers \"F.Cu\") (net \"N\") (options (anchor rect)) (primitives (gr_rect (start 0 0) (end 1 1) (width 0) (fill yes)) (gr_rect (start 3 0) (end 4 1) (width 0) (fill yes)))))",
  )
  assert_eq(status(c), "disconnected")
}

///|
test "different declared nets touching create a geometric short report" {
  let c = copper_fixture(
    "(segment (start 0 0) (end 2 0) (width 0.2) (layer \"F.Cu\") (net \"N\")) (segment (start 1 -1) (end 1 1) (width 0.2) (layer \"F.Cu\") (net \"OTHER\"))",
  )
  assert_eq(status(c), "short_detected")
  assert_eq(array(get(get(c.continuity("N"), "result"), "shorts")).length(), 1)
}

///|
test "zone boundary alone is indeterminate; saved copper fill can establish a path" {
  let source = "(segment (start 0 0) (end 0.5 0) (width 0.1) (layer \"F.Cu\") (net \"N\")) (segment (start 2 0) (end 2.5 0) (width 0.1) (layer \"F.Cu\") (net \"N\")) (zone (net \"N\") (layer \"F.Cu\") (polygon (pts (xy 0 -1) (xy 3 -1) (xy 3 1) (xy 0 1)))"
  assert_eq(status(copper_fixture(source + ")")), "indeterminate")
  assert_eq(
    status(
      copper_fixture(
        source +
        " (filled_polygon (layer \"F.Cu\") (pts (xy 0 -1) (xy 3 -1) (xy 3 1) (xy 0 1))))",
      ),
    ),
    "connected",
  )
}

///|
test "serialized hole bridges in filled polygons are not copper" {
  let c = copper_fixture(
    "(zone (net \"N\") (layer \"F.Cu\") (filled_polygon (layer \"F.Cu\") (pts (xy -2 -2) (xy 2 -2) (xy 2 2) (xy -2 2) (xy -2 -2) (xy -1 -1) (xy -1 1) (xy 1 1) (xy 1 -1) (xy -1 -1) (xy -2 -2)))) (segment (start -0.5 0) (end 0.5 0) (width 0.1) (layer \"F.Cu\") (net \"N\"))",
  )
  assert_eq(status(c), "disconnected")
}

///|
test "stored copper arcs conduct along the actual arc, not its chord" {
  let c = copper_fixture(
    "(arc (start 0 0) (mid 1 1) (end 2 0) (width 0.2) (layer \"F.Cu\") (net \"N\")) (segment (start 1 1) (end 1 2) (width 0.2) (layer \"F.Cu\") (net \"N\"))",
  )
  assert_eq(status(c), "connected")
}

///|
test "chamfered corners do not become rectangular copper" {
  let pad = "(footprint \"F\" (at 0 0) (property \"Reference\" \"P\") (pad \"1\" smd roundrect (at 0 0) (size 2 2) (roundrect_rratio 0.25) (chamfer_ratio 0.25) (chamfer top_left top_right bottom_left bottom_right) (layers \"F.Cu\") (net \"N\")))"
  let corner = copper_fixture(
    pad +
    " (segment (start 0.95 1) (end 1.1 1) (width 0.1) (layer \"F.Cu\") (net \"N\"))",
  )
  assert_eq(status(corner), "disconnected")
  let side = copper_fixture(
    pad +
    " (segment (start 0.7 0.2) (end 1.1 0.2) (width 0.1) (layer \"F.Cu\") (net \"N\"))",
  )
  assert_eq(status(side), "connected")
}

///|
test "sub-resolution gaps stay uncertain unless a separate proven path bypasses them" {
  let pads = "(footprint \"F\" (at 0 0) (property \"Reference\" \"P\") (pad \"1\" smd circle (at 0 0) (size 2 2) (layers \"F.Cu\") (net \"N\")) (pad \"2\" smd circle (at 2.0005 0) (size 2 2) (layers \"F.Cu\") (net \"N\")))"
  assert_eq(status(copper_fixture(pads)), "indeterminate")
  assert_eq(
    status(
      copper_fixture(
        pads +
        " (segment (start 0 0) (end 2.0005 0) (width 0.1) (layer \"F.Cu\") (net \"N\"))",
      ),
    ),
    "connected",
  )
}

///|
test "unknown layer and missing drill declarations remain explicit analysis gaps" {
  let c = copper_fixture(
    "(via (at 0 0) (size 0.6) (drill 0.3) (layers \"NoSuchLayer\" \"NoOtherLayer\") (net \"N\"))",
  )
  assert_eq(status(c), "indeterminate")
  let p = copper_fixture(
    "(footprint \"F\" (at 0 0) (property \"Reference\" \"P\") (pad \"1\" thru_hole circle (at 0 0) (size 2 2) (layers \"*.Cu\") (net \"N\")))",
  )
  assert_eq(status(p), "indeterminate")
}
