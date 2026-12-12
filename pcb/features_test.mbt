///|
test "feature grouping tolerates item order and localized text without merging unrelated holes" {
  let source =
    #|(kicad_pcb (version 20260206) (layers (0 "F.Cu" signal) (2 "B.Cu" signal))
    #| (footprint "J" (at 20 10 90) (property "Reference" "J1")
    #| (pad "" np_thru_hole circle (at 0 0) (size 1 1) (drill 1) (layers "*.Cu") (uuid a))
    #| (pad "" np_thru_hole circle (at 4 0) (size 1 1) (drill 1) (layers "*.Cu") (uuid b))
    #| (fp_poly (pts (xy 1 0) (xy 2 0) (xy 1 1)) (fill yes) (layer "B.Mask") (uuid m)))
    #| (segment (start 1 0) (end 2 0) (width 0.2) (layer "F.Cu") (uuid s)))
  let c = @pcb.Copper::new(@pcb.Board::parse(source, path="order"))
  let digest = get(get(c.coverage(), "source"), "sha256")
  let rows : Array[Json] = [
    ["s", "a"],
    ["a", "s"],
    ["b", "s"],
    ["b", "a"],
    ["bad", "bad"],
  ].map(ids => {
    "type": "hole_clearance",
    "description": "空",
    "severity": "error",
    "items": ids.map(id => { "uuid": id }),
  })
  let check = c.review_index({
    "source": { "sha256": digest },
    "drc": { "violations": rows },
    "assembly": { "parts": [] },
  })
  assert_true(
    check
    is {
      "result": {
        "features": {
          "groups": [{ "indices": [0, 1], .. }, { "indices": [2], .. }],
          "individual": [3, 4],
          ..
        },
        ..
      },
      ..
    },
  )
  guard digest is String(hash) else { fail("digest") }
  let sel = get(c.locate(hash, [{ "uuid": "m" }]), "result")
  guard sel
    is { "svg": String(svg), "objects": [{ "mask_vertices": 3, .. }], .. } else {
    fail("mask")
  }
  assert_true(svg.contains("<polygon") && svg.contains("20,9"))
}
