///|
#derive(Eq, FromJson)
struct J33Barrel {
  x : Int32
  y : Int32
  n : Double
  o : Double
  p : Double
}

///|
#derive(Eq, FromJson)
struct J33Rail {
  net : String
  track_mm : Double
  below_200um_mm : Double
  track_sum_mohm : Double
}

///|
#derive(Eq, FromJson)
struct J33Review {
  barrels : Array[J33Barrel]
  rails : Array[(J33Rail, J33Rail)]
}

///|
/// Resolve indices against the active revision even if the compiler has
/// reordered tracks. Do not carry a P index into the N and O links.
fn j33_view(
  report : J33Review,
  design : T1Layout,
  url : String,
  n : Double,
  old : Double,
  now : Double,
) -> Array[Html] {
  let fixed = []
  let others = []
  for b in report.barrels {
    let label = "VBUS · " + u_xy(b.x, b.y)
    let link = match
      design.traces.search_by(t => {
        t.layer == "via" && t.net == "VBUS_TYPEC0" && t.x == b.x && t.y == b.y
      }) {
      Some(i) =>
        td([
          a(
            escape=true,
            href=url + "copper&net=VBUS_TYPEC0&via=" + i.to_string(),
            label,
          ),
        ])
      None => td(label)
    }
    let row = tr([
      link,
      td(pi_round3(b.n)),
      td(pi_round3(b.o)),
      td(pi_round3(b.p)),
    ])
    if b.o > b.n + 0.000001 {
      fixed.push(row)
    } else {
      others.push(row)
    }
  }
  fn vias(rows : Array[Html]) {
    table([
      thead([
        tr([th("Nearest ground · mm"), th("Rev N"), th("Rev O"), th("Rev P")]),
      ]),
      tbody(rows),
    ])
  }
  fn change(a : Double, b : Double) {
    td(pi_round3(a) + " → " + pi_round3(b))
  }
  [
    div(class="t2-files", [
      a(escape=true, href=url + "board&ref=J33", "Locate J33"),
      a(
        escape=true,
        href=url + "circuit&net=VBUS_TYPEC0&ref=J33",
        "VBUS circuit",
      ),
      a(escape=true, href=url + "copper&net=TYPEC0_RX1_N", "RX1_N copper"),
    ]),
    vias(fixed),
    table([
      thead([
        tr([
          th("Missing reference · mm"),
          th("Rev N"),
          th("Rev O"),
          th("Rev P"),
        ]),
      ]),
      tbody([
        tr(
          [
            td("TYPEC0_RX1_N"),
            ..[("n", n), ("o", old), ("p", now)].map(entry => {
              let (rev, v) = entry
              td([
                a(
                  escape=true,
                  href="/?source=t2-" + rev + "&view=copper&net=TYPEC0_RX1_N",
                  pi_round3(v),
                ),
              ])
            }),
          ],
        ),
      ]),
    ]),
    p(
      "Select a VBUS via to inspect its return. RX1_N shows the total trace length outside the refilled reference polygons. It includes clearances around through holes. Neither measure predicts current flow.",
    ),
    details([
      summary("Other VBUS vias and rail widths · O → P"),
      vias(others),
      table([
        thead([
          tr([
            th("Rail"),
            th("Length · mm"),
            th("Below 200 µm · mm"),
            th("Sum · mΩ"),
          ]),
        ]),
        tbody(
          report.rails.map(pair => {
            let (a0, b) = pair
            tr([
              td([
                a(
                  escape=true,
                  href=url + "copper&net=" + pcb_encode(b.net),
                  b.net,
                ),
              ]),
              change(a0.track_mm, b.track_mm),
              change(a0.below_200um_mm, b.below_200um_mm),
              change(a0.track_sum_mohm, b.track_sum_mohm),
            ])
          }),
        ),
      ]),
      p(
        "Totals count routed segments. Removing a duplicate GND segment changes the sum without changing its physical copper. Verify voltage drop under load.",
      ),
    ]),
  ]
}
