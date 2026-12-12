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

///|
test "switching probes remembers drafts on this board and explicit reset starts clean" {
  let c = physical_study("docs/examples/two-hop.kicad_pcb", "R602", "R601", 0)
    .set("node-prediction", "high")
    .set("node-drive", "2")
  let other = ps(pa(pg(c.columns()[0], "pins"))[1], "offset")
  let b = c.switch_probe(other)
  assert_eq(b.settings.get("node-drive"), None)
  let a = b.set("node-drive", "1").switch_probe(c.probe)
  assert_eq(a.settings, c.settings)
  assert_eq(
    a.change("R602", "").switch_probe(other).settings.get("node-drive"),
    Some("1"),
  )
  let (reset, _) = pcb_action(
    { ..pcb_initial(), loaded: true, circuit: a, },
    "reset-node",
    pcb_test_emit(),
  )
  assert_eq(reset.circuit.settings.length(), 1)
  assert_eq(
    reset.circuit.switch_probe(other).switch_probe(c.probe).settings.get(
      "node-drive",
    ),
    None,
  )
}

///|
test "explicit continuation retains both original RC trials, binds the child and replays all three" {
  let record = pj(@fs.read_file_to_string("docs/examples/rc-step.case.json"))
  let c = physical_study("public/examples/rc-step.kicad_pcb", "R1", "C1", 1)
  let initial = { ..pcb_initial(), loaded: true, catalog: c.report, }
  let m = initial.open_record(record)
  assert_eq(m.experiment_records().length(), 0)
  let saved = m.continue_case()
  let trial = pg(saved.journal.trials()[0], "trial")
  let (pending, _) = saved.reopen_circuit(pg(trial, "view"), pcb_test_emit())
  let (model, _) = pending.receive_circuit({
    "report": c.report,
    "request": pending.circuit_request(),
  })
  assert_eq(model.experiment_records().length(), 2)
  let changed = pcb_field(model, "node-explanation", "a different explanation").keep_node()
  let output = pj(changed.make_record().stringify())
  assert_true(output is { "inherited": 2, "experiments": [_, _, _], .. })
  let clean = initial.open_record(output)
  assert_eq(
    ps(
      pg(pg(pg(clean.journal.trials()[2], "trial"), "view"), "settings"),
      "node-parent",
    ),
    pcb_hash(trial.stringify()),
  )
  for i, item in clean.journal.trials() {
    let r = clean.receive_trial({
      "trial": pg(item, "trial"),
      "case": i,
      "report": c.report,
    })
    assert_true(r.journal.rerun is { "same": true, .. })
  }
  let mut j = saved.journal
  for i in 0..<15 {
    j = j.remember({ "trial": i })
  }
  assert_eq({ ..saved, journal: j, }.experiment_records().length(), 14)
  assert_eq({ ..saved, catalog: @json.null, }.inherited().length(), 0)
  assert_eq(
    { ..saved, journal: { ..saved.journal, continuing: false, }, }
    .experiment_records()
    .length(),
    0,
  )
}
