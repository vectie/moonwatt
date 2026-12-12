///|
test "reopen in a clean session requires the original PCB and exact review" {
  let hash = "0123456789012345678901234567890123456789012345678901234567890123"
  let source : Json = { "sha256": hash, "path": "fixture.kicad_pcb" }
  let m = pcb_initial()
  let saved = {
    ..m,
    loaded: true,
    catalog: { "source": source },
    fabrication: { "source": source },
    journal: {
      ..m.journal,
      report_name: "report.json",
      report_hash: hash,
      note: "Verify orientation",
      alternative: "candidate",
    },
    focus: {
      "result": {
        "objects": [{ "resolved": true, "evidence": { "start_utf16": 42 } }],
        "svg": "private drawing",
      },
    },
  }.annotate()
  let record = saved.make_record()
  assert_false(record.stringify().contains("private drawing"))
  assert_true(
    record
    is {
      "selection": [{ "offset": 42, .. }],
      "notes": [{ "state": "unverified", .. }],
      "release_ready": false,
      ..
    },
  )
  let opened = m.open_record(pj(record.stringify()))
  assert_false(opened.can_replay())
  let board = { ..opened, catalog: saved.catalog, loaded: true, }
  assert_false(board.can_replay())
  let both = {
    ..board,
    fabrication: saved.fabrication,
    journal: { ..board.journal, report_hash: hash, },
  }
  assert_true(both.can_replay())
  let (pending, _) = both.resume_record(pcb_test_emit())
  assert_true(pending.busy)
  assert_eq(pending.journal.notes.length(), 1)
  let revised = { ..both, journal: { ..both.journal, report_hash: "new", }, }
  assert_false(revised.can_replay())
  assert_false(
    { ..both, catalog: { "source": { "sha256": "new design" } }, }.can_replay(),
  )
}

///|
test "manual changes drop stale finding and experiment focus" {
  let m = {
    ..pcb_initial(),
    focus: { "result": {} },
    finding: 12,
    loaded: true,
    excerpt: "prior",
  }
  let (changed, _) = pcb_reply(
    m,
    {
      "command": "component",
      "component": { "result": { "reference": "R81" } },
    },
    pcb_test_emit(),
  )
  assert_eq(changed.finding, -1)
  assert_eq(changed.excerpt, "")
  assert_true(changed.focus == @json.null)
  let (next, _) = pcb_update(m, Field("net", "NEW"), pcb_test_emit())
  assert_eq(next.finding, -1)
  assert_eq(next.net, "NEW")
  assert_true(next.focus == @json.null)
}

///|
test "reopen distinguishes a single picked span from a paired finding and keeps the traced net" {
  let sha = pcb_hash("board")
  let source : Json = { "sha256": sha }
  let fab : Json = {
    "source": source,
    "drc": {
      "violations": [{ "items": [{ "uuid": "via" }, { "uuid": "land" }] }],
    },
  }
  let m = pcb_initial()
  let selected = {
    ..m,
    loaded: true,
    net: "GND",
    study: { ..m.study, start: "11", finish: "42", },
    catalog: { "source": source },
    fabrication: fab,
    journal: { ..m.journal, report_hash: pcb_hash("fab"), },
    report: { "source": source },
    review: Review::new(fab),
    finding: 0,
    focus: {
      "result": {
        "objects": [
          {
            "item": { "offset": 42 },
            "resolved": true,
            "evidence": { "start_utf16": 42 },
          },
        ],
      },
    },
  }
  assert_true(
    selected.make_record()
    is {
      "focus_kind": "selection",
      "finding": 0,
      "selection": [{ "offset": 42, .. }],
      ..
    },
  )
  let paired : Json = {
    "source": source,
    "result": {
      "objects": [
        { "item": { "uuid": "via" }, "net": "OTHER" },
        { "item": { "uuid": "land" }, "net": "GND" },
      ],
    },
  }
  let record = { ..selected, focus: paired, }.make_record()
  assert_true(record is { "focus_kind": "finding", .. })
  let (pending, _) = selected.open_record(record).resume_record(pcb_test_emit())
  assert_true(pending.follow_after_pick)
  let (tracing, _) = pcb_located(
    pending,
    { "selection": paired, "finding": 0 },
    pcb_test_emit(),
  )
  assert_true(tracing.busy && !tracing.follow_after_pick)
  assert_true(
    tracing.net_request() is { "net": "GND", "start": 11, "finish": 42, .. },
  )
}
