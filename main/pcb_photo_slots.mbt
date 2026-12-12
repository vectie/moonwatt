///|
#derive(Eq)
struct PhotoSlot {
  url : String
  hash : String
  width : Int32
  height : Int32
  candidates : String
  project : String
  points : String
}

///|
fn PhotoSlot::empty() -> PhotoSlot {
  {
    url: "",
    hash: "",
    width: 0,
    height: 0,
    candidates: "{}",
    project: "{}",
    points: "[]",
  }
}

///|
fn PcbInspector::current_photo(m : PcbInspector) -> PhotoSlot {
  {
    url: m.photo_url,
    hash: m.image_hash,
    width: m.photo_width,
    height: m.photo_height,
    candidates: m.candidates,
    project: m.project,
    points: m.trace_points,
  }
}

///|
fn PcbInspector::switch_side(m : PcbInspector, side : String) -> PcbInspector {
  if m.busy || side == m.side || !["front", "back"].contains(side) {
    return m
  }
  let p = m.other
  {
    ..m,
    side,
    other: m.current_photo(),
    photo_url: p.url,
    image_hash: p.hash,
    photo_width: p.width,
    photo_height: p.height,
    candidates: p.candidates,
    project: p.project,
    trace_points: p.points,
    mode: "inspect",
    photo_report: "{}",
    note: "",
    datum_x: "",
    datum_y: "",
    pixel_x: "",
    pixel_y: "",
    label: "",
    from: "",
    to: "",
    photo_ref: "",
    pin: "",
    value: "",
    error: "",
    notice: "\{side} · Reconstruct to check this side against the active design.",
  }
}

///|
fn pcb_observations(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  report : Json,
) -> Html {
  let linked = m.loaded &&
    pcb_digest(m.catalog) == ps(pg(report, "project"), "source_sha256")
  div(
    class="pcb-results",
    [
      h3("Source candidates · \{m.side}"),
      p(
        "Search radius is the local estimated error with a 0.25 mm minimum. A unique anchor still needs independent identification.",
      ),
      ..pa(pg(report, "nodes")).mapi((index, n) => {
        let candidate = pg(n, "source_match")
        let choices = if ps(candidate, "owner") != "" {
          [candidate]
        } else {
          pa(pg(candidate, "candidates"))
        }
        div(class="pcb-source-card", [
          strong(
            "\{ps(n,"id")} · \{ps(n,"reference")} \{ps(n,"pin")} · \{ps(candidate,"status")}",
          ),
          p(
            "Estimated error \{pcb_fab_number(pg(n,"position"),"estimated_error_mm")} mm · \{choices.length()} candidates",
          ),
          div(
            class="pcb-row",
            choices.map(c => {
              div([
                p("\{ps(c,"footprint")} · \{ps(c,"value")}"),
                pcb_button(
                  emit,
                  "pick:\{ps(c,"owner")}",
                  "\{ps(c,"reference")}:\{ps(c,"pin")} · \{pcb_fab_number(c,"distance_mm")} mm · L\{ps(pg(c,"evidence"),"line")}",
                  disabled=!linked || m.busy,
                ),
              ])
            }),
          ),
          if linked &&
            choices is [c] &&
            ps(c, "pin") != "" &&
            (
              ps(candidate, "owner") != "" ||
              ps(candidate, "status").has_prefix("candidate")
            ) {
            pcb_button(
              emit,
              "confirm-mark:\{index}",
              "Confirm \{ps(n,"id")} as \{ps(c,"reference")}:\{ps(c,"pin")}",
              disabled=m.busy,
            )
          } else {
            span("")
          },
          p(ps(candidate, "next")),
        ])
      }),
      ..pa(pg(report, "measurement_notes")).map(t => {
        p(
          "Measurement note · \{ps(t,"from")} ↔ \{ps(t,"to")} · \{ps(t,"note")} · excluded from connectivity.",
        )
      }),
    ],
  )
}
