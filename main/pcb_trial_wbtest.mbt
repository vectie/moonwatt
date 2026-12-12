///|
test "case v2 reruns a real isolated DC solve and reports a changed result" {
  let sha = pcb_hash("fixture")
  let source : Json = { "sha256": sha }
  let part : Json = {
    "source": source,
    "result": {
      "reference": "R81",
      "value": "10K",
      "total_pads": 2,
      "pads": [{ "net": "VCC_3V3" }, { "net": "DATA" }],
      "evidence": { "start_utf16": 80 },
    },
  }
  let app = {
    ..pcb_initial(),
    loaded: true,
    catalog: { "source": source },
    component: part,
    study: { ..Study::new(), resistance: "4K7", load: "low", },
  }
  let record = pj(app.make_record().stringify())
  guard record
    is {
      "experiments": [
        { "trial": trial, "after": { "milliamps": Number(n, ..), .. }, .. },
      ],
      "schema": "moonwatt.case.v2",
      ..
    } else {
    fail("Missing DC trial")
  }
  assert_true((n - 3300.0 / 4700.0).abs() < 0.000001)
  let clean = { ..pcb_initial(), catalog: app.catalog, loaded: true, }.open_record(
    record,
  )
  let reply : Json = { "trial": trial, "report": part, "case": 0 }
  assert_true(clean.receive_trial(reply).journal.rerun is { "same": true, .. })
  let tampered = pj(
    record.stringify().replace_all(old="moonwatt-linear-dc/1", new="different"),
  )
  assert_true(
    clean.open_record(tampered).receive_trial(reply).journal.rerun
    is { "same": false, .. },
  )
  let other = {
    ..clean,
    catalog: { "source": { "sha256": pcb_hash("other") } },
  }
  assert_false(other.can_replay())
  assert_true(other.receive_trial(reply).journal.rerun == @json.null)
  let legacy = pj(
    record
    .stringify()
    .replace_all(old="moonwatt.case.v2", new="moonwatt.case.v1"),
  )
  let restored = clean.open_record(legacy)
  assert_true(restored.can_replay() && restored.journal.trials().is_empty())
}

///|
test "a chosen track is serialized without embedding a copy and stale replies are ignored" {
  let source : Json = { "sha256": pcb_hash("sense-board") }
  let route : Json = {
    "endpoints": { "start": 1, "end": 90 },
    "steps": [
      { "region": { "kind": "segment", "evidence": { "start_utf16": 11 } } },
      { "region": { "kind": "segment", "evidence": { "start_utf16": 44 } } },
    ],
  }
  let m = {
    ..pcb_initial(),
    loaded: true,
    catalog: { "source": source },
    net: "SENSE",
    study: Study::new().with_route(route),
  }
  assert_eq(m.study.target, "11")
  let chosen = pcb_field(
    pcb_field(m, "target", "44"),
    "prediction",
    "connected",
  )
  let trial = chosen.copper_trial()
  let report : Json = {
    "source": source,
    "result": {
      "net": "SENSE",
      "change": "segment",
      "offset": 44,
      "before": "connected",
      "after": "connected",
      "edit": { "removed": { "start_utf16": 44 } },
      "copy": {
        "source": { "sha256": pcb_hash("copy") },
        "private": "private artwork",
      },
    },
  }
  let reply : Json = {
    "command": "experiment",
    "trial": trial,
    "report": report,
    "case": 0,
  }
  let (done, _) = pcb_study_reply(chosen, reply)
  let record = done.make_record()
  assert_false(record.stringify().contains("private artwork"))
  let restored = m.open_record(pj(record.stringify()))
  assert_true(
    restored.receive_trial(reply).journal.rerun is { "same": true, .. },
  )
  let (late, _) = pcb_study_reply(m, reply)
  assert_true(late.study.experiment == @json.null)
  assert_true(pcb_field(done, "finish", "45").experiment_records().is_empty())
}
