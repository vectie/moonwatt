///|
#derive(Eq, FromJson)
struct FanoutNet {
  net : String
  prior_mm : Double
  now_mm : Double
  prior_gap : Double
  now_gap : Double
  delta20 : Double
  trend : String
}

///|
#derive(Eq, FromJson)
struct FanoutConflict {
  net : String
  via : Int32
  x : Int32
  y : Int32
  other : String
}

///|
#derive(Eq, FromJson)
struct FanoutReview {
  rx_samples : Array[Array[Double]]?
  rx_clipped_mm : Array[Double]?
  recovery : Array[NRecovery]?
  polygon_mm : Array[Double]?
  polygon_growth : Array[PriorGap]?
  prior_growth : Array[FanoutGrowth]?
  whole20_mm : Array[Double]?
  local_growth : Array[FanoutGrowth]?
  previous_nets : Array[PriorGap]?
  whole_mm : Array[Double]?
  clock_match_mm : Array[Double]?
  conflicts : Array[FanoutConflict]
  prior_mm : Double
  now_mm : Double
  prior20 : Double
  now20 : Double
  upper : Int32
  lower : Int32
  unrerouted_stubs : Int32
  nets : Array[FanoutNet]
}

///|
#derive(Eq, FromJson)
struct FanoutGrowth {
  net : String
  prior_mm : Double
  now_mm : Double
  prior20 : Double
  now20 : Double
}

///|
#derive(Eq, FromJson)
struct PriorGap {
  net : String
  prior_mm : Double
  now_mm : Double
}

///|
fn fan_view(
  f : FanoutReview,
  url : String,
  placed~ : Bool = false,
  islands~ : Bool = false,
  dual~ : Bool = false,
  switching~ : Bool = false,
  balance~ : Bool = false,
  share~ : Bool = false,
  socket~ : Bool = false,
  auto~ : Bool = false,
  corridor~ : Bool = false,
  usb~ : Bool = false,
  respace~ : Bool = false,
) -> Array[Html] {
  let from = if dual {
    "S"
  } else if switching {
    "R"
  } else if balance {
    "Q"
  } else if share {
    "P"
  } else if socket {
    "O"
  } else if auto {
    "N"
  } else if corridor {
    "M"
  } else if usb {
    "L"
  } else if islands {
    "K"
  } else if respace {
    "J"
  } else if placed {
    "I"
  } else {
    "H"
  }
  let to = if dual {
    "T"
  } else if switching {
    "S"
  } else if balance {
    "R"
  } else if share {
    "Q"
  } else if socket {
    "P"
  } else if auto {
    "O"
  } else if corridor {
    "N"
  } else if usb {
    "M"
  } else if islands {
    "L"
  } else if respace {
    "K"
  } else if placed {
    "J"
  } else {
    "I"
  }
  let rows = f.nets.copy()
  rows.sort_by((a, b) => (b.now_mm - b.prior_mm).compare(a.now_mm - a.prior_mm))
  let gained = rows.filter(n => n.trend == "shorter").length()
  let lost = rows.filter(n => n.trend == "longer").length()
  let count = rows.length()
  let unresolved = count - gained - lost
  fn dist(v : Double) {
    if v == 0 {
      "—"
    } else {
      pi_round3(v)
    }
  }
  [
    ..if placed &&
      f.clock_match_mm is Some([before, after]) &&
      f.whole_mm is Some([old, new_mm]) {
      [
        p(
          "TX control vs clock · absolute routed length difference through R55 and R57 · " +
          pi_round3(before) +
          " → " +
          pi_round3(after) +
          " mm. This excludes package and propagation effects.",
        ),
        p(
          "All monitored nets · missing ground at 10 µm pitch · " +
          pi_round3(old) +
          " → " +
          pi_round3(new_mm) +
          " mm.",
        ),
      ]
    } else {
      []
    },
    ..if f.polygon_mm is Some([m_total, n_total]) &&
      f.polygon_growth is Some(exceptions) {
      let rows = exceptions.map(gap => {
        let query = "copper&net=" + pcb_encode(gap.net)
        tr([
          td([a(escape=true, href=url + query, gap.net)]),
          td([
            a(
              escape=true,
              href="/?source=t2-" + from.to_lower() + "&view=" + query,
              pi_round3(gap.prior_mm),
            ),
          ]),
          td(pi_round3(gap.now_mm)),
          td(pi_round3((gap.now_mm - gap.prior_mm) * 1000)),
        ])
      })
      [
        p(
          "Polygon intersection · all monitored nets · " +
          n_delta(m_total, n_total) +
          " mm. " +
          rows.length().to_string() +
          " nets increased by more than 1 µm.",
        ),
        ..if rows.is_empty() {
          []
        } else {
          [
            table([
              thead([
                tr([
                  th("Open Rev " + to),
                  th(from + " · mm"),
                  th(to + " · mm"),
                  th("Increase · µm"),
                ]),
              ]),
              tbody(rows),
            ]),
          ]
        },
      ]
    } else {
      []
    },
    ..if f.recovery is Some(records) {
      n_returns(
        records,
        url,
        dual~,
        switching~,
        balance~,
        share~,
        socket~,
        auto~,
      )
    } else {
      []
    },
    ..if islands &&
      f.local_growth is Some(growth) &&
      f.whole20_mm is Some([prev20, next20]) {
      [
        h3("Longer ground gaps · " + growth.length().to_string() + " nets"),
        p(
          "The whole board at 20 µm pitch went from " +
          pi_round3(prev20) +
          " to " +
          pi_round3(next20) +
          " mm. The table lists local increases above 0.01 mm at both sampling pitches. Select a net to inspect its copper.",
        ),
        ..if growth.is_empty() {
          []
        } else {
          [
            table([
              thead([
                tr([
                  th("Net"),
                  th("10 µm · " + from + " → " + to + " (mm)"),
                  th("20 µm · " + from + " → " + to + " (mm)"),
                  th("Previous copper"),
                ]),
              ]),
              tbody(
                growth.map(finding => {
                  let query = "copper&net=" + pcb_encode(finding.net)
                  tr([
                    td([a(escape=true, href=url + query, finding.net)]),
                    td(
                      pi_round3(finding.prior_mm) +
                      " → " +
                      pi_round3(finding.now_mm),
                    ),
                    td(
                      pi_round3(finding.prior20) +
                      " → " +
                      pi_round3(finding.now20),
                    ),
                    td([
                      a(
                        escape=true,
                        href="/?source=t2-" + from.to_lower() + "&view=" + query,
                        "Open Rev " + from,
                      ),
                    ]),
                  ])
                }),
              ),
            ]),
          ]
        },
      ]
    } else {
      []
    },
    h3("Through-hole conversion"),
    p(
      if f.upper + f.lower == 0 {
        "All vias span L1–L6. Fabrication cost and the stackup still need supplier confirmation."
      } else {
        "Remaining blind vias · L1–L3 \{f.upper} · L4–L6 \{f.lower}. Extending those barrels in place would introduce \{f.unrerouted_stubs} differential stubs. Confirm the drill spans with the supplier."
      },
    ),
    ..if f.upper + f.lower == 0 {
      []
    } else {
      [
        details([
          summary(
            f.conflicts.length().to_string() +
            " sites would conflict with opposite-side copper",
          ),
          p(
            "Hypothetical through drill with the existing diameter and location. Checks foreign traces and surface lands at 100 µm clearance. Select a via to inspect the retained blind span.",
          ),
          table([
            thead([tr([th("Via"), th("X / Y mm"), th("Copper in the way")])]),
            tbody(
              f.conflicts.map(n => {
                tr([
                  td([
                    a(
                      escape=true,
                      href=url +
                        "copper&net=" +
                        pcb_encode(n.net) +
                        "&via=" +
                        n.via.to_string(),
                      n.net,
                    ),
                  ]),
                  td(u_xy(n.x, n.y)),
                  td(n.other),
                ])
              }),
            ),
          ]),
        ]),
      ]
    },
    h3(
      if count == 1 {
        "Reference ground · 1 net flagged in Rev " + from
      } else {
        "Reference ground · \{count} nets flagged in Rev " + from
      },
    ),
    p(
      "Uncovered trace length · " +
      pi_round3(f.prior_mm) +
      " → " +
      pi_round3(f.now_mm) +
      " mm. " +
      (if placed {
        "Both revisions use 110 µm clearance to the L2 and L5 ground pours. These lengths describe projected gaps. Actual return currents remain unmeasured."
      } else {
        "L2 and L5 ground pour clearance changed from 135 to 110 µm. Check the narrower isolation with the fabricator."
      }),
    ),
    details([
      summary(
        if socket {
          "RX1_N · compare samples and nearest ground"
        } else if auto {
          "\{from} → \{to} · \{unresolved} of \{count} nets show no consistent change above 10 µm"
        } else {
          "\{gained} shorter · \{lost} longer · \{unresolved} inconclusive"
        },
      ),
      p(
        "The table shows centreline gaps sampled every 10 µm after refill. A change above 10 µm must agree at both 10 and 20 µm pitch. Nearest ground shows the worst via distance in mm. A dash means no transfer. Select a length to inspect that revision.",
      ),
      table([
        thead([
          tr(
            [
              th("Net"),
              ..if usb && !auto {
                [th(if corridor { "L · mm" } else { "K · mm" })]
              } else {
                []
              },
              th(from + " · mm"),
              th(to + " · mm"),
              ..if usb {
                [th("Reduction at 20 µm · mm")]
              } else {
                []
              },
              th("Gap trend"),
              th("Nearest ground · " + from + " → " + to),
            ],
          ),
        ]),
        tbody(
          rows.map(n => {
            let query = "copper&net=" + pcb_encode(n.net)
            tr(
              [
                td(n.net),
                ..if usb && !auto {
                  match
                    f.prior_growth
                    .unwrap_or([])
                    .iter()
                    .find_first(r => r.net == n.net) {
                    Some(k) =>
                      [
                        td([
                          a(
                            escape=true,
                            href=(if corridor {
                                "/?source=t2-l&view="
                              } else {
                                "/?source=t2-k&view="
                              }) +
                              query,
                            pi_round3(k.prior_mm),
                          ),
                        ]),
                      ]
                    None => [td("—")]
                  }
                } else {
                  []
                },
                td([
                  a(
                    escape=true,
                    href="/?source=t2-" + from.to_lower() + "&view=" + query,
                    pi_round3(n.prior_mm),
                  ),
                ]),
                td([a(escape=true, href=url + query, pi_round3(n.now_mm))]),
                ..if usb {
                  [td(pi_round3(n.delta20))]
                } else {
                  []
                },
                td(
                  if auto && n.trend == "check" {
                    "Below threshold or mixed"
                  } else {
                    n.trend
                  },
                ),
                td(dist(n.prior_gap) + " → " + dist(n.now_gap)),
              ],
            )
          }),
        ),
      ]),
    ]),
    ..if placed && f.previous_nets is Some(items) {
      let old = items.fold(init=0.0, (a, i) => a + i.prior_mm)
      let now = items.fold(init=0.0, (a, i) => a + i.now_mm)
      [
        details([
          summary(
            "Earlier \{items.length()} nets · " +
            pi_round3(old) +
            " → " +
            pi_round3(now) +
            " mm",
          ),
          p(
            (if dual {
              "Rev S’s RX1_N"
            } else if switching {
              "Rev R’s RX1_N"
            } else if balance {
              "Rev Q’s RX1_N"
            } else if share {
              "Rev P’s RX1_N"
            } else if socket {
              "Rev N’s three remaining"
            } else if auto {
              "The original L → M"
            } else if corridor {
              "The original K → L"
            } else if usb {
              "The original J → K"
            } else if islands {
              "The original I → J"
            } else if respace {
              "The original H → I"
            } else {
              "The original G → H"
            }) +
            " return concerns, checked again at 10 µm pitch. Small changes may reflect sampling.",
          ),
          table([
            thead([
              tr([
                th("Net"),
                th(from + " · mm"),
                th(to + " · mm"),
                th("Change · mm"),
              ]),
            ]),
            tbody(
              items.map(n => {
                let query = "copper&net=" + pcb_encode(n.net)
                tr([
                  td(n.net),
                  td([
                    a(
                      escape=true,
                      href="/?source=t2-" + from.to_lower() + "&view=" + query,
                      pi_round3(n.prior_mm),
                    ),
                  ]),
                  td([a(escape=true, href=url + query, pi_round3(n.now_mm))]),
                  td(pi_round3(n.now_mm - n.prior_mm)),
                ])
              }),
            ),
          ]),
        ]),
      ]
    } else {
      []
    },
  ]
}
