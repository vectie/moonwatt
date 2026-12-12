///|
fn pcb_study_action(
  model : PcbInspector,
  action : String,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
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
  (model, @rabbita.none)
}

///|
fn pcb_study_reply(
  model : PcbInspector,
  reply : Json,
) -> (PcbInspector, @rabbita.Cmd) {
  match ps(reply, "command") {
    "experiment" => {
      let report = pg(reply, "report")
      let valid = model.loaded &&
        pcb_digest(report) == pcb_digest(model.catalog) &&
        pg(reply, "trial") == model.copper_trial() &&
        ps(pg(report, "result"), "net") == model.net
      (
        {
          ..model,
          busy: false,
          journal: if valid {
            model.journal.remember(copper_record(model.copper_trial(), report))
          } else {
            model.journal
          },
          study: {
            ..model.study,
            experiment: if valid {
              report
            } else {
              @json.null
            },
          },
          notice: if valid {
            "Trial kept in Compare & reopen. The original PCB is unchanged."
          } else {
            "Experiment changed. Run again."
          },
        },
        @rabbita.none,
      )
    }
    "diagram" => {
      let diagram = pg(reply, "schematic")
      if model.loaded &&
        ps(reply, "net") == model.net &&
        pcb_digest(diagram) == pcb_digest(model.catalog) {
        return (
          {
            ..model,
            busy: false,
            schematic: diagram,
            notice: "External-pin diagram ready.",
          },
          @rabbita.none,
        )
      }
      (
        {
          ..model,
          busy: false,
          notice: "Selection changed. Open the current diagram again.",
        },
        @rabbita.none,
      )
    }
    "net" => {
      let context = pg(reply, "request") is { "context": true, .. }
      let reuse = pg(reply, "report") == @json.null
      let report = if reuse { model.report } else { pg(reply, "report") }
      if !model.loaded ||
        (reuse && ps(reply, "source_sha256") != pcb_digest(model.catalog)) ||
        pcb_digest(report) != pcb_digest(model.catalog) ||
        pg(reply, "request") != model.net_request(context~) ||
        ps(pg(report, "result"), "net") != model.net {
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
          report,
          study: if context {
            { ..model.study, route: pg(reply, "route"), }
          } else {
            model.study.with_route(pg(reply, "route"))
          },
          overview: if pg(reply, "overview") != @json.null {
            ps(reply, "overview")
          } else if pg(reply, "svg") != @json.null {
            ""
          } else {
            model.overview
          },
          copper_svg: if pg(reply, "svg") == @json.null {
            model.copper_svg
          } else {
            ps(reply, "svg")
          },
          schematic: if reuse {
            model.schematic
          } else {
            pg(reply, "schematic")
          },
          notice: "Copper analysis completed. Contact witnesses and source spans are available below.",
        },
        @rabbita.none,
      )
    }
    _ => (model, @rabbita.none)
  }
}

///|
fn PcbInspector::drawing_request(m : PcbInspector, download : Bool) -> Json {
  {
    "command": "drawing",
    "net": m.net,
    "digest": pcb_digest(m.catalog),
    "layer": m.layer,
    "download": download,
  }
}

///|
fn PcbInspector::receive_drawing(
  m : PcbInspector,
  reply : Json,
) -> (PcbInspector, @rabbita.Cmd) {
  let request = pg(reply, "request")
  let download = request is { "download": true, .. }
  let svg = ps(reply, "svg")
  guard m.loaded && request == m.drawing_request(download) && svg != "" else {
    return (
      {
        ..m,
        busy: false,
        notice: "Board or layer changed. Request the current drawing again.",
      },
      @rabbita.none,
    )
  }
  if download {
    pcb_download("moonwatt-copper.svg", svg, "image/svg+xml")
    return (
      { ..m, busy: false, notice: "Full copper SVG exported.", },
      @rabbita.none,
    )
  }
  (
    {
      ..m,
      busy: false,
      overview: "",
      copper_svg: svg,
      notice: "Full copper polygons and fills shown.",
    },
    @rabbita.none,
  )
}
