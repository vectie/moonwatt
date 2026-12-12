///|
fn impact_fixture(tracks : String) -> @pcb.Board raise {
  let src =
    #|(kicad_pcb (version 20260206) (layers (0 "F.Cu" signal) (2 "B.Cu" signal))
    #|(footprint "F" (at 0 0) (property "Reference" "X1")
    #| (pad "1" smd rect (at 0 0) (size 0.5 0.5) (layers "F.Cu") (net "DATA"))
    #| (pad "2" smd rect (at 4 0) (size 0.5 0.5) (layers "F.Cu") (net "DATA")))
  @pcb.Board::parse(src + tracks + ")", path="fixture")
}

///|
test "revision maps a missing track to its exact pair but preserves touching segmentation" {
  let track = "(segment (start 0 0) (end 4 0) (layer \"F.Cu\") (width 0.2) (net \"DATA\"))"
  let a = impact_fixture(track)
  let b = impact_fixture("")
  let split = impact_fixture(
    (
      #|(segment (start 0 0) (end 2 0) (layer "F.Cu") (width 0.2) (net "DATA"))
      #|(segment (start 2 0) (end 4 0) (layer "F.Cu") (width 0.2) (net "DATA"))
    ),
  )
  guard a.compare_revision(b)
    is {
      "result": {
        "unchanged_single_lands": 2,
        "impact": {
          "nets": [
            {
              "status": "path lost",
              "lost": [[_, _]],
              "events": [{ "span": { "start_utf16": Number(n, ..), .. }, .. }],
              ..
            },
          ],
          ..
        },
        ..
      },
      ..
    } else {
    fail("missing affected path")
  }
  let detail = @pcb.Copper::new(a).revision_region(
    @pcb.Copper::new(b),
    n.to_int(),
  )
  assert_true(
    detail is { "focus": String(s), "context": String(t), .. } &&
    s.contains("#ffc166") &&
    !t.contains("#ffc166"),
  )
  assert_true(
    a.compare_revision(split)
    is {
      "result": {
        "impact": {
          "nets": [
            {
              "status": "terminal connectivity preserved",
              "lost": [],
              "gained": [],
              ..
            },
          ],
          ..
        },
        ..
      },
      ..
    },
  )
  assert_true(
    a.compare_revision(impact_fixture(track + track))
    is {
      "result": { "impact": { "nets": [{ "wider_review": true, .. }], .. }, .. },
      ..
    },
  )
}

///|
test "moved vias and saved fills feed the same impact check" {
  let a = impact_fixture(
    (
      #|(via (at 2 0) (layers "F.Cu" "B.Cu") (size 0.6) (drill 0.25) (net "DATA"))
      #|(zone (net "DATA") (layer "F.Cu") (filled_polygon (layer "F.Cu")
      #| (pts (xy -1 -1) (xy 5 -1) (xy 5 1) (xy -1 1))))
    ),
  )
  let b = impact_fixture(
    (
      #|(via (at 1 0) (layers "F.Cu" "B.Cu") (size 0.6) (drill 0.25) (net "DATA"))
      #|(zone (net "DATA") (layer "F.Cu") (filled_polygon (layer "F.Cu")
      #| (pts (xy -1 -1) (xy 3 -1) (xy 3 1) (xy -1 1))))
    ),
  )
  guard a.compare_revision(b)
    is {
      "result": {
        "impact": { "nets": [{ "lost": [_], "events": Array(events), .. }], .. },
        ..
      },
      ..
    } else {
    fail("fill result")
  }
  assert_true(events.any(e => e is { "kind": "via", "layer": "Plated", .. }))
  assert_true(events.any(e => e is { "kind": "filled_polygon", .. }))
}
