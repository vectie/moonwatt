///|
fn land_title(node : Json) -> String {
  "\{ps(node,"reference")}:\{ps(node,"pin")} · L\{ps(pg(node,"evidence"),"line")}"
}

///|
fn pcb_pair_result(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let res = pg(m.study.experiment, "result")
  let pair = pg(res, "pair")
  let whole = ps(res, "after")
  let after = ps(pair, "after")
  let prediction = if m.study.change == "bridge" { whole } else { after }
  let lost = pa(pg(pair, "no_longer_reached"))
  let route = pg(res, "route")
  let copy = pg(pg(res, "copy"), "result")
  div(class="pcb-results", [
    div(class="pcb-status \{whole}", [
      strong(
        if prediction == "indeterminate" {
          "Unresolved · prediction not scored"
        } else if prediction == m.study.prediction {
          "Prediction matched"
        } else {
          "Prediction differed"
        },
      ),
      p("Selected pair · \{ps(pair,"before")} → \{after}"),
      p(
        "Whole net · \{ps(res,"before")} → \{whole} · \{ps(copy,"island_count")} islands",
      ),
      if whole == "short_detected" {
        strong(
          "Short detected · different named nets share copper. Inspect the contacts even when the pair still connects.",
        )
      } else {
        p(
          "Lands reachable from the start · \{ps(pair,"previously_reached")} → \{ps(pair,"reached")}",
        )
      },
    ]),
    if !lost.is_empty() {
      div([
        h3(
          if after == "indeterminate" || whole == "indeterminate" {
            "No longer witnessed"
          } else {
            "Lost from this start"
          },
        ),
        div(
          class="pcb-list",
          lost.map(land => {
            pcb_button(
              emit,
              "pick:\{ps(land,"offset")}",
              land_title(land),
              disabled=m.busy,
            )
          }),
        ),
      ])
    } else {
      span("")
    },
    if ps(route, "svg") != "" {
      div([
        strong("Surviving path · \{pa(pg(route,"steps")).length()} regions"),
        pcb_svg(
          ps(route, "svg").replace_all(
            old="data-pcb-offset=",
            new="data-copy-offset=",
          ),
          "100",
        ),
      ])
    } else {
      div(
        [
          p(
            if after == "disconnected" {
              "No path between the selected lands in the edited copy."
            } else {
              "Check unsupported geometry and near contacts before judging continuity."
            },
          ),
          ..pa(pg(copy, "islands")).mapi((i, row) => {
            let pads = pa(pg(row, "pads")).filter_map(x => {
              match x {
                String(v) => Some(v)
                _ => None
              }
            })
            p(
              "Island \{i+1} · \{ps(row,"regions")} regions · \{pads.join(", ")}",
            )
          }),
        ],
      )
    },
    pcb_raw_fields(emit, m, "raw-experiment", "Edit and copy evidence", res),
  ])
}
