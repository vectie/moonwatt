///|
#derive(Eq, FromJson)
struct T1KCap {
  id : String
  ball : String
  power_mm : Double
  ground_mm : Double
  pitch_mm : Double
}

///|
#derive(Eq, FromJson)
struct T1KPower {
  fp10_mm : Double
  escape_mm : Double
  bypass_mm : Double
  ground_mm : Double
  other_mm : Double
  caps : Array[T1KCap]
}

///|
#derive(Eq, FromJson)
struct T1KPair {
  id : String
  plus_mm : Double
  minus_mm : Double
  unpaired_mm : Double
  vias : Int32
}

///|
#derive(Eq, FromJson)
struct T1KSection {
  width_um : Int32
  gap_um : Int32
  ohm : Double
  mm : Double
}

///|
#derive(Eq, FromJson)
struct T1KUsb {
  stack : String
  sections : Array[T1KSection]
  pairs : Array[T1KPair]
  measured : Bool
}

///|
#derive(Eq, FromJson)
struct T1KReview {
  j : T1KPower
  k : T1KPower
  usb : T1KUsb
}

///|
fn t1_k_heading(s : T1Standard) -> Html {
  guard s.design is Some(d) else { return p("Missing K review") }
  div(class="t1-compare-title", [
    h2("Rev K · FPGA power and USB routing"),
    code(
      "J → K  /  FP10 · \{pi_round3(d.j.fp10_mm)} → \{pi_round3(d.k.fp10_mm)} mm  /  Longest return spacing · \{pi_round3(@opt.core_max(s.before.core))} → \{pi_round3(@opt.core_max(s.after.core))} mm",
    ),
  ])
}

///|
fn t1_k_details(
  emit : @rabbita.Emit[T1Msg],
  d : T1KReview,
  board : T1Layout,
) -> Html {
  fn inspect(target : String, label : String) -> Html {
    button(on_click=emit(SetT1("inspect", target)), label)
  }
  fn change(name : String, a : Double, b : Double) -> Html {
    tr([td(name), td(pi_round3(a)), td(pi_round3(b)), td(pi_round3(a - b))])
  }
  let a = d.j
  let b = d.k
  div([
    div(class="t1-k-sections", [
      div([
        h3("FP10 · where the length changed"),
        table([
          thead([
            tr([th("Outer copper"), th("J · mm"), th("K · mm"), th("Saved")]),
          ]),
          tbody([
            change("9 ball escapes", a.escape_mm, b.escape_mm),
            change("7 bypass feeds", a.bypass_mm, b.bypass_mm),
            change("Other FP10", a.other_mm, b.other_mm),
            change("Total FP10", a.fp10_mm, b.fp10_mm),
            change("Separate GND leads", a.ground_mm, b.ground_mm),
          ]),
        ]),
        p(
          "Other FP10 includes the relocated probe. GND leads are counted separately.",
        ),
        div(class="t1-quick", [
          inspect("TP_OUT0:1", "Locate TP_OUT0 →"),
          inspect("CF00:1", "Rear bypass →"),
        ]),
      ]),
      div([
        h3("USB · 90 Ω differential ±10%"),
        table([
          thead([
            tr([
              th("Width / gap · µm"),
              th("Both legs · mm"),
              th("Model · Ω"),
            ]),
          ]),
          tbody(
            d.usb.sections.map(z => {
              tr([
                td("\{z.width_um} / \{z.gap_um}"),
                td(pi_round3(z.mm)),
                td(comparison_number(z.ohm)),
              ])
            }),
          ),
        ]),
        p(
          d.usb.stack +
          " · 2D estimates for parallel sections. TDR and eye tests pending.",
        ),
        div(class="t1-quick", [
          inspect("J3:9", "J3 · TX+ →"),
          inspect("P2:89", "P2 · TX+ →"),
        ]),
      ]),
    ]),
    details([
      summary("Seven rear bypass capacitors · select a pad or ball"),
      p(
        "Both leads end on through vias. Spacing is between the two vias serving each capacitor.",
      ),
      table([
        thead([
          tr([
            th("Part"),
            th("Ball"),
            th("Power · mm"),
            th("GND · mm"),
            th("Spacing · mm"),
          ]),
        ]),
        tbody(
          b.caps.mapi((i, c) => {
            let old = a.caps[i]
            fn diff(before : Double, now : Double) -> Html {
              td(pi_round3(before) + " → " + pi_round3(now))
            }
            tr([
              td([inspect(c.id + ":1", c.id)]),
              td([button(on_click=emit(SetT1("escape", c.ball)), c.ball)]),
              diff(old.power_mm, c.power_mm),
              diff(old.ground_mm, c.ground_mm),
              diff(old.pitch_mm, c.pitch_mm),
            ])
          }),
        ),
      ]),
    ]),
    details([
      summary("USB lengths, stack and exceptions"),
      p(
        "F.Cu / B.Cu · 35 µm copper over 99.4 µm 3313. Reference planes on In1 / In4. Inner copper 15.2 µm. Two 550 µm cores enclose 108.8 µm 2116.",
      ),
      table([
        thead([
          tr([
            th("Pair"),
            th("+ mm"),
            th("− mm"),
            th("Skew · µm"),
            th("Outside model · mm"),
            th("Vias"),
          ]),
        ]),
        tbody(
          d.usb.pairs.map(pair => {
            tr([
              td(if pair.id == "D" { "USB 2" } else { "SS " + pair.id }),
              td(pi_round3(pair.plus_mm)),
              td(pi_round3(pair.minus_mm)),
              td(pi_round3((pair.plus_mm - pair.minus_mm).abs() * 1000)),
              td(pi_round3(pair.unpaired_mm)),
              td(pair.vias.to_string()),
            ])
          }),
        ),
      ]),
      p(
        "Skew compares drawn copper. Outside model sums unmatched segments across both legs. The solver excludes launch, pad, barrel, component and nearby conductor effects.",
      ),
    ]),
    details([
      summary("Fabrication hold · socket fit and finished holes"),
      p(
        "P1–P4 · Forlinx FET3588-C carrier sockets only. Match 400 contacts, 16 anchors and 1.5 mm stack height. Await the OEM drawing and ordering code.",
      ),
      p(
        "J3 · Amphenol GSB311131HR. Check 11.78 ±0.20 mm to the board edge, nine 0.70 ±0.05 mm holes and two 2.30 ±0.10 mm shell holes. Confirm finished tolerances with the fabricator before release.",
      ),
      div(class="t1-quick", [
        inspect("P1:1", "P1 datum →"),
        inspect("J3:S1", "Shell →"),
        t1_download("contacts.csv", "427 contact checks", rev="K"),
      ]),
    ]),
    details([
      summary("U23 · nine thermal vias retained"),
      div(class="t1-j-grid", [
        div(class="t1-h-pair", [t1_j_grid(board, false), t1_j_grid(board, true)]),
      ]),
      div(class="t1-quick", [inspect("U23:57", "Inspect U23.57 →")]),
    ]),
  ])
}
