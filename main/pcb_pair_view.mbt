///|
fn land_title(node : Json) -> String {
  "\{ps(node,"reference")}:\{ps(node,"pin")} · L\{ps(pg(node,"evidence"),"line")}"
}

///|
fn contact_xy(contact : Json) -> String {
  match pg(contact, "witness_mm") {
    [Number(x, ..), Number(y, ..)] =>
      "≈ (\{(x*1000).round()/1000}, \{(y*1000).round()/1000}) mm"
    _ => "Position unavailable"
  }
}

///|
fn contact_name(region : Json) -> String {
  let label = if ps(region, "reference") == "" {
    ps(region, "kind")
  } else {
    "\{ps(region,"reference")}:\{ps(region,"pin")}"
  }
  "\{label} · \{ps(region,"net")} · \{ps(region,"layer")} · L\{ps(pg(region,"evidence"),"line")}"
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
  let shorts = pa(pg(copy, "shorts"))
  let unsupported = pa(pg(copy, "unsupported")).length()
  let ambiguous = pa(pg(copy, "ambiguous_contacts")).length()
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
        "Whole net · \{ps(res,"before")} → \{whole} · Islands \{ps(copy,"island_count")}",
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
    if shorts.is_empty() {
      span("")
    } else {
      div(
        class="pcb-source-card",
        [
          strong("Cross-net contacts in the edited copy · up to 100"),
          ..shorts.map(contact => {
            p(
              "\{contact_name(pg(contact,"a"))} ↔ \{contact_name(pg(contact,"b"))} · \{contact_xy(contact)}",
            )
          }),
        ],
      )
    },
    if unsupported > 0 ||
      ambiguous > 0 ||
      pg(copy, "near_records_overflow") == Json::boolean(true) {
      p(
        "Check the copy evidence · \{unsupported} unsupported items · \{ambiguous} unresolved contacts shown. A missing path may depend on this geometry.",
      )
    } else {
      span("")
    },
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
