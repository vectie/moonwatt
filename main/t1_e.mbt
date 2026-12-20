///|
fn t1_e_heading(change : T1Change) -> Html {
  let old = change.before
  let now = change.after
  fn total(p : @opt.DrillStats) -> Int32 {
    p.ground + p.supply + p.signal
  }
  fn length(a : @opt.EAudit) -> Double {
    a.logic.fold(init=0.0, fn(acc, t) { acc + t.mm })
  }
  let saving = comparison_number(100.0 * (1.0 - length(now) / length(old)))
  div(class="t1-compare-title", [
    h2("Rev E · \{saving}% shorter CAN controls"),
    code(
      "\{total(old.drills)-total(now.drills)} fewer vias vs D · same outline",
    ),
  ])
}

///|
fn t1_can_review(
  emit : @rabbita.Emit[T1Msg],
  m : T1Desk,
  change : T1Change,
  d : T1Layout,
  e : T1Layout,
  prior : @opt.Coverage,
  current : @opt.Coverage,
) -> Html {
  let old = change.before
  let now = change.after
  let prev_rev = t1_previous(m.rev)
  let next_rev = m.rev
  let a = old.drills
  let b = now.drills
  fn gap(r : @opt.EAudit) -> String {
    comparison_number(r.logic.fold(init=0.0, fn(sum, row) { sum + row.gap_mm }))
  }
  fn count(label : String, x : Int32, y : Int32) -> Html {
    tr([td(label), td(x.to_string()), td(y.to_string())])
  }
  div(class="t1-e-review", [
    p(
      "CAN logic vias \{a.can_changes} → \{b.can_changes} · missing adjacent ground \{gap(old)} → \{gap(now)} mm across TX, RX and standby.",
    ),
    details([
      summary("Compare all 18 control lines"),
      table([
        thead([
          tr([
            th("Select net"),
            th(prev_rev + " mm"),
            th(next_rev + " mm"),
            th("Vias " + prev_rev + " → " + next_rev),
            th("Gaps " + next_rev + " mm"),
          ]),
        ]),
        tbody(
          now.logic.mapi((i, r) => {
            let prev = old.logic[i]
            tr([
              td([t1_switch(emit, "net", r.net, r.net, m.net == r.net)]),
              td(comparison_number(prev.mm)),
              td(comparison_number(r.mm)),
              td("\{prev.vias} → \{r.vias}"),
              td(comparison_number(r.gap_mm)),
            ])
          }),
        ),
      ]),
      p(
        "Select a line to highlight it above. CAN_H and CAN_L bus traces are excluded.",
      ),
    ]),
    details([
      summary("CAN bus · adjacent ground gaps"),
      p(
        "Uncovered length along the bus pairs, including clearances at contacts. Select H or L to inspect a single wire.",
      ),
      table([
        thead([
          tr([
            th("Bus"),
            th(prev_rev + " gap mm"),
            th(next_rev + " gap mm"),
            th("Vias " + prev_rev + " → " + next_rev),
          ]),
        ]),
        tbody(
          Array::makei(12, i => {
            let net = "CAN" +
              (i / 2).to_string() +
              (if i % 2 == 0 { "_H" } else { "_L" })
            fn mm(c : @opt.Coverage) -> String {
              match c.by_net.get(net) {
                Some(n) => comparison_number(n)
                None => "Unknown"
              }
            }
            tr([
              td([t1_switch(emit, "net", net, net, m.net == net)]),
              td(mm(prior)),
              td(mm(current)),
              td(t1_via_delta(d, e, net)),
            ])
          }),
        ),
      ]),
    ]),
    details([
      summary(
        if m.rev != "E" {
          "Telemetry and timing"
        } else {
          "Other links · D and E"
        },
      ),
      table([
        thead([
          tr([
            th("Group"),
            th(prev_rev + " mm"),
            th(next_rev + " mm"),
            th("Change mm"),
          ]),
        ]),
        tbody(
          (if m.rev != "E" { [3, 4] } else { [0, 1, 2, 3, 4] }).map(i => {
            let group = @opt.link_groups()[i]
            let x = old.secondary_mm[i]
            let y = now.secondary_mm[i]
            tr([
              td(group.0),
              td(comparison_number(x)),
              td(comparison_number(y)),
              td((if y > x { "+" } else { "" }) + comparison_number(y - x)),
            ])
          }),
        ),
      ]),
      div(
        class="t1-quick",
        (if m.rev != "E" {
          ["MON_TX", "RADIO_RX", "TICK", "OBS_CS"]
        } else {
          ["A_TX", "AB", "BA", "IMU_SCK", "MON_TX", "TICK"]
        }).map(n => t1_switch(emit, "net", n, n, m.net == n)),
      ),
    ]),
    details([
      summary("Drills, bypass and power trade-offs"),
      table([
        thead([
          tr([th("Manufacturing"), th("Rev " + prev_rev), th("Rev " + next_rev)]),
        ]),
        tbody(
          [
            count("GND vias", a.ground, b.ground),
            count("Supply vias", a.supply, b.supply),
            count("Signal vias", a.signal, b.signal),
            count("Holes crossing SMD lands", a.through_smd, b.through_smd),
            count("Ø 0.15 mm vias", a.small, b.small),
            tr([
              td("Via drill / land · mm"),
              td(
                if ["J", "K", "L", "M", "N", "O", "P", "Q"].contains(m.rev) {
                  "0.20 / 0.45"
                } else if m.rev != "E" {
                  "0.20 / 0.40"
                } else {
                  "0.15 / 0.35"
                },
              ),
              td(
                if m.rev == "I" ||
                  ["J", "K", "L", "M", "N", "O", "P", "Q"].contains(m.rev) {
                  "0.20 / 0.45"
                } else {
                  "0.20 / 0.40"
                },
              ),
            ]),
            ..["SW0", "SW1", "SW2", "SW3"].mapi((i, n) => {
              tr([
                td(n + " · mm"),
                td(comparison_number(old.switch_mm[i])),
                td(comparison_number(now.switch_mm[i])),
              ])
            }),
            ..["U20", "U21", "U22", "U23"].mapi((i, id) => {
              tr([
                td(id + " max bypass · mm"),
                td(comparison_number(old.bypass_max[i])),
                td(comparison_number(now.bypass_max[i])),
              ])
            }),
          ],
        ),
      ]),
      table([
        thead([
          tr([
            th("Rail"),
            th("Vias " + prev_rev + " → " + next_rev),
            th(prev_rev + " trace mm"),
            th(next_rev + " trace mm"),
          ]),
        ]),
        tbody(
          [
            "GND", "SOM12", "CTRL12", "RT5", "AUX5", "LOGIC33", "FP10", "FP18", "FP33",
            "RF33", "VIO", "HOST33", "CTRL_IN", "VDD_SPI", "VBUS",
          ].map(net => {
            fn total(board : T1Layout) -> String {
              comparison_number(
                board.traces.fold(init=0.0, fn(v, t) {
                  if t.net == net && t.layer != "via" {
                    v + @opt.length(t)
                  } else {
                    v
                  }
                }),
              )
            }
            tr([
              td([t1_switch(emit, "net", net, net, m.net == net)]),
              td(t1_via_delta(d, e, net)),
              td(total(d)),
              td(total(e)),
            ])
          }),
        ),
      ]),
      p(
        "Trace lengths exclude planes and via depth. Each buck output keeps three vias and the ESP32 thermal pad keeps nine.",
      ),
      p(
        "Each PHY connects directly to its bypass capacitors. Some holes still intersect SMD lands. Filled and capped vias, stackup, signal integrity and thermal performance require review.",
      ),
    ]),
  ])
}

///|
fn t1_via_delta(d : T1Layout, e : T1Layout, net : String) -> String {
  fn count(board : T1Layout) -> String {
    board.traces
    .iter()
    .filter(t => t.net == net && t.layer == "via")
    .count()
    .to_string()
  }
  count(d) + " → " + count(e)
}
