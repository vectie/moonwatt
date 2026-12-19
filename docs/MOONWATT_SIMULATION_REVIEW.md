# MoonWatt after v3 · Which parts actually entered the calculation?

12 December 2026 · historical review of [workspace v3](BOARD_WORKSPACE_V3.md)
at `ef0e23b`. Observations and original counts below describe that revision.
See [the five implementation phases and measured results](BOARD_WORKSPACE_V4.md)
for current coverage, the circuit editor, case replay and rendering costs.

**Start with one question.** I can follow the copper to U4 pin 3. Why does
MoonWatt show no voltage there, and which parts would I need to understand
to predict it? A useful answer should show the path, the circuit assumed by
the calculation, the missing models and one experiment that tests the answer.

## The highest priority finding

The default ELF lab omits **65 of 173 resistors marked for assembly**
(37.6%). All 65 have values ending in `_1%`. Each reference and raw value
matched one row in the derived ELF manufacturing review. All 65 rows carry
a 1% specification. Its `assemble` flag records intended population. The
physical build and purchasing identity remain unverified.

| ELF catalog positions | Two assigned pins | Marked DNP | Marked for assembly | In default calculation |
|---|---:|---:|---:|---:|
| Resistors and links | 183 | 10 | 173 | 108 |
| Capacitors | 146 | 3 | 143 | 143 |

The [value reader](../electrical.mbt) and the [isolated pull-up tool](../main/pcb_trial.mbt)
use the same parser. When parsing fails, the lab leaves the branch out
before calling the solver. The [lab panel](../main/hardware_view.mbt)
shows counts and a general exclusion note. The user cannot tell whether a
missing reading came from an omitted resistor or an electrically floating
node. Zero solver issues only describes the branches supplied.

| Input to the resistor reader | Observed at this revision | Desired handling |
|---|---|---|
| `1K_1%`, `44.2K_1%`, `2.2Ω_1%` | All absent | Preserve raw text and parse nominal value and tolerance separately |
| `4K7`, `4K7K2` | Both return 4,700 Ω | Accept the first and identify the second as malformed |
| `1m`, `1M` | Both return 1,000,000 Ω | Preserve case and require an explicit convention for ambiguous input |
| `1mΩ`, `1MΩ` | Both absent | Distinguish explicit milli and mega units |
| `0R_DNP` | Absent | Keep the population decision separate from nominal resistance |

## Reproduce with real source evidence

On the [derived carrier](ELF_JLCPCB_REPLICA.md) open **Local circuit**
and compare R29 with R32. The same check is available through
`pcb neighborhood BOARD R29 R32`. The board and review share SHA-256
`88d1d355e00f98e0229e377a48d6b95bfea8fbecf3a297ea4e008cce1b5ca65d`.

```text
VCC_3V3 ── R29 200K_1% ──┬── R32 44.2K_1% ── GND
                         │
                     NetR29_2
                         │
                      U4 pin 3
```

R29:2 at L76283, R32:1 at L76587 and U4:3 at L19028 share a modeled
copper island. R29:1 and R32:2 have the rail assignments shown. **For
the calculation only**, fix the rails to 3.3 V and 0 V, and give U4:3
no load. This is an ideal passive divider. It cannot establish U4's
behavior or the voltage on an assembled board.

| In-memory test on the catalog | Passive models | Solver issues | NetR29_2 | NetC71_2 |
|---|---:|---:|---:|---:|
| Original values | 251 | 0 | Unavailable | Unavailable |
| Only R29, R32, R84 written as 200K, 44.2K, 1K | 254 | 0 | 0.597297 V | 3.3 V |
| Nominal values for the 65 matched rows | 316 | 0 | 0.597297 V | 3.3 V |

The nominal result follows from `3.3 × 44.2 / (200 + 44.2)`. Independently
varying the two resistors by ±1% gives 0.587576 to 0.607144 V with the
same ideal rails. In a separate two-resistor run, removing R29 yields 0 V
and removing R32 yields 3.3 V. These give three distinct predictions for
one circuit and a way to check whether the model actually included both parts.

The previous R81/R83 lesson exposes the same problem. The derived board
places R84:2, Q9:1 and C71:2 on one island. C71 enters the lab as 100 pF.
R84 is visible in the layout and omitted by the parser. The 3.3 V control
above assumes an unloaded node, an open capacitor at DC and no Q9 model.

## What to change, in order

| Priority | User-facing change | Acceptance test |
|---|---|---|
| 1 · Explain model coverage | Every passive position has an inclusion or exclusion reason. Share the value reader across the lab and inspector. Show source text, nominal value, tolerance, population and overrides separately. | Account for all 329 ELF R/C positions. Resolve 173 resistors and 143 capacitors, exclude 13 DNP positions, and identify invalid input. Distinguish missing values, disconnected copper, floating nodes and excluded semiconductor behavior. |
| 2 · Solve the circuit being inspected | Select a node in **Local circuit**. Preview a small circuit built from its witnessed islands, supported passives and explicit boundary conditions. Show the omitted device pins. Reuse the MoonBit solver. | Reproduce the divider and both removal cases from the source. Cut one branch in a copy. An identical net label must never reconnect the cut. Try a second, renamed divider without ELF shortcuts. |
| 3 · Save the reasoning | Extend the existing case with selected columns, expanded pins, source and model identities, applied boundaries, omissions and a learner's explanation. Show what changed on reopen. | A second operator can recover the R29/R32 question without retyping the references, distinguish the original and edited cases and explain a missing result. A changed input keeps the old result historical. Preserve v1/v2 replay. |
| 4 · Teach time scales | Let the learner select a time window and see the integration step. Separate simulated time from UI refresh. | On a **synthetic** 1 kΩ / 100 pF step, compare the curve with the analytic response and show convergence under step refinement. Preserve the slower existing RC lesson. |
| 5 · Send less drawing data | Retain unchanged geometry in the renderer and send the path and evidence separately. Draw the local context on demand. | Repeat the ten E1 switches. Compare witness equality, bytes, peak memory and browser time to a visible path. Preserve exact land selection and the full export. |

[Current case export](../main/pcb_handoff.mbt) stores endpoints and trials.
[Local circuit navigation](../main/pcb_circuit.mbt) keeps the two references,
expanded pins and back stack in session state. The existing isolated DC
tool models one resistor to a fixed rail. Connecting those pieces would
remove manual transcription between the two workspaces.

**Time resolution.** The [lab step](../main/hardware_model.mbt) is 1 ms.
For a synthetic grounded 100 pF capacitor fed through 1 kΩ, the time
constant is 100 ns. One lab step spans 10,000 time constants. Starting
at zero, the solver gives 3.29967 V on the first 1 ms step for a 3.3 V
input. At a step of 100 ns it gives 1.65 V, while the analytic voltage
at 100 ns is about 2.086 V. A single step per time constant is still
coarse. This fixture deliberately uses different boundaries from C71 on ELF.

**Rendering cost.** For `pcb inspect BOARD GND All 563451 733659`, the
route JSON was 1,906,442 bytes. The decoded route SVG alone was 1,892,076
bytes. The four steps serialized to 2,373 bytes. These are local byte
counts with different escaping. Browser latency needs separate measurement.
Reuse the existing graph and profile the drawing before changing the solver.

## Different boards need different evidence

Run the same two-assigned-pin inventory separately on each catalog. On
PRX100, 5 of 451 resistor positions and 5 of 293 capacitor positions
entered the model at this earlier checkpoint. All 734 exclusions then carried
`Value unresolved`. [Stage 03](STAGE03_POWER.md) adds 10 divider resistors and
244 usable capacitor markings. Two starred positions remain excluded. The
[importer](../scripts/import-prx100.mbtx) distinguishes source pin and
net records from missing values. Prioritize retrieving local source
values for the selected branch. The S3 photo model has no eligible
two-pin R/C records. Keep its header lessons and unknown internals explicit.
ECB remains a separate reference. No values transfer between boards.

Defer new board catalogs, broad semiconductor emulation and a second
simulation engine. Start by making a missing branch visible and
reproducible. Keep the existing manufacturing hold and read-only scope.

## Small repeatable check

The following probe ran on both JS and native. Save as
`coverage_probe_test.mbt` in the module root and run
`moon test --target js coverage_probe_test.mbt` or its native equivalent.
It prints current coverage without making the known omission a test
requirement. The catalog check needs no private PCB or manufacturing files.

```mbt
///|
test "audit the nominal ELF divider without changing the source" {
  let original = @moonwatt.hardware_electrical_parts([])
  let candidates = @moonwatt.elf_components().filter(c => {
    c.kind == "resistor" &&
    !c.id.has_prefix("CORE.") &&
    c.pins.length() == 2 &&
    c.pins.all(p => p.net != "")
  })
  let missing = candidates.filter(c => !original.any(p => p.id == c.id))
  let tagged = missing.filter(c => c.value.has_suffix("_1%"))
  println(
    "R positions \{candidates.length()}, absent \{missing.length()}, tolerance suffix \{tagged.length()}",
  )
  let supply : Array[@moonwatt.NetReading] = [
    { net: "VCC_3V3", volts: Some(3.3), },
    { net: "GND", volts: Some(0.0), },
  ]
  let control = @moonwatt.hardware_electrical_parts([
    { id: "R29", enabled: true, value: "200K", },
    { id: "R32", enabled: true, value: "44.2K", },
    { id: "R84", enabled: true, value: "1K", },
  ])
  for parts in [original, control] {
    let result = @moonwatt.solve_electrical(parts, supply, [], 0.0)
    println("\{parts.length()} models, \{result.issues.length()} issues")
    for net in ["NetR29_2", "NetC71_2"] {
      match @moonwatt.net_voltage(result.nets, net) {
        Some(v) => println("\{net} = \{v} V")
        None => println("\{net} unavailable")
      }
    }
  }
}
```
