///|
fn revision_item(items : Array[Json], raw : String) -> Json {
  let i = @string.parse_int(raw) catch { _ => 0 }
  if i < 0 {
    @json.null
  } else {
    items.get(i).unwrap_or(@json.null)
  }
}

///|
fn PcbInspector::region_request(m : PcbInspector) -> Json {
  let result = pg(m.comparison, "result")
  let row = revision_item(pa(pg(pg(result, "impact"), "nets")), m.impact_index)
  let item = revision_item(pa(pg(row, "events")), m.event_index)
  {
    "command": "region",
    "side": ps(item, "side"),
    "offset": ps(pg(item, "span"), "start_utf16"),
    "candidate": ps(pg(result, "candidate"), "sha256"),
    "baseline": pcb_digest(m.comparison),
  }
}

///|
fn impact_pairs(row : Json, key : String, title : String) -> Html {
  let pairs = pa(pg(row, key))
  if pairs.is_empty() {
    return span("")
  }
  div(
    class="pcb-list",
    pairs.map(pair => {
      match pair {
        [String(a), String(b)] => strong("\{title} · \{a} ↔ \{b}")
        _ => span("")
      }
    }),
  )
}

///|
fn pcb_impact(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  linked : Bool,
) -> Html {
  let impact = pg(pg(m.comparison, "result"), "impact")
  let rows = pa(pg(impact, "nets"))
  let selected = revision_item(rows, m.impact_index)
  let events = pa(pg(selected, "events"))
  let item = revision_item(events, m.event_index)
  if rows.is_empty() {
    return p(
      "No mapped copper or drill changes. Review the full artwork comparison below.",
    )
  }
  div(class="pcb-source-card", [
    h3(
      if rows.length() == 1 {
        "Circuit impact · 1 affected group"
      } else {
        "Circuit impact · \{rows.length()} affected groups"
      },
    ),
    pcb_select(
      emit,
      "impact_index",
      "Affected net",
      m.impact_index,
      rows.mapi((i, r) => {
        let name = if ps(r, "net") == "" { "Unassigned" } else { ps(r, "net") }
        (i.to_string(), "\{name} · \{ps(r,"status")}")
      }),
    ),
    impact_pairs(selected, "lost", "Path lost"),
    impact_pairs(selected, "gained", "Path gained"),
    div(
      class="pcb-detail",
      ["before", "after"].map(side => {
        let state = pg(selected, side)
        let focused = ps(item, "side") == side
        let drawing = ps(m.region, if focused { "focus" } else { "context" })
        div([
          strong(if side == "before" { "Baseline" } else { "Candidate" }),
          p(
            "\{ps(state,"status")} · islands \{ps(state,"islands")} · unique lands \{ps(state,"unique")}",
          ),
          if drawing != "" {
            pcb_svg(
              drawing.replace_all(
                old="data-pcb-offset=",
                new="data-review-offset=",
              ),
              "100",
            )
          } else {
            span("")
          },
        ])
      }),
    ),
    if pg(selected, "wider_review") == Json::boolean(true) {
      p(
        "Review both complete source nets. Ambiguous, missing or unsupported objects cannot establish pair equivalence.",
      )
    } else {
      span("")
    },
    pcb_select(
      emit,
      "event_index",
      "Changed source object",
      m.event_index,
      events.mapi((i, e) => {
        (
          i.to_string(),
          "\{ps(e,"side")} · \{ps(e,"kind")} · L\{ps(pg(e,"span"),"line")} · \{ps(e,"layer")}",
        )
      }),
    ),
    pcb_button(
      emit,
      "region",
      "Compare this region",
      disabled=!linked || m.busy,
    ),
    if m.region != @json.null {
      p(
        if pg(m.region, "supported") == Json::boolean(true) {
          "Amber marks the selected object. Context is limited to nearby modeled copper. Review fills and final artwork separately."
        } else {
          "No supported copper shape for this object. Inspect its source and plotted event."
        },
      )
    } else {
      span("")
    },
    details([
      summary("Plot event and source ownership"),
      pre(class="pcb-json", item.stringify(indent=2)),
    ]),
    p(ps(impact, "scope")),
  ])
}
