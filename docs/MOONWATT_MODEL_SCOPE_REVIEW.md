# MoonWatt after v4 · What circuit did we actually solve?

12 December 2026 · examined `f26c428`. [Workspace v4](BOARD_WORKSPACE_V4.md)
records the shipped changes and checks. This review adds observations,
three small reproductions and a proposed sequence. All observations below
describe the v4 baseline. See the [v5 implementation and measurements](BOARD_WORKSPACE_V5.md)
and [current workflow](BOARD_WORKSPACE.md#follow-through-a-resistor) for
the resulting changes.

**First improvement to ship** — let a learner start at a connector, see
where the calculation stops and follow one more passive component to a
known source. Assign each ideal voltage to a physical copper island. Show
the exact path and the assumptions behind any change in the answer.

## Start with a real question

**What sets the voltage on ELF P4 pin 33 if the module draws no current?**

The [derived ELF carrier](MOONWATT_SIMULATION_REVIEW.md#reproduce-with-real-source-evidence)
has SHA-256 `88d1d355e00f98e0229e377a48d6b95bfea8fbecf3a297ea4e008cce1b5ca65d`.
The saved copper groups the lands below. Each resistor joins two groups
only in the electrical model.

```text
G1   P26:1 L26563  ───  P26:17 L26738  ───  R36:1 L49784     assumed 3.3 V
                                             │ R36 20 kΩ ±1%
G2   Q4:1 L65667   ───  R37:2 L74689   ───  R36:2 L49792     NetQ4_1
                           │ R37 1 kΩ ±1%
G3   P4:33 L43249  ───  R37:1 L74681                        GPIO0_B6--GPIO3_C7
```

G1 through G3 are labels for this sketch. Horizontal lines mean membership
in the same copper island. They do not specify trace order. The G1 row
shows three of 110 lands. Neither Q4 nor the module has a behavioral model.

In **Local circuit** enter R37 and R36 and choose **Read circuit**.
**Model R37:1** reports **Floating**. **Model R37:2** reports **3.3 V**.
Both columns are present, but only one island enters each solve. On the
first land R37 ends at NetQ4_1 with an open boundary. On the second land
R36 reaches a suggested 3.3 V source. The catalog DC calculation with
VCC_3V3 at 3.3 V and GND at 0 V gives 3.3 V at both nets.

The useful explanation for R37:1 is *the calculation stops at R37:2.
R36 reaches the supply on the next island. Include R36 to test this.*
A learner should be able to act on that sentence without copying a net
name or inventing a voltage for the midpoint.

### Control experiment

I supplied the two nominal resistors and explicit boundaries to the
[existing MoonBit solver](../electrical.mbt). Q4 and the module draw no
current. The last row substitutes an ideal sink for the unloaded module.
Each row starts from the same original model.

| Change | G2 | G3 | Current magnitude through R36 |
|---|---:|---:|---:|
| None | 3.3 V | 3.3 V | ≈ 0 µA |
| Remove R36 | Floating | Floating | Branch absent |
| Remove R37 | 3.3 V | No remaining modeled branch | ≈ 0 µA |
| Fix G3 at 0 V | 0.157143 V | 0 V | 157.143 µA |

The final row follows from 3.3 V across 21 kΩ. It is a useful check
because both resistor values now matter. All values are predictions under
the stated assumptions. The physical voltage and pin configuration remain
unknown.

**Portable reproduction.** Import [two-hop.kicad_pcb](examples/two-hop.kicad_pcb)
in **Copper & continuity**. Read R602 alongside R601. Model R602:1
and R602:2. OUT and MID reproduce the two readings above without an ELF
file. The simple fixture has an unloaded test point and header.

## Two different drawings currently produce the same answer

Import each of these synthetic inputs separately. Read R501 and R502.
Check the supply in **Copper & continuity**, then model R501:2 at TAP.
Leave R501 at its suggested 3.3 V and enter 0 for **R502 far pad**.

| Input | Supply islands | v4 result | Consistent physical model |
|---|---:|---:|---|
| [Shared supply](examples/tap-shared.kicad_pcb) | 1 | 2.2 V, solved | Both ends are on one island. Flag incompatible ideal sources and identify R501:1 and R502:2. |
| [Split supply](examples/tap-split.kicad_pcb) | 2 | 2.2 V, solved | 2.2 V is consistent when the two isolated ends are explicitly driven at 3.3 V and 0 V. |

The files differ by one segment. All assignments and values are unchanged.
The [neighborhood reader](../pcb/neighborhood.mbt) supplies the far pad's
span and assignment. The [local calculation](../main/pcb_node.mbt) gives
each far end a separate solver node. This is consistent with v4's stated
independent-terminal exercise. The shared example exposes the limit of
using that exercise to explain an actual board.

**Design rule.** Resolve far-pad membership from saved copper before
sharing an electrical boundary. Keep the exact land as the selection and
the island as the electrical node. Combine equal ideal drives once. Send
conflicting drives on the same node to the existing solver's conflict
check. An unexpanded or ambiguous far end stays unresolved. Preserve the
independent-terminal calculation for older trials and explicitly detached
experiments. A matching net name alone cannot join two islands.

## What the user has to reconcile today

| Task | Observed in v4 | Remove this manual step |
|---|---|---|
| Move from 3D to PCB | The [lab link](../main/pcb_study.mbt) carries the reference and pin. The supply, edits and jumpers stay in the lab. | Offer a side-by-side list of assumptions. Transfer only explicitly selected edits with a unique verified binding. |
| Compare nearby nodes | The [probe action](../main/pcb_inspector_update.mbt) replaces settings on a different pad. In the portable example, returning to R602:1 left zero of two draft fields. | Keep one draft per source and probe, or offer to keep a changed trial before replacing it. Preserve explicit Reset. |
| Continue a saved study | Both [RC trials](examples/rc-step.case.json) reproduce. In a clean study, rerunning alone leaves zero current experiments for export. Restoring the last view gives one. Editing its explanation and keeping it still exports one. | Offer **Continue from this case** next to the existing session-only export. Preserve the two historical results and add the edited result with its parent. |
| Compare a prediction with a bench observation | [Photo measurement notes](../pcb/photo_reconstruct.mbt) stay outside connectivity. [Node trials](../main/pcb_node_case.mbt) summarize predictions and explanations. | Attach an optional observation to a trial, with probe and reference lands, units, operating conditions and uncertainty. Show the difference and missing context. Keep observations separate from ideal sources and copper. |

The original case file remains intact. The [historical journal](../main/pcb_handoff.mbt)
and [current export](../main/pcb_trial.mbt) have different purposes.
Continuing a study should be an explicit choice. Do not auto-merge across
different source hashes, turn imported answers into fresh results or
silently discard prior evidence at the 12-trial session limit.

### P26 is a useful coverage check

The same JS probe expanded all 40 pins in the derived board. The saved
geometry returned connected status for all 40. This describes connectivity
on their respective nets. The local DC answers fell into three groups.

| Pins | Count | Default local result | What the interface should explain |
|---|---:|---|---|
| 3, 5, 19, 21, 23, 24, 27, 28 | 8 | 3.3 V | One modeled branch reaches an assumed source. Identify the resistor and unloaded devices. |
| Eight grounds, two VCC_3V3, two VCC_5V | 12 | Floating | The probe itself has no fixed voltage in this model. Offer to assign a reference or source to its verified island. |
| Remaining signal pins, including 8 and 10 | 20 | No supported passive branches | Show the connected lands and the missing device or external load. Preserve the unknown voltage. |

In particular P26:6 belongs to a 508-land GND island. The catalog fixes
GND at 0 V. The local result says Floating because only far ends can be
driven. The correct next action is to ask which island is the reference.
A label alone cannot establish an applied voltage.

## Performance and repeated work

I measured compact JSON in UTF-8 on the JS target, before the browser
message wrapper. On the same carrier a fresh workspace selected GND,
all layers, offsets 563451 → 733418, with route deferral enabled.

| Payload | Bytes |
|---|---:|
| Complete selection | 17,185,134 |
| Base copper SVG field, including JSON quoting | 16,571,287 |
| Contact report | 487,319 |
| Deferred schematic data | 120,959 |
| Route | 5,436 |
| P26 neighborhood with zero / one / eight GND pins expanded | 19,280 / 159,811 / 1,143,522 |
| One unedited P26:6 trial | 352,663 |

The base drawing accounts for 96.4% of this first selection. The eight
ground pins repeat membership in the same island. The trial has 142
passive rows and 366 omitted lands. Identical before and after objects
each serialize to 176,105 bytes. These measurements describe serialized
objects. They do not measure retained browser memory or paint time.

Keep the full drawing available for export. Try showing the chosen path
and a local viewport first. Reference repeated island evidence once. Store
an unchanged baseline once per study and keep its digest alongside edits.
Use the [paired browser procedure](BOARD_WORKSPACE_V4.md#profile-and-reproduction)
before claiming faster interaction. V4 reduced native serialization costs
but showed no browser speedup. Separate cold import, worker time, parsing,
view update and first visible path before choosing the next optimization.

## Proposed order and exit checks

1. **Explain the boundary.** Show the selected land, included islands,
   applied drives, omitted devices and first unresolved branch together.
   Recheck all 40 P26 pins. Each answer should explain what is known
   and offer a specific next action where one is available.
2. **Expand one passive at a time.** Reuse the contact graph, source spans
   and linear solver. Reproduce the four R36/R37 controls and the renamed
   fixture. Only the shared-supply example must reject the conflicting
   drives. Retain the v4 divider, cut and 100 ns controls.
3. **Continue an investigation.** Switch probes and back without losing
   the draft. Reopen the RC case, keep a third trial and hand it to a
   second person. They should be able to distinguish the two historical
   results from the edit, rerun all three and identify a mismatched board.
4. **Compare with evidence.** Make a manual observation optional. A
   synthetic reading with missing reference or different drive conditions
   must stay incomparable. A comparable reading may show a residual.
   Neither case changes a connection, solver input or manufacturing status.
5. **Reduce drawing and evidence duplication.** Profile the packaged
   browser on the same two E1 destinations. Preserve all 508 reachable
   lands, exact selected lines, full exports and fresh replay. Report cold
   and warm timings separately.

Start with the first two steps together on R37. Defer new catalogs, full
chip emulation, another solver and hardware transport. Keep PRX100's
unresolved markings, S3's unknown internals and ECB's reference-only
role explicit. The [ELF manufacturing hold](ELF_JLCPCB_REPLICA.md) remains.

## How to repeat the checks

Use **Inspect PCB** and the examples above. The native adapter can also
check the source geometry independently of the UI.

```sh
moon build --target native cmd/pcb
pcb=_build/native/debug/build/cmd/pcb/pcb.exe
"$pcb" neighborhood docs/examples/two-hop.kicad_pcb R602 R601
"$pcb" inspect docs/examples/tap-shared.kicad_pcb VCC_3V3 All
"$pcb" inspect docs/examples/tap-split.kicad_pcb VCC_3V3 All
"$pcb" neighborhood _build/elf-replica/elf-carrier-review.kicad_pcb R37 R36
```

The last command requires the local review board. The counts and model
results came from temporary MoonBit whitebox tests of v4 in an isolated
source snapshot. For P26 read the offsets from `Copper::neighborhood`,
pass those offsets as `expanded`, then call `node_solve` with empty
settings for each pin. For trial sizes call `CircuitStudy::node_record`
on P26:6 with just that pin expanded. Measure UTF-8 bytes of compact
`stringify()` output. No physical readings or independent second-operator
results were collected.
