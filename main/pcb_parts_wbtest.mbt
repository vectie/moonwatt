///|
fn test_part(spec : String, footprint : String, label : String) -> Json {
  {
    "populate": "assemble",
    "reference": label,
    "specification": spec,
    "footprint": footprint,
    "value": "100nF",
    "source_fields": { "symbol": "Cap", "存货编码": "42" },
  }
}

///|
fn recorded_part(part : Json) -> PcbInspector {
  let sha = pcb_hash("board")
  let m = pcb_initial()
  let entry = {
    ..m,
    loaded: true,
    catalog: { "source": { "sha256": sha } },
    fabrication: {
      "source": { "sha256": sha },
      "assembly": { "parts": [part] },
    },
    journal: { ..m.journal, report_hash: pcb_hash("report"), },
    library: {
      ..m.library,
      position: 0,
      draft: Map([
        ("part-mpn", "test only"),
        ("part-evidence", "test reference"),
      ]),
    },
  }
  entry.record_part()
}

///|
test "reusable research requires exact electrical and package evidence and does not rewrite BOM" {
  let part = test_part("25V X5R", "A:0402", "C1")
  let m = recorded_part(part)
  let exported = m.library.export_json()
  let clean = pcb_initial()
    .merge_library(pj(exported.stringify()))
    .merge_library(exported)
  let lib = clean.library
  assert_eq(lib.entries.length(), 1)
  assert_eq(
    lib.lookup(test_part("25V X5R", "A:0402", "C4"), "different").length(),
    1,
  )
  assert_true(
    lib.lookup(test_part("16V X7R", "A:0402", "C2"), "different").is_empty(),
  )
  assert_true(
    lib.lookup(test_part("25V X5R", "B:0402", "C3"), "different").is_empty(),
  )
  assert_eq(pa(pg(pg(m.fabrication, "assembly"), "parts"))[0], part)
  assert_true(m.journal.notes.is_empty())
  let bad = clean.merge_library({
    "schema": "moonwatt.parts.v1",
    "entries": [{ "state": "approved" }],
  })
  assert_true(bad.library == lib && bad.error != "")
}

///|
test "removing a local candidate leaves board evidence unchanged and undo avoids duplicates" {
  let m = recorded_part(test_part("25V X5R", "A:0402", "C1"))
  let (removed, _) = pcb_update(
    m,
    Action("remove-candidate:0"),
    pcb_test_emit(),
  )
  assert_true(removed.library.entries.is_empty())
  assert_eq(removed.fabrication, m.fabrication)
  assert_true(removed.library.export_json() is { "entries": [], .. })
  let (restored, _) = pcb_update(
    removed,
    Action("undo-removal"),
    pcb_test_emit(),
  )
  assert_eq(restored.library.entries, m.library.entries)
  let merged = removed.merge_library(m.library.export_json())
  assert_eq(merged.undo_candidate_removal().library.entries, m.library.entries)
}

///|
test "missing specifications stay position bound and conflicting labels remain visible" {
  let a = test_part("", "A:0402", "C1")
  let m = recorded_part(a)
  assert_eq(m.library.lookup(a, m.journal.report_hash).length(), 1)
  assert_true(m.library.lookup(a, "other").is_empty())
  assert_true(
    m.library
    .lookup(test_part("", "A:0402", "C2"), m.journal.report_hash)
    .is_empty(),
  )
  let q = part_question({
    "reference": "U15",
    "value": "SGM2588C",
    "source_fields": { "symbol": "SGM2588D" },
  })
  assert_true(q.contains("SGM2588C") && q.contains("SGM2588D"))
}
