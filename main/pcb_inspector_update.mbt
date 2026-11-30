///|
fn pcb_update(
  model : PcbInspector,
  msg : PcbMsg,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  match msg {
    Field(key, value) => (pcb_field(model, key, value), @rabbita.none)
    Reply(raw) => {
      let reply = pj(raw)
      match ps(reply, "command") {
        "point" => (pcb_point(model, reply), @rabbita.none)
        "error" =>
          (
            {
              ..model,
              busy: false,
              error: ps(reply, "message"),
              notice: "Step stopped. Previous successful results and editable evidence are retained.",
              loaded: if pg(reply, "reset") == Json::boolean(true) {
                false
              } else {
                model.loaded
              },
            },
            @rabbita.none,
          )
        "loaded" => {
          let catalog = pg(reply, "catalog")
          let names = pa(pg(pg(catalog, "result"), "nets"))
          let name = if names.contains(Json::string(model.net)) {
            model.net
          } else {
            match names.get(0) {
              Some(String(s)) => s
              _ => ""
            }
          }
          (
            {
              ..model,
              busy: false,
              loaded: true,
              catalog: catalog.stringify(),
              coverage: pg(reply, "coverage").stringify(),
              net: name,
              error: "",
              report: "{}",
              copper_svg: "",
              schematic: "{}",
              component: "{}",
              audit: "{}",
              photo_report: "{}",
              notice: "Design imported. Choose a net and Analyze copper. Photograph/project data is retained; source hash checks prevent mixing boards.",
            },
            @rabbita.none,
          )
        }
        "net" => {
          if ps(pg(pg(reply, "report"), "result"), "net") != model.net ||
            ps(reply, "layer") != model.layer {
            return (
              {
                ..model,
                busy: false,
                notice: "Selection changed while analyzing. Analyze the current selection to update the views.",
              },
              @rabbita.none,
            )
          }
          (
            {
              ..model,
              busy: false,
              error: "",
              report: pg(reply, "report").stringify(),
              copper_svg: ps(reply, "svg"),
              schematic: pg(reply, "schematic").stringify(),
              notice: "Copper analysis completed. Contact witnesses and source spans are available below.",
            },
            @rabbita.none,
          )
        }
        "component" =>
          (
            {
              ..model,
              busy: false,
              error: "",
              component: pg(reply, "component").stringify(),
              value: ps(pg(pg(reply, "component"), "result"), "value"),
              notice: "Component pad records are ready. Select a source line for original evidence.",
            },
            @rabbita.none,
          )
        "select-pad" => {
          let reference = ps(reply, "reference")
          let pin = ps(reply, "pin")
          if model.busy || !model.loaded || reference.is_empty() {
            return (model, @rabbita.none)
          }
          (
            {
              ..model,
              busy: true,
              reference,
              pin,
              component: "{}",
              error: "",
              notice: "Loading component and pad source records.",
            },
            pcb_effect({ "command": "component", "reference": reference }, emit),
          )
        }
        "photo" => {
          let project = pg(reply, "project")
          let saved = pcb_case_read(ps(project, "image_sha256"))
          (
            {
              ..model,
              busy: false,
              error: "",
              photo_url: ps(reply, "url"),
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
        "project" =>
          (
            {
              ..model,
              busy: false,
              error: "",
              project: pg(reply, "project").stringify(indent=2),
              photo_report: "{}",
              notice: "Evidence project imported. Reconstruction validates it against the matching photograph and source.",
            },
            @rabbita.none,
          )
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
        "audit" =>
          (
            {
              ..model,
              busy: false,
              error: "",
              audit: pg(reply, "report").stringify(),
              notice: "Whole-board net audit completed. Results are saved below the selected net.",
            },
            @rabbita.none,
          )
        "progress" =>
          (
            {
              ..model,
              notice: "Auditing \{ps(reply,"index")} / \{ps(reply,"total")} nets · \{ps(reply,"name")}",
            },
            @rabbita.none,
          )
        "evidence" =>
          (
            {
              ..model,
              busy: false,
              error: "",
              component: pg(reply, "evidence").stringify(),
              notice: "Original source text retrieved from the imported file.",
            },
            @rabbita.none,
          )
        _ => (model, @rabbita.none)
      }
    }
    Action(action) => {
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
        let hash = ps(pg(pj(model.catalog), "source"), "sha256")
        if hash.is_empty() {
          return (
            { ..model, error: "Import the matching source design first.", },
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
        match action {
          "download-project" =>
            pcb_download(
              "moonwatt-photo-project.json",
              model.project,
              "application/json",
            )
          "download-netlist" =>
            pcb_download(
              "moonwatt-reconstruction.net",
              if model.schematic_origin == "photo" {
                ps(pj(model.photo_report), "netlist")
              } else {
                ps(pg(pj(model.schematic), "result"), "netlist")
              },
              "text/plain",
            )
          "download-audit" =>
            pcb_download(
              "moonwatt-whole-board-audit.json",
              model.audit,
              "application/json",
            )
          "download-report" =>
            pcb_download(
              "moonwatt-copper-report.json",
              model.report,
              "application/json",
            )
          "download-svg" =>
            pcb_download(
              "moonwatt-copper.svg",
              model.copper_svg,
              "image/svg+xml",
            )
          "download-schematic" =>
            pcb_download(
              "moonwatt-schematic.svg",
              if model.schematic_origin == "photo" {
                ps(pj(model.photo_report), "svg")
              } else {
                ps(pg(pj(model.schematic), "result"), "svg")
              },
              "image/svg+xml",
            )
          _ => ()
        }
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
        return (
          { ..model, busy: true, },
          pcb_effect({ "command": "cancel" }, emit),
        )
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
          "board-file" =>
            { "command": "file", "kind": "board", "input": "pcb-design-file" }
          "photo-file" =>
            { "command": "file", "kind": "photo", "input": "pcb-photo-file" }
          "project-file" =>
            {
              "command": "file",
              "kind": "project",
              "input": "pcb-project-file",
            }
          "analyze" =>
            { "command": "net", "net": model.net, "layer": model.layer }
          "audit" => { "command": "audit" }
          "component" =>
            { "command": "component", "reference": model.reference }
          "component-next" =>
            {
              "command": "component",
              "reference": ps(pg(pj(model.component), "result"), "reference"),
              "offset": pg(pg(pj(model.component), "result"), "next_offset"),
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
            { "command": "reconstruct", "project": project }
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
  }
}
