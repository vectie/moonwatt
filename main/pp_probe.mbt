///|
#derive(Eq)
struct ProbeGuide {
  key : String
  a : String
  b : String
  zoom : String
  mask : Bool
}

///|
fn ProbeGuide::pair(g : ProbeGuide) -> @pp.ProbePair {
  let p = @pp.probe_pair(g.key).unwrap()
  if g.a == "" || (g.a == p.a && g.b == p.b) {
    return p
  }
  {
    id: "Custom",
    area: p.area,
    title: "Manual comparison",
    a: g.a,
    b: g.b,
    basis: "You chose these two locations independently. Check that each point is accessible on this revision.",
    limit: "No trace or shared node is assumed. Compare nearby metal as a control.",
    related: [],
  }
}

///|
fn pp_suggest(m : PcbInspector) -> String {
  let state = m.desk.pp
  let id = m.reference
  if id == "F3" && m.desk.pin != "" {
    for p in @pp.probe_pairs {
      if p.a == "F3:" + m.desk.pin || p.b == "F3:" + m.desk.pin {
        return p.id
      }
    }
  }
  if id.has_prefix("J") {
    let key = id + "." + m.desk.pin
    if @pp.probe_pair(key) is Some(_) {
      return key
    }
    if state.mode == "Ports" {
      for w in state.regions() {
        if w.connector == id {
          if w.first_check() is Some(key) {
            return key
          }
          for contact in w.contacts {
            if @pp.probe_pair(id + "." + contact) is Some(_) {
              return id + "." + contact
            }
          }
        }
      }
    }
  }
  if pp_case(m) is Some(n) {
    if n.id == "U5.USBDM" {
      return "U11"
    }
    if n.id == "U5.USBDP" {
      return "U12"
    }
    if @pp.probe_options(n.id) is [p, ..] {
      return p.id
    }
  }
  match id {
    "U6" => "M01"
    "U7" => "M06"
    "U3" => "M10"
    "F2" => "F01"
    "F3" => "G1"
    "J1" => "J1.C3"
    "J2" => "J2.B1"
    "J3" => "J3.C13"
    "J4" => "J4.C6"
    "U4" => "D1"
    "U5" => "U11"
    "L1" | "L2" | "L3" | "L4" => id + "A"
    _ => "H01"
  }
}

///|
fn pp_probe_links(emit : @rabbita.Emit[PcbMsg], n : @pp.Candidate) -> Html {
  let list = @pp.probe_options(n.id)
  div(class="pp-access", [
    strong(
      if list.is_empty() {
        "No mapped probe pair"
      } else {
        "Surface checks"
      },
    ),
    @html.p(@pp.probe_limit(n)),
    div(
      class="pp-lanes",
      [..list.map(q => desk_btn(emit, Field("pp-check", q.id), q.id, ""))],
    ),
  ])
}

///|
fn pp_probe_panel(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let circuit = m.desk.page == "circuit"
  let s = m.desk.pp
  let g = s.guide
  let p = g.pair()
  let r = s.book.form(p)
  let preset = @pp.probe_pair(g.key).unwrap()
  let within = if p.area == "Cable" { preset.b[:2].to_owned() } else { "" }
  let choices = @pp.probe_pairs.filter(q => {
    q.area == p.area && q.b.has_prefix(within)
  })
  let mut index = 0
  for i, item in choices {
    if item.id == g.key {
      index = i
    }
  }
  fn custom(
    key : String,
    caption : String,
    current : String,
    other : String,
  ) -> Html {
    pcb_select(
      emit,
      key,
      caption,
      current,
      @pp.probe_sites
      .filter(site => site.id != other)
      .map(site => (site.id, site.id + " · " + site.face())),
    )
  }
  aside(
    class=if circuit { "mw-browser pp-panel" } else { "mw-panel pp-panel" },
    [
      div(class="pp-evidence", [
        div(class="pp-meter-head", [
          h2("Probe guide"),
          pp_log_button(emit, s.book, r.key()),
          desk_btn(emit, Field("pp-mode", "pins"), "Pin map", ""),
        ]),
        div(
          class="pp-lanes",
          [
            ..["H6", "Memory", "Signals", "Ports", "Cable", "Power"].map(area => {
              let first = @pp.probe_pairs.filter(q => q.area == area)[0]
              desk_btn(
                emit,
                Field("pp-check", first.id),
                area,
                "",
                active=p.area == area,
              )
            }),
          ],
        ),
        if p.area == "Cable" {
          div(
            class="pp-lanes",
            [
              ..["J1", "J2", "J3", "J4"].map(id => {
                let first = @pp.probe_pairs.filter(q => {
                    q.area == "Cable" && q.b.has_prefix(id)
                  })[0]
                desk_btn(
                  emit,
                  Field("pp-check", first.id),
                  id,
                  "",
                  active=within == id,
                )
              }),
            ],
          )
        } else {
          span("")
        },
        pcb_select(
          emit,
          "pp-check",
          "Probe pair",
          g.key,
          choices.map(q => {
            (
              q.id,
              q.id +
              " · " +
              q.title +
              s.book.saved(q.id).map(v => " · " + v.status()).unwrap_or(""),
            )
          }),
        ),
        div(class="pp-lanes", [
          desk_btn(
            emit,
            Field("pp-check", choices[(index - 1).max(0)].id),
            "Previous",
            "",
            disabled=index == 0,
          ),
          span("\{index+1} / \{choices.length()}"),
          desk_btn(
            emit,
            Field("pp-check", choices[(index + 1).min(choices.length() - 1)].id),
            "Next",
            "",
            disabled=index + 1 == choices.length(),
          ),
        ]),
        pp_meter(emit, s.book, r),
        details([
          summary("Choose any two points"),
          custom("pp-a", "Point A", p.a, p.b),
          custom("pp-b", "Point B", p.b, p.a),
          desk_btn(emit, Field("pp-check", g.key), "Restore suggested pair", ""),
        ]),
        if !p.related.is_empty() {
          details([
            summary("Related hypotheses"),
            div(
              class="pp-lanes",
              [
                ..p.related.map(id => {
                  desk_btn(emit, Field("pp-route", id), id, "")
                }),
              ],
            ),
          ])
        } else {
          span("")
        },
      ]),
      div([
        h2("Photo overlay"),
        @html.p("Load each original PNG once. Both views stay local."),
        input(
          id="pp-photo-file",
          input_type=@html.File,
          accept="image/png",
          attrs=attrs([("aria-label", "Reference screenshot")]),
        ),
        div(class="pp-lanes", [
          desk_btn(
            emit,
            Action("pp-photo"),
            if m.busy {
              "Loading…"
            } else {
              "Compare photo"
            },
            "photo",
            disabled=m.busy,
          ),
          if s.front != "" || s.back != "" {
            desk_btn(
              emit,
              Action("pp-overlay"),
              if s.overlay {
                "Drawing"
              } else {
                "Show photo"
              },
              "",
            )
          } else {
            span("")
          },
        ]),
      ]),
      div(class="pp-choices", [
        desk_btn(
          emit,
          Action("pp-worksheet"),
          "Export probe worksheet",
          "export",
        ),
        desk_btn(emit, Action("pp-export"), "Export reference JSON", "export"),
        desk_btn(emit, Field("pp-mode", "verified"), "Verified · 0", ""),
        details([
          summary("Reading the meter"),
          @html.p(
            "Enter the shorted-lead reading, then measure A to B and swap the leads. Use OL for overrange. Both values must be within the chosen tolerance of the lead reading for a low result. A beep can include planes, beads, coils or semiconductor paths. Verify contact and inspect the route independently.",
          ),
        ]),
      ]),
    ],
  )
}

///|
fn pp_probe_workspace(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let s = m.desk.pp
  let p = s.guide.pair()
  let (a, b) = p.points()
  let key = s.book.form(p).key()
  let entry = s.book.saved(key)
  let panel = pp_probe_panel(emit, m)
  let circuit = m.desk.page == "circuit"
  let stage = div(class="mw-diagram pp-map pp-probe", [
    div(class="pp-legend", [
      strong(p.id + " · " + p.title),
      span(entry.map(r => "Recorded · " + r.status()).unwrap_or("Unmeasured")),
      if circuit {
        desk_btn(emit, Action("pp-locate"), "Show in Copper", "copper")
      } else {
        desk_btn(
          emit,
          Field("desk-page", "circuit"),
          "Open in Circuit",
          "circuit",
        )
      },
    ]),
    div(class="pp-probe-content", [
      @html.p(class="pp-caution", @pp.probe_safety),
      div(
        class="pp-lanes",
        [
          ..["Detail", "Region", "Board"].map(z => {
            desk_btn(
              emit,
              Field("pp-probe-zoom", z),
              z,
              "",
              active=s.guide.zoom == z,
            )
          }),
          if s.overlay && (s.front != "" || s.back != "") {
            desk_btn(
              emit,
              Action("pp-mask"),
              "Mask lines",
              "",
              active=s.guide.mask,
            )
          } else {
            span("")
          },
          if p.offset() is Some((dx, dy)) {
            span("B − projected A · (\{dx}, \{dy}) px")
          } else {
            span("Same face")
          },
        ],
      ),
      div(class="pp-probe-grid", [
        pp_site_view(m, a, "A"),
        pp_site_view(m, b, "B"),
      ]),
      if entry is Some(row) {
        pp_interpretation(emit, s.book, row)
      } else {
        span("")
      },
      div(class="pp-probe-note", [
        strong(
          if p.id == "Custom" {
            "Selected points"
          } else {
            "What to check"
          },
        ),
        @html.p(p.basis),
        @html.p(p.limit),
      ]),
    ]),
  ])
  if circuit {
    div(class="mw-study pp-study", [panel, stage])
  } else {
    div(class="mw-stage", [stage, panel])
  }
}
