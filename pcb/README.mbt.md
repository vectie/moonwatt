# PCB source investigations

This pure MoonBit package provides source evidence, geometric continuity and
evidence-assisted photo reconstruction. `cmd/pcb` is its native adapter; the
browser worker uses the same engine. See
[the investigation guide](../docs/PCB_INVESTIGATION.md) for CLI use, photo
registration, source limitations and the ELF audit.

`Altium` reads original CFB streams and schematic purchasing parameters directly.
`Board::compare_altium`, `assembly`, `check_cam` and `check_placements` support
the [ELF manufacturing review](../docs/ELF_JLCPCB_REPLICA.md). These evidence
checks do not approve a board for ordering.

```mbt check
///|
test "manufacturing APIs reject missing evidence" {
  let board = @pcb.Board::parse(
    "(kicad_pcb (version 20260206))",
    path="fixture",
  )
  assert_true(board.assembly([]) is Object(_))
  assert_true(board.check_cam([]) is Object(_))
  assert_true(
    board.compare_revision(board)
    is { "result": { "same_source": true, .. }, .. },
  )
  assert_true(
    try {
      ignore(board.artwork([]))
      false
    } catch {
      @pcb.Invalid(_) => true
    },
  )
  assert_true(
    try {
      ignore(@pcb.console_artwork("{}", []))
      false
    } catch {
      @pcb.Invalid(_) => true
    },
  )
  assert_true(
    try {
      ignore(@pcb.compare_plots([], []))
      false
    } catch {
      @pcb.Invalid(_) => true
    },
  )
  let rejected = try {
    ignore(@pcb.Altium::parse(b"not an Altium compound file"))
    false
  } catch {
    @pcb.Invalid(_) => true
  }
  assert_true(rejected)
}
```

Prepare geometry once and share it between reports and app views:

```mbt check
///|
test "geometric continuity APIs" {
  let source =
    #|(kicad_pcb (version 20260206) (layers (0 "F.Cu" signal) (2 "B.Cu" signal))
    #| (footprint "Header" (at 0 0) (property "Reference" "J1") (property "Value" "Header")
    #|  (pad "1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "N")))
    #| (footprint "Header" (at 2 0) (property "Reference" "J2") (property "Value" "Header")
    #|  (pad "1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "N")))
    #| (segment (start 0 0) (end 2 0) (width 0.2) (layer "F.Cu") (net "N")))
  let copper = @pcb.Copper::new(
    @pcb.Board::parse(source, path="authored-example"),
  )
  assert_true(copper.coverage() is Object(_))
  assert_true(copper.catalog() is Object(_))
  assert_true(copper.continuity("N") is Object(_))
  assert_true(copper.audit() is Object(_))
  let workspace = copper.workspace()
  assert_true(workspace.select("N", "All") is { "scans": 1, .. })
  assert_true(
    workspace.select("N", "F.Cu", retain_report=true)
    is { "scans": 1, "report": Null, .. },
  )
  assert_true(
    copper.neighborhood(["J1", "J2"])
    is { "result": { "columns": [_, _], .. }, .. },
  )
  assert_true(copper.inspect("N", "F.Cu") is Object(_))
  guard copper.inspect("N", "All")
    is {
      "route": {
        "steps": [
          _,
          {
            "region": { "evidence": { "start_utf16": Number(at, ..), .. }, .. },
            ..
          },
          _,
        ],
        ..
      },
      ..
    } else {
    fail("Expected one connecting track")
  }
  assert_true(
    copper.experiment("N", "segment", at.to_int())
    is { "result": { "before": "connected", "after": "disconnected", .. }, .. },
  )
  assert_true(
    try {
      ignore(copper.uart_experiment("via"))
      false
    } catch {
      @pcb.Invalid(_) => true
    },
  )
  assert_true(copper.schematic("N") is Object(_))
  assert_true(copper.view_svg("N", "F.Cu").contains("data-pcb-reference"))
  guard copper.coverage() is { "source": { "sha256": String(digest), .. }, .. } else {
    fail("source")
  }
  let focus = copper.locate(digest, [{ "uuid": "absent" }])
  assert_true(
    focus is { "result": { "objects": [{ "resolved": false, .. }], .. }, .. },
  )
  let report : Json = {
    "source": { "sha256": digest },
    "drc": { "violations": [] },
    "assembly": { "parts": [] },
  }
  assert_true(
    copper.review_index(report) is { "result": { "unresolved": 0, .. }, .. },
  )
  assert_true(
    @pcb.research_groups([{ "populate": "DNP" }]) is { "placements": 0, .. },
  )
  assert_true(
    @pcb.research_signature({ "value": "10K", "footprint": "R:0402" })
    is ["10K", "R:0402", "", "", ""],
  )
}
```

Photo projects start without identities or wires. These are synthetic API
fixtures, not measurements of a real photograph:

```mbt check
///|
test "photo identity, candidates and empty evidence" {
  assert_eq(
    @pcb.photo_mark_ids([
      { "mark_id": "mark-1" },
      { "reference": "P26", "pin": "8" },
    ]),
    ["mark-1", "P26:8"],
  )
  let header = b"\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR\x00\x00\x03\xe8\x00\x00\x03\xe8"
  assert_true(@pcb.photo_identity(header, path="header-fixture") is Object(_))
  assert_true(@pcb.photo_candidates(b"\x00\x00\x00\xff", 1, 1) is Object(_))
  let rejected = try {
    ignore(
      @pcb.photo_reconstruct(
        @pcb.photo_project(),
        header,
        image_path="header-fixture",
      ),
    )
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}
```

```mbt check
///|
test "inspect source without inventing connectivity" {
  let source =
    #|(kicad_pcb (version 20260206)
    #| (footprint "Demo:Header" (at 10 20 90) (layer "B.Cu")
    #|  (property "Reference" "J1")
    #|  (pad "1" smd rect (at 1 2) (size 1 1) (net "SIGNAL")))
    #| (segment (start 12 19) (end 14 19) (width 0.2) (layer "B.Cu") (net "SIGNAL")))
  let board = @pcb.Board::parse(source, path="authored-example")
  assert_true(board.summary() is Object(_))
  assert_true(board.component("J1") is Object(_))
  assert_true(board.search("SIGN") is Object(_))
  assert_true(board.net("SIGNAL") is Object(_))
  assert_true(board.net_svg("SIGNAL").contains("J1:1"))
  assert_true(board.evidence(0, 10) is Object(_))
  assert_eq(@pcb.millimetres_to_nm("2.54"), 2540000L)
}
```

Photo analysis requires an image and supplied landmarks, including an independent
check datum. It never accepts arbitrary bytes as a board image:

```mbt check
///|
test "invalid photo input is rejected" {
  let manifest = Json::empty_object()
  let rejected = try {
    ignore(@pcb.photo_report(manifest, b"not an image", image_path="example"))
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}
```
