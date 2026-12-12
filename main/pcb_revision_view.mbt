///|
fn pcb_delta_lands(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  diffs : Array[Json],
  linked : Bool,
) -> Html {
  let index = @string.parse_int(m.delta_index) catch { _ => 0 }
  guard diffs.get(index) is Some(diff) else { return span("") }
  div(class="pcb-source-card", [
    pcb_select(
      emit,
      "delta_index",
      "Inspect terminal differences",
      m.delta_index,
      diffs.mapi((i, d) => {
        (i.to_string(), ps(d, "status") + " · " + ps(d, "terminal"))
      }),
    ),
    if ps(diff, "status") == "ambiguous" {
      p(
        "Repeated contacts are shown separately. List order does not establish a correspondence.",
      )
    } else {
      span("")
    },
    div(
      class="pcb-detail",
      ["before", "after"].map(side => {
        div(
          [
            strong(if side == "before" { "Baseline" } else { "Candidate" }),
            if pa(pg(diff, side)).is_empty() {
              p("Absent")
            } else {
              span("")
            },
            ..pa(pg(diff, side)).map(record => {
              let o = pg(record, "observation")
              let ev = pg(record, "span")
              div(class="pcb-entry", [
                div([
                  p(
                    "\{ps(o,"reference")} · \{ps(o,"pin")} · \{ps(o,"net")} · L\{ps(ev,"line")}",
                  ),
                  p(
                    "\{ps(o,"footprint")} · \{ps(o,"side")} · \{ps(o,"shape")} \{pg(o,"size_mm").stringify()} mm · \{ps(o,"angle")}°",
                  ),
                  p(
                    "XY (nm) \{pg(o,"xy_nm").stringify()} · \{pg(o,"layers").stringify()}",
                  ),
                ]),
                if side == "before" && linked {
                  pcb_button(
                    emit,
                    "pick:\{ps(ev,"start_utf16")}",
                    "Show baseline L\{ps(ev,"line")}",
                    disabled=m.busy,
                  )
                } else {
                  span("")
                },
              ])
            }),
          ],
        )
      }),
    ),
  ])
}
