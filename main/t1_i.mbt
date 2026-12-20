///|
#derive(Eq, FromJson)
struct T1ViaReview {
  conflicts : Array[@opt.WidthConflict]
  core : Array[@opt.CoreReturn]
  bga : Int32
  fp10_um : Int32
  fp18_um : Int32
  distinct_mm : Double
  openings : T1Openings?
}

///|
#derive(Eq, FromJson)
struct T1Standard {
  pdn : T1Pdn?
  before : T1ViaReview
  after : T1ViaReview
  design : T1KReview?
}

///|
fn t1_standard(report : Json, rev~ : String = "I") -> T1Standard raise {
  guard report is { "standard": raw, .. } else {
    fail("Missing carrier copper review")
  }
  let data : T1Standard = @json.from_json(raw)
  let rows = match (rev, report) {
    ("Q", { "returns_q": rows, .. }) => rows
    ("P", { "returns_p": rows, .. }) => rows
    ("O", { "returns_o": rows, .. }) => rows
    ("N", { "returns_n": rows, .. }) => rows
    ("M", { "returns_m": rows, .. }) => rows
    ("L", { "returns_l": rows, .. }) => rows
    ("K", { "returns_k": rows, .. }) => rows
    ("J", { "returns_j": rows, .. }) => rows
    ("I", { "returns_i": rows, .. }) => rows
    _ => fail("Missing return data")
  }
  if ["J", "K", "L", "M", "N", "O", "P", "Q"].contains(rev) {
    guard data.before.openings is Some(_) && data.after.openings is Some(_) else {
      fail("Missing aperture review")
    }
  }
  let returns : Array[@opt.LocalReturn] = @json.from_json(rows)
  guard data.before.core.length() == 9 &&
    data.before.core.map(t => t.ball) == data.after.core.map(t => t.ball) &&
    data.after.core.all(t => t.supply.width == 450 && t.supply.net == "FP10") &&
    data.after.conflicts.is_empty() &&
    data.after.fp10_um > 0 &&
    data.after.fp18_um > 0 &&
    returns.map(r => r.net) == @opt.local_returns() else {
    fail("Incomplete carrier copper review")
  }
  if ["L", "M", "N", "O", "P", "Q"].contains(rev) {
    { ..data, pdn: Some(t1_pdn(report, rev~)), }
  } else if rev == "K" {
    guard report is { "standard_k": review, .. } else {
      fail("Missing K review")
    }
    let k : T1KReview = @json.from_json(review)
    guard k.k.caps.length() == 7 &&
      k.j.caps.map(c => c.id) == k.k.caps.map(c => c.id) &&
      k.usb.pairs.length() == 3 &&
      !k.usb.measured else {
      fail("Missing bypass or USB data")
    }
    { ..data, design: Some(k), }
  } else {
    data
  }
}

///|
fn t1_i_heading(s : T1Standard, delta : T1Change) -> Html {
  div(class="t1-compare-title", [
    h2("Rev I · 0.45 mm via lands"),
    code(
      "H → I  /  Clearance conflicts at 0.45 mm · \{s.before.conflicts.length()} → \{s.after.conflicts.length()}  /  Holes in pads · \{delta.before.drills.through_smd} → \{delta.after.drills.through_smd}",
    ),
  ])
}

///|
fn t1_i_results(
  emit : @rabbita.Emit[T1Msg],
  s : T1Standard,
  h : T1Layout,
  i : T1Layout,
  rev~ : String = "I",
) -> Html {
  let prior = s.before
  let prev = t1_previous(rev)
  let b = s.after
  fn fp10_length(d : T1Layout) -> String {
    let total = d.traces.fold(init=0.0, fn(n, t) {
      if t.net == "FP10" && t.layer != "via" {
        n + @opt.length(t)
      } else {
        n
      }
    })
    pi_round3(total)
  }
  fn xy(x : Int32, y : Int32) -> String {
    pi_round3(x.to_double() / 1000) + ", " + pi_round3(y.to_double() / 1000)
  }
  fn mm(n : Int32) -> String {
    pi_round3(n.to_double() / 1000)
  }
  div(
    class="t1-h-review",
    [
      div(class="t1-h-split", [
        div(class="t1-h-pair", [t1_fanout_map(h, prev), t1_fanout_map(i, rev)]),
        div([
          h3("U22 · FPGA core supply"),
          div(class="t1-h-legend", [
            span("Drill crosses ball pad"),
            span("Clear of ball pads"),
          ]),
          p(
            "FP10 feed width · \{mm(prior.fp10_um)} → \{mm(b.fp10_um)} mm. Maximum core to ground via pitch · \{pi_round3(@opt.core_max(prior.core))} → \{pi_round3(@opt.core_max(b.core))} mm.",
          ),
          p(
            "FP18 at G8 · \{prior.fp18_um} → \{b.fp18_um} µm of continuous copper in the sampled section. Verify voltage drop and transients under load.",
          ),
          div(class="t1-quick", [
            button(
              on_click=emit(SetT1("escape", "F11")),
              "Inspect F11 return →",
            ),
            button(on_click=emit(SetT1("plane", "In3.Cu")), "In3 copper →"),
            t1_download("review.zip", "KiCad review", rev~),
          ]),
        ]),
      ]),
      details([
        summary("Nine core returns · FP10 and nearest ground via"),
        p(
          "FP10 outer traces · \{fp10_length(h)} → \{fp10_length(i)} mm in total. Includes pad escapes and capacitor leads. The via distances below exclude those leads.",
        ),
        p(
          "Select a ball to see its supply and ground vias in Layout. Dashed lines measure distance. Actual current spreads through the planes.",
        ),
        table([
          thead([
            tr([
              th("Ball"),
              th(rev + " · FP10 X, Y"),
              th(rev + " · GND X, Y"),
              th(prev + " · mm"),
              th(rev + " · mm"),
            ]),
          ]),
          tbody(
            b.core.mapi((k, t) => {
              tr([
                td([
                  button(
                    on_click=emit(SetT1("escape", t.ball)),
                    t.ball + " →",
                  ),
                ]),
                td(xy(t.supply.x, t.supply.y)),
                td(xy(t.ground.gx, t.ground.gy)),
                td(pi_round3(prior.core[k].ground.mm)),
                td(pi_round3(t.ground.mm)),
              ])
            }),
          ),
        ]),
        p(
          "FP10 sums horizontal fill spans above LP0 on In3. FP18 uses the narrowest sampled vertical span near G8. Coordinates in mm from the upper left.",
        ),
      ]),
      ..if ["L", "M", "N", "O", "P", "Q"].contains(rev) && s.pdn is Some(study) {
        [t1_pdn_parts(emit, study)]
      } else if rev == "K" && s.design is Some(k) {
        [t1_k_details(emit, k, i)]
      } else if rev == "J" {
        [t1_j_openings(emit, s, i)]
      } else {
        [
          details([
            summary(
              "Clearance review · \{prior.conflicts.length()} pairs on H with enlarged via lands",
            ),
            p(
              "The H test expands every land from 0.40 to 0.45 mm at its original centre. I keeps the 0.20 mm drill and 0.10 mm copper rule. Select a net to highlight it above.",
            ),
            p(
              "Distinct signal segments · \{comparison_number(prior.distinct_mm)} → \{comparison_number(b.distinct_mm)} mm. Five duplicate segments in H count once here.",
            ),
            table([
              thead([
                tr([
                  th("Net"),
                  th("H · X, Y in mm"),
                  th("Obstacle"),
                  th("Gap · µm"),
                ]),
              ]),
              tbody(
                prior.conflicts.map(c => {
                  tr([
                    td([button(on_click=emit(SetT1("net", c.net)), c.net)]),
                    td(xy(c.x, c.y)),
                    td(c.pad),
                    td(c.gap_um.to_string()),
                  ])
                }),
              ),
            ]),
          ]),
          details([
            summary(
              "JLCPCB · estimated saving of ¥110.34 for five bare boards",
            ),
            p(
              "China · ¥499.62 with the small-via fee and ¥389.28 without it. International · USD 81.25 and USD 63.00. The forms group sizes into tiers. Neither file has a factory quote.",
            ),
            p(
              "The international calculator exempts 0.20 mm holes on multilayer boards with lands ≥ 0.45 mm. Confirm domestic eligibility during file review.",
            ),
            p(
              "122 × 113 mm · 6 layers · 1.6 mm TG155 · 1 / 0.5 oz · green OSP · epoxy filled and capped · Kelvin test. China includes ¥10 quality coverage. Shipping and assembly excluded. Filled vias are still required.",
            ),
            div(class="t1-quick", [
              a(
                escape=true,
                href="https://pcb.jlc.com/newOrder/",
                "China calculator ↗",
              ),
              a(
                escape=true,
                href="https://cart.jlcpcb.com/quote?stencilLayer=6",
                "International calculator ↗",
              ),
              a(
                escape=true,
                href="https://jlcpcb.com/capabilities/pcb-capabilities",
                "Process limits ↗",
              ),
            ]),
          ]),
        ]
      },
    ],
  )
}
