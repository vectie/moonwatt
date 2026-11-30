///|
test "source view contains actual routes and anchors with explicit omissions" {
  let svg = @pcb.Board::parse(fixture(), path="synthetic").net_svg("3V3")
  assert_true(svg.has_prefix("<svg"))
  assert_true(svg.contains("2 pad anchors"))
  assert_true(svg.contains("1 segments · 1 vias"))
  assert_true(svg.contains("cx=\"12\" cy=\"19\""))
  assert_true(svg.contains("2 copper items"))
  assert_true(svg.contains("physical continuity remains unverified"))
}

///|
test "source view XML-escapes source-provided net names and references" {
  let source = "(kicad_pcb (version 20260206) (footprint \"F\" (at 0 0) (property \"Reference\" \"<J>\") (pad \"1\" smd rect (at 1 1) (size 1 1) (net \"A&B\"))))"
  let svg = @pcb.Board::parse(source, path="escaped").net_svg("A&B")
  assert_true(svg.contains("A&amp;B"))
  assert_true(svg.contains("&lt;J&gt;:1"))
  assert_true(!svg.contains("<J>"))
}
