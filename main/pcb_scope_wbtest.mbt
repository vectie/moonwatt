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
  for i, item in m.journal.trials {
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
  let trial = pg(saved.journal.trials[0], "trial")
  let (pending, _) = saved.reopen_circuit(pg(trial, "view"), pcb_test_emit())
  let (model, _) = pending.receive_circuit({
    "report": c.report,
    "request": pending.circuit_request(),
  })
  assert_eq(model.experiment_records().length(), 2)
  let c = model.circuit
  let returned = c.switch_probe("42").switch_probe(c.probe)
  assert_eq(returned.view(), c.view())
  assert_eq(returned.parent, pcb_hash(trial.stringify()))
  let converted = returned.switch_probe(c.probe)
  assert_eq(converted.settings.get("node-mode"), Some("copper"))
  assert_eq(converted.settings.get("node-parent"), Some(returned.parent))
  let changed = pcb_field(model, "node-explanation", "a different explanation").keep_node()
  let output = pj(changed.make_record().stringify())
  assert_true(output is { "inherited": 2, "experiments": [_, _, _], .. })
  let clean = initial.open_record(output)
  assert_eq(
    ps(
      pg(pg(pg(clean.journal.trials[2], "trial"), "view"), "settings"),
      "node-parent",
    ),
    pcb_hash(trial.stringify()),
  )
  for i, item in clean.journal.trials {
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

///|
test "manual observations need a reference and matching conditions and never stamp sources" {
  let c = physical_study("docs/examples/tap.kicad_pcb", "R501", "R502", 1)
  let expected = solved(c)
  let refs = observation_refs(expected)
  let entry = c
    .set("node-observe-volts", "2.21")
    .set("node-observe-uncertainty", "0.005")
    .set("node-observe-conditions", "Synthetic, 3.3 V, unloaded")
  fn obs(c : CircuitStudy) -> Json {
    pg(c.node_record().unwrap(), "observation")
  }
  assert_eq(ps(obs(entry), "state"), "incomparable")
  let reference = entry.set("node-observe-reference", refs[2].0)
  assert_eq(ps(obs(reference), "state"), "incomparable")
  let matched = reference.set("node-observe-match", "same")
  assert_eq(ps(obs(matched), "state"), "comparable")
  assert_true((pn(obs(matched), "difference_v") - 0.01).abs() < 1.0e-8)
  assert_eq(solved(matched), expected)
  assert_eq(ps(obs(matched.set("node-drive", "2")), "state"), "incomparable")
  assert_eq(
    ps(
      obs(
        matched
        .set("node-observe-reference", "missing")
        .set("node-observe-match", "same"),
      ),
      "state",
    ),
    "incomparable",
  )
  let above = matched
    .set("node-observe-reference", refs[1].0)
    .set("node-observe-match", "same")
  assert_true((pn(obs(above), "predicted_v") + 1.1).abs() < 1.0e-8)
  let m = {
    ..pcb_initial(),
    catalog: c.report,
    loaded: true,
    circuit: matched,
  }.keep_node()
  let rec = pj(m.make_record().stringify())
  assert_true(rec is { "release_ready": false, .. })
  let clean = { ..pcb_initial(), loaded: true, catalog: c.report, }.open_record(
    rec,
  )
  let reply = clean.receive_trial({
    "report": c.report,
    "trial": pg(clean.journal.trials[0], "trial"),
    "case": 0,
  })
  assert_true(reply.journal.rerun is { "same": true, .. })
}

///|
test "case export shares immutable baselines and rejects a missing or edited baseline" {
  let c = physical_study("docs/examples/tap.kicad_pcb", "R501", "R502", 1)
  let m = { ..pcb_initial(), circuit: c, catalog: c.report, loaded: true, }.keep_node()
  let changed = { ..m, circuit: c.set("node-drive", "1"), }.keep_node()
  let entries = changed.experiment_records()
  let record = pj(changed.make_record().stringify(indent=2))
  guard record is { "baselines": Object(table), "experiments": [a, b], .. } else {
    fail("expected two trials")
  }
  assert_eq(table.length(), 1)
  assert_eq(pg(a, "before"), pg(a, "after"))
  assert_eq(pg(a, "before"), pg(b, "before"))
  assert_eq(pcb_initial().open_record(record).journal.trials, entries)
  let id = ps(pg(a, "before"), "baseline_sha256")
  table[id] = { "state": "changed" }
  assert_true(pcb_initial().open_record(record).error != "")
  table.clear()
  assert_true(pcb_initial().open_record(record).error != "")
  assert_eq(changed.experiment_records(), entries)
}

///|
test "full copper drawing retains path and selection and ignores late replies" {
  let c = physical_study("docs/examples/tap.kicad_pcb", "R501", "R502", 1)
  let m = {
    ..pcb_initial(),
    loaded: true,
    catalog: c.report,
    net: "TAP",
    layer: "All",
    overview: "pads",
    study: { ..Study::new(), start: "42", finish: "55", },
  }
  let reply : Json = { "request": m.drawing_request(false), "svg": "full" }
  let (next, _) = m.receive_drawing(reply)
  assert_eq(next.copper_svg, "full")
  assert_eq(next.overview, "")
  assert_true(next.study == m.study)
  for
    stale in [
      { ..m, net: "GND", },
      { ..m, layer: "F.Cu", },
      { ..m, catalog: @json.null, },
    ] {
    let (ignored, _) = stale.receive_drawing(reply)
    assert_eq(ignored.copper_svg, "")
    assert_eq(ignored.overview, "pads")
  }
}
