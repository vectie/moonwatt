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
  if !model.busy && action == "resume" {
    return model.resume_record(emit)
  }
  if action.split(":").to_array() is ["rerun", raw] {
    return model.rerun_trial(@string.parse_int(raw) catch { _ => -1 }, emit)
  }
  if !model.busy && action == "annotate" {
    return (model.annotate(), @rabbita.none)
  }
  if action == "save-research" {
    return (model.record_part(), @rabbita.none)
  }
  if action == "export-research" {
    pcb_download(
      "moonwatt-part-research.json",
      model.library.export_json().stringify(indent=2),
      "application/json",
    )
    return (model, @rabbita.none)
  }
  if action.split(":").to_array() is ["research", raw] {
    let position = @string.parse_int(raw) catch { _ => -1 }
    return (
      { ..model, library: { ..model.library, position, draft: Map([]), }, },
      pcb_jump("part-research"),
    )
  }
  if action == "raw-component" || action == "raw-report" {
    return (
      {
        ..model,
        raw_panel: if model.raw_panel == action {
          ""
        } else {
          action
        },
      },
      @rabbita.none,
    )
  }
  if action == "clear-focus" {
    return (
      { ..model, focus: @json.null, finding: -1, excerpt: "", },
      @rabbita.none,
    )
  }
  if action.has_prefix("download-") {
    pcb_export(model, action)
    return (model, @rabbita.none)
  }
  if action.split(":").to_array() is [op, raw] &&
    (op == "identify" || op == "confirm-mark") {
    let index = @string.parse_int(raw) catch { _ => -1 }
    return (model.identify_mark(index, op == "confirm-mark"), @rabbita.none)
  }
  if action.split(":").to_array() is [_, _] {
    return pcb_review_action(model, action, emit)
  }
  match action {
    "return-finding" => pcb_review_action(model, action, emit)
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
      "analyze" =>
        {
          "command": "net",
          "net": model.net,
          "layer": model.layer,
          "start": @string.parse_int(model.study.start) catch {
            _ => -1
          },
          "finish": @string.parse_int(model.study.finish) catch {
            _ => -1
          },
        }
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
