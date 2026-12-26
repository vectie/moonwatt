///|
#derive(Eq, FromJson)
struct NCorridor {
  before : Array[NSection]
  after : Array[NSection]
}

///|
#derive(Eq, FromJson)
struct NSection {
  root : String
  paired_mm : Double
  longest_mm : Double
  foreign_mm : Double
  gap_min_um : Double?
  gap_max_um : Double?
  error_ohm : Double?
}

///|
#derive(Eq, FromJson)
struct NRecovery {
  net : String
  baseline : String
  target10 : Double
  target20 : Double
  now10 : Double
  now20 : Double
  polygon_m : Double
  polygon_base : Double
  polygon_now : Double
  met : Bool
}

///|
fn n_delta(a : Double, b : Double) -> String {
  pi_round3(a) + " → " + pi_round3(b)
}

///|
fn n_corridor(
  pair : NCorridor,
  url : String,
  dual~ : Bool = false,
  switching~ : Bool = false,
  balance~ : Bool = false,
  share~ : Bool = false,
  socket~ : Bool = false,
  auto~ : Bool = false,
) -> Array[Html] {
  let rows = []
  for b in pair.after {
    guard pair.before.iter().find_first(a => a.root == b.root) is Some(prev) else {
      continue
    }
    let query = "copper&net=" + pcb_encode(b.root + "_N")
    rows.push(
      tr([
        td([a(escape=true, href=url + query, b.root)]),
        td(n_delta(prev.paired_mm, b.paired_mm)),
        td(n_delta(prev.longest_mm, b.longest_mm)),
        td(n_delta(prev.foreign_mm, b.foreign_mm)),
        td(
          if prev.error_ohm is Some(x) && b.error_ohm is Some(y) {
            n_delta(x, y)
          } else {
            "Unknown"
          },
        ),
        td(
          if b.gap_min_um is Some(x) && b.gap_max_um is Some(y) {
            pi_round3(x) + "–" + pi_round3(y)
          } else {
            "Unknown"
          },
        ),
        td([
          a(
            escape=true,
            href=(if dual {
                "/?source=t2-s&view="
              } else if switching {
                "/?source=t2-r&view="
              } else if balance {
                "/?source=t2-q&view="
              } else if share {
                "/?source=t2-p&view="
              } else if socket {
                "/?source=t2-o&view="
              } else if auto {
                "/?source=t2-n&view="
              } else {
                "/?source=t2-m&view="
              }) +
              query,
            if dual {
              "Rev S"
            } else if switching {
              "Rev R"
            } else if balance {
              "Rev Q"
            } else if share {
              "Rev P"
            } else if socket {
              "Rev O"
            } else if auto {
              "Rev N"
            } else {
              "Rev M"
            },
          ),
        ]),
      ]),
    )
  }
  [
    p(
      if dual {
        "SSRX1 · parallel copper · Rev S → T"
      } else if switching {
        "SSRX1 · parallel copper · Rev R → S"
      } else if balance {
        "SSRX1 · parallel copper · Rev Q → R"
      } else if share {
        "SSRX1 · parallel copper · Rev P → Q"
      } else if socket {
        "SSRX1 · parallel copper · Rev O → P"
      } else if auto {
        "SSRX1 · parallel copper · Rev N → O"
      } else {
        "SSRX1 · parallel copper · Rev M → N"
      },
    ),
    table([
      thead([
        tr([
          th(
            if dual {
              "Open Rev T"
            } else if switching {
              "Open Rev S"
            } else if balance {
              "Open Rev R"
            } else if share {
              "Open Rev Q"
            } else if socket {
              "Open Rev P"
            } else if auto {
              "Open Rev O"
            } else {
              "Open Rev N"
            },
          ),
          th("Paired mm"),
          th("Longest run mm"),
          th("Other nets <3W mm"),
          th("Peak ΔΩ"),
          th(
            if dual {
              "T gap µm"
            } else if switching {
              "S gap µm"
            } else if balance {
              "R gap µm"
            } else if share {
              "Q gap µm"
            } else if socket {
              "P gap µm"
            } else if auto {
              "O gap µm"
            } else {
              "N gap µm"
            },
          ),
          th("Compare"),
        ]),
      ]),
      tbody(rows),
    ]),
    p(
      "Paired length counts the overlap once at gaps up to 400 µm. Other nets counts parallel exposure on both legs. Peak error uses the nominal 90 Ω stack model. These estimates exclude connectors and packages. Crosstalk is unmeasured.",
    ),
  ]
}

///|
fn n_returns(
  records : Array[NRecovery],
  url : String,
  dual~ : Bool = false,
  switching~ : Bool = false,
  balance~ : Bool = false,
  share~ : Bool = false,
  socket~ : Bool = false,
  auto~ : Bool = false,
) -> Array[Html] {
  let hits = records.filter(r => r.met).length()
  let total = records.length()
  let reduced = records.filter(r => r.polygon_now < r.polygon_m).length()
  let excess = records.fold(init=0.0, (prior, r) => {
    prior.max(r.polygon_now - r.polygon_base)
  })
  [
    h3(
      "Ground gaps · " +
      reduced.to_string() +
      " of " +
      total.to_string() +
      " shorter than M by polygon intersection",
    ),
    p(
      hits.to_string() +
      " of " +
      total.to_string() +
      " at or below baseline at both sample pitches. Maximum excess after clipping · " +
      pi_round3(excess * 1000) +
      " µm. The saved polygons have 1 µm coordinate resolution.",
    ),
    p(
      "Each net uses its own pre-regression revision. Both 10 and 20 µm samples must meet the baseline. Clipping intersects the trace centreline with the refilled ground polygons to resolve sub-sample changes.",
    ),
    table([
      thead([
        tr([
          th(
            if dual {
              "Open Rev T"
            } else if switching {
              "Open Rev S"
            } else if balance {
              "Open Rev R"
            } else if share {
              "Open Rev Q"
            } else if socket {
              "Open Rev P"
            } else if auto {
              "Open Rev O"
            } else {
              "Open Rev N"
            },
          ),
          th("Baseline"),
          th("10 µm · mm"),
          th("20 µm · mm"),
          th(
            if dual {
              "Clipped · base → M → T (mm)"
            } else if switching {
              "Clipped · base → M → S (mm)"
            } else if balance {
              "Clipped · base → M → R (mm)"
            } else if share {
              "Clipped · base → M → Q (mm)"
            } else if socket {
              "Clipped · base → M → P (mm)"
            } else if auto {
              "Clipped · base → M → O (mm)"
            } else {
              "Clipped · base → M → N (mm)"
            },
          ),
          th("Both pitches"),
        ]),
      ]),
      tbody(
        records.map(r => {
          let query = "copper&net=" + pcb_encode(r.net)
          tr([
            td([a(escape=true, href=url + query, r.net)]),
            td([
              a(
                escape=true,
                href="/?source=t2-" + r.baseline.to_lower() + "&view=" + query,
                "Rev " + r.baseline,
              ),
            ]),
            td(n_delta(r.target10, r.now10)),
            td(n_delta(r.target20, r.now20)),
            td(
              pi_round3(r.polygon_base) +
              " → " +
              n_delta(r.polygon_m, r.polygon_now),
            ),
            td(if r.met { "Met" } else { "Check" }),
          ])
        }),
      ),
    ]),
  ]
}
