///|
fn fixture_workspace(file : String) -> @investigation.NetWorkspace raise {
  let src = @fs.read_file_to_string(file)
  @investigation.Copper::new(@investigation.Board::parse(src, path=file)).workspace()
}

///|
fn physical_study(
  file : String,
  left : String,
  right : String,
  pin : Int32,
) -> CircuitStudy raise {
  let w = fixture_workspace(file)
  let refs = [left, right]
  let c = { ..CircuitStudy::new(), left, right, report: w.circuit(refs), }
  let pad = pa(pg(c.columns()[0], "pins"))[pin]
  let id = pn(pad, "offset").to_int()
  {
    ..c,
    probe: id.to_string(),
    report: w.circuit(refs, probe=id),
    settings: Map([("node-mode", "copper")]),
  }
}

///|
fn solved(c : CircuitStudy) -> Json {
  pg(c.node_record().unwrap(), "after")
}

///|
test "one copper island accepts one voltage and split supply lands remain independent" {
  for (file, shared) in [("tap-shared", true), ("tap-split", false)] {
    let c = physical_study(
      "docs/examples/" + file + ".kicad_pcb",
      "R501",
      "R502",
      1,
    )
    let result = solved(c)
    assert_eq(ps(result, "reading"), "3.3 V")
    let rows = pa(pg(result, "rows"))
    assert_eq(pg(rows[0], "to") == pg(rows[1], "to"), shared)
    let change = c.set("node-volts-" + ps(pg(rows[1], "land"), "offset"), "0")
    if shared {
      assert_true(
        solved(change)
        is {
          "state": "invalid",
          "volts": Null,
          "issues": [String(conflict)],
          ..
        } &&
        conflict.contains("R501:1") &&
        conflict.contains("R502:2"),
      )
    } else {
      assert_eq(ps(solved(change), "reading"), "2.2 V")
    }
  }
}

///|
test "extend the same probe through a verified far island, remove either branch or drive the probe" {
  let file = "docs/examples/two-hop.kicad_pcb"
  let c = physical_study(file, "R602", "R601", 0)
  let w = fixture_workspace(file)
  assert_eq(ps(solved(c), "state"), "floating")
  let dest = pn(pa(pg(solved(c), "rows"))[0], "to").to_int()
  let c = {
    ..c,
    report: w.circuit([c.left, c.right], probe=@string.parse_int(c.probe), traverse=[
      dest,
    ]),
  }.set("node-expand-" + dest.to_string(), "yes")
  let result = solved(c)
  assert_eq(ps(result, "reading"), "3.3 V")
  let rows = pa(pg(result, "rows"))
  assert_eq(rows.length(), 2)
  for row in rows {
    let removed = c.set("node-remove-" + ps(pg(row, "land"), "offset"), "yes")
    assert_eq(ps(solved(removed), "state"), "floating")
  }
  let sink = solved(c.set("node-drive", "0"))
  assert_eq(ps(sink, "reading"), "0 V")
  assert_true(
    (pn(pa(pg(sink, "nodes"))[1], "volts") - 0.157142857).abs() < 1.0e-8,
  )
  assert_true(
    (pn(pa(pg(sink, "currents"))[0], "amps").abs() - 3.3 / 21000).abs() <
    1.0e-12,
  )
}

///|
test "copper calculations preserve divider, cut, RC and historical independent trials" {
  for (name, reading) in [("tap", "2.2 V"), ("tap-cut", "3.3 V")] {
    let c = physical_study(
      "docs/examples/" + name + ".kicad_pcb",
      "R501",
      "R502",
      1,
    )
    assert_eq(ps(solved(c), "reading"), reading)
  }
  let c = physical_study("public/examples/rc-step.kicad_pcb", "R1", "C1", 1)
  let rc = solved(c.set("node-window", "5").set("node-resolution", "100"))
  assert_true((pn(pg(rc, "rc"), "at_tau") - 2.079953).abs() < 1.0e-6)
  let record = pj(@fs.read_file_to_string("docs/examples/rc-step.case.json"))
  let m = { ..pcb_initial(), loaded: true, catalog: c.report, }.open_record(
    record,
  )
  for i, item in m.journal.trials() {
    let r = m.receive_trial({
      "trial": pg(item, "trial"),
      "case": i,
      "report": c.report,
    })
    assert_true(r.journal.rerun is { "same": true, .. })
  }
}
