///|
#derive(Eq, FromJson)
struct QLoad {
  pitch : Int32
  contact_mohm : Array[Double]
  amperes : Array[Double]
  spread : Double
  drop_mv : Double
  copper_mw : Double
  rise_k : Double
}

///|
fn q_view(
  rows : Array[Array[QLoad]],
  rx : Array[Array[Double]],
  d : T1Layout,
  url : String,
) -> Array[Html] {
  guard rows is [[coarse_p, coarse_q], [before, now], [skew_p, skew_q]] &&
    rx.length() == 4 &&
    rx.all(row => row.length() == 3) &&
    rows
    .flatten()
    .all(r => r.amperes.length() == 4 && r.contact_mohm.length() == 4) else {
    return [
      p(
        "Incomplete J33 review. Rebuild the Q comparison to inspect the load model.",
      ),
    ]
  }
  let launch = d.traces.search_by(t => {
    t.net == "TYPEC0_RX1_N" && t.layer == "via" && t.x > 14000
  })
  let copper = url + "copper&net=TYPEC0_RX1_N&ref=R309"
  fn pair(a : Double, b : Double) {
    td(pi_round3(a) + " → " + pi_round3(b))
  }
  fn load(label : String, x : QLoad, y : QLoad, amps : Double) {
    let sq = amps * amps
    tr([
      td(label),
      pair(x.spread * amps * 1000, y.spread * amps * 1000),
      pair(x.drop_mv * amps, y.drop_mv * amps),
      pair(x.copper_mw * sq, y.copper_mw * sq),
      pair(x.rise_k * sq, y.rise_k * sq),
    ])
  }
  fn pin(label : String, x : QLoad) {
    tr([td(label), ..x.amperes.map(i => td(pi_round3(100 * i) + "%"))])
  }
  let reference = []
  for
    i, label in [
      "R309 · nearest GND", "RX1_N · 10 µm", "RX1_N · 20 µm", "RX1_N · polygon clip",
    ] {
    let cols = []
    for j, rev in ["o", "p", "q"] {
      let link = "/?source=t2-" + rev + "&view=copper&net=TYPEC0_RX1_N&ref=R309"
      cols.push(td([a(escape=true, href=link, pi_round3(rx[i][j] * 1000))]))
    }
    reference.push(tr([td(label), ..cols]))
  }
  [
    div(class="t2-files", [
      a(escape=true, href=url + "board&ref=R309&layer=B.Cu", "Locate R309"),
      a(
        escape=true,
        href=if launch is Some(i) {
          copper + "&via=" + i.to_string()
        } else {
          copper
        },
        "RX1_N via",
      ),
      a(
        escape=true,
        href=url + "copper&net=VBUS_TYPEC0&ref=J33&layer=In3.Cu",
        "J33 power trunk",
      ),
      a(
        escape=true,
        href=url + "circuit&net=VBUS_TYPEC0&ref=U215",
        "U215 circuit",
      ),
    ]),
    table([
      thead([
        tr([th("Reference · µm"), th("Rev O"), th("Rev P"), th("Rev Q")]),
      ]),
      tbody(reference),
    ]),
    p(
      "Select a value to open that revision. The launch is closer to ground. Both samples decrease, while the continuous length outside the ground polygons is unchanged from P.",
    ),
    h3("J33 · simulated DC load"),
    p(
      "U215.1 to the common plug node · " +
      pi_round3(now.pitch.to_double()) +
      " µm mesh · " +
      pi_round3(now.contact_mohm[0]) +
      " mΩ per contact. Spread is the difference between the highest and lowest pin currents.",
    ),
    table([
      thead([
        tr([
          th("P → Q"),
          th("Spread · mA"),
          th("Drop · mV"),
          th("Copper · mW"),
          th("Peak rise · K"),
        ]),
      ]),
      tbody([
        load("0.5 A", before, now, 0.5),
        load("1 A", before, now, 1.0),
        load("1.5 A", before, now, 1.5),
      ]),
    ]),
    details([
      summary("Contact shares, mesh sensitivity and heat assumptions"),
      table([
        thead([tr([th("1 A"), th("A4"), th("A9"), th("B4"), th("B9")])]),
        tbody([
          pin("P", before),
          pin("Q", now),
          pin("P · A9 ×2", skew_p),
          pin("Q · A9 ×2", skew_q),
        ]),
      ]),
      table([
        thead([
          tr([
            th("1 A · P → Q"),
            th("Spread · mA"),
            th("Drop · mV"),
            th("Copper · mW"),
            th("Peak rise · K"),
          ]),
        ]),
        tbody([
          load(
            coarse_q.pitch.to_string() + " µm mesh",
            coarse_p,
            coarse_q,
            1.0,
          ),
          load(
            "A9 · " + pi_round3(skew_q.contact_mohm[1]) + " mΩ",
            skew_p,
            skew_q,
            1.0,
          ),
        ]),
      ]),
      p(
        "The DC model merges overlapping copper and includes seven plated vias. Drop includes contact resistance. The thermal estimate uses copper loss alone, a fixed board bath at 1000 W/m²K and 1 mW/K per terminal. Switch, return, connector heating and cable losses are excluded. These scenarios do not establish a port current rating.",
      ),
    ]),
  ]
}
