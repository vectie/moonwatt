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

///|
test "model history restores editable assumptions and compares a fresh source calculation" {
  let a = divider_study(false)
  let c = { ..a, expanded: [231], }
  let active = { ..pcb_initial(), loaded: true, catalog: c.report, circuit: c, }.keep_node()
  let draft = c
    .set("node-prediction", "expect zero")
    .set("node-remove-" + c.probe, "yes")
    .set("node-explanation", "Only the ground branch remains.")
  let item = { ..active, circuit: draft, }.keep_node()
  let record = pj(item.make_record().stringify())
  let clean = { ..pcb_initial(), loaded: true, catalog: c.report, }.open_record(
    record,
  )
  assert_true(clean.can_replay())
  assert_eq(clean.journal.trials().length(), 2)
  let restored = CircuitStudy::restore(pg(record, "circuit")).unwrap()
  assert_eq(restored.probe, c.probe)
  assert_eq(restored.expanded, [231])
  assert_eq(restored.right, "R502")
  assert_true(restored.report == @json.null)
  assert_true(restored.settings == draft.settings)
  for i, saved in clean.journal.trials() {
    let reply : Json = {
      "trial": pg(saved, "trial"),
      "case": i,
      "report": c.report,
    }
    let rerun = clean.receive_trial(reply)
    assert_true(rerun.journal.rerun is { "same": true, .. })
    let mismatch = { ..clean, catalog: divider_study(true).report, }
    assert_false(mismatch.can_replay())
    assert_true(mismatch.receive_trial(reply).journal.rerun == @json.null)
  }
  let summary = trial_summary(clean.journal.trials()[1])
  assert_true(
    summary.contains("Only the ground") &&
    summary.contains("expect zero") &&
    summary.contains("R501 removed"),
  )
  let changed = clean.open_record(
    pj(record.stringify().replace_all(old="island-dc/1", new="retired")),
  )
  let trial = pg(clean.journal.trials()[0], "trial")
  assert_true(
    changed.receive_trial({ "trial": trial, "case": 0, "report": c.report }).journal.rerun
    is { "same": false, .. },
  )
}

///|
test "unknown values, unpopulated positions and uncertain copper give different explanations" {
  let c = divider_study(false)
  let pin = c.pin().unwrap()
  let raw = pin.stringify()
  let missing = pj(raw.replace_all(old="10K_1%", new="Value unresolved"))
  assert_true(
    node_solve(missing, Map([])) is { "state": "incomplete", "volts": Null, .. },
  )
  let corrected = node_solve(missing, Map([("node-value-" + c.probe, "20K")]))
  assert_true(corrected is { "state": "solved", "volts": 1.65, .. })
  let absent = pj(raw.replace_all(old="10K_1%", new="0R_DNP"))
  assert_true(
    node_solve(absent, Map([]))
    is { "volts": 0, "rows": [{ "dnp": true, .. }, _], .. },
  )
  for status in ["short", "indeterminate", "not evaluated"] {
    let uncertain = pj(raw.replace_all(old="connected", new=status))
    assert_true(node_solve(uncertain, Map([])) is { "state": "unresolved", .. })
  }
}
