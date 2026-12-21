///|
fn d_allocations() -> Array[String] {
  ["3000", "160", "500", "180", "100", "50", "500", "1000", "250", "200", "88"]
}

///|
fn t1_power_d(emit : @rabbita.Emit[T1Msg], m : T1Desk) -> Html {
  let loads = m.loads.map(s => @string.parse_int(s) catch { _ => -1 })
  let parts = m.design.unwrap().parts
  let fp10_v = if m.rev == "Q" || t1_io_rev(m.rev) {
    0.6 * (1 + 3300.0 / 4700)
  } else if ["O", "P"].contains(m.rev) {
    0.6 * (1 + 3600.0 / 4990)
  } else {
    1.0
  }
  fn net(n : String) -> Html {
    t1_switch(emit, "net", n, n, m.net == n)
  }
  section(
    class="t1-scroll",
    [
      h2("Rev " + m.rev + " · rail budget"),
      ..if t1_io_rev(m.rev) {
        [
          p(
            "Q control loads only. J1 also feeds the proposed media converters. Their thermal, SSD inrush and simultaneous port budgets are unresolved.",
          ),
          div(class="t1-quick", [
            net("SOM12"),
            net("IO5"),
            net("IO33"),
            net("IO18"),
          ]),
          a(
            escape=true,
            href="/?source=t1&view=scope&rev=Q",
            "Q reference scope ↗",
          ),
        ]
      } else {
        []
      },
      ..if ["L", "M", "N", "O", "P", "Q"].contains(m.rev) {
        [
          button(
            on_click=emit(SetT1("view", "scope")),
            "FP10 · Open virtual scope →",
          ),
        ]
      } else {
        []
      },
      p(
        "Illustrative DC loads. J1 feeds the SOM separately. J2 feeds U6, then two 5 V converters. Motors and stop circuitry are external.",
      ),
      if @opt.budget_d(loads, fp10_v~) is Some(b) {
        div(
          class="t1-budget",
          [
            h2("\{comparison_number(b.input_w)} W at 12 V"),
            strong(
              if b.within {
                "Within DC allocations"
              } else {
                "Allocation exceeded"
              },
            ),
            p(
              "\{comparison_number(b.losses_w)} W estimated buck losses · efficiency applied per stage",
            ),
            ..[
              ("CTRL12", "U6 · switched", b.switched),
              ("AUX5", "U1 · USB + FPGA", b.aux),
              ("RT5", "U2 · PHY + host + U33", b.rt),
              ("LOGIC33", "U33 · G474 + S3 + IMU", b.logic),
            ].map(r => {
              div([
                net(r.0),
                span(r.1),
                code(comparison_number(r.2) + " / 2000 mA"),
                div(class="t1-meter", [
                  span(
                    style=[
                      "width:" + comparison_number((r.2 / 20).min(100.0)) + "%",
                    ],
                    "",
                  ),
                ]),
              ])
            }),
          ],
        )
      } else {
        p("Enter non-negative mA and efficiency from 1 to 100%.")
      },
      h3("Buck sequence"),
      ..if m.rev == "Q" {
        [
          p(
            "FP10 · U30 TPS628503DRLR. AUX5 drives VIN, EN and MODE/SYNC. COMP/FSET is grounded. Measure the startup ramp at TP_OUT0 alongside TP_PG0 before qualifying U31 sequencing.",
          ),
        ]
      } else if ["O", "P"].contains(m.rev) {
        [
          p(
            "FP10 · U30 TPS62A02APDDCR. The DC budget uses the unloaded divider setpoint. Check PG0 before enabling U31. Verify the RP00 / RP01 ratio over temperature.",
          ),
        ]
      } else {
        []
      },
      p(
        "PG0 enables U31. PG1 enables U32. U33 starts with RT5. Check ramps, discharge and cross-domain backfeed on hardware.",
      ),
      table([
        thead([
          tr([
            th("Part"),
            th("Input / EN"),
            th("Output"),
            th("Switch / sense"),
            th("Probe"),
          ]),
        ]),
        tbody(
          @opt.supplies_d().mapi((i, s) => {
            tr([
              td([button(on_click=emit(PickT1("U\{30+i}")), "U\{30+i}")]),
              td([net(s.input), net(s.enable)]),
              td([
                net(s.rail),
                span(
                  (if i == 0 && ["O", "P", "Q"].contains(m.rev) {
                    pi_round3(fp10_v)
                  } else {
                    comparison_number(
                      0.6 * (1 + s.top.to_double() / s.bottom.to_double()),
                    )
                  }) +
                  " V",
                ),
              ]),
              td([net("SW\{i}"), net("FB\{i}")]),
              td([
                net("PG\{i}"),
                button(on_click=emit(PickT1("TP_OUT\{i}")), "TP_OUT\{i}"),
              ]),
            ])
          }),
        ),
      ]),
      h3("Local bypass · projected spans"),
      p(
        "Nearest same-rail shunt capacitor by pad centre. Select a capacitor to locate it. The XY span excludes barrel depth and plane spreading.",
      ),
      ..["U20", "U21", "U22", "U23"].map(id => {
        let spans = @opt.bypass_spans(
          parts,
          id,
          review=["O", "P", "Q"].contains(m.rev),
        )
        let worst = spans.fold(init=0.0, fn(v, s) { v.max(s.2) })
        details([
          summary(
            "\{id} · \{spans.length()} supply pins · max \{comparison_number(worst)} mm",
          ),
          div(
            class="t1-quick",
            spans.map(s => {
              button(
                on_click=emit(PickT1(s.1)),
                "\{id}.\{s.0} → \{s.1} · \{comparison_number(s.2)} mm",
              )
            }),
          ),
        ])
      }),
      div(
        class="t1-loads",
        [
          "SOM", "Each G474", "ESP32-S3", "IMU + logic I/O", "Each CAN PHY", "Host LDO input",
          "USB port", "FP10 · core", "FP18 · AUX", "FP33 · I/O", "Per-stage efficiency",
        ].mapi((i, name) => {
          label([
            span(name),
            input(
              value=m.loads[i],
              inputmode="numeric",
              on_input=emit.map(s => LoadT1(i, s)),
            ),
            code(if i == 10 { "%" } else { "mA" }),
          ])
        }),
      ),
      button(on_click=emit(SetT1("mode", "reset")), "Restore allocations"),
    ],
  )
}

///|
fn t1_compare_d(
  emit : @rabbita.Emit[T1Msg],
  m : T1Desk,
  boards : Array[T1Layout],
  reports : Array[T1Measured],
  changes~ : T1Change? = None,
  returns~ : T1Returns? = None,
  fabrication~ : T1Fab? = None,
  standard~ : T1Standard? = None,
) -> Html {
  let a = reports.map(r => r.metrics.area.to_double())
  fn saving(i : Int32) -> String {
    comparison_number((1.0 - a[2] / a[i]) * 100) + "%"
  }
  fn line(label : String, metric : (T1Measured) -> Double) -> Html {
    tr([td(label), ..reports.map(r => td(comparison_number(metric(r))))])
  }
  let last = boards.length() - 1
  let revisions = [
    "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q",
  ][:boards.length()].to_owned()
  let back = boards[boards.length() - 1].parts
    .filter(p => @opt.rear(p))
    .length()
  section(class="t1-scroll t1-compare", [
    if changes is Some(delta) && standard is Some(s) {
      if ["L", "M", "N", "O", "P", "Q"].contains(m.rev) && s.pdn is Some(study) {
        t1_l_heading(emit, study)
      } else if m.rev == "K" {
        t1_k_heading(s)
      } else if m.rev == "J" {
        t1_j_heading(s, delta)
      } else {
        t1_i_heading(s, delta)
      }
    } else if changes is Some(delta) && fabrication is Some(fab) {
      t1_h_heading(fab, delta)
    } else if changes is Some(delta) && m.rev == "G" {
      t1_g_heading(delta, reports[last - 1].metrics, reports[last].metrics)
    } else if changes is Some(delta) && m.rev == "F" {
      t1_f_heading(delta)
    } else if changes is Some(delta) {
      t1_e_heading(delta)
    } else {
      div(class="t1-compare-title", [
        h2("Rev D · \{saving(1)} smaller than C"),
        code("\{saving(0)} smaller than B · same scale"),
      ])
    },
    div(
      class=if m.rev == "Q" {
        "t1-quad t1-six t1-seven t1-nine t1-ten t1-eleven t1-twelve t1-thirteen t1-fourteen t1-fifteen t1-sixteen"
      } else if m.rev == "P" {
        "t1-quad t1-six t1-seven t1-nine t1-ten t1-eleven t1-twelve t1-thirteen t1-fourteen t1-fifteen"
      } else if m.rev == "O" {
        "t1-quad t1-six t1-seven t1-nine t1-ten t1-eleven t1-twelve t1-thirteen t1-fourteen"
      } else if m.rev == "N" {
        "t1-quad t1-six t1-seven t1-nine t1-ten t1-eleven t1-twelve t1-thirteen"
      } else if m.rev == "M" {
        "t1-quad t1-six t1-seven t1-nine t1-ten t1-eleven t1-twelve"
      } else if m.rev == "L" {
        "t1-quad t1-six t1-seven t1-nine t1-ten t1-eleven"
      } else if m.rev == "K" {
        "t1-quad t1-six t1-seven t1-nine t1-ten"
      } else if m.rev == "J" {
        "t1-quad t1-six t1-seven t1-nine"
      } else if m.rev == "I" {
        "t1-quad t1-six t1-seven t1-eight"
      } else if m.rev == "H" {
        "t1-quad t1-six t1-seven"
      } else if m.rev == "G" {
        "t1-quad t1-six"
      } else if m.rev == "F" {
        "t1-quad t1-five"
      } else if changes is Some(_) {
        "t1-quad"
      } else {
        "t1-trio"
      },
      (if ["J", "K", "L", "M", "N", "O", "P", "Q"].contains(m.rev) {
        revisions.rev()
      } else {
        revisions
      }).mapi((index, rev) => {
        let i = if ["J", "K", "L", "M", "N", "O", "P", "Q"].contains(m.rev) {
          last - index
        } else {
          index
        }
        t1_minimap(boards[i], rev, m.net, reports[i].coverage)
      }),
    ),
    div(
      class="t1-quick",
      [
        ..(if m.rev == "N" || ["O", "P", "Q"].contains(m.rev) {
          ["FP10", "DAMP0", "FB0", "SW0", "GND", "FP18", "D_P", "RX_P", "TX_P"]
        } else if m.rev == "M" {
          ["FP10", "FB0", "SW0", "GND", "FP18", "D_P", "RX_P", "TX_P"]
        } else if ["K", "L"].contains(m.rev) {
          ["FP10", "FP18", "GND", "D_P", "RX_P", "TX_P", "SSTX_P"]
        } else if m.rev == "J" {
          ["FP10", "FP18", "GND", "IMU_SCK", "BA", "PG2", "TDO"]
        } else if m.rev == "I" {
          ["FP10", "FP18", "GND", "ESP_BOOT", "IMU_CS", "AB", "BA"]
        } else if m.rev == "H" {
          ["FP33", "FP18", "FP10", "GND", "VIO", "IMU_SCK", "AB", "BA"]
        } else if m.rev == "G" {
          ["VIO", "HOST33", "LOGIC33", "RT5", "IMU_CS", "IMU_MOSI", "AB", "BA"]
        } else if m.rev == "F" {
          ["AB", "BA", "IMU_SCK", "IMU_CS", "A_TX", "RX0", "TX5", "RT5"]
        } else {
          ["RX0", "TX5", "IMU_CS", "TICK", "RT5", "FP10", "LOGIC33"]
        }).map(n => t1_switch(emit, "net", n, n, n == m.net)),
        button(
          on_click=emit(SetT1("view", "layout")),
          "Inspect " + m.rev + " →",
        ),
      ],
    ),
    if standard is Some(detail) {
      t1_i_results(emit, detail, boards[last - 1], boards[last], rev=m.rev)
    } else if fabrication is Some(fab) {
      t1_h_results(emit, fab, boards[last - 1], boards[last])
    } else if returns is Some(detail) {
      t1_g_results(emit, m, detail, boards[last - 1], boards[last])
    } else {
      span("")
    },
    if changes is Some(delta) &&
      ["F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q"].contains(
        m.rev,
      ) {
      t1_f_links(
        emit,
        m,
        delta,
        boards[last - 1],
        boards[last],
        reports[last - 1].coverage,
        reports[last].coverage,
      )
    } else {
      span("")
    },
    if changes is Some(delta) {
      t1_can_review(
        emit,
        m,
        delta,
        boards[last - 1],
        boards[last],
        reports[last - 1].coverage,
        reports[last].coverage,
      )
    } else {
      span("")
    },
    table(class="t1-geometry", [
      thead([
        tr([th("Carrier geometry"), ..revisions.map(rev => th("Rev " + rev))]),
      ]),
      tbody([
        tr(
          [
            td("Copper layers"),
            ..revisions.map(rev => td(t1_layers(rev).length().to_string())),
          ],
        ),
        line("Area · mm²", r => r.metrics.area.to_double()),
        line("Tracks · mm", r => r.metrics.total),
        line("CAN logic · mm", r => r.metrics.can_io),
        line("Vias incl. GND", r => r.metrics.vias.to_double()),
        line("Supply traces · mm", r => r.metrics.power),
        line("12 PHY bypass spans · mm", r => r.metrics.decoupling),
        line("Signal vias", r => r.metrics.transitions.to_double()),
        line("Farthest GND barrel · mm", r => r.metrics.largest_gap),
        line("Beyond 2.5 mm", r => r.metrics.remote.to_double()),
        line("Missing GND · mm", r => r.coverage.uncovered_mm),
        line("Missing GND · %", r => {
          100.0 * r.coverage.uncovered_mm / r.coverage.signal_mm
        }),
      ]),
    ]),
    if m.rev == "Q" {
      p(
        "U30 changes to DRL8. CP00 moves next to VIN and GND. The local escape changes, while the FPGA fanout, CAN, IMU and host routes remain in place. Verify startup, PG0 and loop gain at temperature.",
      )
    } else if m.rev == "P" {
      p(
        "Same routing and pads as O. HOLD · verify distributed capacitance, loop gain, inrush and PG0 before release.",
      )
    } else if ["O", "P", "Q"].contains(m.rev) {
      p(
        "Same pads, copper and drill centres as N. Check U30 startup, PG0 timing, effective capacitance and the 980–1050 mV window on hardware.",
      )
    } else if m.rev == "N" {
      p(
        "M drill centres, digital routes and FPGA supply feeds retained. New 0.30 mm DAMP0 link on the rear CFB0 return. Review MLCC bias, damping loss and loop gain on hardware.",
      )
    } else if m.rev == "M" {
      p(
        "Same stack, drill centres and digital routes as L. Review the CFF0 sense branch and SW0 at U30. Validate bias, current limits and loop stability before fabrication.",
      )
    } else if m.rev == "L" {
      p(
        "K and L share all pad and drill centres, stackup and signal routes. Review LP0 lands, capacitor models and the converter loop on hardware.",
      )
    } else if m.rev == "K" {
      p(
        "TP_OUT0 moved to (72.9, 33.7) mm. Check the new USB opening and probe fixture. All nine U23 thermal vias stay in place.",
      )
    } else if m.rev == "J" {
      p(
        "J moves eleven rear bypass capacitors. RF0, RF3, RP22, TP_TDO and TP_PG2 move to the rear. Review the test fixture before assembly. Track lengths include only drawn segments. Some leads now end 105 µm inside the pad.",
      )
    } else if m.rev == "I" {
      p(
        "All placements match H. I removes five duplicate signal segments and reroutes the radio leads. Compare distinct signal lengths in the clearance review.",
      )
    } else if m.rev == "H" {
      p(
        "Placement and all signal routes match G. VIO moves to a local pour. The supply total excludes plane travel. Check IR drop, transient response and the chosen impedance stack before ordering.",
      )
    } else if m.rev == "G" {
      p(
        "TP11 moves to (63.8, 81.0) mm. Update the test fixture. Six CAN bypass capacitors move closer to their transceivers. Connector locations are unchanged from F.",
      )
    } else if m.rev == "F" {
      p(
        "J5 moves 5.2 mm left and 6.4 mm up. Check the IMU cable and clearance above U1. All eight CAN outlets and the SOM sockets keep their coordinates.",
      )
    } else if changes is Some(_) {
      p(
        "E moves both controllers and their clocks to the rear, beside their CAN banks. All eight bus connectors stay fixed. The longer links to the host, IMU and peer controller still need timing checks.",
      )
    } else {
      p(
        "D places \{back} footprints on the rear, including six CAN transceivers. Two STM32G474s, ESP32-S3FN8 and Artix-7 replace four modules. FET3588-C stays socketed.",
      )
    },
    p(
      "The carrier now includes the modules’ support circuitry. Counts exclude tracks inside modules, plane lengths and barrel depth. Ground gaps sample the refilled adjacent layers at ≤ 0.2 mm. These are geometry checks, with no measured impedance or timing.",
    ),
    div(class="t1-quick", [
      button(on_click=emit(SetT1("view", "power")), "Explore power rails"),
      t1_download("compare.json", "Rev " + m.rev + " audit", rev=m.rev),
      t1_download(
        "search.json",
        if ["L", "M", "N", "O", "P", "Q"].contains(m.rev) {
          "FP10 trials"
        } else if ["H", "I", "J", "K"].contains(m.rev) {
          "Fan-out trials"
        } else if m.rev == "G" {
          "Supply cell trials"
        } else {
          "Placement trials"
        },
        rev=m.rev,
      ),
    ]),
  ])
}
