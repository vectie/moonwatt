///|
fn scope_pick(
  emit : @rabbita.Emit[PcbMsg],
  key : String,
  title : String,
  value : String,
  items : Array[(String, String)],
) -> Html {
  select(
    attrs=attrs([("aria-label", title)]),
    on_change=emit.map(v => Field("scope-" + key, v)),
    items.map(pair => option(value=pair.0, selected=value == pair.0, pair.1)),
  )
}

///|
fn scope_field(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  d : Dial,
  part~ : Bool = false,
) -> Html {
  let name = if part { "Value" } else { d.label }
  label(class="sc-input", [
    span(name),
    input(
      value=lab.edits.get(d.id).unwrap_or(d.value.to_string()),
      inputmode="decimal",
      attrs=attrs([("aria-label", d.label + " (" + d.unit + ")")]),
      on_input=emit.map(v => Field("scope-edit-" + d.id, v)),
    ),
    code(d.unit),
  ])
}

///|
fn scope_hint(d : Dial, lab : ScopeDesk) -> String {
  if d.id.has_prefix("PRX100.R") || d.id == "feedback" {
    return "DC target = reference × (1 + upper / lower). The model omits switching and regulation dynamics."
  }
  if d.bank != "" {
    let mut total = 0.0
    for part in lab.parts {
      if part.bank == d.bank {
        let raw = lab.edits.get(part.id).unwrap_or(part.value.to_string())
        let x = @string.parse_double(raw.trim()) catch {
          _ => return "Check the capacitor values."
        }
        if !x.is_finite() || x < 0 || x > part.high {
          return "Check the capacitor values."
        }
        total += x
      }
    }
    if lab.mode == "rail" {
      return "\{scope_round(total)} µF on this return. Hold the trace, remove a capacitor and compare Rail and Ground rise."
    }
    let tip = match d.id {
      "C9" => "Hold the trace, remove C9 and compare the input swing."
      "C6" => "Step the 1.8 V load to see U1 recover."
      _ => "Compare rail sag before and after a load step."
    }
    return "\{scope_round(total)} µF on \{d.bank}. " + tip
  }
  match d.id {
    "drive" =>
      "Open-circuit voltage for this experiment. It is not a measured value or a supply recommendation."
    "rf" | "lf" =>
      "Watch Supply drop. Compare the fast edge and the steady current plateau."
    "rr" | "lr" =>
      "Watch Ground rise. Rail subtracts this local offset from Pad."
    "L1" => "U3:9 → L1 → 5 V. Increase L1 to reduce current ripple."
    "L2" => "U4:1 / 9 → L2 → 3.3 V. Compare L2 current with U4 SW."
    "C16" | "R21" =>
      "Watch U3 FB at pin 12. R21 injects the switch ramp and C16 couples output ripple."
    "R22" | "R24" =>
      "U3 FB also receives current from R21. Compare U3 FB and the 5 V output."
    "R29" | "R32" =>
      "U4:3 senses the divider. Target ≈ 0.6 × (1 + R29 / R32) V."
    "pass" =>
      "Compare U1 loss and 1.8 V as the pass element runs out of headroom."
    "R" => "Lower R to draw more current and damp oscillation."
    "gate" => "Try 1 V and 5 V. The modeled channel switches at 2 V."
    "esl" =>
      "Series inductance creates a voltage spike when current changes rapidly."
    "esr" => "Compare the instant voltage step with the slower discharge."
    "top" | "bottom" | "ref" =>
      "Target = reference × (1 + upper / lower). Compare FB with Out."
    "C" =>
      "A larger capacitor changes voltage more slowly for the same current."
    "L" =>
      "Inductor current changes at V / L. Compare L current and SW voltage."
    "vf" =>
      "The diode conducts above this forward voltage. Watch SW at turn-off."
    "dcr" | "dcr1" | "dcr2" =>
      "Winding resistance dissipates I²R and damps the circuit."
    "source" | "vin" =>
      "Compare the supply voltage and current during the pulse."
    _ =>
      "Higher channel resistance increases conduction loss at the same current."
  }
}

///|
fn scope_panel(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  busy : Bool,
) -> Html {
  let parts = lab.parts
  let d = parts.filter(x => x.id == lab.part)[0]
  let loads = scope_loads(lab.mode, lab.target)
  let elf = lab.mode == "elf"
  let rail = lab.mode == "rail"
  let rlc = lab.mode == "rlc"
  let fields : Array[Html] = [h3(if rlc { "Gate pulse" } else { "Load step" })]
  if elf {
    fields.push(
      scope_pick(emit, "target", "Stepped rail", lab.target.to_string(), [
        ("0", "P3 · VCC12V_DCIN"),
        ("1", "USB / 5 V rail"),
        ("2", "3.3 V rail"),
        ("3", "1.8 V rail"),
      ]),
    )
    fields.push(scope_field(emit, lab, loads[lab.target]))
  }
  for i, dial in loads {
    if !elf || i >= 4 {
      fields.push(scope_field(emit, lab, dial))
    }
  }
  if elf {
    let others : Array[Html] = [summary("Other rail loads")]
    for i = 0; i < 4; i = i + 1 {
      if i != lab.target {
        others.push(scope_field(emit, lab, loads[i]))
      }
    }
    fields.push(details(others))
  }
  let origin = if rail &&
    (d.bank != "" || d.id.has_prefix("PRX100.R")) &&
    d.id != "extra" {
    "Drawing · " + power_short(d.id) + " · \{d.value} " + d.unit
  } else if rail && d.id == "drive" && d.value == 0 {
    "Unknown · enter assumption"
  } else if elf && @lab.hardware_component(d.id) is Some(c) {
    "ELF · " + c.id + "   " + c.value
  } else if elf && (d.id.has_prefix("hs") || d.id.has_prefix("ls")) {
    "Datasheet typical · \{d.value} \{d.unit}"
  } else {
    "Model default · \{d.value} \{d.unit}"
  }
  aside(
    class="mw-panel ep-panel sc-panel",
    attrs=attrs(if busy { [("inert", "")] } else { [] }),
    [
      div([
        div(class="mw-row", [
          h3("Oscilloscope"),
          desk_btn(
            emit,
            Field("scope-close", ""),
            "Power tree",
            "power",
            disabled=busy,
          ),
        ]),
        if scope_rails.contains(lab.rail) {
          scope_pick(emit, "mode", "Simulation circuit", lab.mode, [
            ("elf", "ELF · Buck → Buck → LDO"),
            ("rail", "Feed and return · " + lab.rail),
            ("rlc", "Lab 01 · MOSFET + RLC"),
            ("boost", "Lab 02 · Boost converter"),
          ])
        } else {
          span("")
        },
        if rail {
          div([
            strong(lab.title),
            p(class="ep-sheet", lab.rail),
            if prx_divider(lab.rail) is Some((a, b, _)) {
              let target = lab.values() catch { _ => Map([]) }
              p(
                "DC target from " +
                a +
                " / " +
                b +
                " · " +
                (if target.get("drive") is Some(v) {
                  scope_round(v).to_string() + " V"
                } else {
                  "check inputs"
                }),
              )
            } else {
              span("")
            },
          ])
        } else {
          span("")
        },
        p(
          class="ep-note",
          if rail {
            "Single rail · assumed source, feed, return and load. Simulated only."
          } else if elf {
            "P5 → U3 / L1 → U4 / L2 → U1"
          } else if rlc {
            "Gate → MOSFET → L → R ∥ C · flyback diode"
          } else {
            "Vin → L → diode → C · low-side MOSFET"
          },
        ),
      ]),
      div([
        h3(if elf { "Component or model" } else { "Component" }),
        scope_pick(
          emit,
          "part",
          "Edit component",
          d.id,
          parts.map(p => {
            (p.id, p.label + (if lab.edits.contains(p.id) { " *" } else { "" }))
          }),
        ),
        scope_field(emit, lab, d, part=true),
        div(class="ep-links", [
          span(origin),
          desk_btn(
            emit,
            Field("scope-edit-" + d.id, d.value.to_string()),
            "Restore",
            "",
            disabled=busy,
          ),
          if d.low == 0 && (d.id.has_prefix("C") || d.bank != "") {
            desk_btn(
              emit,
              Field("scope-edit-" + d.id, "0"),
              "Remove",
              "",
              disabled=busy,
            )
          } else {
            span("")
          },
        ]),
        p(class="ep-note", scope_hint(d, lab)),
        if d.bank != "" && d.id != "extra" {
          desk_btn(
            emit,
            Field("scope-locate", ""),
            "Locate " + d.id + " in power tree",
            "mark",
            disabled=busy,
          )
        } else {
          span("")
        },
      ]),
      if lab.elf_rail {
        div(
          [
            h3("Integrity assumptions"),
            ..lab.study_dials().map(d => scope_field(emit, lab, d)),
            p(
              class="ep-note",
              "Budget defaults to 1% of the nominal rail. Set 0 to omit. Retention scales drawing capacitors. Added ESL uses the XY span of both legs, not routed length.",
            ),
          ],
        )
      } else {
        span("")
      },
      div(fields),
      div([
        details([
          summary("Model assumptions"),
          p(
            if rail {
              "Rail = Pad − Ground rise. Pad is referenced to the source. Cap is total charging current. Source and Return can differ when shunts use different grounds."
            } else if elf {
              "Carrier pad pairs and nominal parts come from ELF 2 V1.2. Each fitted shunt has its own ESR and ESL branch. Copper impedance is omitted. P3 is a load. The core, negotiation and startup are outside this model."
            } else {
              "This is a teaching circuit separate from the ELF carrier."
            },
          ),
          p(
            if rail {
              "One ESR / ESL branch per included marking. Extra capacitance is hypothetical. No converter control, limits, startup or measured impedances. Path loss includes feed and return resistors."
            } else if elf {
              "U3 and U4 use approximate on-time control. U1 uses a pass element with a 0.5 A model ceiling. Parasitics and loads are assumptions. Protection and thermal behavior are omitted."
            } else if rlc {
              "2 V gate threshold. Change R to compare damping. The diode carries current after turn-off."
            } else {
              "500 kHz PWM with feedback. A 1 V reference and 80 / 10 kΩ divider set a 9 V target."
            },
          ),
          p(
            "60 MS/s · 180 µs · simulated only. Changes stay in this experiment.",
          ),
        ]),
      ]),
    ],
  )
}

///|
fn scope_view(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  busy : Bool,
) -> Html {
  let msg = if busy {
    if lab.bench.open {
      "Processing…"
    } else {
      "Solving…"
    }
  } else if lab.error != "" {
    lab.error + (if lab.trace is Some(_) { " Showing last run." } else { "" })
  } else if lab.dirty {
    if lab.trace is Some(_) {
      "Edits pending · showing last run"
    } else {
      "Run to capture samples"
    }
  } else if lab.bench.driven {
    "Model · CSV current replay"
  } else if lab.integrity {
    "AC simulation · 241 points"
  } else if lab.mode == "elf" &&
    lab.trace is Some(t) &&
    (
      t.signals["VCC_5V"].any(x => x > 5.5 || x < 2.8) ||
      t.signals["L1"].any(x => x > 6.6 || x < -2.5) ||
      t.signals["L2"].any(x => x > 6 || x < -4)
    ) {
    "Large excursion · simulation omits protection"
  } else {
    "Simulation · 60 MS/s"
  }
  let bar = div(class="ep-bar sc-tools", [
    desk_btn(
      emit,
      Field("scope-run", ""),
      "Run",
      "",
      primary=true,
      disabled=busy,
    ),
    desk_btn(emit, Field("scope-reset", ""), "Reset", "", disabled=busy),
    if lab.elf_rail {
      desk_btn(
        emit,
        Field("scope-pi", ""),
        if lab.integrity {
          "Waveforms"
        } else {
          "Impedance"
        },
        "",
        active=lab.integrity,
        disabled=busy,
      )
    } else {
      span("")
    },
    if lab.bench.enabled && lab.mode is ("rail" | "elf") {
      desk_btn(
        emit,
        Field("scope-bench-toggle", ""),
        if lab.bench.open {
          "Model"
        } else {
          "Compare CSV"
        },
        "",
        active=lab.bench.window is Some(_),
        disabled=busy,
      )
    } else {
      span("")
    },
    span(
      class=if (lab.dirty || msg.has_prefix("Large excursion")) && !busy {
        "sc-alert"
      } else {
        "ep-note"
      },
      attrs=attrs([("role", "status")]),
      msg,
    ),
    desk_btn(
      emit,
      Field("scope-hold", ""),
      if lab.held is Some(_) {
        "Clear held"
      } else {
        "Hold trace"
      },
      "",
      active=lab.held is Some(_),
      disabled=busy || lab.trace is None,
    ),
    if lab.integrity {
      desk_btn(
        emit,
        Field("scope-report", ""),
        "Report",
        "export",
        disabled=busy || lab.trace is None || lab.dirty,
      )
    } else {
      desk_btn(
        emit,
        Field("scope-csv", ""),
        "CSV",
        "export",
        disabled=busy || lab.trace is None,
      )
    },
  ])
  div(class="mw-study ep-study sc-work", [
    if lab.bench.open && lab.mode is ("rail" | "elf") {
      bench_panel(emit, lab, busy)
    } else {
      scope_panel(emit, lab, busy)
    },
    section(class="sc-stage", [
      bar,
      if lab.trace is Some(trace) {
        if lab.integrity {
          integrity_screen(emit, lab, trace)
        } else {
          scope_screen(emit, lab, trace)
        }
      } else {
        div(
          class="sc-wait",
          if busy {
            "Computing the first capture…"
          } else {
            "Adjust the inputs and run again."
          },
        )
      },
    ]),
  ])
}
