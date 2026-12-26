///|
fn t2_rf_notice(emit : @rabbita.Emit[T1Msg], state : String) -> Html {
  if state != "Open" {
    return p(
      if state == "Populated" {
        "RF parts fitted in the plan. Matching and antenna performance remain untested."
      } else {
        "RF path unknown. Check U23, LM1 and J6."
      },
    )
  }
  div(class="t2-files t2-error", [
    strong("RF path open"),
    span("U23 → LM1 → J6 · LM1 is marked DNP between RF_IN and RF_OUT."),
    button(on_click=emit(SetT1("pin-t2", "LM1:1")), "Locate LM1"),
  ])
}

///|
fn t2_bom_rows(
  parts : Array[@t1.Part],
  review : @compiler.AssemblyReview,
  group : String,
  query : String,
) -> Array[@t1.Part] {
  let key = query.trim().to_owned().to_lower()
  parts.filter(p => {
    let offer = review.offers.get(p.id)
    let action = review.action(p.id, p.fit)
    let keep = match group {
      "HOLD" => p.fit == "HOLD"
      "Candidates" => offer is Some(_)
      "Pair" =>
        action == "Pair" ||
        ["RP10", "RP11", "RP20", "RP21", "RP30", "RP31"].contains(p.id)
      "Clock" =>
        action == "Clock" ||
        ["YA", "YB", "YF", "Y3", "CX1", "CX2"].contains(p.id)
      "Active TBD" => p.fit != "DNP" && p.fit != "BARE" && p.mpn.contains("TBD")
      "RF" =>
        action == "RF" || p.pads.any(a => a.net == "RF_IN" || a.net == "RF_OUT")
      "Fit checks" => action == "Height" || action == "Land"
      "All" => true
      _ => action == group
    }
    if !keep || key == "" {
      return keep
    }
    let proposal = match offer {
      Some(o) =>
        o.offer.mpn +
        " " +
        o.value +
        " " +
        o.package_name +
        " " +
        o.offer.rating
      None => ""
    }
    [p.id, p.value, p.footprint, p.mpn, p.fit, action, proposal]
    .join(" ")
    .to_lower()
    .contains(key) ||
    p.pads.any(pin => pin.net.to_lower().contains(key))
  })
}

///|
fn t2_sourcing(emit : @rabbita.Emit[T1Msg], m : T1Desk, d : T1Layout) -> Html {
  let review = @compiler.assembly_review(d.parts)
  let held = d.parts.filter(p => p.fit == "HOLD").length()
  let shown = t2_bom_rows(d.parts, review, m.bom_group, m.bom_filter)
  let groups = [
    "All", "Candidates", "Active TBD", "Pair", "Clock", "RF", "Fit checks",
  ]
  if m.balance {
    groups.push("HOLD")
  }
  if !review.missing.is_empty() {
    groups.push("Unresolved")
  }
  section(
    class="t1-scroll t2-bom",
    [
      t2_rf_notice(emit, review.rf),
      h3("Candidate parts · HOLD"),
      ..if m.balance {
        [
          p(
            "\{review.fitted_tbd} active TBD · \{held} sites on hold. FIT identifies the prototype selection. Recheck all three divider pairs under load.",
          ),
          div(class="t2-files", [
            a(
              escape=true,
              href="/t2-" + m.t2_letter().to_lower() + "/T2.selection.csv",
              if m.dual {
                "S → T decisions and sources"
              } else if m.switching {
                "R → S decisions and sources"
              } else {
                "Q → R decisions and sources"
              },
            ),
            a(
              escape=true,
              href="/t2-" + m.t2_letter().to_lower() + "/T2.evidence.csv",
              "Evidence checklist",
            ),
          ]),
        ]
      } else {
        [
          p(
            "\{review.offers.length()} proposed sites · \{review.fitted_tbd} active TBD · \{review.hold_specs} HOLD with specifications only. \{review.dnp_tbd} DNP tuning sites excluded. The original BOM is unchanged. Replace divider pairs together.",
          ),
        ]
      },
      div(
        class="t2-files",
        groups.map(group => {
          t1_switch(
            emit,
            "bom-group",
            group,
            if group == "Pair" {
              "Dividers"
            } else {
              group
            },
            m.bom_group == group,
          )
        }),
      ),
      div(
        class="t2-files",
        [
          input(
            value=m.bom_filter,
            placeholder="Find a reference, MPN or net",
            attrs=attrs([("aria-label", "Filter assembly sites")]),
            on_input=emit.map(value => SetT1("bom-find", value)),
          ),
          code("\{shown.length()} of \{d.parts.length()} sites"),
          ..if m.bom_group != "All" || m.bom_filter != "" {
            [button(on_click=emit(SetT1("bom-clear", "")), "Clear filters")]
          } else {
            []
          },
        ],
      ),
      if shown.is_empty() {
        p("No matching sites. Clear filters or search for another reference.")
      } else {
        div(class="t2-site-table", [
          table([
            thead([
              tr([
                th("Ref"),
                th("Side"),
                th("Fit"),
                th(
                  if m.balance {
                    "Engineering value / MPN"
                  } else {
                    "Original value / MPN"
                  },
                ),
                th("Candidate · source"),
                th("Review"),
              ]),
            ]),
            tbody(
              shown.map(p => {
                let action = review.action(p.id, p.fit)
                tr([
                  td([button(on_click=emit(PickT1(p.id)), p.id)]),
                  td(if @opt.rear(p) { "Back" } else { "Front" }),
                  td(p.fit),
                  td([strong(p.value), div(p.mpn)]),
                  if review.offers.get(p.id) is Some(o) {
                    td([
                      a(escape=true, href=o.offer.url, o.offer.mpn),
                      div(
                        o.value +
                        " · " +
                        o.package_name +
                        " · " +
                        o.offer.rating,
                      ),
                    ])
                  } else {
                    td("—")
                  },
                  td(
                    match action {
                      "Pair" => "Replace as a pair"
                      "Height" => "Over height"
                      "Land" => "Check land pattern"
                      "Clock" => "Verify clock"
                      "RF" => "Verify RF"
                      "Review" => "Candidate"
                      _ => action
                    },
                  ),
                ])
              }),
            ),
          ]),
        ])
      },
    ],
  )
}
