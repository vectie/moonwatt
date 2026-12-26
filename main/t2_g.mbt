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
  paths : Map[String, Array[ULeg]]?,
) -> Array[Html] {
  let ordered = review.sequence is Some(_)
  let dual = review.profile is { "parent": "T2-S", .. }
  let switching = dual || review.profile is { "parent": "T2-R", .. }
  let balance = switching || review.profile is { "parent": "T2-Q", .. }
  let share = balance || review.profile is { "parent": "T2-P", .. }
  let socket = share || review.profile is { "parent": "T2-O", .. }
  let auto = socket || review.profile is { "parent": "T2-N", .. }
  let corridor = auto || review.profile is { "parent": "T2-M", .. }
  let usb = corridor || review.profile is { "parent": "T2-L", .. }
  let islands = usb || review.profile is { "parent": "T2-K", .. }
  let k = islands || review.profile is { "parent": "T2-J", .. }
  let placed = k || review.profile is { "parent": "T2-I", .. }
  let fan = placed || review.profile is { "parent": "T2-H", .. }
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
  } else if k {
    "J"
  } else if placed {
    "I"
  } else if fan {
    "H"
  } else if ordered {
    "G"
  } else {
    "F"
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
  } else if k {
    "K"
  } else if placed {
    "J"
  } else if fan {
    "I"
  } else if ordered {
    "H"
  } else {
    "G"
  }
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
  let flags = snapshot.samples.filter(z => {
    z.coupled > 0 && z.error > z.target.to_double() * 0.10
  })
  let close = snapshot.samples.filter(z => {
    let target = z.target.to_double()
    z.coupled > 0 && z.error > target * 0.095 && z.error <= target * 0.10
  })
  let aux : Array[String] = []
  if review.profile is { "auxiliary": Array(nets), .. } {
    for net in nets {
      if net is String(n) && !aux.contains(n) {
        aux.push(n)
      }
    }
  }
  [
    h3("Rev " + to + " · inspect the changes"),
    ..if review.sequence is Some(seqs) {
      h_changes(seqs, review, url)
    } else {
      []
    },
    p(
      if d.bores is Some([]) {
        "HOLD · Six layers with through vias. Confirm the stackup and pad process with the fabricator. Delay, spacing and impedance are estimates."
      } else {
        "HOLD · Six layers. Blind drilling needs stackup and supplier review. Delay, 3W spacing and impedance are model estimates. No field or bench sign-off."
      },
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
            tr([
              th("Path"),
              th(from + " · ps"),
              th(to + " · ps"),
              th("Growth · ps"),
            ]),
          ]),
          tbody(rows),
        ]),
      ]
    },
    g_layer_order(snapshot, paths, url),
    details([
      summary(
        uneven.length().to_string() +
        " paths with unequal via counts · inspect all " +
        snapshot.channels.length().to_string(),
      ),
      p(
        "A and B share the Type-C trunk. Open either polarity to inspect its copper. Via counts include the series sections together.",
      ),
      table([
        thead([
          tr([
            th("Path"),
            th(from + " · P / N"),
            th(to + " · P / N"),
            th("Δps"),
            th("Copper sections"),
          ]),
        ]),
        tbody(
          (uneven +
          snapshot.channels.filter(c => c.legs[0].vias == c.legs[1].vias)).map(c => {
            let p = c.legs[0]
            let n = c.legs[1]
            let links = []
            for
              name in c.name.split(" · ").collect()[0].to_owned().split(" + ") {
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
              td(
                match
                  review.before.channels
                  .iter()
                  .find_first(b => b.name == c.name) {
                  Some(q) =>
                    q.legs[0].vias.to_string() +
                    " / " +
                    q.legs[1].vias.to_string()
                  None => "—"
                },
              ),
              td(p.vias.to_string() + " / " + n.vias.to_string()),
              td(pi_round3((p.ps - n.ps).abs())),
              td([div(class="t2-files", links)]),
            ])
          }),
        ),
      ]),
    ]),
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
    ..if close.is_empty() {
      []
    } else {
      [
        p("Within half a percentage point of the 10% estimate limit"),
        div(
          class="t2-files",
          close.map(z => {
            a(
              escape=true,
              href=url + "copper&net=" + pcb_encode(z.root + "_P"),
              z.root +
              " · " +
              pi_round3(z.error * 100.0 / z.target.to_double()) +
              "%",
            )
          }),
        ),
      ]
    },
    ..if aux.is_empty() {
      []
    } else {
      [
        details([
          summary(
            aux.length().to_string() + " auxiliary nets · compare copper",
          ),
          p(
            "Open the same net on Rev F or Rev G. Lengths sum all routed segments, including branches.",
          ),
          table([
            thead([
              tr([th("Net"), th("G · mm"), th("G · vias"), th("Open copper")]),
            ]),
            tbody(
              aux.map(n => {
                let routes = d.traces.filter(t => t.net == n)
                let length = routes.fold(init=0.0, (l, t) => {
                  if t.layer == "via" {
                    l
                  } else {
                    l + @opt.length(t)
                  }
                })
                let query = "copper&net=" + pcb_encode(n)
                tr([
                  td(n),
                  td(pi_round3(length)),
                  td(routes.filter(t => t.layer == "via").length().to_string()),
                  td([
                    div(class="t2-files", [
                      a(
                        escape=true,
                        href="/?source=t2-f&view=" + query,
                        "F · " + n,
                      ),
                      a(escape=true, href=url + query, "G · " + n),
                    ]),
                  ]),
                ])
              }),
            ),
          ]),
        ]),
      ]
    },
    ..if changes.is_empty() && usb {
      [
        p(
          "Connector and protection footprints stay at their Rev L positions. Inspect the new routes at each end.",
        ),
        div(class="t2-files", [
          a(escape=true, href=url + "board&ref=J33&side=front", "J33 · USB-C"),
          a(
            escape=true,
            href=url + "copper&ref=DT218&net=TYPEC0_RX1_N",
            "DT218 · RX1",
          ),
          a(
            escape=true,
            href=url + "copper&ref=DT220&net=TYPEC0_TX2_N",
            "DT220 · TX2",
          ),
          a(
            escape=true,
            href=url + "copper&ref=DT221&net=TYPEC0_OTG_N",
            "DT221 · USB 2.0",
          ),
          a(
            escape=true,
            href=url + "circuit&ref=P3&net=USB3_OTG0_SSRX1_N",
            "P3 · SoM",
          ),
        ]),
      ]
    } else {
      [
        details([
          summary(
            changes.length().to_string() +
            " relocated parts · board coordinates in mm",
          ),
          table([
            thead([
              tr([th("Part"), th("Rev " + from), th("Rev " + to), th("Shift")]),
            ]),
            tbody(
              changes.map(p => {
                let dx = (p.x - p.from_x).to_double()
                let dy = (p.y - p.from_y).to_double()
                tr([
                  td([a(escape=true, href=url + "board&ref=" + p.id, p.id)]),
                  td([
                    a(
                      escape=true,
                      href="/?source=t2-" +
                        from.to_lower() +
                        "&view=board&ref=" +
                        p.id,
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
      ]
    },
    ..if holes.is_empty() {
      []
    } else {
      [
        details([
          summary(
            holes.length().to_string() + " blind vias · inspect a section",
          ),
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
    },
  ]
}

///|
/// Compare ordered foil runs along the two actual endpoints. A series
/// component can separate runs, so a change alone cannot count a via.
fn g_layer_order(
  snapshot : JointSnapshot,
  paths : Map[String, Array[ULeg]]?,
  url : String,
) -> Html {
  guard paths is Some(legs) else {
    return p(
      "Layer order unavailable. Reopen the board to reload the endpoint paths.",
    )
  }
  let rows = []
  fn order(leg : ULeg) -> String {
    let names = []
    for (layer, _, _, _, _) in leg.lines {
      if layer != "via" && names.last() != Some(layer) {
        names.push(layer)
      }
    }
    names.join(" → ")
  }
  for channel in snapshot.channels {
    guard legs.get(channel.name) is Some([pos, neg]) &&
      !pos.lines.is_empty() &&
      !neg.lines.is_empty() else {
      return p(
        "Layer order unavailable for " +
        channel.name +
        ". Reopen the board to reload the endpoint paths.",
      )
    }
    let first = order(pos)
    let second = order(neg)
    if first != second && channel.legs[0].vias == channel.legs[1].vias {
      fn cell(l : ULeg, label : String) {
        if l.nets is [net, ..] {
          td([a(escape=true, href=url + "copper&net=" + pcb_encode(net), label)])
        } else {
          td(label)
        }
      }
      rows.push(tr([td(channel.name), cell(pos, first), cell(neg, second)]))
    }
  }
  if rows.is_empty() {
    return p(
      "All " +
      snapshot.channels.length().to_string() +
      " paths checked · 0 paths with equal via counts but different layer order",
    )
  }
  details([
    summary(
      rows.length().to_string() +
      " paths with equal via counts but different layer order",
    ),
    p(
      "Consecutive segments on the same layer are grouped. The order spans series parts. Select either leg to inspect the first net.",
    ),
    table([
      thead([tr([th("Path"), th("P · copper"), th("N · copper")])]),
      tbody(rows),
    ]),
  ])
}
