///|
fn t1_pilot(emit : @rabbita.Emit[T1Msg], m : T1Desk) -> Html {
  let s = m.scenario
  fn number(i : Int32) {
    @string.parse_int(s[i]) catch {
      _ => -1
    }
  }
  fn value(i : Int32) {
    @string.parse_double(s[i]) catch {
      _ => -1.0
    }
  }
  fn edit(i : Int32, name : String, unit : String) -> Html {
    label([
      span(name),
      input(
        value=s[i],
        inputmode="decimal",
        on_input=emit.map(v => Scenario(i, v)),
      ),
      code(unit),
    ])
  }
  let ambient = number(3)
  let watts = value(4)
  let theta = value(5)
  section(class="t1-scroll t1-pilot", [
    h2("Prototype checks"),
    p(
      "Design files passed connectivity checks. P1–P4, J3 and controlled impedance still need supplier confirmation. No T1 bench capture is bundled.",
    ),
    div(class="t1-files", [
      t1_download(
        "review.zip",
        "Review package · PCB, drawings, placement and reports",
        rev=m.rev,
      ),
      t1_download(
        "Gerber.zip",
        "Fabrication files · supplier review only",
        rev=m.rev,
      ),
    ]),
    h3("400 Hz · simulated pipeline"),
    p(
      "Each cycle stages the next command while six CAN buses process the current one. Changing a field runs the MoonBit frame checks again.",
    ),
    div(class="t1-loads", [
      edit(0, "UART", "kBd"),
      edit(1, "Processing + jitter", "µs"),
      label([
        span("Inject a fault"),
        select(
          on_change=emit.map(v => Scenario(2, v)),
          [
            ("none", "None"),
            ("crc", "Bad CRC"),
            ("duplicate", "Replay"),
            ("lost", "Lost reply"),
            ("skew", "Skew"),
            ("reset", "Reset"),
          ].map(x => option(value=x.0, selected=x.0 == s[2], x.1)),
        ),
      ]),
    ]),
    if @t1.timing(number(0), number(1), s[2]) is Some(t) {
      div(
        class="t1-budget",
        [
          strong(
            class=if t.decision < 0 { "t1-stop" } else { "" },
            match t.decision {
              -2 => "Inhibited · reset"
              -3 => "Inhibited · duplicate sequence"
              -4 => "Inhibited · frame mismatch"
              -5 => "Inhibited · incomplete feedback"
              -6 => "Inhibited · deadline or sync"
              _ => "Model fits the period"
            },
          ),
          ..[
            ("Host + peer + acknowledgement", t.host_us + 2 * t.hop_us),
            ("Longest CAN trunk", t.can_us),
            ("Pipeline + processing", t.pipeline_us),
          ].map(r => {
            div([
              span(r.0),
              code("\{r.1} µs"),
              div(class="t1-meter", [
                span(
                  attrs=attrs([
                    (
                      "style",
                      "width:\{(r.1*100/2500).min(100)}%;background:" +
                      (if r.1 >= 2500 { "#db6340" } else { "#27988a" }),
                    ),
                  ]),
                  "",
                ),
              ]),
            ])
          }),
          code(
            "\{2500-t.pipeline_us} µs slack · sequential \{t.serial_us} µs",
          ),
        ],
      )
    } else {
      p("Enter 100–4000 kBd and 0–10000 µs in whole numbers.")
    },
    h3("Rev B · shared software loopback"),
    if m.report is Some(r) {
      p(
        "\{r.ticks} ticks · \{r.deadline_misses} deadline misses · \{r.protocol_errors} protocol errors. Peak release delay \{pi_round3(r.max_release_delay_us)} µs. Physical timing is unverified.",
      )
    } else {
      p("Host timing report unavailable. Reload to retry.")
    },
    div(class="t1-files", [
      t1_download("host.json", "Host run report"),
      t1_download("soak.json", "Accelerated simulation · 1,440,000 cycles"),
      t1_download("M7.zip", "Cortex-M7 object and virtual CPU self-test"),
    ]),
    details([
      summary("Check a timing capture"),
      p(
        "Paste a CSV from one session, starting at tick 0. Times are in µs. Use elapsed time for finish_us and decimal feedback masks. The first rejected row stops the check.",
      ),
      code("session,tick,start_us,finish_us,skew_us,a_mask,b_mask,flags"),
      textarea(
        value=m.log,
        rows=5,
        attrs=attrs([("aria-label", "Timing CSV")]),
        on_input=emit.map(v => SetT1("log", v)),
        "",
      ),
      if m.log.trim().is_empty() {
        p("No user capture. Data stays in this tab.")
      } else if m.log.length() > 1000000 {
        p("Use the native checker for captures over 1 MB.")
      } else {
        let r = @t1.capture(m.log)
        if r.first_bad_line > 0 {
          p("Row \{r.first_bad_line} · \{r.fault}. Check the source capture.")
        } else {
          p(
            "User data · \{r.rows} cycles · peak jitter \{r.max_jitter_us} µs · latest finish \{r.max_finish_us} µs. Timing fields only.",
          )
        }
      },
    ]),
    h3("Heat · model"),
    div(class="t1-loads", [
      edit(3, "Ambient", "°C"),
      edit(4, "SOM heat", "W"),
      edit(5, "Total thermal resistance", "K/W"),
    ]),
    if ambient >= 0 &&
      ambient <= 80 &&
      watts > 0 &&
      watts <= 36 &&
      theta > 0 &&
      theta <= 100 &&
      m.budget() is Some(b) {
      let tj = ambient.to_double() + watts * theta
      let u6 = ambient.to_double() + b.switch_w * 182
      div(class="t1-budget", [
        strong("SOM \{pi_round3(tj)} °C · U6 \{pi_round3(u6)} °C"),
        span(
          "For an 80 °C SOM target, the complete cooling path must be ≤ \{pi_round3((80-ambient).to_double()/watts)} K/W.",
        ),
        if tj > 80 || u6 >= 105 || !b.within {
          strong(class="t1-stop", "Review cooling or load allocation")
        } else {
          span("Confirm temperatures on the assembled prototype.")
        },
      ])
    } else {
      p(
        "Check the Power inputs. Use 0–80 °C, 0 < W ≤ 36 and 0 < K/W ≤ 100.",
      )
    },
    h3("USB differential pair · estimate"),
    div(class="t1-loads", [
      edit(6, "Width", "µm"),
      edit(7, "Gap", "µm"),
      edit(8, "Dielectric", "µm"),
      edit(9, "Relative permittivity", "Dk"),
    ]),
    if @t1.usb_ohms(value(6), value(7), value(8), value(9)) is Some(z) {
      div(class="t1-budget", [
        strong(
          "\{pi_round3(z)} Ω · " +
          (if (z - 90).abs() <= 9 {
            "inside nominal band"
          } else {
            "outside 90 Ω ±10%"
          }),
        ),
        span(
          "JLC06161H-3313 · straight section, 35 µm outer copper. Ask for field-solver and coupon results. Edits change the estimate only.",
        ),
      ])
    } else {
      p(
        "Check width (100–300), gap (100–3000), dielectric (70–150) and Dk (3–5).",
      )
    },
    button(on_click=emit(SetT1("pilot", "reset")), "Reset pilot inputs"),
  ])
}
