# MoonWatt · from a connector to a testable explanation

12 December 2026 · baseline `f373389`. The [model scope review](MOONWATT_MODEL_SCOPE_REVIEW.md)
records the original behavior, ELF evidence and three portable counterexamples.

| Phase | Deliverable | Exit check |
|---|---|---|
| P0 · Land and node | Resolve an exact pad to its physical island. Expose the assumed drives, omissions and boundary where the model stops. | Explain all 40 P26 probes. Permit an explicit reference on a verified ground island. Reject conflicting drives on shared copper. Keep split copper separate. |
| P1 · Cross a passive | Follow the next island without changing probe. Show the path, currents and affected voltages using the existing MoonBit solver. | R37/R36 and the renamed chain, both removals and ideal sink. Preserve the cut divider and 100 ns controls. Compare lab assumptions before applying any edit. |
| P2 · Keep the investigation | Restore probe drafts and let a reviewer explicitly continue a case. Preserve parentage and the independent v4 calculation. | Reopen two saved RC trials, add a third, export and replay all three. Reject mismatched source bindings. Retain prior evidence across the session history limit. |
| P3 · Observation | Attach an optional manual voltage observation with reference, conditions and uncertainty. | Compare only on a matching reference and declared conditions. Missing information remains visible. No observed value changes a drive, copper or release state. |
| P4 · Drawing and evidence | Avoid repeated island payloads and defer full drawings for large networks. | Compare cold and warm bytes and browser timings. Verify both E1 paths, all 508 reachable lands, original SVG export, land picking and case replay. |

Use MoonBit for evidence, models, user state and tests. Keep the browser
adapter focused on I/O. Verify the packaged build on narrow and wide screens.
Keep the private board, measurements and generated build outputs local.

## What shipped

The [walkthrough](BOARD_WORKSPACE.md#follow-through-a-resistor) works on
either the complete local carrier or the public examples. All five phases
have code and reproducible checks. The [review](MOONWATT_MODEL_SCOPE_REVIEW.md)
describes the old behavior.

```text
KiCad bytes + digest → saved contact geometry → island membership by land
                                                   ↓
3D edits → compare bindings → explicit edit → selected passive branches
                                                   ↓
                                  existing MoonBit solver → prediction
                                                            ↓
manual observation + reference + conditions ────────────→ comparison
                                                            ↓
                 matching source → fresh computation ← saved case
                                         ↓
                            compare, explain, edit again
```

- **P0 · `6bf8d54`, `d96a712`.** A source offset selects a physical pad.
  A verified island supplies the solver node. Names can suggest ideal
  voltages. Only saved contacts establish shared membership. Equal drives
  coalesce. Conflicting drives identify both pads and suppress the reading.
  The shared-supply example rejects 3.3 V and 0 V on one island. The split
  example accepts both and gives 2.2 V. The intact and cut TAP fixtures
  give 2.2 V and 3.3 V respectively.
- **P1 · `d96a712`, `8685106`.** Explicitly follow one branch, retaining
  the probe. On the derived carrier R37:1 starts floating. Including R36
  gives 3.3 V. Removing either branch leaves the probe floating. Fixing
  R37:1 at 0 V gives 0.157143 V at NetQ4_1 and 157.143 µA through each
  resistor. The renamed R602/R601 example agrees. A lab proposal requires
  an explicit action after checking both ends. Jumpers never create copper.
- **P2 · `87d60a4`, `d2cc873`.** Preserve drafts by physical offset for
  this import. Opening a case keeps it historical by default. Continuation
  keeps the original trials separate from the 12 recent session entries.
  A child identifies its parent by the digest of the trial settings and
  source. Switching probes alone leaves the parent unchanged. The original
  independent-terminal model remains available for old trials.
- **P3 · `850f326`.** Record a manual DC voltage with an exact driven
  far pad, uncertainty and declared conditions. At R29:2 a synthetic
  0.600 ± 0.005 V relative to R32:2 yielded +0.002703 V against 0.597297 V.
  A missing reference or changed drive suppresses comparison. Recording
  this value leaves the prediction intact.
- **P4 · `baee4e6`, `d2cc873`.** Defer full copper above 50 lands and
  draw pickable pad centers first. Share repeated island membership in the
  worker response and index components once on first use. Format raw
  evidence only on request. The case v2 envelope stores each distinct
  `copper-dc/1` baseline once under its SHA-256. Identical results reuse
  that reference. Verify and expand references before replay. Keep the
  original envelope for the continuation digest. A digest checks consistency,
  while replay checks the result against the board.

## Reproduce the checks

Run the [portable checks](BOARD_WORKSPACE.md#reproduce-the-checks) first.
With the local derived ELF carrier identified in the review, run the
additional MoonBit check and native profile from the module root.

```sh
MOONWATT_ELF_REVIEW=_build/elf-replica/elf-carrier-review.kicad_pcb \
  moon test --target js main/pcb_elf_scope_wbtest.mbt
moon build --target native cmd/pcb
/usr/bin/time -l _build/native/debug/build/cmd/pcb/pcb.exe route-profile \
  _build/elf-replica/elf-carrier-review.kicad_pcb GND 563451 733418 733659
```

Without the environment variable the private-board test returns immediately.
With it set, the test requires the exact revision and prints the payload
sizes. Of 40 P26 pins, eight give 3.3 V under the suggested assumptions,
12 float and 20 have no supported passive branches. The test also fixes
each probe to 0 V in an independent model. It verifies an explicit R37
lab edit and rejects it on a mismatched source.

| Same carrier, all layers | v4 | v5 |
|---|---:|---:|
| Native first selection, bytes | 17,187,196 | 695,586 |
| Native E1 switches L34408 / L34418, bytes | 5,581 / 6,287 | 5,581 / 6,287 |
| JS P26, zero expanded grounds, bytes | 19,280 | 19,277 |
| JS P26, one expanded ground, bytes | 159,811 | 160,067 |
| JS P26, eight expanded grounds, bytes | 1,143,522 | 160,256 |
| Browser first GND analysis after import, ms | 1,864 | 1,276 |
| Browser median warm switch, ms | 329.5 | 304 |

The native profiler scanned GND once. Each of ten route switches matched
its independent cold control, including the full diagram when requested.
The isolated median was 2 ms with peak resident size 449,200,128 bytes.
A concurrent build run gave 15 ms and 427,900,928 bytes. The [previous
native run](BOARD_WORKSPACE_V4.md#profile-and-reproduction) reported 5 ms
and 447,594,496 bytes. There is no clear memory improvement.

JS sizes use compact UTF-8 JSON before browser wrapping. One unedited
P26:6 trial with the probe expanded took 403,822 bytes in memory when
serialized in full. Its packed experiments and baseline table took 202,457
bytes including the schema, excluding the rest of the case. The browser
still materializes results for editing. This measures serialization only.

The paired local production builds used `f373389` and `baee4e6`. Time
from **Analyze copper** to **Trace path** after import once per build.
Warm each with P26:6 → P18:E1 L34408. Alternate the two E1 lines ten
times per build, reversing build order each round. Wait for the correct
three- or four-region summary and check the endpoint after every switch.
Ranges were 318–362 ms and 293–310 ms. These are end-to-end observations
including automation overhead. A single cold sample cannot establish a
general speedup. Worker, parse and paint time were not measured separately.
Both paths reached 508 of 508 lands. Picking the overview restored L26617.
Both full SVG downloads matched byte for byte at 16,491,481 bytes, including
the export made directly from the overview.

## Verification limits

157 JS tests passed with the private check enabled, plus 69 native PCB
and two native passive tests. The production build, workspace verification,
ELF checks and console comparison passed. The existing generated-SVG
HTML warning and Vite bundle-size warning remain. At 390 and 1280 CSS
pixels the observation and case views fit the page. An empty browser
session reproduced both observation trials and all three continued RC
trials. The two old runs retained their original model. A different board
disabled continuation and replay.

These checks used one operator and synthetic observations. Independent
human review and bench measurements remain outstanding. Q4, module
internals, unknown S3 wiring and disputed markings retain their original
limits. ECB stays a separate reference. No hardware control was introduced.
The [fabrication hold](ELF_JLCPCB_REPLICA.md) remains in effect.
