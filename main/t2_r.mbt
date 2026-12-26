///|
#derive(Eq, FromJson)
struct RHeat {
  amps : Double
  ambient_c : Double
  contacts : Array[Double]
  supply : Array[Double]
  ground : Array[Double]
  spread_ma : Double
  mv : Array[Double]
  losses_mw : Array[Double]
  rise_k : Array[Double]
}

///|
#derive(Eq, FromJson)
struct RTrial {
  ron : Double
  prior : RHeat
  now : RHeat
}

///|
#derive(Eq, FromJson)
struct RStudy {
  dual_study : TTStudy?
  switch_study : SStudy?
  cases : Array[RTrial]
  coarse : Array[RHeat]
  measured : Bool
}

///|
fn rr_view(
  study : RStudy,
  dc : Array[Array[QLoad]],
  url : String,
  emit : @rabbita.Emit[T1Msg],
  readings : Array[String],
  dual~ : Bool = false,
  switching~ : Bool = false,
) -> Array[Html] {
  let left = if dual { "S" } else if switching { "R" } else { "Q" }
  let right = if dual { "T" } else if switching { "S" } else { "R" }
  let legs = left + " → " + right
  let prefix = "/t2-" + right.to_lower() + "/T2."
  fn valid(r : RHeat) {
    r.mv.length() == 6 &&
    r.losses_mw.length() == 6 &&
    r.rise_k.length() == 11 &&
    r.supply.length() == 4 &&
    r.ground.length() == 4 &&
    r.contacts.length() == 8
  }
  guard !study.measured &&
    study.cases.length() == 15 &&
    study.cases.all(r => valid(r.prior) && valid(r.now)) &&
    study.coarse.length() == 2 &&
    study.coarse.all(valid) &&
    (
      (dual && study.dual_study is Some(d) && tt_complete(d)) ||
      (!dual && !switching) ||
      (
        !dual &&
        study.switch_study is Some(s) &&
        s.sweep.length() == 14 &&
        s.sweep.all(t => {
          t.b9_ma.length() == 2 &&
          t.spread_ma.length() == 2 &&
          t.ground_ma.length() == 2
        }) &&
        valid(s.tps2069c_2_board_only) &&
        valid(s.thermal_120) &&
        valid(s.s_copper_r_switch) &&
        valid(s.r_copper_s_switch)
      )
    ) &&
    dc is [_, [old, fresh], _] else {
    return [
      p(
        "Incomplete J33 results. Rebuild Rev " +
        right +
        " before comparing loads.",
      ),
    ]
  }
  let base = study.cases[0].prior
  let now = study.cases[0].now
  let names = ["A4", "A9", "B4", "B9", "A1", "A12", "B1", "B12"]
  let currents = []
  fn change(x : Double, y : Double) {
    td(pi_round3(x) + " → " + pi_round3(y))
  }
  for i, pin in names {
    let supply = i < 4
    let net = if supply { "VBUS_TYPEC0" } else { "GND" }
    let j = i % 4
    let x = if supply { base.supply[j] } else { base.ground[j] }
    let y = if supply { now.supply[j] } else { now.ground[j] }
    currents.push(
      tr([
        td([
          a(
            escape=true,
            href=url + "copper&ref=J33&net=" + net + "&pad=" + pin,
            (if supply { "VBUS " } else { "GND " }) + pin,
          ),
        ]),
        change(1000 * x, 1000 * y),
        change(base.rise_k[i + 3], now.rise_k[i + 3]),
      ]),
    )
  }
  let losses = []
  for
    i, label in [
      "IO5 feed", "U215 switch", "VBUS copper", "4 supply contacts", "4 return contacts",
      "GND copper",
    ] {
    losses.push(
      tr([
        td(label),
        td(pi_round3(base.mv[i])),
        td(pi_round3(now.mv[i])),
        td(pi_round3(now.mv[i] - base.mv[i])),
      ]),
    )
  }
  fn total(r : RHeat) {
    r.mv.fold(init=0.0, (s, x) => s + x)
  }
  fn ground_span(r : RHeat) {
    let max = r.ground.fold(init=0.0, (x, y) => x.max(y))
    let min = r.ground.fold(init=r.amps, (x, y) => x.min(y))
    pi_round3(1000 * (max - min))
  }
  let trials = []
  for r in study.cases {
    let x = r.prior
    let y = r.now
    let changed = if y.contacts.all(c => c == 20) {
      "All ×2"
    } else if y.contacts.search(20) is Some(i) {
      names[i] + " ×2"
    } else {
      "Equal"
    }
    let condition = pi_round3(y.amps) +
      " A · " +
      pi_round3(y.ambient_c) +
      " °C · " +
      changed +
      (if dual {
        if r.ron == 110 {
          " · 105 → 110 hot mΩ"
        } else {
          " · 70 → 66 mΩ"
        }
      } else if switching {
        if r.ron == 105 {
          " · 150 cold → 105 hot mΩ"
        } else {
          " · 100 → 70 mΩ"
        }
      } else if r.ron == 100 {
        ""
      } else {
        " · " + pi_round3(r.ron) + " mΩ switch"
      })
    trials.push(
      tr([
        td(
          condition +
          (if x.ambient_c + x.rise_k[1] > 125 && switching {
            " · R outside model range"
          } else if y.ambient_c + y.rise_k[1] > 125 {
            " · outside model range"
          } else {
            ""
          }),
        ),
        change(x.spread_ma, y.spread_ma),
        td(ground_span(x) + " → " + ground_span(y)),
        change(total(x), total(y)),
        change(x.ambient_c + x.rise_k[1], y.ambient_c + y.rise_k[1]),
        change(x.ambient_c + x.rise_k[2], y.ambient_c + y.rise_k[2]),
      ]),
    )
  }
  [
    div(class="t2-files", [
      a(escape=true, href=url + "board&ref=J33", "Locate J33"),
      a(
        escape=true,
        href=url + "copper&net=VBUS_TYPEC0&ref=J33&layer=In3.Cu",
        "VBUS trunk",
      ),
      a(
        escape=true,
        href=url + "circuit&net=VBUS_TYPEC0&ref=U215",
        "U215 circuit",
      ),
      a(
        escape=true,
        href=url + "copper&net=GND&ref=J33&layer=In1.Cu",
        "Ground plane",
      ),
      a(
        escape=true,
        href="/?source=t2-" +
          left.to_lower() +
          "&view=compare&ref=J33&net=VBUS_TYPEC0",
        "Compare with " + left,
      ),
    ]),
    p(
      if dual {
        "Steady-state simulation · 1 A at 25 °C · 10 mΩ per contact. J33 uses Amphenol 10163749-00022LF as a candidate. U215 changes from TPS2069EDBVR to SGM2594BXN5G/TR."
      } else if switching {
        "Steady-state simulation · 1 A at 25 °C · 10 mΩ per contact. U215 changes from SGM2588C to TPS2069EDBVR. Both use a 125 °C junction limit."
      } else {
        "Steady-state simulation · 1 A at 25 °C · 10 mΩ per contact · 100 mΩ switch at 25 °C. The J33 part and thermal boundary still need measurement."
      },
    ),
    table([
      thead([tr([th("Local loop"), th("Rev " + left), th("Rev " + right)])]),
      tbody([
        tr([
          td("VBUS spread · mA"),
          td(pi_round3(base.spread_ma)),
          td(pi_round3(now.spread_ma)),
        ]),
        tr([td("GND spread · mA"), td(ground_span(base)), td(ground_span(now))]),
        tr([
          td("Loop drop · mV"),
          td(pi_round3(total(base))),
          td(pi_round3(total(now))),
        ]),
        tr([
          td("Switch ΔT · K"),
          td(pi_round3(base.rise_k[1])),
          td(pi_round3(now.rise_k[1])),
        ]),
        tr([
          td("Connector ΔT · K"),
          td(pi_round3(base.rise_k[2])),
          td(pi_round3(now.rise_k[2])),
        ]),
      ]),
    ]),
    ..if dual && study.dual_study is Some(device) {
      tt_view(study.cases, device, url, emit, readings)
    } else if switching && study.switch_study is Some(device) {
      let hot = study.cases[14]
      let b9 = study.cases[9]
      [
        table([
          thead([
            tr([th("Stress case · simulation"), th("Rev R"), th("Rev S")]),
          ]),
          tbody([
            tr([
              td([
                a(
                  escape=true,
                  href=url + "copper&ref=J33&net=VBUS_TYPEC0&pad=B9",
                  "B9 ×2 · spread (mA)",
                ),
              ]),
              td(pi_round3(b9.prior.spread_ma)),
              td(pi_round3(b9.now.spread_ma)),
            ]),
            tr([
              td("B9 current loss · 10 → 20 mΩ (mA)"),
              td(pi_round3(1000.0 * (base.supply[3] - b9.prior.supply[3]))),
              td(pi_round3(1000.0 * (now.supply[3] - b9.now.supply[3]))),
            ]),
            tr([
              td("50 °C · 1.5 A · junction (°C)"),
              td(
                pi_round3(hot.prior.ambient_c + hot.prior.rise_k[1]) +
                " · extrapolated",
              ),
              td(pi_round3(hot.now.ambient_c + hot.now.rise_k[1])),
            ]),
            tr([
              td("Hot loop drop · mV"),
              td(pi_round3(total(hot.prior))),
              td(pi_round3(total(hot.now))),
            ]),
          ]),
        ]),
        p(
          "Hot case · 20 mΩ per contact. Rev R uses a cold resistance assumption. Rev S uses a fixed hot bound. Check the connector, P4.4 at boot and FLT visibility before release.",
        ),
        p(
          "HOLD · Disabled U215 discharges VBUS. Verify the unattached Rp state and the EN pull-up at boot. J33 has 44.1 µF nominal on VBUS. Dual-role operation needs a separate capacitance check.",
        ),
        ss_panel(device, url),
      ]
    } else {
      []
    },
    table([
      thead([tr([th("J33 pin"), th(legs + " · mA"), th("Pin ΔT · K")])]),
      tbody(currents),
    ]),
    details([
      summary("Where voltage is lost · 1 A"),
      table([
        thead([
          tr([
            th("Path"),
            th(left + " · mV"),
            th(right + " · mV"),
            th("Δ mV"),
          ]),
        ]),
        tbody(losses),
      ]),
      p(
        "At 1 A each mV corresponds to 1 mW. The local model ends at the IO5 feed and the ground via by U215. Cable, upstream regulator and shell currents are excluded.",
      ),
    ]),
    details([
      summary("15 load and contact scenarios · " + legs),
      table([
        thead([
          tr([
            th("Scenario"),
            th("VBUS · ΔmA"),
            th("GND · ΔmA"),
            th("Drop · mV"),
            th("Junction · °C"),
            th("Body · °C"),
          ]),
        ]),
        tbody(trials),
      ]),
      p(
        "Junction values above the recommended 125 °C limit are extrapolations. ×2 changes the named pin from 10 to 20 mΩ. The 150 mΩ switch is a sensitivity case. These simulations establish no connector current rating.",
      ),
    ]),
    details([
      summary("Mesh sensitivity and Rev Q method"),
      table([
        thead([tr([th("Supply spread · mA"), th(legs)])]),
        tbody([
          tr([
            td("40 / 100 µm · coupled"),
            change(study.coarse[0].spread_ma, study.coarse[1].spread_ma),
          ]),
          tr([
            td("25 / 80 µm · coupled"),
            change(base.spread_ma, now.spread_ma),
          ]),
          tr([
            td("25 µm · fixed resistance"),
            change(old.spread * 1000, fresh.spread * 1000),
          ]),
          tr([td("Forward only · mV"), change(old.drop_mv, fresh.drop_mv)]),
        ]),
      ]),
    ]),
    p(
      if dual {
        "T extrapolates 110 mΩ at 200 mA to 1.5 A. Verify switch loss, leakage, short-circuit response, contact resistance and board cooling on hardware."
      } else if switching {
        "R uses an assumed 150 mΩ at 25 °C in its high-resistance case. S uses TI’s 105 mΩ maximum at 5 V and 1.5 A across temperature, with no extra temperature factor. J33 and board cooling are unmeasured."
      } else {
        "Ground currents diverge more in R. Doubling B9 resistance also worsens VBUS sharing. The 50 °C, 1.5 A case with a 150 mΩ switch and 20 mΩ contacts exceeds the junction limit."
      },
    ),
    p(
      "HOLD · Engineering BOM only. The three feedback pairs keep their nominal ratios. PG0 has a static check only. Startup, fault response, part fit and first articles remain open.",
    ),
    div(class="t2-files", [
      a(escape=true, href=prefix + "selection.csv", "Part decisions"),
      a(escape=true, href=url + "circuit&ref=U30&net=PG0", "PG0 chain"),
      a(escape=true, href=prefix + "evidence.csv", "20 evidence requests"),
      a(escape=true, href="/review.html#all", "Release checks"),
    ]),
  ]
}
