///|
fn pcb_reply(
  model : PcbInspector,
  reply : Json,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  match ps(reply, "command") {
    "drawing" => model.receive_drawing(reply)
    "neighborhood" => model.receive_circuit(reply)
    "region" => {
      let region = if model.region_request() == pg(reply, "request") {
        pg(reply, "drawings")
      } else {
        @json.null
      }
      (
        {
          ..model,
          region,
          busy: false,
          notice: if region == @json.null {
            "Event changed. Inspect the current change again."
          } else {
            "Both drawings use the same board coordinates."
          },
        },
        @rabbita.none,
      )
    }
    "replay" => (model.receive_trial(reply), pcb_jump("pcb-rerun"))
    "parts" => (model.merge_library(pg(reply, "data")), @rabbita.none)
    "features"
    | "handoff"
    | "digest"
    | "verified"
    | "comparison"
    | "fabrication" => pcb_review_reply(model, reply)
    "photo" | "project" | "reconstructed" => pcb_photo_reply(model, reply)
    "net" | "experiment" | "diagram" => pcb_study_reply(model, reply)
    "point" => (pcb_point(model, reply), @rabbita.none)
    "error" => {
      let model = if pg(reply, "reset") == Json::boolean(true) {
        {
          ..model,
          focus: @json.null,
          raw_panel: "",
          photo_report: "{}",
          audit: "{}",
          study: Study::new(),
          finding: -1,
          excerpt: "",
          component: @json.null,
          overview: "",
          copper_svg: "",
          report: @json.null,
          schematic: @json.null,
        }
      } else {
        model
      }
      (
        {
          ..model,
          busy: false,
          error: ps(reply, "message"),
          follow_after_pick: false,
          lab_pin: "",
          notice: if pg(reply, "reset") == Json::boolean(true) {
            "Worker reset. Editable evidence retained. Reimport local sources."
          } else {
            "Step stopped. Previous results and editable evidence are retained."
          },
          loaded: if pg(reply, "reset") == Json::boolean(true) {
            false
          } else {
            model.loaded
          },
        },
        @rabbita.none,
      )
    }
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
      pcb_after_load(
        {
          ..model,
          busy: false,
          loaded: true,
          raw_panel: "",
          journal: {
            ..model.journal,
            continuing: model.journal.continuing &&
            pcb_digest(catalog) == pcb_digest(model.catalog),
            history: if pcb_digest(catalog) == pcb_digest(model.catalog) {
              model.journal.history
            } else {
              []
            },
            note: "",
            alternative: "",
            rerun: @json.null,
          },
          follow_after_pick: false,
          study: Study::new(),
          focus: @json.null,
          finding: -1,
          excerpt: "",
          layer: "All",
          query: "",
          catalog,
          circuit: if model.desk.page == "" &&
            pg(reply, "rc") == Json::boolean(true) {
            CircuitStudy::new().change("R1", "C1")
          } else {
            CircuitStudy::new()
          },
          region: @json.null,
          coverage: pg(reply, "coverage"),
          net: name,
          error: "",
          report: @json.null,
          overview: "",
          copper_svg: "",
          schematic: @json.null,
          component: @json.null,
          audit: "{}",
          photo_report: "{}",
          notice: "Design imported. Choose a net and Analyze copper. Photograph/project data is retained; source hash checks prevent mixing boards.",
        },
        emit,
      )
    }
    "component" =>
      pcb_after_component(
        {
          ..model,
          busy: false,
          error: "",
          component: pg(reply, "component"),
          raw_panel: "",
          finding: -1,
          focus: @json.null,
          study: { ..model.study, resistance: "", load: "open", },
          excerpt: "",
          notice: "Component pad records are ready. Select a source line for original evidence.",
        },
        emit,
      )
    "located" => pcb_located(model, reply, emit)
    "select-pad" =>
      pcb_locate(
        model,
        [{ "offset": pg(reply, "offset") }],
        -1,
        ps(reply, "layer"),
        emit,
      )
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
          excerpt: ps(pg(pg(reply, "evidence"), "result"), "text"),
          notice: "Original source text retrieved from the imported file.",
        },
        @rabbita.none,
      )
    _ => (model, @rabbita.none)
  }
}
