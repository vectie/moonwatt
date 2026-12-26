///|
#derive(Eq, FromJson)
struct HSequence {
  name : String
  old_p : String
  old_n : String
  p : String
  n : String
}

///|
/// Router codes visit the two outer layers before the two inner signals.
/// Display physical stack numbers, matching the drill inspector.
fn h_layers(code : String) -> String {
  let out = []
  for ch in code {
    out.push(
      match ch {
        '0' => "L1"
        '1' => "L6"
        '2' => "L3"
        '3' => "L4"
        _ => "?"
      },
    )
  }
  out.join(" → ")
}

///|
fn h_changes(
  paths : Array[HSequence],
  review : JointReview,
  url : String,
) -> Array[Html] {
  let dual = review.profile is { "parent": "T2-S", .. }
  let switching = dual || review.profile is { "parent": "T2-R", .. }
  let balance = switching || review.profile is { "parent": "T2-Q", .. }
  let share = balance || review.profile is { "parent": "T2-P", .. }
  let socket = share || review.profile is { "parent": "T2-O", .. }
  let auto = socket || review.profile is { "parent": "T2-N", .. }
  let corridor = auto || review.profile is { "parent": "T2-M", .. }
  let usb = corridor || review.profile is { "parent": "T2-L", .. }
  let islands = usb || review.profile is { "parent": "T2-K", .. }
  let respace = islands || review.profile is { "parent": "T2-J", .. }
  let placed = respace || review.profile is { "parent": "T2-I", .. }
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
  } else if respace {
    "J"
  } else if placed {
    "I"
  } else if fan {
    "H"
  } else {
    "G"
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
  } else if respace {
    "K"
  } else if placed {
    "J"
  } else if fan {
    "I"
  } else {
    "H"
  }
  let prior = "/?source=t2-" + from.to_lower() + "&view="
  let changed = paths.filter(s => {
    if fan {
      s.old_p != s.p || s.old_n != s.n
    } else {
      s.old_p != s.old_n || s.p != s.n
    }
  })
  let rows = []
  for s in paths {
    if !changed.contains(s) &&
      s.name != "HDMI_TX_SBD" &&
      !(placed && s.name.has_prefix("USB3_OTG0_SSTX1")) {
      continue
    }
    guard review.before.channels.iter().find_first(c => c.name == s.name)
      is Some(prev) &&
      review.after.channels.iter().find_first(c => c.name == s.name)
      is Some(now) else {
      continue
    }
    fn skew(c : JointChannel) {
      pi_round3((c.legs[0].ps - c.legs[1].ps).abs())
    }
    let first = s.name.split(" + ").collect()[0].to_owned()
    rows.push(
      tr([
        td([
          a(
            escape=true,
            href=url + "copper&net=" + pcb_encode(first + "_P"),
            s.name,
          ),
        ]),
        td([
          a(
            escape=true,
            href=prior + "copper&net=" + pcb_encode(first + "_P"),
            h_layers(s.old_p),
          ),
        ]),
        td([
          a(
            escape=true,
            href=prior + "copper&net=" + pcb_encode(first + "_N"),
            h_layers(s.old_n),
          ),
        ]),
        td(
          h_layers(s.p) + (if s.p != s.n { " / " + h_layers(s.n) } else { "" }),
        ),
        td(skew(prev)),
        td(skew(now)),
      ]),
    )
  }
  [
    ..if fan {
      []
    } else {
      [
        p(
          "C286 moved to the connector side. Both blind drilling spans remain. Hole count alone cannot establish a change in fabrication cost.",
        ),
        div(class="t2-files", [
          a(
            escape=true,
            href=url + "board&side=back&ref=C286&net=USB3_OTG0_SSTX1_N",
            "C286 · back",
          ),
          a(escape=true, href=url + "copper&net=HDMI_TX2_P", "HDMI D2"),
          a(escape=true, href=url + "copper&net=HDMI_TX_SBD_N", "HDMI SBD"),
        ]),
      ]
    },
    details([
      summary(
        "Compare layer sequences and estimated P/N delay · " +
        rows.length().to_string() +
        " paths",
      ),
      p(
        "Arrows show copper layers across series parts. Each delay is the absolute difference between the two legs. Select a path to open Rev " +
        to +
        " or a previous sequence to open Rev " +
        from +
        ".",
      ),
      table([
        thead([
          tr([
            th("Channel"),
            th(from + " · P"),
            th(from + " · N"),
            th(to + " · P / N"),
            th(from + " · ps"),
            th(to + " · ps"),
          ]),
        ]),
        tbody(rows),
      ]),
    ]),
    div(
      class="t2-files",
      review.after.samples
      .filter(s => {
        review.before.samples.any(old => old.root == s.root && old.coupled == 0)
      })
      .map(s => {
        a(
          escape=true,
          href=url + "copper&net=" + pcb_encode(s.root + "_P"),
          s.root + " · " + pi_round3(s.coupled) + " mm sampled",
        )
      }),
    ),
  ]
}

///|
#derive(Eq, FromJson)
struct HReturn {
  net : String
  prior_mm : Double
  now_mm : Double
  prior_blind : Int32
  now_blind : Int32
}

///|
fn h_returns(
  items : Array[HReturn],
  url : String,
  fan~ : Bool = false,
  placed~ : Bool = false,
  islands~ : Bool = false,
  dual~ : Bool = false,
  switching~ : Bool = false,
  balance~ : Bool = false,
  share~ : Bool = false,
  socket~ : Bool = false,
  auto~ : Bool = false,
  corridor~ : Bool = false,
  usb~ : Bool = false,
  respace~ : Bool = false,
) -> Html {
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
  } else if respace {
    "J"
  } else if placed {
    "I"
  } else if fan {
    "H"
  } else {
    "G"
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
  } else if respace {
    "K"
  } else if placed {
    "J"
  } else if fan {
    "I"
  } else {
    "H"
  }
  let rows = items.copy()
  rows.sort_by((a, b) => (b.now_mm - b.prior_mm).compare(a.now_mm - a.prior_mm))
  let loss = rows.filter(x => x.now_mm > x.prior_mm)
  details([
    summary(
      "Ground projection and blind vias · 200 µm pitch · " +
      loss.length().to_string() +
      " nets with more uncovered copper",
    ),
    p(
      "This coarse screen counts every increase. Short gaps can fall between samples. Select either length to compare the same net after refill. Return current has not been measured.",
    ),
    table([
      thead([
        tr([
          th("Net"),
          th(from + " · mm"),
          th(to + " · mm"),
          th(from + " · blind"),
          th(to + " · blind"),
        ]),
      ]),
      tbody(
        rows.map(x => {
          let q = "copper&net=" + pcb_encode(x.net)
          tr([
            td(x.net),
            td([
              a(
                escape=true,
                href="/?source=t2-" + from.to_lower() + "&view=" + q,
                pi_round3(x.prior_mm),
              ),
            ]),
            td([a(escape=true, href=url + q, pi_round3(x.now_mm))]),
            td(x.prior_blind.to_string()),
            td(x.now_blind.to_string()),
          ])
        }),
      ),
    ]),
  ])
}
