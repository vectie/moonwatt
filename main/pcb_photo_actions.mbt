///|
fn pcb_photo_action(
  model : PcbInspector,
  action : String,
  _emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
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
  if action == "add-trace" {
    guard pj(model.project) is Object(fields) else {
      return ({ ..model, error: "Import a photo first.", }, @rabbita.none)
    }
    let ids = @investigation.photo_mark_ids(
      pa(pg(Json::object(fields), "pads")),
    )
    if !ids.contains(model.from) ||
      !ids.contains(model.to) ||
      model.from == model.to ||
      model.note.is_empty() {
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
  (model, @rabbita.none)
}

///|
fn pcb_photo_reply(
  model : PcbInspector,
  reply : Json,
) -> (PcbInspector, @rabbita.Cmd) {
  match ps(reply, "command") {
    "photo" => {
      let project = pg(reply, "project")
      let hash = ps(project, "image_sha256")
      let raw = pcb_case_read(hash, model.side)
      let saved = if ps(pj(raw), "side") == model.side &&
        ps(pj(raw), "image_sha256") == hash {
        raw
      } else {
        ""
      }
      (
        {
          ..model,
          busy: false,
          error: "",
          photo_url: ps(reply, "url"),
          from: "",
          to: "",
          mode: "inspect",
          photo_ref: "",
          pin: "",
          value: "",
          note: "",
          image_hash: hash,
          photo_width: pn(reply, "width").to_int(),
          photo_height: pn(reply, "height").to_int(),
          candidates: pg(reply, "candidates").stringify(),
          project: if saved.is_empty() {
            project.stringify(indent=2)
          } else {
            saved
          },
          photo_report: "{}",
          trace_points: "[]",
          tab: "photo",
          notice: if saved.is_empty() {
            "Photo decoded locally. Add four fit datums and at least one independent check, then identify pads."
          } else {
            "Saved evidence restored for this exact photograph. Reimport the matching board for source-assisted links."
          },
        },
        @rabbita.none,
      )
    }
    "project" => {
      let project = pg(reply, "project")
      if model.image_hash == "" ||
        ps(project, "image_sha256") != model.image_hash ||
        ps(project, "side") != model.side {
        return (
          {
            ..model,
            busy: false,
            error: "Open the matching photo and side first. The active ledger was preserved.",
          },
          @rabbita.none,
        )
      }
      (
        {
          ..model,
          busy: false,
          error: "",
          project: project.stringify(indent=2),
          from: "",
          to: "",
          note: "",
          trace_points: "[]",
          photo_report: "{}",
          notice: "Evidence project imported. Reconstruction validates it against the matching photograph and source.",
        },
        @rabbita.none,
      )
    }
    "reconstructed" => {
      if pg(pg(reply, "report"), "project") != pj(model.project) {
        return (
          {
            ..model,
            busy: false,
            notice: "Evidence changed while reconstructing. Reconstruct again to use the current ledger.",
          },
          @rabbita.none,
        )
      }
      (
        {
          ..model,
          busy: false,
          error: "",
          photo_report: pg(reply, "report").stringify(),
          schematic_origin: "photo",
          tab: "schematic",
          notice: "Reconstruction completed. Hypotheses remain separate and are excluded from the exported netlist.",
        },
        @rabbita.none,
      )
    }
    _ => (model, @rabbita.none)
  }
}
