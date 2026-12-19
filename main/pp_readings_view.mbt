///|
fn pp_log_button(
  emit : @rabbita.Emit[PcbMsg],
  book : ProbeBook,
  key : String,
) -> Html {
  desk_btn(emit, Field("pp-log", key), "Readings · \{book.rows.length()}", "")
}

///|
fn pp_reading_links(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  n : @pp.Candidate,
) -> Html {
  let hits = m.desk.pp.book.rows.filter(r => {
    let pair = r.pair()
    if pair.related.contains(n.id) {
      return true
    }
    if pair.area == "Cable" && pair.a.has_prefix("U5.") {
      return n.ends.any(e => e.owner == "U5" && pair.a == "U5.W" + e.pin)
    }
    false
  })
  if hits.is_empty() {
    return span("")
  }
  div(class="pp-log-links", [
    strong("Meter observations"),
    div(
      class="pp-lanes",
      [
        ..hits.map(r => {
          desk_btn(
            emit,
            Field("pp-log", r.key()),
            r.key() + " · " + r.status(),
            "",
          )
        }),
      ],
    ),
  ])
}

///|
fn pp_meter(
  emit : @rabbita.Emit[PcbMsg],
  book : ProbeBook,
  r : @pp.Reading,
) -> Html {
  let key = r.key()
  let dirty = book.drafts.any(d => d.key() == key)
  let saved = book.saved(key)
  let error = r.problem()
  let confirm = book.confirm == key
  div(class="pp-meter", [
    div(class="mw-row", [
      strong("Resistance · Ω"),
      span(
        if dirty {
          "Unsaved"
        } else if saved is Some(_) {
          "Recorded"
        } else {
          "Use OL for overrange"
        },
      ),
    ]),
    div(class="pp-meter-grid", [
      pcb_input(emit, "pp-lead", "Shorted leads", r.lead),
      pcb_input(emit, "pp-margin", "Tolerance ±", r.margin),
      pcb_input(emit, "pp-forward", "A → B", r.forward),
      pcb_input(emit, "pp-reverse", "B → A", r.reverse),
    ]),
    pcb_input(emit, "pp-note", "Notes", r.note),
    if dirty && error != "" {
      p(class="pp-hint", error)
    } else {
      span("")
    },
    div(class="pp-lanes", [
      if confirm {
        desk_btn(emit, Action("pp-erase"), "Confirm removal", "")
      } else {
        desk_btn(
          emit,
          Action("pp-save"),
          if saved is Some(_) {
            "Update reading"
          } else {
            "Save reading"
          },
          "",
          primary=true,
          disabled=!dirty || error != "",
        )
      },
      if confirm {
        desk_btn(emit, Action("pp-cancel"), "Cancel", "")
      } else if dirty {
        desk_btn(emit, Action("pp-discard"), "Discard edit", "")
      } else if saved is Some(_) {
        desk_btn(emit, Action("pp-remove"), "Remove", "")
      } else {
        span("")
      },
    ]),
    if book.warning != "" && !book.warning.has_prefix("Imported ") {
      p(class="pp-hint", book.warning)
    } else if !dirty && saved is Some(entry) {
      span(class="pp-saved", "Saved on this browser · " + entry.status())
    } else {
      span("")
    },
  ])
}

///|
fn pp_interpretation(
  emit : @rabbita.Emit[PcbMsg],
  book : ProbeBook,
  r : @pp.Reading,
) -> Html {
  let f = r.finding(book.rows)
  div(class="pp-probe-note pp-result", [
    strong("What the readings suggest"),
    p(f.text),
    if !f.next.is_empty() {
      div(
        class="pp-lanes",
        [
          span("Check next"),
          ..f.next[:f.next.length().min(4)]
          .to_owned()
          .map(k => desk_btn(emit, Field("pp-check", k), k, "")),
        ],
      )
    } else {
      span("")
    },
  ])
}

///|
fn pp_log_panel(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let s = m.desk.pp
  let book = s.book
  let circuit = m.desk.page == "circuit"
  aside(
    class=if circuit { "mw-browser pp-panel" } else { "mw-panel pp-panel" },
    [
      div(class="pp-evidence pp-log", [
        div(class="mw-row", [
          h2("Readings · \{book.rows.length()}"),
          desk_btn(emit, Field("pp-mode", "pins"), "Pin map", ""),
        ]),
        div(class="pp-lanes", [
          desk_btn(emit, Field("pp-check", s.guide.key), "Probe guide", ""),
          desk_btn(emit, Field("pp-mode", "verified"), "Verified · 0", ""),
        ]),
        if book.warning != "" {
          p(class="pp-hint", book.warning)
        } else {
          span("")
        },
        if !book.drafts.is_empty() {
          p(
            "Unsaved edits stay in this session. Exports include saved readings only.",
          )
        } else {
          span("")
        },
        if book.current() is Some(r) {
          let pair = r.pair()
          div(class="pp-choices", [
            pcb_select(
              emit,
              "pp-log",
              "Recorded pair",
              r.key(),
              book.rows.map(entry => {
                (
                  entry.key(),
                  entry.key() +
                  " · " +
                  entry.status() +
                  " · " +
                  entry.pair().title,
                )
              }),
            ),
            if !circuit {
              div([
                strong(pair.title),
                p(r.a + " ↔ " + r.b),
                p(pp_summary(r)),
                pp_interpretation(emit, book, r),
              ])
            } else {
              span("")
            },
            desk_btn(
              emit,
              Field("pp-reopen", r.key()),
              "Edit in probe guide",
              "",
              primary=true,
            ),
          ])
        } else {
          p(
            "No readings yet. Choose a pair in Probe guide and save a resistance reading, or import a saved log.",
          )
        },
        div(
          class="pp-history",
          [
            ..book.rows.map(r => {
              button(
                type_="button",
                class=if r.key() == book.selected ||
                  (book.selected == "" && book.rows[0] == r) {
                  "pp-history-item chosen"
                } else {
                  "pp-history-item"
                },
                on_click=emit(Field("pp-log", r.key())),
                [strong(r.key()), span(r.status()), span(r.a + " ↔ " + r.b)],
              )
            }),
          ],
        ),
      ]),
      div(class="pp-choices", [
        h2("Local log"),
        p(
          "One entry per pair for this specimen. Saved in this browser at this site. Export a backup before changing browsers or sites.",
        ),
        desk_btn(
          emit,
          Action("pp-backup"),
          "Export readings JSON",
          "export",
          disabled=book.rows.is_empty(),
        ),
        desk_btn(
          emit,
          Action("pp-worksheet"),
          "Export probe worksheet",
          "export",
        ),
        desk_btn(emit, Action("pp-export"), "Export reference JSON", "export"),
        details([
          summary("Import readings"),
          p(
            "Choose a PP002111.02 readings or reference JSON for the same specimen. Only missing pairs are added.",
          ),
          input(
            id="pp-log-file",
            input_type=@html.File,
            accept=".json",
            attrs=attrs([("aria-label", "Readings JSON")]),
          ),
          desk_btn(
            emit,
            Action("pp-import"),
            if m.busy {
              "Importing…"
            } else {
              "Add missing readings"
            },
            "",
            disabled=m.busy,
          ),
        ]),
      ]),
    ],
  )
}

///|
fn pp_summary(r : @pp.Reading) -> String {
  fn value(v : String) -> String {
    if v.trim() == "" {
      "—"
    } else if v.trim().to_owned().to_upper() == "OL" {
      "OL"
    } else {
      v + " Ω"
    }
  }
  "A → B  " + value(r.forward) + "  ·  B → A  " + value(r.reverse)
}

///|
fn pp_log_diagram(emit : @rabbita.Emit[PcbMsg], book : ProbeBook) -> Html {
  guard book.current() is Some(r) else {
    return div(class="mw-diagram pp-map", [
      div(class="pp-sheet", [
        div(class="pp-empty", [
          h2("Start a measurement"),
          p(
            "Record both directions to compare a possible path against its controls.",
          ),
          desk_btn(emit, Field("pp-check", "H01"), "Open H01", "", primary=true),
        ]),
      ]),
    ])
  }
  let pair = r.pair()
  fn terminal(letter : String, id : String) -> Html {
    let site = @pp.probe_site(id).unwrap()
    div(class="pp-measured-node", [
      strong(class=if letter == "A" { "pp-tip-a" } else { "pp-tip-b" }, letter),
      strong(id),
      span(site.face() + " · \{site.x}, \{site.y} px"),
      p(site.landmark),
    ])
  }
  let shared = book.rows.filter(q => {
    q.key() != r.key() && (q.a == r.a || q.a == r.b || q.b == r.a || q.b == r.b)
  })
  div(class="mw-diagram pp-map", [
    div(class="pp-legend", [
      strong("Meter readings · " + r.key()),
      span("Independent of verified nets"),
      desk_btn(emit, Action("pp-locate"), "Show in Copper", "copper"),
    ]),
    div(class="pp-sheet", [
      div(class="pp-paper", [
        span(class="pp-meta", pair.area + " · " + pair.title),
        h2(r.status()),
        div(class="pp-measured", [
          terminal("A", r.a),
          div(class="pp-between", [
            strong(pp_summary(r)),
            span("Leads " + r.lead + " Ω"),
            span("Tolerance ±" + r.margin + " Ω"),
          ]),
          terminal("B", r.b),
        ]),
        if r.note != "" {
          p(class="pp-user-note", r.note)
        } else {
          span("")
        },
        pp_interpretation(emit, book, r),
        if !shared.is_empty() {
          div(class="pp-more", [
            strong("Other readings at either site"),
            div(
              class="pp-lanes",
              [
                ..shared.map(q => {
                  desk_btn(
                    emit,
                    Field("pp-log", q.key()),
                    q.key() + " · " + q.status(),
                    "",
                  )
                }),
              ],
            ),
          ])
        } else {
          span("")
        },
        pp_comparison_readings(emit, book, pair),
        p(pair.limit),
        if !pair.related.is_empty() {
          div(
            class="pp-lanes",
            [
              span("Related hypotheses"),
              ..pair.related.map(k => {
                desk_btn(emit, Field("pp-route", k), k, "")
              }),
            ],
          )
        } else {
          span("")
        },
      ]),
    ]),
  ])
}

///|
fn pp_log_workspace(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  part : @pp.Part,
) -> Html {
  let panel = pp_log_panel(emit, m)
  if m.desk.page == "circuit" {
    div(class="mw-study pp-study", [panel, pp_log_diagram(emit, m.desk.pp.book)])
  } else {
    div(class="mw-stage", [pp_surface(emit, m, part), panel])
  }
}

///|
/// Mark only metal on the current side. Never draw a path between tips.
fn pp_reading_marks(
  objects : Array[@svg.Svg],
  book : ProbeBook,
  back : Bool,
) -> Unit {
  let marked : Map[String, Bool] = Map([])
  for r in book.rows {
    for id in [r.a, r.b] {
      if marked.contains(id) {
        continue
      }
      let s = @pp.probe_site(id).unwrap()
      if s.back != back {
        continue
      }
      marked[id] = true
      objects.push(
        @svg.circle(
          class="pp-meter-point",
          cx=s.x,
          cy=s.y,
          r=6,
          stroke="white",
          stroke_width=2,
          fill="none",
        ),
      )
    }
  }
  if book.current() is Some(r) {
    for (id, letter, colour) in [(r.a, "A", "#ffbd3b"), (r.b, "B", "#4becff")] {
      let s = @pp.probe_site(id).unwrap()
      if s.back != back {
        continue
      }
      let dx = if letter == "A" { -36 } else { 36 }
      objects.push(
        @svg.g(class="pp-meter-point", [
          @svg.circle(
            cx=s.x,
            cy=s.y,
            r=11,
            stroke=colour,
            stroke_width=4,
            fill="none",
          ),
          @svg.circle(cx=s.x + dx, cy=s.y, r=19, fill=colour),
          pp_text(s.x + dx, s.y + 8, letter, "pp-meter-tag"),
        ]),
      )
    }
  }
}
