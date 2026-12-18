///|
fn pp_citations(keys : Array[String]) -> Html {
  div(
    class="pp-citations",
    [
      ..keys.map(key => {
        let doc = @pp.source(key).unwrap()
        div([
          a(
            escape=true,
            href=doc.url,
            attrs=attrs([("target", "_blank"), ("rel", "noopener noreferrer")]),
            doc.title,
          ),
          p(doc.section),
        ])
      }),
    ],
  )
}

///|
fn pp_package(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  part : @pp.Part,
) -> Html {
  let state = m.desk.pp
  guard @pp.pinout(part.id) is Some(pkg) else {
    if part.id == "U2" {
      return details([
        summary("H6 evidence"),
        p(
          "No matching H6 ball map or PP002111.02 schematic located. See DJI study for the memory and USB candidates.",
        ),
        pp_citations(["eagle", "stencil", "wm231", "wm232", "teardown"]),
      ])
    }
    return span("")
  }
  let selected = state.terminal
  let relevant = @pp.expectations.filter(h => {
    h.owner == part.id && (selected == "" || h.pins.contains(selected))
  })
  let title = if selected == "" {
    "Package functions"
  } else {
    "Package pin · " + part.id + ":" + selected
  }
  let at = @pp.estimate(part.id, selected, state.corner)
  div(class="pp-evidence", [
    pcb_select(
      emit,
      "pp-terminal",
      "Datasheet pin or ball",
      selected,
      [
        ("", "Choose a package pin…"),
        ..pkg.terminals.map(t => (t.number, t.number + " · " + t.signal)),
      ],
    ),
    if selected != "" {
      div([
        strong(title),
        p(pkg.condition),
        if at is Some(pt) {
          if m.desk.page == "copper" {
            div([
              pcb_select(
                emit,
                "pp-corner",
                "Assumed pin 1 / A1",
                state.corner,
                @pp.corners(part.id).map(c => {
                  (
                    c,
                    match c {
                      "SW" => "Lower left"
                      "SE" => "Lower right"
                      "NE" => "Upper right"
                      _ => "Upper left"
                    },
                  )
                }),
              ),
              p(
                "Estimated centre ≈ (\{pt.x}, \{pt.y}) px. The dashed ring depends on orientation. No continuity measured.",
              ),
              if @pp.facing(pt) is Some(other) {
                let opposite = other.owner + ":" + other.number
                let signal = @pp.terminal(other.owner, other.number).unwrap().signal
                div([
                  p(
                    "With A1 in the same photo corner, the mirrored row is \{opposite} (\{signal}). Projected point (\{pt.opposite_px.0}, \{pt.opposite_px.1}) px, model centre (\{other.x}, \{other.y}) px. Geometric comparison only.",
                  ),
                  desk_btn(
                    emit,
                    Field("pp-facing", opposite),
                    "Compare " + opposite,
                    "layers",
                  ),
                ])
              } else {
                span("")
              },
            ])
          } else {
            desk_btn(emit, Action("pp-locate"), "Estimate on photo", "copper")
          }
        } else {
          p("The package hides this ball. Board position unresolved.")
        },
      ])
    } else {
      span("")
    },
    details([
      summary(
        if selected == "" {
          title + " and sources"
        } else {
          "Package sources"
        },
      ),
      if selected == "" {
        p(pkg.condition)
      } else {
        span("")
      },
      pp_citations(pkg.refs),
    ]),
    if selected != "" && relevant.is_empty() && pp_case(m) is None {
      p("No board connection inferred for this pin.")
    } else if m.desk.page == "circuit" || selected != "" {
      div(
        [
          span(class="pp-origin", "Inferred circuits · unverified"),
          ..relevant.map(h => {
            let names = h.pins
              .map(n => n + " " + @pp.terminal(h.owner, n).unwrap().signal)
              .join(" · ")
            details([
              summary(h.role),
              p(names),
              if h.peer != "" {
                strong("Candidate · " + h.peer)
              } else {
                span("")
              },
              p(h.limit),
              pp_citations(h.refs),
            ])
          }),
        ],
      )
    } else {
      span("")
    },
  ])
}
