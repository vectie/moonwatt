///|
fn pcb_update(
  model : PcbInspector,
  msg : PcbMsg,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  match msg {
    Field("net", value) =>
      (
        pcb_field(
          { ..model, focus: @json.null, excerpt: "", finding: -1, lab_pin: "", },
          "net",
          value,
        ),
        @rabbita.none,
      )
    Field(key, value) => (pcb_field(model, key, value), @rabbita.none)
    Reply(raw) => pcb_reply(model, pj(raw), emit)
    Action(action) => pcb_action(model, action, emit)
  }
}

///|
fn pcb_action(
  model : PcbInspector,
  action : String,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  if action.split(":").to_array() is [op, raw] {
    let index = @string.parse_int(raw) catch {
      _ => return (model, @rabbita.none)
    }
    return match op {
      "probe" if !model.busy => {
        let probe = raw.to_owned()
        if probe == model.circuit.probe &&
          model.circuit.settings.get("node-mode") == Some("copper") {
          return (model, pcb_jump("node-study"))
        }
        let c = model.circuit.switch_probe(probe)
        { ..model, circuit: c, }.circuit_action("neighborhood", -1, emit)
      }
      "lab-edit" if !model.busy => (model.apply_lab_edit(index), @rabbita.none)
      "extend" if !model.busy => {
        let c = model.circuit.set("node-expand-" + raw.to_owned(), "yes")
        { ..model, circuit: c, }.circuit_action("neighborhood", -1, emit)
      }
      "toggle-node" if !model.busy => {
        let key = "node-remove-" + raw.to_owned()
        let removed = model.circuit.settings.get(key) == Some("yes")
        (
          pcb_field(model, key, if removed { "no" } else { "yes" }),
          @rabbita.none,
        )
      }
      "branch-left" | "branch-right" | "expand-net" =>
        model.circuit_action(op.to_owned(), index, emit)
      "restore-island" if index >= 0 &&
        model.journal.trials.get(index) is Some(e) =>
        model.reopen_circuit(pg(pg(e, "trial"), "view"), emit)
      "rerun" => model.rerun_trial(index, emit)
      "research" =>
        (
          {
            ..model,
            library: { ..model.library, position: index, draft: Map([]), },
          },
          if index >= 0 {
            pcb_jump("part-research")
          } else {
            @rabbita.none
          },
        )
      "remove-candidate" => (model.remove_candidate(index), @rabbita.none)
      "set-hypothesis" => (model.set_hypothesis(index), @rabbita.none)
      "identify" | "confirm-mark" =>
        (model.identify_mark(index, op == "confirm-mark"), @rabbita.none)
      _ => pcb_review_action(model, op, index, emit)
    }
  }
  if action == "download-svg" && model.copper_svg == "" {
    return pcb_worker_action(model, "export-full", emit)
  }
  if action.has_prefix("download-") {
    pcb_export(model, action)
    return (model, @rabbita.none)
  }
  match action {
    "continue-case" if !model.busy && model.can_replay() =>
      (model.continue_case(), @rabbita.none)
    "session-only" =>
      (
        {
          ..model,
          journal: { ..model.journal, continuing: false, },
          notice: "Current session only. The original file stays unchanged.",
        },
        @rabbita.none,
      )
    "keep-node" => (model.keep_node(), @rabbita.none)
    "reopen-circuit" =>
      model.reopen_circuit(pg(model.journal.record, "circuit"), emit)
    "reset-node" if !model.busy => {
      let c = { ..model.circuit, settings: Map([("node-mode", "copper")]), }
      { ..model, circuit: c, }.circuit_action("neighborhood", -1, emit)
    }
    "clear-observation" => {
      let fields : Map[String, String] = Map([])
      for k, v in model.circuit.settings {
        if !k.has_prefix("node-observe-") {
          fields[k] = v
        }
      }
      (
        { ..model, circuit: { ..model.circuit, settings: fields, }, },
        @rabbita.none,
      )
    }
    "node-ground" => (pcb_field(model, "node-drive", "0"), @rabbita.none)
    "node-supply" => (pcb_field(model, "node-drive", "3.3"), @rabbita.none)
    "open-chain"
    | "open-divider"
    | "explore-component"
    | "circuit-back"
    | "compare-pullups"
    | "neighborhood" => model.circuit_action(action, -1, emit)
    "resume" if !model.busy => model.resume_record(emit)
    "keep-dc" => (model.keep_dc(), @rabbita.none)
    "clear-trials" if !model.busy =>
      (
        {
          ..model,
          journal: { ..model.journal, history: [], },
          notice: "Kept trials cleared. Current experiments still export.",
        },
        @rabbita.none,
      )
    "annotate" if !model.busy => (model.annotate(), @rabbita.none)
    "save-research" if !model.busy => (model.record_part(), @rabbita.none)
    "undo-removal" => (model.undo_candidate_removal(), @rabbita.none)
    "export-research" => {
      pcb_download(
        "moonwatt-part-research.json",
        model.library.export_json().stringify(indent=2),
        "application/json",
      )
      (model, @rabbita.none)
    }
    _ if action.has_prefix("raw-") => {
      let raw_panel = if model.raw_panel == action { "" } else { action }
      ({ ..model, raw_panel, }, @rabbita.none)
    }
    "clear-focus" =>
      ({ ..model, focus: @json.null, finding: -1, excerpt: "", }, @rabbita.none)
    "return-finding" => pcb_return_finding(model)
    "lab-tx" | "lab-pullup" | "signal" | "restore-study" =>
      pcb_study_action(model, action, emit)
    "mark-coordinate"
    | "candidates"
    | "bind-source"
    | "add-trace"
    | "clear-trace" => pcb_photo_action(model, action, emit)
    _ => pcb_worker_action(model, action, emit)
  }
}

///|
fn pcb_worker_action(
  model : PcbInspector,
  action : String,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  if action == "cancel" {
    return ({ ..model, busy: true, }, pcb_effect({ "command": "cancel" }, emit))
  }
  if model.busy {
    return (model, @rabbita.none)
  }
  let request : Json = if action.has_prefix("evidence:") {
    let tokens = action.split(":").to_array()
    if tokens.length() != 3 {
      return (model, @rabbita.none)
    }
    let start = @string.parse_int(tokens[1]) catch {
      _ => return (model, @rabbita.none)
    }
    let end = @string.parse_int(tokens[2]) catch {
      _ => return (model, @rabbita.none)
    }
    { "command": "evidence", "start": start, "end": end }
  } else {
    match action {
      "features" =>
        {
          "command": "features",
          "report_hash": model.journal.report_hash,
          "review": {
            "source": pg(model.fabrication, "source"),
            "drc": pg(model.fabrication, "drc"),
            "assembly": { "parts": [] },
          },
        }
      "demo" => { "command": "demo" }
      "demo-rc" => { "command": "demo", "example": "rc" }
      "import-research" =>
        { "command": "file", "kind": "parts", "input": "pcb-part-library" }
      "handoff" =>
        { "command": "file", "kind": "handoff", "input": "pcb-handoff" }
      "verify" => { "command": "verify" }
      "plots" => { "command": "plots" }
      "revision" =>
        { "command": "file", "kind": "revision", "input": "pcb-revision-file" }
      "board-file" =>
        { "command": "file", "kind": "board", "input": "pcb-design-file" }
      "photo-file" =>
        {
          "command": "file",
          "kind": "photo",
          "input": "pcb-photo-file",
          "side": model.side,
        }
      "project-file" =>
        { "command": "file", "kind": "project", "input": "pcb-project-file" }
      "experiment" =>
        {
          "command": "experiment",
          "digest": pcb_digest(model.catalog),
          "trial": model.copper_trial(),
          "case": "",
        }
      "draw-full" | "export-full" =>
        model.drawing_request(action == "export-full")
      "analyze" => model.net_request()
      "route-context" => model.net_request(context=true)
      "region" => model.region_request()
      "diagram" => { "command": "diagram", "net": model.net }
      "audit" => { "command": "audit" }
      "fabrication-file" =>
        {
          "command": "file",
          "input": "pcb-fabrication-file",
          "kind": "fabrication",
        }
      "component" => { "command": "component", "reference": model.reference }
      "component-next" =>
        {
          "command": "component",
          "reference": ps(pg(model.component, "result"), "reference"),
          "offset": pg(pg(model.component, "result"), "next_offset"),
        }
      "reconstruct" => {
        let project = @json.parse(model.project) catch {
          _ =>
            return (
              {
                ..model,
                error: "Evidence JSON is invalid. Correct it before reconstructing.",
              },
              @rabbita.none,
            )
        }
        { "command": "reconstruct", "project": project, "side": model.side }
      }
      _ => return (model, @rabbita.none)
    }
  }
  (
    {
      ..model,
      busy: true,
      error: "",
      notice: "Analyzing locally. The interface remains available while the worker runs.",
    },
    pcb_effect(request, emit),
  )
}
