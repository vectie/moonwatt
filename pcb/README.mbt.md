# PCB source investigations

This pure MoonBit package keeps source evidence separate from browser simulation.
`cmd/pcb` provides the native, read-only file adapter. See
[the investigation guide](../docs/PCB_INVESTIGATION.md) for CLI use, photo
registration, source limitations and the ELF audit.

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
