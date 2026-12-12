///|
fn trial_summary(item : Json) -> String {
  let t = pg(item, "trial")
  if ps(t, "kind") == "island" {
    return node_summary(item)
  }
  if ps(t, "kind") == "pullup" {
    let after = pg(item, "after")
    let before = pg(item, "before")
    let r = if ps(t, "load").has_prefix("removed") {
      "removed"
    } else if ps(t, "resistance") == "" {
      ps(t, "original")
    } else {
      ps(t, "resistance")
    }
    let drive = if ["low", "removed-low"].contains(ps(t, "load")) {
      "ideal low sink"
    } else {
      "high impedance"
    }
    "\{ps(t,"reference")} · \{ps(t,"original")} → \{r} · \{drive} · \{ps(before,"voltage")}, \{ps(before,"current")} → \{ps(after,"voltage")}, \{ps(after,"current")}"
  } else {
    let edit = pg(pg(item, "edit"), "removed")
    let line = if edit == @json.null {
      "P26:8 to P26:10"
    } else {
      "L" + ps(edit, "line")
    }
    let pair = pg(item, "pair")
    let scope = if ps(item, "scored") == "pair" { "pair" } else { "whole net" }
    let summary = "\{ps(t,"net")} · \{ps(t,"change")} · \{line} · predicted \{scope} \{ps(t,"prediction")}"
    let whole = "whole net \{ps(item,"before")} → \{ps(item,"after")}"
    if pair == @json.null {
      "\{summary} · \{whole}"
    } else {
      let ends = pa(pg(pair, "ends")).map(land_title).join(" ↔ ")
      let lost = pa(pg(pair, "no_longer_reached")).length()
      "\{summary} · \{ends} · pair \{ps(pair,"after")} · \{lost} no longer reached · \{whole}"
    }
  }
}

///|
fn trial_parent(trials : Array[Json], item : Json) -> Html {
  let id = ps(pg(pg(pg(item, "trial"), "view"), "settings"), "node-parent")
  if id == "" {
    return span("")
  }
  for i, t in trials {
    if pcb_hash(pg(t, "trial").stringify()) == id {
      return p("Edited from experiment #\{i+1}")
    }
  }
  p("Parent trial in another case · " + id)
}

///|
fn pcb_experiment_history(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
) -> Html {
  let histories = m.journal.trials
  let run = m.journal.rerun
  div(
    id="pcb-rerun",
    class="pcb-results",
    [
      h3("Saved experiments"),
      if histories.is_empty() {
        p(
          if ps(m.journal.record, "schema") == "moonwatt.case.v1" {
            "Legacy case · experiment settings were not recorded."
          } else {
            "No experiment was recorded."
          },
        )
      } else {
        span("")
      },
      ..histories.mapi((i, e) => {
        div(class="pcb-source-card", [
          strong(
            if ps(e, "question") == "" {
              "Legacy experiment"
            } else {
              ps(e, "question")
            },
          ),
          if i.to_double() < pn(m.journal.record, "inherited") {
            p("Inherited trial · rerun to verify")
          } else {
            span("")
          },
          trial_parent(histories, e),
          p(trial_summary(e)),
          if ps(pg(e, "trial"), "kind") == "island" {
            pcb_button(
              emit,
              "restore-island:\{i}",
              "Inspect model #\{i+1}",
              disabled=m.busy || !m.can_replay(),
            )
          } else {
            span("")
          },
          p("\{ps(e,"solver")} · \{ps(e,"boundary")}"),
          pcb_button(
            emit,
            "rerun:\{i}",
            "Rerun experiment #\{i+1}",
            disabled=m.busy || !m.can_replay(),
          ),
          pcb_raw_fields(
            emit,
            m,
            "raw-saved-\{i}",
            "Saved settings and expected result",
            e,
          ),
          if m.can_replay() &&
            run != @json.null &&
            pn(run, "index").to_int() == i {
            let fresh = pg(run, "result")
            div([
              strong(
                if pg(run, "same") == Json::boolean(true) {
                  "Reproduced · fresh result matches"
                } else {
                  "Result differs · review settings and outcome"
                },
              ),
              p(trial_summary(fresh)),
              pcb_raw_fields(
                emit,
                m,
                "raw-fresh-\{i}",
                "Fresh calculation",
                fresh,
              ),
            ])
          } else {
            span("")
          },
        ])
      }),
    ],
  )
}
