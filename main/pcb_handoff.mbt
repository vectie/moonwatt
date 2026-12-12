///|
#derive(Eq)
struct Journal {
  continuing : Bool
  history : Array[Json]
  rerun : Json
  report_hash : String
  report_name : String
  record : Json
  trials : Array[Json]
  verified : Map[String, String]
  notes : Array[Json]
  note : String
  alternative : String
}

///|
fn Journal::new() -> Journal {
  {
    continuing: false,
    history: [],
    rerun: @json.null,
    report_hash: "",
    report_name: "",
    record: @json.null,
    trials: [],
    verified: Map([]),
    notes: [],
    note: "",
    alternative: "",
  }
}

///|
fn pcb_hash(data : String) -> String {
  @crypto.bytes_to_hex_string(@crypto.sha256(@utf8.encode(data)))
}

///|
fn PcbInspector::selection_items(m : PcbInspector) -> Array[Json] {
  m
  .objects()
  .filter_map(o => {
    if pg(o, "resolved") == Json::boolean(true) {
      Some({ "offset": pg(pg(o, "evidence"), "start_utf16") })
    } else {
      None
    }
  })
}

///|
fn PcbInspector::annotate(m : PcbInspector) -> PcbInspector {
  if !m.loaded ||
    m.journal.note.trim().is_empty() ||
    m.selection_items().is_empty() {
    return {
      ..m,
      error: "Choose a resolved source object and enter an evidence note.",
    }
  }
  let notes = m.journal.notes.copy()
  notes.push({
    "design": pcb_digest(m.catalog),
    "report": if m.matched() {
      m.journal.report_hash
    } else {
      ""
    },
    "selection": m.selection_items(),
    "finding": m.finding,
    "reference": ps(pg(m.component, "result"), "reference"),
    "candidate": m.journal.alternative,
    "note": m.journal.note,
    "state": "unverified",
  })
  {
    ..m,
    error: "",
    notice: "Note saved in this session. Export the case in Compare & reopen to keep it.",
    journal: { ..m.journal, notes, alternative: "", note: "", },
  }
}

///|
fn PcbInspector::make_record(m : PcbInspector) -> Json {
  let inputs : Array[Json] = []
  let outputs : Array[Json] = []
  let source = pg(m.catalog, "source")
  let report = if m.matched() { m.fabrication } else { @json.null }
  let sha = pcb_digest(m.catalog)
  fn add(path : String, hash : String, role : String) {
    if hash.length() == 64 {
      inputs.push({ "path": path, "sha256": hash, "role": role })
    }
  }
  add(ps(source, "path"), sha, "active design")
  if m.matched() {
    add(m.journal.report_name, m.journal.report_hash, "manufacturing review")
    add(
      "Original PcbDoc",
      ps(pg(report, "comparison"), "original_sha256"),
      "upstream design",
    )
    for f in pa(pg(report, "artifacts")) {
      add(ps(f, "path"), ps(f, "sha256"), "manufacturing output")
    }
  }
  for
    (side, slot) in [
      (m.side, m.current_photo()),
      (if m.side == "front" { "back" } else { "front" }, m.other),
    ] {
    let project = pj(slot.project)
    if slot.hash != "" &&
      ps(project, "source_sha256") == sha &&
      ps(project, "side") == side &&
      ps(project, "image_sha256") == slot.hash {
      add(side + " image", slot.hash, "photograph")
      add(side + " project JSON", pcb_hash(slot.project), "photo ledger")
    }
  }
  let compare = if pcb_digest(m.comparison) == sha ||
    ps(pg(m.comparison, "result"), "kind") == "plots" {
    pg(m.comparison, "result")
  } else {
    @json.null
  }
  let candidate = pg(compare, "candidate")
  add(ps(candidate, "path"), ps(candidate, "sha256"), "comparison design")
  for side in ["baseline", "candidate"] {
    for f in pa(pg(pg(compare, "comparison"), side)) {
      add(ps(f, "name"), ps(f, "sha256"), side + " CAM")
    }
  }
  if compare != @json.null {
    outputs.push({
      "name": "moonwatt-comparison.json",
      "sha256": pcb_hash(m.comparison.stringify()),
    })
  }
  if m.report != @json.null && pcb_digest(m.report) == sha {
    outputs.push({
      "name": "moonwatt-copper-report.json",
      "sha256": pcb_hash(m.report.stringify()),
    })
  }
  let (experiments, baselines) = pack_trials(m.experiment_records())
  {
    "schema": "moonwatt.case.v2",
    "experiments": experiments,
    "baselines": baselines,
    "inherited": m.inherited().length(),
    "continued_from": if m.inherited().is_empty() {
      ""
    } else {
      pcb_hash(m.journal.record.stringify())
    },
    "circuit": if !m.circuit.columns().is_empty() &&
      pcb_digest(m.circuit.report) == sha {
      m.circuit.view()
    } else {
      @json.null
    },
    "release_ready": false,
    "source": source,
    "inputs": inputs,
    "outputs": outputs,
    "engine": "MoonWatt 0.1.0 · case v2",
    "toolchain": pg(report, "toolchain"),
    "manufacturing_sha256": if m.matched() {
      m.journal.report_hash
    } else {
      ""
    },
    "net": m.net,
    "layer": m.layer,
    "selection": m.selection_items(),
    "focus_kind": if m
      .objects()
      .any(o => pg(o, "item") is { "uuid": String(_), .. }) {
      "finding"
    } else {
      "selection"
    },
    "finding": m.finding,
    "start": m.study.start,
    "finish": m.study.finish,
    "rule": m.review.rule,
    "filter": m.review.query,
    "assumptions": [
      "Saved copper only. No zone refill.", "Manual observations and isolated experiments require independent verification.",
    ],
    "blockers": pg(report, "blockers"),
    "notes": m.journal.notes.filter(n => ps(n, "design") == sha),
    "recheck": if compare != @json.null {
      [
        "Check changed or ambiguous lands and layer exposures", "Repeat copper, DRC, photo and placement checks for new bytes",
      ]
    } else {
      ["Recompute selected continuity and confirm all inputs"]
    },
  }
}

///|
fn PcbInspector::open_record(m : PcbInspector, record : Json) -> PcbInspector {
  if !["moonwatt.case.v1", "moonwatt.case.v2"].contains(ps(record, "schema")) ||
    pg(record, "release_ready") != Json::boolean(false) ||
    pcb_digest(record).length() != 64 ||
    !(pg(record, "inputs") is Array(_)) {
    return {
      ..m,
      busy: false,
      error: "Expected an engineering review case with a source digest.",
    }
  }
  guard unpack_trials(record) is Some(trials) else {
    return {
      ..m,
      busy: false,
      error: "Missing or changed model baseline. Reopen the original case.",
    }
  }
  {
    ..m,
    busy: false,
    error: "",
    raw_panel: "",
    journal: {
      ..m.journal,
      trials,
      record,
      continuing: false,
      verified: Map([]),
      rerun: @json.null,
    },
    notice: "Historical case opened. Import the same inputs to replay. No evidence was rebound.",
  }
}

///|
fn PcbInspector::can_replay(m : PcbInspector) -> Bool {
  let record = m.journal.record
  let fab = ps(record, "manufacturing_sha256")
  m.loaded &&
  pcb_digest(record) == pcb_digest(m.catalog) &&
  (fab == "" || (m.matched() && m.journal.report_hash == fab))
}

///|
fn PcbInspector::resume_record(
  m : PcbInspector,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  if !m.can_replay() {
    return (
      {
        ..m,
        error: "Open the exact design and any recorded manufacturing review before replay.",
      },
      @rabbita.none,
    )
  }
  let record = m.journal.record
  let net = ps(record, "net")
  let finding = pn(record, "finding").to_int()
  let items = pa(pg(record, "selection"))
  let has_copper = pa(pg(record, "outputs")).any(o => {
    ps(o, "name") == "moonwatt-copper-report.json"
  })
  let notes = m.journal.notes.copy()
  for note in pa(pg(record, "notes")) {
    if ps(note, "design") == pcb_digest(m.catalog) && !notes.contains(note) {
      notes.push(note)
    }
  }
  let next = {
    ..m,
    tab: "copper",
    journal: { ..m.journal, notes, },
    focus: @json.null,
    raw_panel: "",
    follow_after_pick: has_copper,
    finding: -1,
    excerpt: "",
    component: @json.null,
    lab_pin: "",
    layer: ps(record, "layer"),
    query: "",
    net,
    study: {
      ..Study::new(),
      start: ps(record, "start"),
      finish: ps(record, "finish"),
    },
    report: @json.null,
    overview: "",
    copper_svg: "",
    schematic: @json.null,
    review: {
      ..m.review,
      rule: ps(record, "rule"),
      feature: "",
      query: ps(record, "filter"),
      page: 0,
    },
  }
  // A related finding can cover several objects. Replay a direct pick by
  // its own span. Older cases did not distinguish the two origins.
  if ps(record, "focus_kind") != "selection" &&
    finding >= 0 &&
    ps(record, "manufacturing_sha256") != "" &&
    next.review.rows.get(finding) is Some(row) {
    return pcb_locate(next, pa(pg(row, "items")), finding, "", emit)
  }
  if !items.is_empty() {
    return pcb_locate(next, items, -1, "", emit)
  }
  if net != "" {
    return pcb_action({ ..next, follow_after_pick: false, }, "analyze", emit)
  }
  ({ ..next, follow_after_pick: false, }, @rabbita.none)
}
