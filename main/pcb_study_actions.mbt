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
      let valid = pcb_digest(report) == pcb_digest(model.catalog) &&
        pg(reply, "trial") == model.copper_trial() &&
        ps(pg(report, "result"), "net") == model.net
      (
        {
          ..model,
          busy: false,
          study: {
            ..model.study,
            experiment: if valid {
              report
            } else {
              @json.null
            },
          },
          notice: if valid {
            "Experiment complete. The original PCB is unchanged."
          } else {
            "Experiment changed. Run again."
          },
        },
        @rabbita.none,
      )
    }
    "net" => {
      let report = pg(reply, "report")
      if !model.loaded ||
        pcb_digest(report) != pcb_digest(model.catalog) ||
        pg(reply, "request") != model.net_request() ||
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
          study: model.study.with_route(pg(reply, "route")),
          copper_svg: ps(reply, "svg"),
          schematic: pg(reply, "schematic"),
          notice: "Copper analysis completed. Contact witnesses and source spans are available below.",
        },
        @rabbita.none,
      )
    }
    _ => (model, @rabbita.none)
  }
}
