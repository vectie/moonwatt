///|
test "the last twelve distinct trials retain a repeated prediction and precise raw witnesses" {
  let mut j = Journal::new()
  for i in 0..<12 {
    j = j.remember({ "trial": i })
  }
  j = j.remember({ "trial": 0 }).remember({ "trial": 12 })
  assert_eq(j.history.length(), 12)
  assert_eq(pn(j.history[0], "trial"), 2.0)
  assert_eq(pn(j.history[10], "trial"), 0.0)
  let contact : Json = { "witness_mm": [106.2882521743, 69.8206] }
  assert_eq(contact_xy(contact), "≈ (106.288, 69.821) mm")
  assert_true(
    contact is { "witness_mm": [Number(x, ..), _], .. } && x == 106.2882521743,
  )
}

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
  let kept = app.keep_dc().keep_dc()
  assert_eq(kept.experiment_records().length(), 1)
  assert_eq(pcb_field(kept, "load", "open").experiment_records().length(), 2)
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
  let item = pa(pg(record, "experiments"))[0]
  assert_true(
    item
    is {
      "before": { "volts": 0, .. },
      "trial": { "baseline_load": "low", .. },
      ..
    },
  )
  assert_true((pn(pg(item, "before"), "milliamps") - 0.33).abs() < 0.000001)
  assert_true((pn(item, "delta_ma") - 0.37213).abs() < 0.00001)
  guard dc_record(pg(part, "result"), { ..app.study, load: "removed", })
    is Some(removed) else {
    fail("removal")
  }
  assert_true(
    removed
    is {
      "before": { "volts": Number(v, ..), .. },
      "after": { "volts": Null, "milliamps": 0, .. },
      ..
    } &&
    (v - 3.3).abs() < 0.000001,
  )
  assert_eq(ps(pg(removed, "trial"), "resistance"), "")
  assert_true(trial_summary(removed).contains("removed · high impedance"))
  let clean = { ..pcb_initial(), catalog: app.catalog, loaded: true, }.open_record(
    record,
  )
  let reply : Json = { "trial": trial, "report": part, "case": 0 }
  assert_true(clean.receive_trial(reply).journal.rerun is { "same": true, .. })
  guard dc_record(pg(part, "result"), app.study, legacy=true) is Some(old) &&
    pj(record.stringify()) is Object(old_case) else {
    fail("legacy record")
  }
  assert_true(
    old
    is {
      "solver": "moonwatt-linear-dc/1",
      "before": { "milliamps": 0, .. },
      ..
    },
  )
  old_case["experiments"] = [old]
  let old_reply : Json = {
    "trial": pg(old, "trial"),
    "report": part,
    "case": 0,
  }
  assert_true(
    clean.open_record(Json::object(old_case)).receive_trial(old_reply).journal.rerun
    is { "same": true, .. },
  )
  let tampered = pj(
    record.stringify().replace_all(old="moonwatt-linear-dc/2", new="different"),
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
      "after": "disconnected",
      "pair": {
        "after": "connected",
        "before": "connected",
        "no_longer_reached": [{ "offset": 55 }],
      },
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
  assert_true(late.journal.history.is_empty())
  assert_true(pcb_field(done, "finish", "45").active_experiments().is_empty())
  assert_eq(pcb_field(done, "finish", "45").experiment_records().length(), 1)
  let first = pcb_field(chosen, "prediction", "disconnected")
  let wrong : Json = {
    "command": "experiment",
    "trial": first.copper_trial(),
    "report": report,
    "case": 0,
  }
  let (failed, _) = pcb_study_reply(first, wrong)
  let (corrected, _) = pcb_study_reply(
    pcb_field(failed, "prediction", "connected"),
    reply,
  )
  let exported = pj(corrected.make_record().stringify())
  guard exported
    is {
      "experiments": [
        {
          "trial": { "prediction": "disconnected", .. },
          "solver": "saved-copper/3",
          "scored": "pair",
          ..
        },
        {
          "trial": { "prediction": "connected", .. },
          "after": "disconnected",
          "pair": { "after": "connected", .. },
          ..
        },
      ],
      ..
    } else {
    fail("Two distinct predictions should survive export")
  }
  let reopened = m.open_record(exported)
  let second : Json = { "trial": trial, "report": report, "case": 1 }
  assert_true(
    reopened.receive_trial(wrong).journal.rerun is { "same": true, .. },
  )
  assert_true(
    reopened.receive_trial(second).journal.rerun is { "same": true, .. },
  )
  let other = {
    ..reopened,
    catalog: { "source": { "sha256": pcb_hash("different") } },
  }
  assert_true(other.receive_trial(wrong).journal.rerun == @json.null)
  guard trial is Object(fields) && record is Object(old_case) else {
    fail("record")
  }
  let legacy = fields.copy()
  legacy.remove("scope")
  let unscoped = Json::object(legacy)
  let historical = copper_record(unscoped, report)
  assert_true(
    historical is { "solver": "saved-copper/2", .. } &&
    pg(historical, "pair") == @json.null,
  )
  old_case["experiments"] = [historical]
  let legacy_reply : Json = { "trial": unscoped, "report": report, "case": 0 }
  assert_true(
    m.open_record(Json::object(old_case)).receive_trial(legacy_reply).journal.rerun
    is { "same": true, .. },
  )
  let switched = pcb_field(done, "net", "GND")
  assert_eq(switched.study.prediction, "")
  assert_eq(switched.study.target, "")
}

///|
test "late replies cannot replace the second E1 with the first on the same net" {
  let source : Json = { "sha256": pcb_hash("fixture") }
  let a = {
    ..pcb_initial(),
    busy: true,
    loaded: true,
    catalog: { "source": source },
    net: "GND",
    study: { ..Study::new(), start: "10", finish: "21", },
  }
  let reply : Json = {
    "command": "net",
    "request": a.net_request(),
    "report": { "source": source, "result": { "net": "GND" } },
    "route": { "endpoints": { "start": 10, "end": 21 } },
  }
  let (first, _) = pcb_study_reply(a, pj(reply.stringify()))
  assert_true(first.study.route != @json.null)
  for
    stale in [
      pcb_field(a, "finish", "22"),
      pcb_field(a, "start", "11"),
      pcb_field(a, "layer", "B.Cu"),
      { ..a, catalog: @json.null, },
    ] {
    let (next, _) = pcb_study_reply(stale, reply)
    assert_false(next.busy)
    assert_true(next.study == stale.study && next.report == @json.null)
  }
}

///|
test "drawing a path keeps the current trial and ignores a reply for a different land" {
  let source : Json = { "sha256": pcb_hash("fixture") }
  let a = {
    ..pcb_initial(),
    busy: true,
    loaded: true,
    catalog: { "source": source },
    report: { "source": source, "result": { "net": "GND" } },
    schematic: { "source": source },
    copper_svg: "base",
    net: "GND",
    study: {
      ..Study::new(),
      start: "10",
      finish: "21",
      prediction: "connected",
      target: "7",
      experiment: { "after": "disconnected" },
    },
  }
  let reply : Json = {
    "command": "net",
    "source_sha256": pcb_hash("fixture"),
    "request": a.net_request(context=true),
    "route": { "endpoints": { "start": 10, "end": 21 }, "svg": "path" },
  }
  let (drawn, _) = pcb_study_reply(a, reply)
  assert_eq(ps(drawn.study.route, "svg"), "path")
  assert_eq(drawn.copper_svg, "base")
  assert_true({ ..drawn.study, route: a.study.route, } == a.study)
  let changed = pcb_field(a, "finish", "22")
  let (ignored, _) = pcb_study_reply(changed, reply)
  assert_true(ignored.study == changed.study)
}
