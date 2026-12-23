///|
#derive(Eq, FromJson)
struct FanoutNet {
  net : String
  prior_mm : Double
  now_mm : Double
  prior_gap : Double
  now_gap : Double
  delta20 : Double
  trend : String
}

///|
#derive(Eq, FromJson)
struct FanoutConflict {
  net : String
  via : Int32
  x : Int32
  y : Int32
  other : String
}

///|
#derive(Eq, FromJson)
struct FanoutReview {
  conflicts : Array[FanoutConflict]
  prior_mm : Double
  now_mm : Double
  prior20 : Double
  now20 : Double
  upper : Int32
  lower : Int32
  unrerouted_stubs : Int32
  nets : Array[FanoutNet]
}

///|
fn fan_view(f : FanoutReview, url : String) -> Array[Html] {
  let rows = f.nets.copy()
  rows.sort_by((a, b) => (b.now_mm - b.prior_mm).compare(a.now_mm - a.prior_mm))
  let gained = rows.filter(n => n.trend == "shorter").length()
  let lost = rows.filter(n => n.trend == "longer").length()
  let count = rows.length()
  let unresolved = count - gained - lost
  fn dist(v : Double) {
    if v == 0 {
      "—"
    } else {
      pi_round3(v)
    }
  }
  [
    h3("Through-hole conversion"),
    p(
      "Remaining blind vias · L1–L3 \{f.upper} · L4–L6 \{f.lower}. Extending those barrels in place would introduce \{f.unrerouted_stubs} differential stubs. Both drill spans still need a supplier quote.",
    ),
    details([
      summary(
        f.conflicts.length().to_string() +
        " sites would conflict with opposite-side copper",
      ),
      p(
        "Hypothetical through drill with the existing diameter and location. Checks foreign traces and surface lands at 100 µm clearance. Select a via to inspect the retained blind span.",
      ),
      table([
        thead([tr([th("Via"), th("X / Y mm"), th("Copper in the way")])]),
        tbody(
          f.conflicts.map(n => {
            tr([
              td([
                a(
                  escape=true,
                  href=url +
                    "copper&net=" +
                    pcb_encode(n.net) +
                    "&via=" +
                    n.via.to_string(),
                  n.net,
                ),
              ]),
              td(u_xy(n.x, n.y)),
              td(n.other),
            ])
          }),
        ),
      ]),
    ]),
    h3("Reference ground · \{count} nets flagged in Rev H"),
    p(
      "Uncovered trace length · " +
      pi_round3(f.prior_mm) +
      " → " +
      pi_round3(f.now_mm) +
      " mm. L2 and L5 ground pour clearance changed from 135 to 110 µm. Check the narrower isolation with the fabricator.",
    ),
    details([
      summary(
        "\{gained} shorter · \{lost} longer · \{unresolved} inconclusive",
      ),
      p(
        "The table shows centreline gaps sampled every 10 µm after refill. A change above 10 µm must agree at both 10 and 20 µm pitch. Nearest ground shows the worst via distance in mm. A dash means no transfer. Select a length to inspect that revision.",
      ),
      table([
        thead([
          tr([
            th("Net"),
            th("H · mm"),
            th("I · mm"),
            th("Gap trend"),
            th("Nearest ground · H → I"),
          ]),
        ]),
        tbody(
          rows.map(n => {
            let query = "copper&net=" + pcb_encode(n.net)
            tr([
              td(n.net),
              td([
                a(
                  escape=true,
                  href="/?source=t2-h&view=" + query,
                  pi_round3(n.prior_mm),
                ),
              ]),
              td([a(escape=true, href=url + query, pi_round3(n.now_mm))]),
              td(n.trend),
              td(dist(n.prior_gap) + " → " + dist(n.now_gap)),
            ])
          }),
        ),
      ]),
    ]),
  ]
}
