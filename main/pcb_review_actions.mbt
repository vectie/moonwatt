///|
fn pcb_review_action(
  model : PcbInspector,
  action : String,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  if action == "return-finding" {
    let mut review = model.review
    if !review.matches().contains(model.finding) {
      review = { ..review, query: "", rule: "all", feature: "", }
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
  (model, @rabbita.none)
}

///|
fn pcb_review_reply(
  model : PcbInspector,
  reply : Json,
) -> (PcbInspector, @rabbita.Cmd) {
  match ps(reply, "command") {
    "features" => {
      if !model.matched() ||
        ps(reply, "digest") != pcb_digest(model.catalog) ||
        ps(reply, "report_hash") != model.journal.report_hash {
        return (
          {
            ..model,
            busy: false,
            error: "Source or report changed. Rebuild groups.",
          },
          @rabbita.none,
        )
      }
      (
        {
          ..model,
          busy: false,
          notice: "Physical groups available. All original findings remain.",
          review: {
            ..model.review,
            features: pg(reply, "features"),
            feature: "",
            page: 0,
            rule: "errors",
            query: "",
          },
        },
        @rabbita.none,
      )
    }
    "handoff" => (model.open_record(pg(reply, "project")), @rabbita.none)
    "digest" => {
      let files = model.journal.verified.copy()
      files[ps(reply, "sha256")] = ps(reply, "name")
      (
        { ..model, journal: { ..model.journal, verified: files, }, },
        @rabbita.none,
      )
    }
    "verified" =>
      (
        {
          ..model,
          busy: false,
          notice: "File digests checked. This does not load the files as an active design.",
        },
        @rabbita.none,
      )
    "comparison" =>
      (
        {
          ..model,
          comparison: pg(reply, "report"),
          delta_index: "0",
          busy: false,
          error: "",
          notice: "Comparison recorded. Source files and review decisions are unchanged.",
        },
        pcb_jump("pcb-delta"),
      )
    "fabrication" => {
      let report = pg(reply, "report")
      if ps(report, "schema") != "moonwatt.fabrication-review.v1" ||
        ps(pg(report, "source"), "sha256").length() != 64 ||
        pg(report, "release_ready") != Json::boolean(false) ||
        ps(report, "status") != "blocked" ||
        !(pg(report, "assembly") is Object(_)) ||
        !(pg(report, "comparison") is Object(_)) ||
        !(pg(report, "cam") is Object(_)) ||
        pa(pg(report, "blockers")).is_empty() {
        return (
          {
            ..model,
            busy: false,
            error: "Expected a MoonWatt engineering review with explicit unresolved release status. Import a report generated by scripts/export-elf-jlc.mbtx.",
          },
          @rabbita.none,
        )
      }
      (
        {
          ..model,
          busy: false,
          error: "",
          fabrication: report,
          library: { ..model.library, position: -1, draft: Map([]), },
          journal: {
            ..model.journal,
            report_hash: ps(reply, "sha256"),
            report_name: ps(reply, "name"),
          },
          review: Review::new(report),
          finding: -1,
          fabrication_query: "",
          tab: "fabrication",
          notice: "Manufacturing review imported locally. Review the source hash, checks and unresolved release items before using any export.",
        },
        @rabbita.none,
      )
    }
    _ => (model, @rabbita.none)
  }
}
