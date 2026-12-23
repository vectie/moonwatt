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
      "Candidates" => offer is Some(_)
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
  let shown = t2_bom_rows(d.parts, review, m.bom_group, m.bom_filter)
  let groups = [
    "All", "Candidates", "Active TBD", "Pair", "Clock", "RF", "Fit checks",
  ]
  if !review.missing.is_empty() {
    groups.push("Unresolved")
  }
  section(class="t1-scroll t2-bom", [
    t2_rf_notice(emit, review.rf),
    h3("Candidate parts · HOLD"),
    p(
      "\{review.offers.length()} proposed sites · \{review.fitted_tbd} active TBD · \{review.hold_specs} HOLD with specifications only. \{review.dnp_tbd} DNP tuning sites excluded. The original BOM is unchanged. Replace divider pairs together.",
    ),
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
              th("Original value / MPN"),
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
  ])
}
