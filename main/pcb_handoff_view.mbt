///|
fn pcb_handoff_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let j = m.journal
  let r = j.record
  section(class="pcb-analysis pcb-results", [
    h2("Reopen a board investigation"),
    if m.loaded {
      let trials = m.experiment_records()
      div(
        [
          h3("Experiments for export · \{trials.length()}"),
          p(
            "This session keeps the last 12 distinct predictions and saved DC comparisons for this design. Current results are also included. Export before changing boards or closing this tab.",
          ),
          ..trials.mapi((i, item) => {
            div(class="pcb-entry", [
              div([
                strong("#\{i+1} · \{ps(item,"question")}"),
                p(trial_summary(item)),
              ]),
            ])
          }),
          if !j.history.is_empty() {
            pcb_button(
              emit,
              "clear-trials",
              "Clear history · keep current results",
              disabled=m.busy,
            )
          } else {
            span("")
          },
        ],
      )
    } else {
      span("")
    },
    p(
      "A case lists required bytes, checks, source positions, review notes and unresolved decisions. Keep the original files separately. A different design or report remains historical.",
    ),
    pcb_button(
      emit,
      "download-handoff",
      "Export current case",
      disabled=!m.loaded || m.busy,
    ),
    if !j.notes.is_empty() {
      details([
        summary("Review notes · \{j.notes.length()}"),
        pre(class="pcb-json", Json::array(j.notes).stringify(indent=2)),
      ])
    } else {
      span("")
    },
    label(class="pcb-field", [
      span("Saved case JSON"),
      input(id="pcb-handoff", input_type=@html.File, accept=".json"),
    ]),
    pcb_button(emit, "handoff", "Open saved case", disabled=m.busy),
    if r != @json.null {
      let files = j.verified.copy()
      if m.loaded {
        files[pcb_digest(m.catalog)] = "Loaded design"
      }
      if j.report_hash != "" {
        files[j.report_hash] = "Loaded review"
      }
      for slot in [m.current_photo(), m.other] {
        if slot.hash != "" {
          files[slot.hash] = "Loaded image"
          files[pcb_hash(slot.project)] = "Loaded ledger"
        }
      }
      let deps = pa(pg(r, "inputs"))
      let missing = deps.filter(d => !files.contains(ps(d, "sha256")))
      div(class="pcb-results", [
        h3("\{ps(r,"net")} · \{ps(r,"engine")}"),
        if ps(r, "schema") == "moonwatt.case.v2" &&
          pg(r, "circuit") != @json.null {
          pcb_button(
            emit,
            "reopen-circuit",
            "Reopen local circuit",
            disabled=m.busy || !m.can_replay(),
          )
        } else {
          span("")
        },
        pcb_experiment_history(emit, m),
        code(pcb_digest(r)),
        p(
          if m.can_replay() {
            "Source dependencies for selection match. Recheck remaining files independently."
          } else {
            "Import the recorded PCB and review to enable replay. File checks alone cannot activate a source."
          },
        ),
        pcb_button(
          emit,
          "resume",
          "Reopen selection",
          disabled=m.busy || !m.can_replay(),
          primary=true,
        ),
        pcb_files("pcb-verify", "Verify additional input or output files"),
        pcb_button(emit, "verify", "Check file hashes", disabled=m.busy),
        p(
          "\{missing.length()} of \{deps.length()} input records still need matching bytes.",
        ),
        div(class="pcb-component-pads", [
          table([
            thead([tr([th("Role"), th("Expected input"), th("SHA-256 match")])]),
            tbody(
              (deps + pa(pg(r, "outputs"))).map(d => {
                tr([
                  td(
                    if ps(d, "role") == "" {
                      "Recorded export"
                    } else {
                      ps(d, "role")
                    },
                  ),
                  td(ps(d, "path") + ps(d, "name")),
                  td(
                    files.get(ps(d, "sha256")).unwrap_or("Missing or different"),
                  ),
                ])
              }),
            ),
          ]),
        ]),
        details([
          summary("Assumptions, unresolved items and historical decisions"),
          pre(class="pcb-json", r.stringify(indent=2)),
        ]),
      ])
    } else {
      span("")
    },
  ])
}
