///|
#derive(Eq, FromJson)
struct GMovement {
  id : String
  from_x : Int32
  from_y : Int32
  x : Int32
  y : Int32
}

///|
fn g_changes(
  changes : Array[GMovement],
  d : T1Layout,
  url : String,
  review : JointReview,
) -> Array[Html] {
  let snapshot = review.after
  let budget = match review.profile {
    { "max_delay_growth_ps": Number(limit, ..), .. } => limit
    _ => 0.0
  }
  let rows = []
  for c in snapshot.channels {
    guard review.before.channels.iter().find_first(p => p.name == c.name)
      is Some(prev) else {
      continue
    }
    let prior = (prev.legs[0].ps - prev.legs[1].ps).abs()
    let delta = (c.legs[0].ps - c.legs[1].ps).abs()
    if delta > prior + budget + 0.000001 {
      let net = c.name.split(" + ").collect()[0].to_owned() + "_P"
      rows.push(
        tr([
          td([
            a(escape=true, href=url + "copper&net=" + pcb_encode(net), c.name),
          ]),
          td(pi_round3(prior)),
          td(pi_round3(delta)),
          td("+" + pi_round3(delta - prior)),
        ]),
      )
    }
  }
  let holes = d.bores.unwrap_or([])
  let unknown = snapshot.samples.filter(z => z.coupled == 0)
  let uneven = snapshot.channels.filter(c => c.legs[0].vias != c.legs[1].vias)
  let flags = snapshot.samples.filter(z => z.error > z.target.to_double() * 0.10)
  [
    h3("Rev G · inspect the changes"),
    p(
      "HOLD · Six layers. Blind drilling needs stackup and supplier review. Delay, 3W spacing and impedance are model estimates. No field or bench sign-off.",
    ),
    ..if rows.is_empty() {
      []
    } else {
      [
        p(
          rows.length().to_string() +
          " paths exceed the " +
          pi_round3(budget) +
          " ps growth budget for P/N delay mismatch.",
        ),
        table([
          thead([
            tr([th("Path"), th("F · ps"), th("G · ps"), th("Growth · ps")]),
          ]),
          tbody(rows),
        ]),
      ]
    },
    ..if uneven.is_empty() {
      []
    } else {
      [
        details([
          summary(
            uneven.length().to_string() +
            " paths with unequal via counts · inspect both legs",
          ),
          p(
            "A and B share the Type-C trunk. Open either polarity to inspect its copper. Via counts include the series sections together.",
          ),
          table([
            thead([
              tr([
                th("Path"),
                th("Vias P / N"),
                th("Δps"),
                th("Copper sections"),
              ]),
            ]),
            tbody(
              uneven.map(c => {
                let p = c.legs[0]
                let n = c.legs[1]
                let links = []
                for
                  name in c.name.split(" · ").collect()[0]
                  .to_owned()
                  .split(" + ") {
                  for leg in ["_P", "_N"] {
                    let id = name.to_owned() + leg
                    if d.traces.any(t => t.net == id) {
                      links.push(
                        a(
                          escape=true,
                          href=url + "copper&net=" + pcb_encode(id),
                          id,
                        ),
                      )
                    }
                  }
                }
                tr([
                  td(c.name),
                  td(p.vias.to_string() + " / " + n.vias.to_string()),
                  td(pi_round3((p.ps - n.ps).abs())),
                  td([div(class="t2-files", links)]),
                ])
              }),
            ),
          ]),
        ]),
      ]
    },
    p(
      (snapshot.samples.length() - unknown.length()).to_string() +
      " of " +
      snapshot.samples.length().to_string() +
      " sections sampled on outer copper. " +
      flags.length().to_string() +
      " exceeded the 10% estimate limit.",
    ),
    div(
      class="t2-files",
      [
        ..flags.map(z => {
          a(
            escape=true,
            href=url + "copper&net=" + pcb_encode(z.root + "_P"),
            z.root + " · ΔZ " + pi_round3(z.error) + " Ω",
          )
        }),
      ],
    ),
    p(
      if unknown.is_empty() {
        "All sections have outer-layer samples."
      } else {
        "No parallel outer-layer sample · " +
        unknown.map(z => z.root).join(", ")
      },
    ),
    details([
      summary(
        changes.length().to_string() +
        " relocated parts · board coordinates in mm",
      ),
      table([
        thead([tr([th("Part"), th("Rev F"), th("Rev G"), th("Shift")])]),
        tbody(
          changes.map(p => {
            let dx = (p.x - p.from_x).to_double()
            let dy = (p.y - p.from_y).to_double()
            tr([
              td([a(escape=true, href=url + "board&ref=" + p.id, p.id)]),
              td([
                a(
                  escape=true,
                  href="/?source=t2-f&view=board&ref=" + p.id,
                  u_xy(p.from_x, p.from_y),
                ),
              ]),
              td(u_xy(p.x, p.y)),
              td(pi_round3((dx * dx + dy * dy).sqrt() / 1000)),
            ])
          }),
        ),
      ]),
    ]),
    details([
      summary(holes.length().to_string() + " blind vias · inspect a section"),
      p(
        "Each row uses the drill span read back from the board file. Select a net to inspect its first copper layer.",
      ),
      table([
        thead([tr([th("Net"), th("X / Y mm"), th("Drill span")])]),
        tbody(
          holes.map(t => {
            tr([
              td([
                a(
                  escape=true,
                  href=url +
                    "copper&layer=" +
                    @studio.foils[t.first - 1] +
                    "&net=" +
                    pcb_encode(t.net) +
                    "&via=" +
                    t.index.to_string(),
                  t.net,
                ),
              ]),
              td(u_xy(t.x, t.y)),
              td("L" + t.first.to_string() + "–L" + t.last.to_string()),
            ])
          }),
        ),
      ]),
    ]),
  ]
}
