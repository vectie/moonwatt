///|
fn ReferenceDisplay::comparing(s : ReferenceDisplay) -> Bool {
  s.mode is ("H6" | "Ports" | "F3" | "Rails" | "probe")
}

///|
fn pp_target(mode : String, id : String) -> Bool {
  match mode {
    "H6" => id == "U2"
    "F3" => id == "F3"
    "Ports" => id is ("J1" | "J2" | "J3" | "J4")
    "Rails" => id is ("U1" | "U3" | "U4" | "U5" | "U6" | "U7")
    _ => false
  }
}

///|
fn pp_default_focus(m : PcbInspector) -> String {
  if m.reference == "U1" && pp_pin(m) == "" {
    return "H6"
  }
  for focus in ["F3", "Ports", "Rails"] {
    if pp_target(focus, m.reference) {
      return focus
    }
  }
  "H6"
}

///|
fn PcbInspector::pp_compare(m : PcbInspector, focus : String) -> PcbInspector {
  let initial = match focus {
    "F3" => "F3"
    "H6" => "U2"
    "Ports" => "J1"
    "Rails" => "U5"
    _ => return m
  }
  let next = if pp_target(focus, m.reference) {
    m
  } else {
    m.pp_select(initial, "")
  }
  let d = next.desk
  {
    ..next,
    desk: { ..d, pp: { ..d.pp, mode: focus, detail: true, route: "", }, },
  }
}

///|
fn ReferenceDisplay::fit(s : ReferenceDisplay) -> @pp.Fit {
  @pp.f3_fits.filter(f => f.corner == s.pmic_corner)[0]
}

///|
fn ReferenceDisplay::signals(s : ReferenceDisplay) -> @pp.SignalGroup {
  @pp.signal_groups.filter(g => g.name == s.bundle)[0]
}

///|
fn ReferenceDisplay::regions(s : ReferenceDisplay) -> Array[@pp.Window] {
  @pp.windows(s.bundle, s.at_corner(s.signals().chip))
}

///|
fn pp_study_legend(m : PcbInspector) -> String {
  let s = m.desk.pp
  match s.mode {
    "F3" =>
      "ACT8846 fit · pin 1 " +
      s.pmic_corner +
      " · violet marks show proximity only"
    "Ports" => s.bundle + " · nearby region only · no assigned contacts"
    "H6" => "H6 V100 · package signals unresolved"
    _ => "Device supply requirements only · no voltage measured"
  }
}

///|
fn pp_comparison_controls(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
) -> Html {
  let s = m.desk.pp
  div(class="pp-choices", [
    div(
      class="pp-lanes",
      [
        ..["H6", "Ports", "F3", "Rails"].map(focus => {
          desk_btn(
            emit,
            Field("pp-compare", focus),
            focus,
            "",
            active=s.mode == focus,
          )
        }),
      ],
    ),
    if s.mode == "F3" {
      pcb_select(
        emit,
        "pp-fit",
        "Assumed ACT8846 pin 1",
        s.pmic_corner,
        @pp.f3_fits.map(f => {
          (f.corner, f.corner + " · " + f.rms_px.to_string() + " px RMS")
        }),
      )
    } else if s.mode == "Ports" {
      let chip = s.signals().chip
      div(class="pp-choices", [
        pcb_select(
          emit,
          "pp-bundle",
          "Signal family",
          s.bundle,
          @pp.signal_groups.map(g => (g.name, g.chip + " · " + g.name)),
        ),
        pcb_select(
          emit,
          "pp-source-corner",
          "Assumed " + chip + " pin 1",
          s.at_corner(chip),
          @pp.corners(chip).map(c => (c, c)),
        ),
      ])
    } else {
      span("")
    },
    if m.desk.page == "copper" {
      pp_comparison_body(emit, m)
    } else {
      p("Only observations from this board can establish a connection.")
    },
  ])
}

///|
fn pp_comparison_sheet(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  div(class="mw-diagram pp-map", [
    div(class="pp-legend", [
      strong("DJI study · " + m.desk.pp.mode),
      span("Reference only · no verified wiring"),
    ]),
    div(class="pp-sheet", [
      div(class="pp-paper", [
        div(class="mw-row", [
          strong(m.desk_title() + " · " + @pp.part(m.reference).unwrap().name),
          desk_btn(emit, Action("pp-locate"), "Show in Copper", "copper"),
        ]),
        pp_comparison_body(emit, m),
      ]),
    ]),
  ])
}

///|
fn pp_comparison_body(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let s = m.desk.pp
  match s.mode {
    "H6" =>
      div(
        class="pp-research",
        [
          p(
            "DJI describes H6 as an Eagle SoC. The tooling photo and teardowns give no ball names. Select a signal to inspect its proposed device end.",
          ),
          pp_study_readings(emit, m),
          ..@pp.h6_groups.map(g => {
            div(class="pp-more", [
              strong(g.name),
              p(g.evidence + " " + g.limit),
              details([
                summary("\{g.candidate_ids.length()} possible signals"),
                div(
                  class="pp-lanes",
                  [
                    ..g.candidate_ids.map(id => {
                      desk_btn(emit, Field("pp-route", id), id, "")
                    }),
                  ],
                ),
              ]),
            ])
          }),
          div(class="pp-more", [
            strong("Power control · unresolved peer"),
            p(
              "If F3 was an ACT8846, compare SDA, SCL, reset and interrupt signals. The MCU could also manage power.",
            ),
            desk_btn(emit, Field("pp-compare", "F3"), "Check F3 controls", ""),
          ]),
          details([
            summary("H6 references"),
            pp_citations(["eagle", "stencil", "wm231", "wm232", "teardown"]),
          ]),
        ],
      )
    "Ports" => {
      let g = s.signals()
      let pins = g.numbers.map(num => {
        g.chip + ":" + num + " " + @pp.terminal(g.chip, num).unwrap().signal
      })
      div(
        class="pp-research",
        [
          strong(pins.join(" · ")),
          p(g.condition),
          strong("Closest regions · geometry only"),
          p(
            "Assumed pin 1 " +
            s.at_corner(g.chip) +
            ". Distances compare group centres in board drawing units. No signal order or power pins are assigned.",
          ),
          ..s
          .regions()
          .map(w => {
            let range = w.contacts[0] +
              "–" +
              w.contacts[w.contacts.length() - 1]
            let label = w.connector +
              " · " +
              range +
              " · " +
              w.distance.to_string() +
              " units"
            desk_btn(
              emit,
              Field("pp-group", w.connector),
              label,
              "",
              active=w.connector == m.reference,
            )
          }),
          if s.regions().filter(w => w.connector == m.reference) is [w] &&
            w.first_check() is Some(key) {
            desk_btn(emit, Field("pp-check", key), "Check this window", "")
          } else {
            p(
              "Cable checks use sampled fillets for U4 pin 1 SE and U5 pin 1 NW only.",
            )
          },
          pp_study_readings(emit, m),
          pp_window_checks(emit, m),
          p(
            "DJI’s SkyPort V2 examples place high-speed signals on consecutive contacts on one port and spaced contacts on another. The nearest row here can be unrelated.",
          ),
          details([
            summary("Inspect source pins"),
            div(
              class="pp-lanes",
              [
                ..g.numbers.map(num => {
                  desk_btn(
                    emit,
                    Field("desk-part", g.chip + ":" + num),
                    g.chip + ":" + num,
                    "",
                  )
                }),
              ],
            ),
          ]),
          details([
            summary("Signal references"),
            pp_citations(
              if g.refs.contains("psdk") {
                g.refs
              } else {
                [..g.refs, "psdk"]
              },
            ),
          ]),
        ],
      )
    }
    "F3" => {
      let fit = s.fit()
      let pin = @pp.f3_lookup(s.pmic_corner, m.desk.pin)
      div(
        class="pp-research",
        [
          strong("ACT8846QM · footprint hypothesis"),
          p(
            "WM231 and WM232 list 8846QM. The empty F3 footprint is compatible with its 6 mm package. Pin labels depend on the assumed part and rotation.",
          ),
          if pin is Some(v) {
            strong(
              "If " +
              fit.corner +
              " · " +
              v.land +
              " → " +
              v.number +
              " · " +
              v.signal,
            )
          } else {
            p("Select a contact for its conditional function.")
          },
          p(
            "Each rotation compares four switch groups against four nearby shapes. Lower RMS means shorter distances. The shapes could serve other functions.",
          ),
          pp_study_readings(emit, m),
          ..fit.checks.map(c => {
            desk_btn(
              emit,
              Field("desk-pin", c.land.split("+").to_array()[0].to_owned()),
              c.signal + " · " + c.land + " → " + c.area,
              "",
              active=c.land.split("+").any(id => id == m.desk.pin),
            )
          }),
          ..@pp.f3_groups.map(g => {
            details([
              summary(g.name),
              p(g.check),
              div(
                class="pp-lanes",
                [
                  ..g.numbers.map(num => {
                    let v = fit.pins.filter(p => p.number == num)[0]
                    desk_btn(
                      emit,
                      Field("desk-pin", v.land),
                      v.land + " · " + v.signal,
                      "",
                      active=v.land == m.desk.pin,
                    )
                  }),
                ],
              ),
            ])
          }),
          details([
            summary("Visible mask fragments"),
            p(
              "Select a nearby land to follow the fragment in Copper. Neither end is confirmed.",
            ),
            div(
              class="pp-lanes",
              [
                ..@pp.fragments
                .filter(f => f.near == "F3")
                .map(f => {
                  let v = @pp.f3_lookup(s.pmic_corner, f.contact).unwrap()
                  desk_btn(
                    emit,
                    Field("desk-pin", v.land),
                    v.land + " · " + v.signal + "?",
                    "",
                    active=v.land == m.desk.pin,
                  )
                }),
              ],
            ),
          ]),
          details([
            summary("All conditional land functions"),
            div(
              class="pp-lanes",
              [
                ..fit.pins.map(v => {
                  desk_btn(
                    emit,
                    Field("desk-pin", v.land),
                    v.land + " · " + v.signal,
                    "",
                    active=v.land == m.desk.pin,
                  )
                }),
              ],
            ),
          ]),
          details([
            summary("Package and board evidence"),
            pp_citations(["act", "act-size", "st", "wm231", "wm232", "teardown"]),
          ]),
        ],
      )
    }
    _ =>
      div(
        class="pp-research",
        [
          p(
            "Device specifications only. A matching voltage cannot identify a board rail or connector input. Select a node for its proposed members.",
          ),
          desk_btn(
            emit,
            Field("pp-route", "U1.CORE-BRAM"),
            "Compare FPGA core and BRAM",
            "",
          ),
          pp_study_readings(emit, m),
          ..@pp.rail_constraints.map(r => {
            div(class="pp-more", [
              strong(r.reference),
              div(
                class="pp-lanes",
                [
                  ..r.nodes.map(id => {
                    desk_btn(emit, Field("pp-route", id), id, "")
                  }),
                ],
              ),
              p(r.condition),
              details([summary("Device references"), pp_citations(r.refs)]),
            ])
          }),
        ],
      )
  }
}

///|
fn pp_window_checks(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let win = m.desk.pp.regions().filter(w => w.connector == m.reference)[0]
  let checks = @pp.test_pairs.filter(n => {
    n.ends[0].owner == m.reference && win.contacts.contains(n.ends[0].pin)
  })
  if checks.is_empty() {
    return p("No local pad comparison recorded in this region.")
  }
  details([
    summary("Nearby pad checks · " + m.reference),
    p(
      "Open a separate photo comparison. These checks remain independent of the signal family.",
    ),
    div(
      class="pp-lanes",
      [
        ..checks.map(n => {
          desk_btn(
            emit,
            Field("pp-route", n.id),
            n.ends[0].pin + " · " + n.ends[1].owner + " " + n.ends[1].signal,
            "",
          )
        }),
      ],
    ),
  ])
}

///|
fn pp_comparison_overlay(
  objects : Array[@svg.Svg],
  m : PcbInspector,
  part : @pp.Part,
) -> Unit {
  let state = m.desk.pp
  let lands = @pp.pads(part)
  if state.mode == "Ports" {
    for w in state.regions() {
      if w.connector != part.id {
        continue
      }
      for i, pad in lands {
        if !w.contacts.contains(pad.id) {
          continue
        }
        objects.push(
          @svg.g(attrs=pp_key(part.id + ":" + pad.id), [
            @svg.circle(
              cx=pad.x,
              cy=pad.y,
              r=if part.id == "J2" { 6 } else { 3 },
              fill=if m.desk.pin == pad.id { "#ffbf45" } else { "#9b67ee" },
              stroke="#fff",
              stroke_width=1,
            ),
          ]),
        )
        if state.detail {
          let vertical = part.id == "J4"
          let dx = if vertical { -13 } else { 0 }
          let dy = if vertical {
            2
          } else if part.id == "J2" {
            -12
          } else if i % 2 == 0 {
            -10
          } else {
            13
          }
          objects.push(pp_text(pad.x + dx, pad.y + dy, pad.id, "pp-port-id"))
        }
      }
    }
  } else if state.mode == "F3" {
    let fit = state.fit()
    for check in fit.checks {
      let (x, y) = check.target_px
      objects.push(
        @svg.circle(
          cx=x,
          cy=y,
          r=10,
          stroke="#c49aff",
          stroke_width=2,
          fill="none",
          class="pp-estimate",
        ),
      )
      for pad in lands {
        if !check.land.split("+").any(l => l == pad.id) {
          continue
        }
        objects.push(
          @svg.path(
            d="M\{pad.x} \{pad.y}L\{x} \{y}",
            class="pp-air pair pp-estimate",
            stroke="#d6acff",
            fill="none",
          ),
        )
      }
    }
    for v in fit.pins {
      let pad = lands.filter(p => p.id == v.land)[0]
      let dx = if v.land.has_prefix("W") {
        -11
      } else if v.land.has_prefix("E") {
        11
      } else {
        0
      }
      let dy = if v.land.has_prefix("N") {
        -9
      } else if v.land.has_prefix("S") {
        12
      } else {
        2
      }
      objects.push(
        @svg.g(attrs=pp_key("F3:" + v.land), [
          @svg.node("title", @svg.Attrs::build(), [
            @svg.text(v.land + " · " + v.number + " · " + v.signal + "?"),
          ]),
          @svg.circle(
            cx=pad.x,
            cy=pad.y,
            r=2,
            fill=if v.land == m.desk.pin { "#ffcf5d" } else { "#c49aff" },
          ),
        ]),
      )
      if state.detail {
        objects.push(pp_text(pad.x + dx, pad.y + dy, v.number, "pp-port-id"))
      }
    }
  }
}
