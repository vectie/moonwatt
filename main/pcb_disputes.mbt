///|
fn PcbInspector::set_hypothesis(m : PcbInspector, i : Int32) -> PcbInspector {
  let report = pj(m.photo_report)
  guard !m.busy &&
    i >= 0 &&
    pj(m.project) is Object(fields) &&
    pg(report, "project") == Json::object(fields) &&
    pa(pg(report, "conflicts")).any(c => pn(c, "trace_index").to_int() == i) &&
    fields.get("traces") is Some(Array(rows)) &&
    rows.get(i) is Some(Object(t)) else {
    return m
  }
  t["basis"] = Json::string("hypothesis")
  {
    ..m,
    project: Json::object(fields).stringify(indent=2),
    photo_report: "{}",
    tab: "photo",
    notice: "Path retained as a hypothesis. Reconstruct to check the other observations.",
  }
}

///|
fn pcb_disputes(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  report : Json,
) -> Html {
  let rows = pa(pg(report, "conflicts"))
  if rows.is_empty() {
    return span("")
  }
  div(
    class="pcb-results",
    [
      h3(
        if rows.length() == 1 {
          "Review before export · 1 disputed path excluded"
        } else {
          "Review before export · \{rows.length()} disputed paths excluded"
        },
      ),
      p(
        "These observations remain in the photo ledger. Check the endpoints and source before interpreting a discrepancy as a board change.",
      ),
      ..rows.map(row => {
        let link = pg(row, "claim")
        div(class="pcb-source-card", [
          strong(
            "\{ps(link,"from")} ↔ \{ps(link,"to")} · \{ps(row,"reason")}",
          ),
          p(ps(link, "note")),
          div(
            class="pcb-row",
            [
              ..pa(pg(row, "anchors"))
              .filter(a => ps(a, "owner") != "")
              .map(a => {
                pcb_button(
                  emit,
                  "pick:\{ps(a,"owner")}",
                  "\{ps(a,"reference")}:\{ps(a,"pin")} · \{ps(a,"net")} · L\{ps(pg(a,"evidence"),"line")}",
                  disabled=m.busy ||
                    !m.loaded ||
                    pcb_digest(m.catalog) != ps(pg(report, "source"), "sha256"),
                )
              }),
              pcb_button(
                emit,
                "set-hypothesis:\{ps(row,"trace_index")}",
                "Keep path \{pn(row,"trace_index").to_int()+1} as a hypothesis",
                disabled=m.busy,
              ),
            ],
          ),
        ])
      }),
    ],
  )
}
