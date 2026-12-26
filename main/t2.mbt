///|
#derive(Eq, FromJson)
struct T2Trial {
  cost : Double?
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
struct T2Robust {
  parent : @compiler.Metrics
  profile : Json
}

///|
#derive(Eq, FromJson)
struct T2Build {
  joint : JointReview?
  robust : T2Robust?
  tree : T2Tree?
  global : T2Floor?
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
struct T2Floor {
  parent : @compiler.Metrics
  width : Int32
  height : Int32
  moves : Array[(String, Int32, Int32)]
  cells : Array[(String, Int32, Int32, Int32, Array[String])]
  outlines : Array[(Int32, Double, Int32)]
  search : Json
}

///|
fn T2Trial::score(
  t : T2Trial,
  z : @compiler.Metrics,
  w : @compiler.Weights,
  source : @compiler.Weights,
) -> Double {
  @compiler.score(z, w) +
  (t.cost.unwrap_or(@compiler.score(z, source)) - @compiler.score(z, source))
}

///|
#derive(Eq, FromJson)
struct T2Review {
  electrothermal : RStudy?
  sharing : Array[Array[QLoad]]?
  fanout : FanoutReview?
  returns : Array[HReturn]?
  barrels : Array[JointBarrel]?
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
      (if b.global is Some(_) {
        t.eligible == Some(true)
      } else {
        @compiler.improve(b.baseline, x, w)
      }) &&
      t.score(x, w, b.spec.weights) < best {
      winner = t.name
      best = t.score(x, w, b.spec.weights)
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
    if b.joint is Some({ groups: Some(_), .. }) {
      "Retained from T2 Rev E"
    } else if b.joint is Some(_) {
      "Retained from T2 Rev D"
    } else if b.robust is Some(_) {
      "Retained from T2 Rev C"
    } else if b.tree is Some(_) {
      "Retained from T2 Rev B"
    } else if b.global is Some(_) {
      "Retained from T2"
    } else {
      "Retained from T1 Rev U"
    }
  } else if net == "GND" {
    "Rechecked ground stitching"
  } else if b.global is Some(_) {
    "Placed or simplified copper · see build record"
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
fn floor_profile(f : T2Floor, spec : @compiler.Spec) -> Json {
  guard f.search is Object(fields) else { return f.search }
  let exported = fields.copy()
  exported["weights"] = @json.to_json(spec.weights)
  exported["ambient_c"] = @json.to_json(spec.ambient_c)
  @json.to_json(exported)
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
  let rev = if m.synthesis { "T2-" + m.t2_letter() } else { "T2" }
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
  fn signal(n : String) {
    button(on_click=emit(SetT1("trace-t2", n)), n)
  }
  let pins = if m.view == "power" || m.view == "bom" {
    []
  } else {
    panel.filtered("Pins", "")
  }
  fn review_rows(tab : String, state : String, label : String) {
    let rows = if tab == "Pins" {
      pins.filter(r => r.state == state)
    } else {
      panel.rows.filter(r => r.section == tab && r.state == state)
    }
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
  fn som_panel() {
    div(
      [
        h3("FET3588-C · module pinout"),
        p(
          "Carrier NC means no net on this board. Check module version, unused pins and boot settings before power-up.",
        ),
        div(
          class="t2-files",
          [
            a(
              escape=true,
              href="https://docs.forlinx.net/rockchip/ok3588-c/OK3588-C_User_Hardware_Manual.html",
              "Forlinx V1.6 · §2.5.2",
            ),
            ..if m.robust {
              [
                a(escape=true, href="/review.html#pins", "Contact table"),
                t1_download("som.csv", "Module pinout CSV", rev~),
              ]
            } else {
              []
            },
          ],
        ),
        ..if pins.any(r => r.at == "P3:88" && r.state == "Documented") {
          [
            button(
              on_click=emit(SetT1("pin-t2", "P3:88")),
              "P3:88 · PWRON_L · check startup",
            ),
          ]
        } else {
          []
        },
        review_rows(
          "Pins", "Documented", "Documented module contacts without ELF labels",
        ),
        ..if pins.any(r => r.state == "Unknown") {
          [review_rows("Pins", "Unknown", "Unresolved contacts")]
        } else {
          []
        },
      ],
    )
  }
  if m.robust && m.view != "power" && m.view != "bom" {
    return section(
      class="t1-scroll t2-report",
      [
        div(class="t2-title", [
          div([
            code(rev + "  /  " + d.size() + "  ·  HOLD"),
            h2("Multi-objective review"),
          ]),
          div(class="t2-files", [
            a(escape=true, href="/review.html", "Review all boards"),
            a(
              escape=true,
              href="/review.html#assembly",
              "Rev D assembly review",
            ),
            t1_download("review.zip", "KiCad project", rev~),
            t1_download("compile.json", "Build record", rev~),
          ]),
        ]),
        t2_rf_notice(emit, @compiler.assembly_review(d.parts).rf),
        ..if b.joint is Some(j) {
          [joint_panel(j, v, d, panel.channels, emit, m.port_contacts)]
        } else {
          []
        },
        ..if b.robust is Some(build) {
          let c = if b.joint is Some(j) { j.parent } else { build.parent }
          let coverage = @compiler.route_coverage(d.traces)
          [
            table([
              thead([
                tr([
                  th("Layout"),
                  th(
                    if m.dual {
                      "T2-S"
                    } else if m.switching {
                      "T2-R"
                    } else if m.balance {
                      "T2-Q"
                    } else if m.share {
                      "T2-P"
                    } else if m.socket {
                      "T2-O"
                    } else if m.auto {
                      "T2-N"
                    } else if m.corridor {
                      "T2-M"
                    } else if m.usb {
                      "T2-L"
                    } else if m.islands {
                      "T2-K"
                    } else if m.respace {
                      "T2-J"
                    } else if m.co_place {
                      "T2-I"
                    } else if m.fanout {
                      "T2-H"
                    } else if m.ordered {
                      "T2-G"
                    } else if m.regional {
                      "T2-F"
                    } else if m.bundle {
                      "T2-E"
                    } else if m.joint {
                      "T2-D"
                    } else {
                      "T2-C"
                    },
                  ),
                  th(rev),
                  th("Change"),
                ]),
              ]),
              tbody([
                metric("Track records · mm", c.mm, y.mm),
                metric("Supply records · mm", c.supply_mm, y.supply_mm),
                metric("CAN records · mm", c.can_mm, y.can_mm),
                metric("Vias", c.vias.to_double(), y.vias.to_double()),
                metric(
                  "Segments",
                  c.segments.to_double(),
                  y.segments.to_double(),
                ),
                metric(
                  "Control return gaps",
                  c.return_risks.to_double(),
                  y.return_risks.to_double(),
                ),
              ]),
            ]),
            p(
              "Rev " +
              m.t2_letter() +
              " · " +
              pi_round3(coverage.unique_mm) +
              " mm of distinct routed centreline. The original search counts " +
              pi_round3(coverage.overlap_mm) +
              " mm more from overlaps, including " +
              coverage.duplicate_records.to_string() +
              " duplicate segments. See Review all boards for corrected comparisons.",
            ),
          ]
        } else {
          [p("Missing Rev D inputs.")]
        },
        h3("FP10 · " + b.winner),
        p(
          "50% effective capacitance scenario · " +
          pi_round3(v.pi.margin_mv) +
          " mV headroom · " +
          pi_round3(v.pi.phase) +
          "° minimum phase margin. Model only.",
        ),
        p(
          "CFB0, CF05 and CF06 remain on hold. Check effective capacitance, inrush, startup and load transients before qualification.",
        ),
        h3("Layout and verification"),
        p(
          (if m.joint {
            "C211 and C222 retained. Modified copper on "
          } else {
            "C211 and C222 moved closer to the regulators. Modified copper on "
          }) +
          b.rerouted.join(", ") +
          ".",
        ),
        p(
          panel.connected.to_string() +
          " refilled paths · " +
          v.impedance.to_string() +
          " impedance flags · " +
          v.stubs.to_string() +
          " stubs. Unverified interfaces and assembly decisions remain open.",
        ),
        div(class="t2-files", [
          a(escape=true, href="/review.html#diff", "Compare revisions"),
          a(escape=true, href="/review.html#bank", "Compare capacitor options"),
          a(
            escape=true,
            href="/?source=" +
              rev.to_lower() +
              "&view=copper&layer=B.Cu&ref=C211&net=SOM12",
            "Locate C211",
          ),
          a(
            escape=true,
            href="/?source=" +
              rev.to_lower() +
              "&view=copper&layer=B.Cu&ref=C222&net=IO5",
            "Locate C222",
          ),
        ]),
        som_panel(),
      ],
    )
  }
  let parent = if b.global is Some(f) { f.parent } else { x }
  let parent_area = comparison_number(
    b.spec.width.to_double() * b.spec.height.to_double() / 1.0e6,
  )
  fn save(spec : @compiler.Spec) {
    if b.joint is Some(j) {
      a(
        escape=true,
        href="data:application/json;charset=utf-8," +
          pcb_encode(j.profile.stringify(indent=2)),
        attrs=attrs([
          (
            "download",
            if m.dual {
              "t2-t.json"
            } else if m.switching {
              "t2-s.json"
            } else if m.balance {
              "t2-r.json"
            } else if m.share {
              "t2-q.json"
            } else if m.socket {
              "t2-p.json"
            } else if m.auto {
              "t2-o.json"
            } else if m.corridor {
              "t2-n.json"
            } else if m.usb {
              "t2-m.json"
            } else if m.islands {
              "t2-l.json"
            } else if m.respace {
              "t2-k.json"
            } else if m.co_place {
              "t2-j.json"
            } else if m.fanout {
              "t2-i.json"
            } else if m.ordered {
              "t2-h.json"
            } else if m.regional {
              "t2-g.json"
            } else if m.bundle {
              "t2-f.json"
            } else {
              "t2-e.json"
            },
          ),
        ]),
        "Save Rev " + m.t2_letter() + " recipe · excludes ambient preview",
      )
    } else if m.robust {
      guard b.robust is Some(build) else { return span("Missing Rev D inputs") }
      a(
        escape=true,
        href="data:application/json;charset=utf-8," +
          pcb_encode(build.profile.stringify(indent=2)),
        attrs=attrs([("download", "t2-d.json")]),
        "Save Rev D recipe · excludes ambient preview",
      )
    } else if b.tree is Some(t) {
      a(
        escape=true,
        href="data:application/json;charset=utf-8," +
          pcb_encode(t.profile.stringify(indent=2)),
        attrs=attrs([("download", "t2-c.json")]),
        "Save routing inputs",
      )
    } else if b.global is Some(f) {
      a(
        escape=true,
        href="data:application/json;charset=utf-8," +
          pcb_encode(floor_profile(f, spec).stringify(indent=2)),
        attrs=attrs([("download", "t2-b.json")]),
        "Save layout profile",
      )
    } else {
      t2_save_profile(spec)
    }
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
  section(class="t1-scroll t2-report", [
    div(class="t2-title", [
      div([
        code(
          rev + "  /  FET3588-C     ·     " + d.size() + "     ·     6 layers",
        ),
        h2(
          if m.view == "power" {
            "Power budget"
          } else if m.view == "bom" {
            "Parts & placement"
          } else if m.tree {
            "Routing comparison"
          } else if m.synthesis {
            "Global layout"
          } else {
            "PCB compiler"
          },
        ),
      ]),
      div(class="t2-files", [
        t1_download("review.zip", "KiCad project", rev~),
        t1_download("bom.csv", "BOM", rev~),
        t1_download("compile.json", "Build record", rev~),
      ]),
    ]),
    if m.view == "power" {
      div(
        [
          ..if m.balance {
            [
              div(class="t2-files", [
                a(
                  escape=true,
                  href="/?source=t2-" +
                    m.t2_letter().to_lower() +
                    "&view=compare&ref=J33&net=VBUS_TYPEC0",
                  "J33 · 15 electrothermal scenarios",
                ),
                a(
                  escape=true,
                  href="/?source=t2-" +
                    m.t2_letter().to_lower() +
                    "&view=circuit&ref=P4&net=TYPEC0_PWREN&pad=4",
                  "U215 enable · P4.4",
                ),
              ]),
              p(
                if m.dual {
                  "J33 is self-powered. Check the R301 pull-down and P4.4 at reset. Verify the thermal path and all eight contacts before advertising 1.5 A."
                } else {
                  "The board budget below is separate from the local J33 load sweep. Check P4.4 pin multiplexing and the IO33 pull-up before enabling VBUS."
                },
              ),
            ]
          } else {
            []
          },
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
                save(spec)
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
            "°. Voltage margin from T1 U to " +
            rev +
            " · " +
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
                  "Thermal limit exceeded · " +
                  spec.limit_c.to_string() +
                  " °C",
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
        ],
      )
    } else if m.view == "bom" {
      div([
        div(
          class="t2-files",
          [
            t1_download("placement.csv", "Placement CSV", rev~),
            ..if m.robust {
              [
                t1_download("sourcing.csv", "Site review CSV", rev~),
                t1_download("candidates.csv", "Candidates CSV", rev~),
                a(
                  escape=true,
                  href="/review.html#assembly",
                  "Rev D assembly review",
                ),
              ]
            } else {
              []
            },
          ],
        ),
        if m.robust {
          t2_sourcing(emit, m, d)
        } else {
          t1_table(emit, d)
        },
      ])
    } else {
      div(
        [
          div(class="t2-grid", [
            if b.global is Some(f) && b.tree is Some(t) {
              tree_comparison(emit, b, f, t)
            } else if b.global is Some(f) {
              div([
                h3("Six-layer comparison"),
                table([
                  thead([tr([th("Measure"), th("T1 U"), th("T2"), th("T2 B")])]),
                  tbody(
                    [
                      tr([
                        td("Area · mm²"),
                        td(parent_area),
                        td(parent_area),
                        td([
                          strong(
                            comparison_number(
                              f.width.to_double() * f.height.to_double() / 1.0e6,
                            ),
                          ),
                        ]),
                      ]),
                      ..[
                        ("All tracks · mm", x.mm, parent.mm, y.mm),
                        (
                          "Vias",
                          x.vias.to_double(),
                          parent.vias.to_double(),
                          y.vias.to_double(),
                        ),
                        (
                          "Segments",
                          x.segments.to_double(),
                          parent.segments.to_double(),
                          y.segments.to_double(),
                        ),
                        (
                          "Rail tracks · mm",
                          x.supply_mm,
                          parent.supply_mm,
                          y.supply_mm,
                        ),
                        ("CAN control · mm", x.can_mm, parent.can_mm, y.can_mm),
                        (
                          "Return gaps > 1.5 mm",
                          x.return_risks.to_double(),
                          parent.return_risks.to_double(),
                          y.return_risks.to_double(),
                        ),
                        (
                          "Fitted + hold",
                          x.fitted.to_double(),
                          parent.fitted.to_double(),
                          y.fitted.to_double(),
                        ),
                      ].map(row => {
                        tr([
                          td(row.0),
                          td(comparison_number(row.1)),
                          td(comparison_number(row.2)),
                          td([strong(comparison_number(row.3))]),
                        ])
                      }),
                    ],
                  ),
                ]),
                p(
                  "\{f.moves.length()} placements changed · \{f.outlines.length()} feasible outlines. Return gaps count monitored control vias. \{y.hold} holds · \{y.tbd} TBD part numbers.",
                ),
                div(class="t2-files", [
                  a(
                    escape=true,
                    href="/?source=t1&rev=U&view=board",
                    "Open T1 Rev U",
                  ),
                  a(escape=true, href="/?source=t2&view=board", "Open T2"),
                  button(on_click=emit(SetT1("view", "board")), "Inspect Rev B"),
                ]),
              ])
            } else {
              div([
                h3("T1 Rev U → T2"),
                table([
                  thead([
                    tr([th("Measure"), th("Rev U"), th("T2"), th("Change")]),
                  ]),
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
                      "TBD sites incl. DNP",
                      x.tbd.to_double(),
                      y.tbd.to_double(),
                    ),
                  ]),
                ]),
                p(
                  "Fixed board outline and stack. \{b.pruned_ground.length()} ground stitches removed. \{y.hold} placements still on hold.",
                ),
              ])
            },
            div(
              [
                h3("Inspect the compiled routes"),
                p(
                  "\{b.rerouted.length()} rerouted signals · \{b.reused.length()} retained nets. Select a name to follow the route across the board.",
                ),
                div(class="t2-signals", b.rerouted.map(signal)),
                ..if b.tree is Some(t) {
                  [
                    p(
                      "\{t.accepted} accepted routing changes and \{t.via_moves} via moves across \{b.trials.length()} passes. Unsuccessful changes keep the previous copper.",
                    ),
                    review_rows("Refinement", "Compared", "Rev B → C by net"),
                  ]
                } else {
                  []
                },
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
              ],
            ),
          ]),
          ..if b.tree is Some(t) {
            [tree_experiment(t)]
          } else {
            []
          },
          ..if b.global is Some(f) {
            [
              h3(
                if m.tree {
                  "Placement inherited from Rev B · changes from T2"
                } else {
                  "Placement changes from T2"
                },
              ),
              p(
                "Green marks moved or rotated parts. Dashed outlines show previous locations. Select a part to locate it in 3D. Both faces use the same board coordinates.",
              ),
              div(class="t2-grid", [
                t2_floor_map(d, f, false),
                t2_floor_map(d, f, true),
              ]),
              p(
                "All eight CAN connectors turned 180°. Left to right on the front is now G · H · L. Pin 1 is still CAN_L.",
              ),
              table([
                thead([
                  tr([
                    th(attrs=attrs([("style", "min-width:110px")]), "Group"),
                    th(
                      attrs=attrs([
                        ("style", "min-width:78px;white-space:nowrap"),
                      ]),
                      "ΔX mm",
                    ),
                    th(
                      attrs=attrs([
                        ("style", "min-width:78px;white-space:nowrap"),
                      ]),
                      "ΔY mm",
                    ),
                    th(attrs=attrs([("style", "min-width:68px")]), "Turn"),
                    th(
                      attrs=attrs([("style", "text-align:left;min-width:186px")]),
                      "Components",
                    ),
                  ]),
                ]),
                tbody(
                  f.cells
                  .filter(c => c.1 != 0 || c.2 != 0 || c.3 != 0)
                  .map(c => {
                    tr([
                      td(c.0),
                      td(comparison_number(c.1.to_double() / 1000)),
                      td(comparison_number(c.2.to_double() / 1000)),
                      td("\{c.3*90}°"),
                      td([
                        div(
                          class="t2-signals",
                          c.4.map(id => button(on_click=emit(PickT1(id)), id)),
                        ),
                      ]),
                    ])
                  }),
                ),
              ]),
            ]
          } else {
            []
          },
          h3("Open review items"),
          ..if m.synthesis {
            [
              review_rows("Return", "Risk", "Control via return gaps"),
              review_rows(
                "Trade-off", "Review", "Longer routes or more vias since the first T2",
              ),
            ]
          } else {
            []
          },
          som_panel(),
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
                save(spec)
              } else {
                button(
                  on_click=emit(SetT1("view", "power")),
                  "Resolve heat budget",
                )
              },
            ],
          ),
          p(
            "Published candidate · \{b.winner}. Current ranking · \{best}. Only the published candidate has independent checks. Recompile the saved profile to generate new copper." +
            (if m.tree {
              " Each pass refines the preceding result. The routing profile retains the parent power assumptions."
            } else if m.synthesis {
              " The score includes the profile’s area weight. The solver keeps the SOM, controllers and matched high-speed tracks fixed."
            } else {
              ""
            }),
          ),
          p(
            (if m.tree {
              "Pass names show the additional via cost. MCU slots → PHY "
            } else if m.synthesis {
              "Candidate IDs show height in µm / via penalty. Retained MCU slots → PHY "
            } else {
              "36 CAN assignments screened. Published MCU slots → PHY "
            }) +
            b.slots.map(i => i.to_string()).join(", ") +
            ". Alternate assignments require matching firmware.",
          ),
          table([
            thead([
              tr([
                th("Candidate"),
                th(if m.tree { "Nets tried" } else { "Placements tried" }),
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
                    td(comparison_number(t.score(z, w, b.spec.weights))),
                    td(
                      if t.name == best {
                        "Preferred"
                      } else if (if m.synthesis {
                          t.eligible == Some(true)
                        } else {
                          @compiler.improve(x, z, w)
                        }) {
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
          code(
            if m.tree {
              "moon run scripts/compile-t2.mbtx -- --rev-c designs/t2-c.json"
            } else if m.synthesis {
              "moon run scripts/compile-t2.mbtx -- --global designs/t2-b.json"
            } else {
              "moon run scripts/compile-t2.mbtx -- designs/t2.json"
            },
          ),
          p(
            "The native compiler generates and checks the board. Review alternatives independently before use.",
          ),
        ],
      )
    },
  ])
}
