///|
fn power_circuit(emit : @rabbita.Emit[PcbMsg], s : PowerStudy) -> Html {
  let row = s.rail
  let net = ps(row, "net")
  let cap = ps(s.site, "cap")
  let (a, b) = s.ends(false)
  let (g, r) = s.ends(true)
  fn lead(key : String) -> Html {
    power_btn(emit, key, key, selected=key == s.focus)
  }
  fn branch(root : String) -> Array[Html] {
    s.rails
    .filter(n => s.parent(n) == root)
    .map(n => {
      let key = ps(n, "net")
      div(
        class="ep-branch",
        [
          button(
            class="ep-node",
            attrs=attrs([
              ("aria-pressed", if key == net { "true" } else { "false" }),
            ]),
            on_click=emit(Field("power", key)),
            [
              strong(ps(n, "name")),
              code(ps(n, "stage")),
              code(key),
              if power_internal(n) {
                span(
                  class="ep-infer",
                  if s.verified_only {
                    "Internal source unknown"
                  } else {
                    "Inferred upstream link"
                  },
                )
              } else {
                span("")
              },
            ],
          ),
          if ps(n, "alternate") != "" {
            power_btn(emit, ps(n, "alternate"), "+ P7 backup")
          } else {
            span("")
          },
          ..branch(key),
        ],
      )
    })
  }
  div(class="ep-schematic", [
    div(class="ep-schematic-head", [
      div(class="mw-row", [
        h2(ps(row, "name")),
        span(class="ep-stamp", "Sheet " + ps(row, "sheet")),
      ]),
      div(class="ep-links", [
        if s.parent(row) != "" {
          power_btn(
            emit,
            ps(row, "parent"),
            (if power_internal(row) { "Inferred · " } else { "" }) +
            ps(row, "parent") +
            " · " +
            ps(row, "input"),
          )
        } else if power_internal(row) {
          span("Internal source unknown")
        } else {
          span("External input")
        },
        desk_icon("arrow"),
        strong(ps(row, "stage")),
        desk_icon("arrow"),
        code(net),
      ]),
      div(class="ep-loop", [
        div([lead(a), span("Source"), lead(r)]),
        div(class="ep-rails", [
          span(
            class=if s.regions(false).is_empty() {
              "ep-open"
            } else {
              "ep-flow"
            },
            "Supply",
          ),
          if cap != "" {
            strong(cap + " · " + ps(s.site, "value"))
          } else {
            strong("Probe pair")
          },
          span(
            class=if s.regions(true).is_empty() {
              "ep-open"
            } else {
              "ep-flow ep-return"
            },
            "GND",
          ),
        ]),
        div([
          lead(b),
          span(if cap != "" { "Capacitor" } else { "Target" }),
          lead(g),
        ]),
      ]),
      if cap == "" {
        p("The ground contact is a suggested voltage reference.")
      } else {
        p(
          if pg(s.site, "dnp") == Json::boolean(true) {
            "DNP · pads only"
          } else {
            "Capacitor across the rail and ground · nominal marking"
          },
        )
      },
      if net == "VCC_3V3" {
        p(
          "Divider estimate · 0.6 V × (1 + 200 kΩ / 44.2 kΩ) ≈ 3.315 V. Assumes normal feedback mode.",
        )
      } else if net == "VCC_5V" {
        p(
          "U3 uses ramp injection through R21 and C16. R22/R24 alone cannot predict its regulated output.",
        )
      } else {
        span("")
      },
    ]),
    div(class="ep-tree", [h2("Power tree"), ..branch("")]),
  ])
}
