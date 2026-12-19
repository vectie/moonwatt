///|
fn bench_preview(w : @power.WaveWindow) -> Html {
  let dx = w.last_us - w.first_us
  let dy = (w.raw_max - w.raw_min).max(1.0e-9)
  let path = StringBuilder()
  path.write_string("M")
  for point in w.overview {
    let x = ((point.0 - w.first_us) / dx * 800).round().to_int()
    let y = (146.0 - (point.1 - w.raw_min) / dy * 132).round().to_int()
    path.write_string("\{x} \{y} ")
  }
  div(class="sc-overview", [
    @svg.svg(view_box="0 0 800 160", [
      @svg.path(
        d=path.to_string(),
        stroke="#ff90c3",
        stroke_width=3,
        fill="none",
      ),
    ]),
    div(class="mw-row", [
      span("\{scope_text(w.first_us)} µs"),
      span("\{scope_text(w.last_us)} µs"),
    ]),
  ])
}

///|
fn bench_fit(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  run : @power.Replay,
) -> Html {
  let f = run.fit
  let applied = lab.bench.undo is Some(_)
  fn rmse(a : Double, b : Double) -> String {
    "\{scope_text(a*1000)} → \{scope_text(b*1000)} mV"
  }
  div([
    h3(if applied { "Applied to model" } else { "Calibration preview" }),
    strong("\{scope_text(f.drive)} V · \{scope_text(f.rf+f.rr)} mΩ loop"),
    p("Idle · \{scope_text(f.v_idle)} V at \{scope_text(f.idle*1000)} mA"),
    p("Loaded · \{scope_text(f.v_high)} V at \{scope_text(f.high*1000)} mA"),
    p(
      "Feed / return · \{scope_text(f.rf)} / \{scope_text(f.rr)} mΩ. Split kept at the previous ratio.",
    ),
    h3("Replay RMSE"),
    p("Before release · " + rmse(f.before, f.after)),
    p("Release check · " + rmse(f.check_before, f.check_after)),
    if f.check_after > f.check_before || f.after > f.before {
      p(
        class="sc-alert",
        "Fit worsens a comparison. Check timing and repeat under the same load.",
      )
    } else {
      p(
        class="ep-note",
        "Both runs use the same CSV current. The release interval was withheld from the fit.",
      )
    },
    if applied {
      desk_btn(emit, Field("scope-bench-undo", ""), "Undo calibration", "")
    } else {
      desk_btn(
        emit,
        Field("scope-bench-apply", ""),
        "Apply and replay",
        "",
        primary=true,
      )
    },
    p(
      class="ep-note",
      "Only this experiment changes. Run keeps the parameters and returns to a simulated pulse. Export before running, switching probes or resetting.",
    ),
  ])
}

///|
fn bench_comparison(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  w : @power.WaveWindow,
) -> Html {
  let b = lab.bench
  let trace = lab.trace.unwrap()
  let error = @power.waveform_rmse(
    trace.signals[lab.voltage_channel()],
    w.voltage,
    w.offset,
  )
  div([
    h3("Whole CSV record"),
    bench_preview(w),
    p(
      "Min \{scope_text(w.raw_min)} · max \{scope_text(w.raw_max)} · mean \{scope_text(w.raw_mean)} V",
    ),
    p("Peak to peak · \{scope_text((w.raw_max-w.raw_min)*1000)} mV"),
    if w.mean_watts is Some(watts) && w.joules is Some(energy) {
      p(
        "V × I · \{scope_text(watts)} W mean · \{scope_text(energy*1000000)} µJ. Selected branch only.",
      )
    } else {
      span("")
    },
    if error is Some(n) {
      div(class="sc-summary", [
        strong("RMSE · \{scope_text(n*1000)} mV"),
        p(
          "\{scope_text(w.offset.to_double()/60)}–\{scope_text((w.offset+w.voltage.length()-1).to_double()/60)} µs · aligned samples",
        ),
        if w.largest_gap_us > 1.000001 {
          p("Sparse sampling. Fast edges may be missing.")
        } else {
          span("")
        },
      ])
    } else {
      p(
        class="sc-alert",
        "Overview only. Align a shorter segment with at least three samples in the 180 µs window.",
      )
    },
    if lab.mode == "elf" {
      desk_btn(
        emit,
        Field("scope-bench-rail", ""),
        "Switch to single rail for fitting",
        "",
      )
    } else if w.current.is_empty() {
      p(
        class="ep-note",
        "Fit requires a simultaneous current channel in the same load branch.",
      )
    } else if b.driven && b.undo is None {
      p(
        class="ep-note",
        "Replaying CSV current without fitting. Run returns to the model pulse.",
      )
    } else if b.replay is None && error is Some(_) {
      div([
        desk_btn(
          emit,
          Field("scope-bench-fit", ""),
          "Preview calibration",
          "",
          disabled=lab.dirty,
          primary=true,
        ),
        desk_btn(
          emit,
          Field("scope-bench-drive", ""),
          "Replay current without fitting",
          "",
          disabled=lab.dirty,
        ),
      ])
    } else {
      span("")
    },
    desk_btn(
      emit,
      Field("scope-bench-export", ""),
      "Export comparison",
      "export",
      disabled=lab.dirty,
    ),
    p(
      class="ep-note",
      "Keep the original CSV with this JSON report. The model CSV contains simulated results.",
    ),
  ])
}

///|
fn bench_mapping(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  file : WaveFile,
) -> Html {
  let b = lab.bench
  fn picker(
    key : String,
    title : String,
    options : Array[(String, String)],
  ) -> Html {
    label([
      span(class="ep-sheet", title),
      scope_pick(emit, "bench-" + key, title, b.get(key), options),
    ])
  }
  fn entry(key : String, title : String, unit : String) -> Html {
    label(class="sc-input", [
      span(title),
      input(
        value=b.get(key),
        attrs=attrs([("aria-label", title)]),
        on_input=emit.map(v => Field("scope-bench-" + key, v)),
      ),
      code(unit),
    ])
  }
  let columns = Array::makei(file.columns.length(), i => {
    (i.to_string(), file.columns[i])
  })
  div([
    div(class="mw-row", [
      h3("Channel mapping"),
      span(class="ep-sheet", "\{file.count} samples"),
    ]),
    strong(class="sc-file", file.name),
    if file.generated {
      p(class="sc-alert", "Synthetic · excluded from bench evidence")
    } else {
      picker("origin", "Source declaration", [
        ("unverified", "Unverified CSV"),
        ("bench", "Bench · user supplied"),
        ("synthetic", "Synthetic / test"),
      ])
    },
    div(class="sc-pair", [
      picker("time", "Time column", columns),
      picker("time-scale", "Time units", [
        ("1000000", "s"),
        ("1000", "ms"),
        ("1", "µs"),
        ("0.001", "ns"),
      ]),
      picker("voltage", "Rail voltage", columns),
      picker("v-scale", "Voltage units", [("1", "V"), ("0.001", "mV")]),
    ]),
    picker(
      "current",
      "Synchronous current",
      [("-1", "None · voltage only")] + columns,
    ),
    if b.get("current") != "-1" {
      div([
        entry("gain", "CSV units per amp", "/ A"),
        p(
          class="ep-note",
          "A → 1 · mA → 1000 · 100 mV/A clamp, five turns in V → 0.5. Check probe scaling.",
        ),
      ])
    } else {
      span("")
    },
    entry("trigger", "CSV trigger time", "µs"),
    p(
      class="ep-note",
      "This instant aligns to Start. Use signed µs even when the file uses seconds. Use DC-coupled rail voltage.",
    ),
    label([
      span(
        class="ep-sheet",
        "Board, instrument, probe, bandwidth, load and date",
      ),
      input(
        class="sc-notes",
        value=b.get("conditions"),
        attrs=attrs([("aria-label", "Test conditions")]),
        on_input=emit.map(v => Field("scope-bench-conditions", v)),
      ),
    ]),
    desk_btn(
      emit,
      Field("scope-bench-align", ""),
      "Compare waveforms",
      "",
      primary=true,
      disabled=lab.dirty || lab.trace is None,
    ),
    details([summary("File fingerprint"), code(file.sha256)]),
  ])
}

///|
fn bench_panel(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  busy : Bool,
) -> Html {
  let b = lab.bench
  aside(
    class="mw-panel ep-panel sc-panel",
    attrs=attrs(if busy { [("inert", "")] } else { [] }),
    [
      div([
        div(class="mw-row", [
          h3("ELF · Bench"),
          desk_btn(
            emit,
            Field("scope-close", ""),
            "Power tree",
            "power",
            disabled=busy,
          ),
        ]),
        strong(lab.rail + " · " + b.pair.replace(old="|", new=" / ")),
        if b.prior_fit is Some(history) {
          p(
            class="ep-note sc-file",
            "Previous fit · " +
            ps(pg(history, "mapping_and_conditions"), "origin") +
            " · " +
            ps(pg(history, "file"), "name"),
          )
        } else {
          span("")
        },
        if !b.driven {
          div(class="sc-load", [
            input(
              id="scope-wave-file",
              input_type=@html.File,
              accept=".csv,.tsv,.txt",
              attrs=attrs([("aria-label", "Oscilloscope CSV")]),
            ),
            div(class="ep-links", [
              desk_btn(
                emit,
                Field("scope-bench-open", ""),
                "Read CSV",
                "",
                primary=true,
              ),
              if b.file is Some(_) {
                desk_btn(emit, Field("scope-bench-clear", ""), "Clear CSV", "")
              } else if b.pair == "P26:2|P26:6" {
                desk_btn(
                  emit,
                  Field("scope-bench-example", ""),
                  "Synthetic example",
                  "",
                )
              } else {
                span("")
              },
            ]),
          ])
        } else {
          span("")
        },
        if b.error != "" {
          p(class="sc-alert", attrs=attrs([("role", "alert")]), b.error)
        } else {
          span("")
        },
        if b.file is Some(file) && b.window is Some(_) {
          div([
            strong(class="sc-file", file.name),
            p(
              class="ep-note",
              if file.generated || b.get("origin") == "synthetic" {
                "Synthetic · excluded from bench evidence"
              } else if b.get("origin") == "bench" {
                "Bench · user supplied"
              } else {
                "Unverified CSV"
              },
            ),
            if !b.driven {
              desk_btn(emit, Field("scope-bench-remap", ""), "Edit mapping", "")
            } else {
              span("")
            },
          ])
        } else if b.file is None {
          p(
            class="ep-note",
            "Local only · time and voltage, optional current. Up to 500,000 samples. Select P26:2 / P26:6 on VCC_5V for a synthetic example.",
          )
        } else {
          span("")
        },
        details([
          summary("Measurement setup"),
          p(
            "Check revision and ground before connecting a probe. Power from the original P5 supply. A grounded probe clip belongs only on confirmed circuit ground.",
          ),
          p(
            "P26:2 is 5 V and P26:6 is GND on this design. Do not add a load without checking spare current and return ratings.",
          ),
          a(
            href="https://github.com/vectie/moonwatt/blob/main/docs/ELF_BENCH.md",
            target=Blank,
            "ELF wiring and instrument guide ↗",
          ),
          p(
            "For calibration capture one controlled pulse with simultaneous voltage and branch current. Include 40 µs before and 140 µs after the trigger. Start at 40 µs, width 80 µs.",
          ),
          p(
            "The fit estimates an effective source and loop resistance from two settled plateaus. It cannot identify individual traces, ESR or inductance.",
          ),
        ]),
      ]),
      if b.replay is Some(run) {
        bench_fit(emit, lab, run)
      } else {
        span("")
      },
      if b.window is Some(w) && lab.trace is Some(_) {
        bench_comparison(emit, lab, w)
      } else {
        span("")
      },
      if b.file is Some(file) && b.window is None {
        bench_mapping(emit, lab, file)
      } else {
        span("")
      },
    ],
  )
}
