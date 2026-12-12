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
  if !model.busy && action == "annotate" {
    return (model.annotate(), @rabbita.none)
  }
  if action == "clear-focus" {
    return (
      { ..model, focus: @json.null, finding: -1, excerpt: "", },
      @rabbita.none,
    )
  }
  if !model.busy &&
    (action == "lab-tx" || action == "lab-pullup") &&
    known_elf(pcb_digest(model.catalog)) {
    let target = if action == "lab-tx" {
      pcb_lab_entry("P26", "8")
    } else {
      pcb_lab_entry("R81", "2")
    }
    let next = pcb_field(model, "net", target.net)
    return pcb_action(
      {
        ..next,
        lab_pin: target.lab_pin,
        reference: target.reference,
        layer: "All",
        query: "",
      },
      "component",
      emit,
    )
  }
  if action == "restore-study" {
    return (
      { ..model, study: { ..model.study, load: "open", resistance: "", }, },
      @rabbita.none,
    )
  }
  if action == "signal" {
    let pads = pa(pg(pg(model.component, "result"), "pads"))
    guard pads.filter(p => ps(p, "net") != "VCC_3V3") is [pad] else {
      return (model, @rabbita.none)
    }
    let next = pcb_field(model, "net", ps(pad, "net"))
    return pcb_locate(
      {
        ..next,
        study: {
          ..next.study,
          start: ps(pg(pad, "evidence"), "start_utf16"),
          finish: "",
        },
        follow_after_pick: true,
        layer: "All",
        query: "",
        schematic_origin: "source",
      },
      [{ "offset": pg(pg(pad, "evidence"), "start_utf16") }],
      -1,
      "",
      emit,
    )
  }
  if action == "return-finding" {
    let mut review = model.review
    if !review.matches().contains(model.finding) {
      review = { ..review, query: "", rule: "all", }
    }
    for i, n in review.matches() {
      if n == model.finding {
        review = { ..review, page: i / pcb_page_size * pcb_page_size, }
        break
      }
    }
    return (
      { ..model, review, tab: "fabrication", },
      pcb_jump("finding-\{model.finding}"),
    )
  }
  if action.split(":").to_array() is [kind, v] {
    let index = @string.parse_int(v) catch {
      _ => return (model, @rabbita.none)
    }
    if index < 0 {
      return (model, @rabbita.none)
    }
    match kind {
      "findings" =>
        return (
          { ..model, review: { ..model.review, page: index, }, },
          @rabbita.none,
        )
      "inventory" =>
        return (
          { ..model, review: { ..model.review, part_page: index, }, },
          @rabbita.none,
        )
      "finding" =>
        if model.review.rows.get(index) is Some(row) {
          return pcb_locate(model, pa(pg(row, "items")), index, "", emit)
        }
      "part" =>
        if model.matched() &&
          pa(pg(pg(model.fabrication, "assembly"), "parts")).get(index)
          is Some(part) {
          return pcb_locate(
            model,
            [{ "offset": pg(pg(part, "evidence"), "start_utf16") }],
            -1,
            "",
            emit,
          )
        }
      "pick" => return pcb_locate(model, [{ "offset": index }], -1, "", emit)
      "bom" =>
        if model.matched() && model.objects().get(index) is Some(obj) {
          return (
            {
              ..model,
              tab: "fabrication",
              review: { ..model.review, part_page: 0, inventory: "all", },
              fabrication_query: ps(obj, "reference"),
            },
            pcb_jump("pcb-inventory"),
          )
        }
      "follow" =>
        if model.objects().get(index) is Some(obj) {
          let next = pcb_field(model, "net", ps(obj, "net"))
          let start = if ps(obj, "kind") == "pad" {
            ps(pg(obj, "evidence"), "start_utf16")
          } else {
            ""
          }
          return pcb_action(
            {
              ..next,
              query: "",
              layer: "All",
              schematic_origin: "source",
              study: { ..next.study, start, finish: "", },
            },
            "analyze",
            emit,
          )
        }
      _ => ()
    }
  }
  if action == "candidates" {
    return (
      { ..model, show_candidates: !model.show_candidates, },
      @rabbita.none,
    )
  }
  if action == "mark-coordinate" {
    let x = @string.parse_double(model.pixel_x) catch {
      _ =>
        return (
          { ..model, error: "Enter a valid image pixel X.", },
          @rabbita.none,
        )
    }
    let y = @string.parse_double(model.pixel_y) catch {
      _ =>
        return (
          { ..model, error: "Enter a valid image pixel Y.", },
          @rabbita.none,
        )
    }
    if !x.is_finite() || !y.is_finite() {
      return (
        { ..model, error: "Pixel coordinates must be finite.", },
        @rabbita.none,
      )
    }
    let point : Json = { "x": x, "y": y }
    return (pcb_point(model, point), @rabbita.none)
  }
  if action == "bind-source" {
    guard pj(model.project) is Object(fields) else {
      return (model, @rabbita.none)
    }
    let hash = ps(pg(model.catalog, "source"), "sha256")
    if hash.is_empty() || !model.loaded {
      return (
        { ..model, error: "Import the matching source design first.", },
        @rabbita.none,
      )
    }
    let prior = ps(pj(model.project), "source_sha256")
    if prior != "" && prior != hash {
      return (
        {
          ..model,
          error: "This ledger belongs to a different source. Keep it as historical evidence and start a separate case.",
        },
        @rabbita.none,
      )
    }
    fields["source_sha256"] = Json::string(hash)
    return (
      {
        ..model,
        project: Json::object(fields).stringify(indent=2),
        photo_report: "{}",
        notice: "Current design bound to this case. Pin coordinates and copper paths must still match.",
      },
      @rabbita.none,
    )
  }
  if action.has_prefix("download-") {
    pcb_export(model, action)
    return (model, @rabbita.none)
  }
  if action == "add-trace" {
    guard pj(model.project) is Object(fields) else {
      return ({ ..model, error: "Import a photo first.", }, @rabbita.none)
    }
    if model.from.is_empty() || model.to.is_empty() || model.note.is_empty() {
      return (
        { ..model, error: "Enter both pad IDs and an evidence note.", },
        @rabbita.none,
      )
    }
    let traces = pa(fields.get("traces").unwrap_or(Json::array([]))).copy()
    traces.push({
      "from": model.from,
      "to": model.to,
      "basis": model.basis,
      "note": model.note,
      "points": pa(pj(model.trace_points)),
    })
    fields["traces"] = Json::array(traces)
    return (
      {
        ..model,
        project: Json::object(fields).stringify(),
        photo_report: "{}",
        trace_points: "[]",
        error: "",
        notice: "Connection evidence recorded. Reconstruct to validate it.",
      },
      @rabbita.none,
    )
  }
  if action == "clear-trace" {
    return ({ ..model, trace_points: "[]", }, @rabbita.none)
  }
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
      "demo" => { "command": "demo" }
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
      "experiment" => { "command": "experiment", "change": model.study.change }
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
