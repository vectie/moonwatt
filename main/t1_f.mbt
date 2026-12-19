///|
fn t1_f_heading(change : T1Change) -> Html {
  fn sum(a : @opt.EAudit) -> Double {
    a.secondary_mm[0] + a.secondary_mm[1] + a.secondary_mm[2]
  }
  let savings = comparison_number(
    100.0 * (1.0 - sum(change.after) / sum(change.before)),
  )
  let a = change.before.drills
  let b = change.after.drills
  let fewer = a.supply + a.signal + a.ground - b.supply - b.ground - b.signal
  div(class="t1-compare-title", [
    h2("Rev F · \{savings}% shorter IMU and UART links"),
    code(
      "\{fewer} fewer vias · \{a.through_smd-b.through_smd} fewer holes in pads vs E",
    ),
  ])
}

///|
fn t1_link_table(
  change : T1Change,
  prior : @opt.Coverage,
  current : @opt.Coverage,
  rev~ : String = "F",
) -> Html {
  let prev = t1_previous(rev)
  let groups = @opt.link_groups()
  table(class="t1-f-summary", [
    thead([
      tr([
        th("Link"),
        th(prev + " mm"),
        th(rev + " mm"),
        th("Saved"),
        th("GND gaps \{prev} → \{rev} · mm"),
      ]),
    ]),
    tbody(
      [2, 0, 1].map(i => {
        let a = change.before.secondary_mm[i]
        let b = change.after.secondary_mm[i]
        fn gap(c : @opt.Coverage) -> String {
          let mut sum = 0.0
          for name in groups[i].1 {
            guard c.by_net.get(name) is Some(value) else { return "Unknown" }
            sum += value
          }
          comparison_number(sum)
        }
        tr([
          td(groups[i].0),
          td(comparison_number(a)),
          td(comparison_number(b)),
          td(comparison_number((1.0 - b / a) * 100) + "%"),
          td(gap(prior) + " → " + gap(current)),
        ])
      }),
    ),
  ])
}

///|
fn t1_f_links(
  emit : @rabbita.Emit[T1Msg],
  m : T1Desk,
  change : T1Change,
  e : T1Layout,
  f : T1Layout,
  prior : @opt.Coverage,
  current : @opt.Coverage,
) -> Html {
  let rev = m.rev
  let prev = t1_previous(rev)
  let names = @opt.link_groups()
  let nets = names[2].1 + names[0].1 + names[1].1
  div(class="t1-e-review", [
    t1_link_table(change, prior, current, rev~),
    details([
      summary("Inspect all 10 IMU and UART nets"),
      table([
        thead([
          tr([
            th("Net"),
            th(prev + " mm"),
            th(rev + " mm"),
            th("Vias \{prev} → \{rev}"),
            th("GND gaps \{prev} → \{rev} · mm"),
          ]),
        ]),
        tbody(
          nets.map(name => {
            fn length(d : T1Layout) -> String {
              comparison_number(
                d.traces.fold(init=0.0, fn(sum, t) {
                  if t.net == name && t.layer != "via" {
                    sum + @opt.length(t)
                  } else {
                    sum
                  }
                }),
              )
            }
            fn gap(c : @opt.Coverage) -> String {
              match c.by_net.get(name) {
                None => "Unknown"
                Some(n) => comparison_number(n)
              }
            }
            tr([
              td([t1_switch(emit, "net", name, name, m.net == name)]),
              td(length(e)),
              td(length(f)),
              td(t1_via_delta(e, f, name)),
              td(gap(prior) + " → " + gap(current)),
            ])
          }),
        ),
      ]),
      p(
        "Host UART includes both sides of U3/U4. Peer UART connects U20 and U21. IMU_CS includes the R6 pull-up and R12 monitor branch. Ground gaps include pad and drill clearances.",
      ),
    ]),
  ])
}
