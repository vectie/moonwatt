# MoonWatt · from a land to a reproducible calculation

12 December 2026 · starting at `a057d82`. The [simulation review](MOONWATT_SIMULATION_REVIEW.md)
provides the baseline and counterexamples. Keep all edits in the model,
reuse the MoonBit solver and preserve the distinction between a source
assignment, a physical island, a model assumption and a measurement.

| Phase | Work | Exit check |
|---|---|---|
| 1 · Coverage | One passive reader for the catalog, editor and inspector. Explain every exclusion. | ELF 173 R and 143 C included, 13 DNP excluded. Reject malformed input. Keep PRX100 unresolved values and S3 boundaries explicit. |
| 2 · Local model | Extract branches at a selected physical island. Preview boundaries and omitted devices. Edit values, remove branches and solve. | R29/R32 nominal and both removals, R84 and C71, a renamed divider and a cut with unchanged net labels. |
| 3 · Reasoning | Record the selected columns and pins, model assumptions, prediction and explanation. Rebuild evidence when reopening. | Recover an edited calculation in a clean session, rerun the original and edited values, block mismatched inputs, retain legacy cases. |
| 4 · Time | Select a physical time window, distinguish display refresh from numerical steps, compare against an analytic reference. | A 100 ns RC example converges on refinement. Preserve the 1 ms lesson. |
| 5 · Rendering | Separate path evidence from the heavy drawing. Make context available on demand. | Ten GND switches match the cold witnesses. Measure response size, memory and time to visible path. Preserve export and land picking. |

Run the portable suite and native adapter, repeat the checks on local ELF
data, verify the packaged application on wide and narrow screens and review
the generated interfaces. Keep original designs and build products local.

## How the pieces fit

```text
Catalog marking + edits ──→ passive.mbt ───────────→ lab DC / RC
                                   │                       │
KiCad source → copper contacts → physical land              │
                                   │                       │
                   nearby R/C terminals + boundaries       │
                                   └──────→ electrical.mbt ←┘
                                                  │
                   predictions + explanations ← results
                                 │
                      case v2 + source digest
                                 │
                 reopen same bytes → rebuild → compare
```

The 3D lesson uses catalog assignments. The inspector checks the selected
land against saved geometry before constructing the local model. Both call
the same MoonBit value reader and linear solver. Changes remain in the study.
The browser loads bytes and renders the results. A measured voltage would
need independent hardware evidence.

## Results by phase

1. **Coverage** · `e76e648`, `7068146`. The ELF catalog supplies 173 resistor
   and link models, up from 108, plus 143 capacitors. All 13 remaining R/C
   positions are marked DNP. The 316 included branches and the 13 exclusions
   account for all 329. The panel explains each exclusion and the part editor
   distinguishes the marking from an override. The reader consumes the
   whole token, including tolerance, and distinguishes mΩ from MΩ. PRX100
   had 734 unresolved values at that checkpoint. [Stage 03](STAGE03_POWER.md)
   leaves 478 unresolved and two starred positions excluded. S3 has no assigned two-terminal passive
   models. ECB contributes no inferred values to any of these boards.
2. **Local model** · `1b1058f`. A single island at R29:2 contains R32:1
   and U4:3. With 3.3 V and 0 V ideal far pads and an unloaded U4 input,
   200 kΩ over 44.2 kΩ yields 0.597297 V and 13.514 µA. Independent ±1%
   extremes give 0.587576–0.607144 V. Removing R29 leaves 0 V. Removing
   R32 alone leaves 3.3 V. At Q9:1, R84:2 and C71:2 share copper. With
   R84 fed by 3.3 V and no load, the DC result is 3.3 V. No C71 ground
   or Q9 behavior was inferred. On the portable TAP fixture a cut isolates
   R502 and changes the R501:2 result from 2.2 V to 3.3 V.
3. **Replay** · `f3b9e0d`, `7068146`. In a fresh browser session the saved
   ELF case stayed historical both without a design and with the unrelated
   RC example. Reimporting the matching board enabled both reruns. The
   original and the 44.2 kΩ R29 substitution reproduced 0.597297 V and
   1.65 V respectively. The selected columns, probe, override and explanation
   returned without retyping. Legacy selection and isolated DC trials remain
   covered. The [public example](examples/rc-step.case.json) contains only
   synthetic data. Both trials also reproduced after a clean reload.
   This was a same-operator test. Independent human review remains open.
4. **Time scales** · `23cc29a`. For the 1 kΩ and 100 pF fixture the
   analytic voltage at τ is 2.085998 V. Backward Euler gives 1.65 V,
   2.027707 V and 2.079953 V at steps of 100 ns, 10 ns and 1 ns.
   Changing the observation window preserves the result at τ. The lab
   retains its original 1 ms default and resets samples when the time
   scale changes. The packaged example and comparison page fit 390 and
   1280 CSS pixels without horizontal page overflow.
5. **Rendering** · `1f353e0`. Large nets return a numbered path first.
   A context request restores the drawing from the prepared graph and
   preserves the trial. Small nets and the default native inspection still
   include drawings. Late results for a different land are discarded.

## Profile and reproduction

Use the [workspace checks](BOARD_WORKSPACE.md#reproduce-the-checks) and
the derived carrier identified in the [baseline review](MOONWATT_SIMULATION_REVIEW.md#reproduce-with-real-source-evidence).
After building the native adapter, run the following from the module root.

```sh
/usr/bin/time -l _build/native/debug/build/cmd/pcb/pcb.exe route-profile \
  _build/elf-replica/elf-carrier-review.kicad_pcb GND 563451 733418 733659
```

| Quantity | [v3](BOARD_WORKSPACE_V3.md) | v4 |
|---|---:|---:|
| First response, bytes | 19,082,817 | 17,187,196 |
| Switch to E1 at L34408, bytes | 1,901,202 | 5,581 |
| Switch to E1 at L34418, bytes | 1,906,587 | 6,287 |
| Native median with serialization, 10 switches | 121 ms | 5 ms |
| Peak native resident bytes including cold controls | 490,225,664 | 447,594,496 |
| Browser median to visible path summary, 10 switches | 349.5 ms | 359 ms |

The workspace scanned GND once. All ten warm routes matched independent
cold results except for the deliberately deferred SVG. Requested full routes
then matched including SVG. P26:6 reached all 508 lands. The two physical
P18:E1 destinations took three and four regions respectively.

For the browser comparison, build the baseline at `a057d82` and current
release separately. Open the same carrier, analyze GND on all layers, choose
P26:6 L26617 and warm each with L34408. Alternate L34418 and L34408 ten
times per build, reversing build order each round. Time from invoking
**Trace path** until the expected three- or four-region summary becomes
visible. Check the destination line after every switch. The ranges were
340–365 ms and 331–429 ms, including automation overhead. A separate
v4 run waiting for both the destination and **Draw path context** had a
426 ms median. These runs show a large payload reduction and no demonstrated
browser speedup. The initial report and base drawing still dominate bytes.
Browser memory was not profiled.

## Scope and delivery

The JS suite passed 147 tests. Native checks passed 68 PCB and two passive
tests. The release build, interface generation, formatting, portable checks,
full local ELF checks and two-layer console comparison passed. Generated
interfaces add passive metadata and a default-off route deferral option.
The existing generated-SVG HTML warning and Vite chunk-size warning remain.

Use a two-pad R or C with a numeric reference for a local passive branch.
Each far terminal has an independent boundary. A blank leaves it open.
Uncertain contacts block a definitive solve. An unmodeled device pin is
listed as unloaded. RC comparison requires one positive resistor and one
grounded capacitor with the stated initial condition. The inspector does
not infer internal chip behavior, measure an assembly or authorize a
fabrication order. The [engineering hold](ELF_JLCPCB_REPLICA.md) remains.
