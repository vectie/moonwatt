///|
fn divider_study(cut : Bool) -> CircuitStudy raise {
  let source =
    #|(kicad_pcb (version 20260206) (layers (0 "F.Cu" signal) (2 "B.Cu" signal))
    #|(footprint "R" (at 0 0) (property "Reference" "R501") (property "Value" "10K_1%")
    #| (pad "1" smd rect (at -2 0) (size 1 1) (layers "F.Cu") (net "VCC_3V3"))
    #| (pad "2" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "TAP")))
    #|(footprint "R" (at 4 0) (property "Reference" "R502") (property "Value" "20K_1%")
    #| (pad "1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "TAP"))
    #| (pad "2" smd rect (at 2 0) (size 1 1) (layers "F.Cu") (net "GND")))
    #|(footprint "Test" (at 2 0) (property "Reference" "TP7") (property "Value" "Probe")
    #| (pad "1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "TAP")))
    #|(segment (start 0 0) (end 2 0) (layer "F.Cu") (width 0.2) (net "TAP"))
    #|(segment (start 2 0) (end 4 0) (layer "F.Cu") (width 0.2) (net "TAP"))
    #|)
  let board = @investigation.Board::parse(
    if cut {
      source.replace_all(old="(end 4 0)", new="(end 3 0)")
    } else {
      source
    },
    path="fixture",
  )
  let report = @investigation.Copper::new(board).neighborhood(["R501", "R502"])
  let c = { ..CircuitStudy::new(), left: "R501", right: "R502", report, }
  let pin = pa(pg(c.columns()[0], "pins"))[1]
  { ..c, probe: ps(pin, "offset"), }
}

///|
test "local extraction uses the island around a physical land and independently editable far pads" {
  let c = divider_study(false)
  let row = pg(c.node_record().unwrap(), "after")
  guard row
    is {
      "rows": [a, b],
      "volts": Number(v, ..),
      "range": [Number(l, ..), Number(h, ..)],
      "omitted": [{ "land": { "reference": "TP7", .. }, .. }],
      ..
    } else {
    fail(row.stringify())
  }
  assert_true((v - 2.2).abs() < 1.0e-10 && l < v && v < h)
  let left = ps(pg(a, "land"), "offset")
  let right = ps(pg(b, "land"), "offset")
  fn run(d : CircuitStudy) -> Json {
    pg(d.node_record().unwrap(), "after")
  }
  assert_true(run(c.set("node-remove-" + left, "yes")) is { "volts": 0, .. })
  assert_true(run(c.set("node-remove-" + right, "yes")) is { "volts": 3.3, .. })
  assert_true(run(c.set("node-value-" + left, "20K")) is { "volts": 1.65, .. })
  assert_true(run(c.set("node-volts-" + left, "")) is { "volts": 0, .. })
  assert_true(
    run(c.set("node-volts-" + left, "oops"))
    is { "state": "invalid", "volts": Null, .. },
  )
  assert_true(
    run(c.set("node-value-" + left, "4K7K2")) is { "state": "invalid", .. },
  )
  assert_true(
    run(c.set("node-remove-" + left, "yes").set("node-remove-" + right, "yes"))
    is { "state": "floating", .. },
  )
  let cut = divider_study(true)
  assert_true(
    cut.node_record().unwrap()
    is {
      "trial": { "status": "disconnected", .. },
      "after": { "rows": [_], "volts": 3.3, .. },
      ..
    },
  )
  assert_true(run(c) == row)
}
