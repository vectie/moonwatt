///|
#derive(Eq, FromJson)
struct T2Trial {
  name : String
  metrics : @compiler.Metrics?
  eligible : Bool?
  sites : Int32
  passes : Int32?
}

///|
#derive(Eq, FromJson)
struct T2Link {
  pair : Array[String]
  worst_mm : Double
  no_backtrack : Bool
  direct : Bool
}

///|
#derive(Eq, FromJson)
struct T2Build {
  spec : @compiler.Spec
  baseline : @compiler.Metrics
  compiled : @compiler.Metrics
  links : Array[T2Link]
  winner : String
  trials : Array[T2Trial]
  rails : Array[@compiler.Rail]
  rerouted : Array[String]
  reused : Array[String]
  pruned_ground : Array[(Int32, Int32)]
  aliases : Map[String, String]
  slots : Array[Int32]
  skew : Double
}

///|
#derive(Eq, FromJson)
struct T2Review {
  pi : T2Pi
  prior : T2Pi
  transitions : Int32
  worst_gap : Double
  stubs : Int32
  impedance : Int32
  before_mm : Double
  after_mm : Double
}

///|
#derive(Eq, FromJson)
struct T2Pi {
  low : Double
  high : Double
  phase : Double
  margin_mv : Double
}

///|
fn T2Build::weights(b : T2Build, criterion : String) -> @compiler.Weights {
  match criterion {
    "short" => { ..b.spec.weights, mm: b.spec.weights.mm * 4, }
    "drill" => { ..b.spec.weights, via: b.spec.weights.via * 4, }
    _ => b.spec.weights
  }
}

///|
fn T2Build::best(b : T2Build, w : @compiler.Weights) -> String {
  let mut winner = ""
  let mut best = 1.0e12
  for t in b.trials {
    if t.metrics is Some(x) &&
      @compiler.improve(b.baseline, x, w) &&
      @compiler.score(x, w) < best {
      winner = t.name
      best = @compiler.score(x, w)
    }
  }
  winner
}

///|
fn T2Build::source(b : T2Build, net : String) -> String {
  if b.rerouted.contains(net) {
    "Routed by the T2 compiler"
  } else if b.aliases.values().any(x => x == net) {
    "Direct copper · link removed"
  } else if b.reused.contains(net) {
    "Retained from T1 Rev U"
  } else if net == "GND" {
    "Rechecked ground stitching"
  } else {
    "No route classification"
  }
}

///|
fn t2_power_preview(
  spec : @compiler.Spec,
  d : T1Layout,
) -> Array[@compiler.Rail]? {
  try {
    let ir = @compiler.index(d.parts, d.traces, d.planes)
    Some(@compiler.power(spec, ir))
  } catch {
    _ => None
  }
}

///|
fn t2_save_profile(spec : @compiler.Spec) -> Html {
  a(
    escape=true,
    href="data:application/json;charset=utf-8," +
      pcb_encode(@json.to_json(spec).stringify(indent=2)),
    attrs=attrs([("download", "t2.json")]),
    "Save profile",
  )
}

///|
fn t2_report(emit : @rabbita.Emit[T1Msg], m : T1Desk, d : T1Layout) -> Html {
  guard m.io is Some(panel) && panel.build is Some(b) && panel.review is Some(v) else {
    return section(class="t1-scroll t2-report", [
      if m.compare_failed || m.io is Some(_) {
        div([
          p("Compiler report unavailable."),
          button(on_click=emit(SetT1("retry", "")), "Retry"),
        ])
      } else {
        p("Reading compiler results…")
      },
    ])
  }
  let x = b.baseline
  let y = b.compiled
  fn metric(label : String, a : Double, z : Double) {
    tr([
      td(label),
      td(comparison_number(a)),
      td([strong(comparison_number(z))]),
      td(
        if z == a {
          "—"
        } else {
          (if z > a { "+" } else { "" }) + comparison_number(z - a)
        },
      ),
    ])
  }
  let w = b.weights(m.criterion)
  let best = b.best(w)
  let spec = {
    ..b.spec,
    weights: w,
    ambient_c: m.ambient.unwrap_or(b.spec.ambient_c),
  }
  let rails = if spec.ambient_c == b.spec.ambient_c {
    Some(b.rails)
  } else {
    t2_power_preview(spec, d)
  }
  fn signal(n : String) {
    button(on_click=emit(SetT1("trace-t2", n)), n)
  }
  fn review_rows(tab : String, state : String, label : String) {
    let rows = panel.rows.filter(r => r.section == tab && r.state == state)
    details([
      summary(label + " · " + rows.length().to_string()),
      table([
        tbody(
          rows.map(r => {
            tr([
              td(
                if r.net != "" {
                  [signal(r.net)]
                } else {
                  [button(on_click=emit(SetT1("pin-t2", r.at)), r.name)]
                },
              ),
              td(r.info),
            ])
          }),
        ),
      ]),
    ])
  }
  section(class="t1-scroll t2-report", [
    div(class="t2-title", [
      div([
        code("T2  /  FET3588-C     ·     122 × 113 mm     ·     6 layers"),
        h2(
          if m.view == "power" {
            "Power budget"
          } else if m.view == "bom" {
            "Parts & placement"
          } else {
            "PCB compiler"
          },
        ),
      ]),
      div(class="t2-files", [
        t1_download("review.zip", "KiCad project", rev="T2"),
        t1_download("bom.csv", "BOM", rev="T2"),
        t1_download("compile.json", "Build record", rev="T2"),
      ]),
    ]),
    if m.view == "power" {
      div([
        h3("Ambient temperature · budget preview"),
        div(
          class="t2-files",
          [
            ..[25, 40, 55, 70].map(c => {
              t1_switch(
                emit,
                "ambient",
                c.to_string(),
                c.to_string() + " °C",
                c == spec.ambient_c,
              )
            }),
            if rails is Some(_) {
              t2_save_profile(spec)
            } else {
              span("Profile outside budget")
            },
          ],
        ),
        p(
          "Estimated loads at \{spec.ambient_c} °C ambient. Values use the input profile, assumed conversion losses and package thermal resistance. Click a rail to inspect its copper.",
        ),
        h3("FP10 · 1.4 A load step · simulation"),
        p(
          "16 parasitic corners at 50% retained capacitance, 4 load phases and two regulator limits. T2 range " +
          pi_round3(v.pi.low) +
          "–" +
          pi_round3(v.pi.high) +
          " V. Minimum phase margin " +
          comparison_number(v.pi.phase) +
          "°. Voltage margin " +
          pi_round3(v.prior.margin_mv) +
          " → " +
          pi_round3(v.pi.margin_mv) +
          " mV.",
        ),
        if rails is Some(values) {
          table([
            thead([
              tr([
                th("Output"),
                th("Driver"),
                th("Input"),
                th("Total mA"),
                th("Loss W"),
                th("Est. °C"),
              ]),
            ]),
            tbody(
              values.map(r => {
                tr([
                  td([signal(r.net)]),
                  td(r.driver),
                  td(if r.parent == "" { "External" } else { r.parent }),
                  td(comparison_number(r.ma)),
                  td(pi_round3(r.loss_w)),
                  td(comparison_number(r.estimate_c)),
                ])
              }),
            ),
          ])
        } else {
          div(
            class="t2-error",
            [
              strong(
                "Thermal limit exceeded · " + spec.limit_c.to_string() + " °C",
              ),
              ..b.rails
              .filter(r => {
                r.estimate_c + (spec.ambient_c - b.spec.ambient_c).to_double() >
                spec.limit_c.to_double()
              })
              .map(r => {
                p(
                  r.driver +
                  " · " +
                  r.net +
                  " · " +
                  comparison_number(
                    r.estimate_c +
                    (spec.ambient_c - b.spec.ambient_c).to_double(),
                  ) +
                  " °C",
                )
              }),
              p("Select a lower ambient temperature to restore the budget."),
            ],
          )
        },
        p(
          "No bench measurements. Validate startup, transient response, shared cooling, current limits and connector ratings before powering.",
        ),
      ])
    } else if m.view == "bom" {
      div([
        t1_download("placement.csv", "Placement CSV", rev="T2"),
        t1_table(emit, d),
      ])
    } else {
      div(
        [
          div(class="t2-grid", [
            div([
              h3("T1 Rev U → T2"),
              table([
                thead([tr([th("Measure"), th("Rev U"), th("T2"), th("Change")])]),
                tbody([
                  metric("CAN control · mm", x.can_mm, y.can_mm),
                  metric("All tracks · mm", x.mm, y.mm),
                  metric("Vias", x.vias.to_double(), y.vias.to_double()),
                  metric(
                    "Segments",
                    x.segments.to_double(),
                    y.segments.to_double(),
                  ),
                  metric(
                    "Fitted + hold",
                    x.fitted.to_double(),
                    y.fitted.to_double(),
                  ),
                  metric("Rail tracks · mm", x.supply_mm, y.supply_mm),
                  metric(
                    "TBD part numbers",
                    x.tbd.to_double(),
                    y.tbd.to_double(),
                  ),
                ]),
              ]),
              p(
                "Fixed board outline and stack. \{b.pruned_ground.length()} ground stitches removed. \{y.hold} placements still on hold.",
              ),
            ]),
            div([
              h3("Inspect the compiled routes"),
              p(
                "\{b.rerouted.length()} rerouted signals · \{b.reused.length()} retained nets. Select a name to follow the route across the board.",
              ),
              div(class="t2-signals", b.rerouted.map(signal)),
              h3("Independent checks"),
              p(
                "\{panel.total} nets · \{panel.connected} copper paths · ERC, DRC and schematic parity clear.",
              ),
              p(
                "Worst channel skew \{pi_round3(b.skew)} mm. \{v.transitions} monitored transitions, nearest ground within \{pi_round3(v.worst_gap)} mm. Uncovered reference length \{pi_round3(v.before_mm)} → \{pi_round3(v.after_mm)} mm.",
              ),
              p(
                "\{v.impedance} impedance flags · \{v.stubs} unused barrel ends. Geometry only. No hardware qualification.",
              ),
            ]),
          ]),
          h3("Open review items"),
          review_rows("Pins", "Unknown", "Unlabelled SOM contacts"),
          review_rows("Rails", "Risk", "Power routing"),
          review_rows("Pairs", "Risk", "Differential pair geometry"),
          h3("Explore the trade-offs"),
          div(
            class="t2-files",
            [
              ..[
                ("balanced", "Design weights"),
                ("short", "Shorter routes"),
                ("drill", "Fewer vias"),
              ].map(k => t1_switch(emit, "rank", k.0, k.1, m.criterion == k.0)),
              if rails is Some(_) {
                t2_save_profile(spec)
              } else {
                button(
                  on_click=emit(SetT1("view", "power")),
                  "Resolve heat budget",
                )
              },
            ],
          ),
          p(
            "Published candidate · \{b.winner}. Current ranking · \{best}. Only the published candidate has independent checks. Recompile the saved profile to generate new copper.",
          ),
          p(
            "36 CAN assignments screened. Published MCU slots → PHY " +
            b.slots.map(i => i.to_string()).join(", ") +
            ". Alternate assignments require matching firmware.",
          ),
          table([
            thead([
              tr([
                th("Candidate"),
                th("Placements tried"),
                th("Passes"),
                th("Length mm"),
                th("Vias"),
                th("Score ↓"),
                th("Result"),
              ]),
            ]),
            tbody(
              b.trials.map(t => {
                if t.metrics is Some(z) {
                  tr([
                    td(t.name),
                    td(t.sites.to_string()),
                    td(t.passes.unwrap_or(0).to_string()),
                    td(comparison_number(z.mm)),
                    td(z.vias.to_string()),
                    td(comparison_number(@compiler.score(z, w))),
                    td(
                      if t.name == best {
                        "Preferred"
                      } else if @compiler.improve(x, z, w) {
                        "Eligible"
                      } else {
                        "Outside budget"
                      },
                    ),
                  ])
                } else {
                  tr([
                    td(t.name),
                    td(t.sites.to_string()),
                    td("—"),
                    td("—"),
                    td("—"),
                    td("—"),
                    td("Unrouted"),
                  ])
                }
              }),
            ),
          ]),
          p(
            "Cost proxy uses \{w.mm} per mm, \{w.via} per via, \{w.part} per populated position and \{w.corner} per segment. Supplier pricing is unknown.",
          ),
          h3("Series links"),
          ..b.links.map(l => {
            p(
              l.pair.join(" / ") +
              " · " +
              (if l.direct {
                "Direct copper"
              } else if !l.no_backtrack {
                "Kept · backtracking or acute bend"
              } else {
                "Kept · skew limit"
              }) +
              " · worst trial skew " +
              pi_round3(l.worst_mm) +
              " mm",
            )
          }),
          h3("Rebuild locally"),
          code("moon run scripts/compile-t2.mbtx -- designs/t2.json"),
          p(
            "The native compiler generates and checks the board. Review alternatives independently before use.",
          ),
        ],
      )
    },
  ])
}
