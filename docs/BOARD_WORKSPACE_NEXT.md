# MoonWatt product review after workspace v2

12 December 2026 · inspected `6c8e579` on `main`. The
[six phases and acceptance results](BOARD_WORKSPACE_V2.md) are the shipped
baseline for these findings. The [implementation and checks](BOARD_WORKSPACE_V3.md)
address the software changes below. The observations in this review describe
the earlier version.

**Product goal.** Pick a physical feature, ask a question about it and see
which evidence supports the answer. Change one condition, check what else
changed, then let someone else reproduce the conclusion. This should work
on an unfamiliar local PCB as well as the ELF example.

**First change to ship.** Show disagreements between hand-drawn paths and
source copper before merging nets. The current reconstruction can put TX
and RX in the same exported net even when both source anchors are known.

## What a reviewer still has to do

| Question | Available today | Work left to the reviewer |
|---|---|---|
| Does the photograph agree with the design? | Local registration, physical marks and source candidates | Compare a manual claim against both source lands and notice contradictions before export |
| Did my edit break this path? | Exact track selection, whole-net status and isolated replay | Read island membership to tell which endpoints lost contact |
| What changed in the new PCB? | Terminal observations and differences in projected artwork | Match a missing stroke to its net, then inspect both boards separately |
| What does this component do here? | One-net diagrams and a pull-up example | Reassemble the adjacent circuit across nets and hold the load constant when comparing values |
| Can I repeat the investigation? | Input digests, selected object, notes and current trials | Retain prior trials, original files, image ledgers and supporting parts research separately |

## 1. Resolve contradictory observations before export

**Reproduced on the original ELF conversion.** In a disposable copy of the
four-mark front photo ledger, keep the source-supported P26:2–4 connection.
Add one deliberately false `manual_visible_trace` from P26:8 to P26:10
using the two marked pixel centres as its endpoints. This tests a data
conflict. No such trace was observed on the board.

| Input | Current result |
|---|---|
| P26:8 and P26:10 | One matching source anchor each, assigned to `UART6--UART9--TX` and `UART6--UART9--RX` respectively |
| Hand-drawn segment | Accepted alongside the source-supported 5 V connection |
| Exported logical netlist | `PHOTO_2` contains both P26 pins 8 and 10. The distinction between the claim and the source is absent from that net. |

[Reconstruction](../pcb/photo_reconstruct.mbt) checks endpoint proximity for
manual traces. Only the source-copper branch requires compatible net
assignments and a witnessed island. Both branches then join the same graph.
The editable JSON keeps the basis. The netlist loses it. A real board may
differ from the design, so deleting the observation would also lose evidence.

**Proposed interaction.** Keep the drawn line. Show the two source spans,
the observed path, and the disagreement together. Offer to inspect the
anchors, correct the trace, or keep it as an unresolved as-built observation.
An ordinary connectivity export must not silently merge disputed groups.
Keep photo-only work possible and distinguish missing evidence from a
contradiction. A source conflict alone cannot prove a short on hardware.

**Acceptance.** The false link stays inspectable after reload. The supported
5 V link survives. The TX/RX merge is absent from ordinary output. Also test
a chain A–B–C with unknown B and conflicting known ends, the same physical
land marked twice, two resolved islands under one label and a photo-only
project. Check the entire proposed connected group before joining it.

## 2. Answer the selected question and show collateral changes

**Try the [three-land example](examples/three-land-branch.kicad_pcb).**
This is a synthetic input for MoonWatt's reader only. Open **Inspect PCB**
and **Import local design**, then analyze SENSE from J1:1 to J1:2.
Choose **Cut one track** at L6. The three 0.4 mm square SMD pads share the
name SENSE on F.Cu. The tracks are 0.1 mm wide. Coordinates are millimetres.

```text
                 J1:3 (2,-2)
                     |
 J1:1 (0,0) ---------+--------- J1:2 (4,0)
             \               /
               \           /
                 (2,3)
```

The horizontal track is one segment from (0,0) to (4,0). The branch from
(2,0) to (2,-2) touches its middle. Two diagonal segments give J1:1 and
J1:2 a second path. Select those endpoints and remove the horizontal
segment in an experiment.

| Scope | Before | After |
|---|---|---|
| Selected pair J1:1 ↔ J1:2 | Connected directly | Still connected via (2,3) |
| J1:3 reachable from J1:1 | Yes | No |
| Entire SENSE net | One island | Two islands |

The [experiment](../pcb/experiment.mbt) correctly reports
`connected → disconnected` for the entire net. The
[prediction result](../main/pcb_study_view.mbt) compares only that status.
The selected endpoints in a [saved trial](../main/pcb_trial.mbt) currently
supply context. The solver receives a net, edit kind and source offset.

**Proposed interaction.** Ask “Will these two lands still connect?” first.
Show the surviving highlighted path or the boundary of each island. Then
list lost lands, new cross-net contacts and any unknown geometry separately.
A surviving path must never hide a short elsewhere. Let the learner compare
two edits without exporting a case between them.

**Acceptance.** A prediction of continued pair connectivity is correct
here. J1:3 is shown as lost. The UART cut still disconnects P26:8 from
P4:21. An unresolved path stays unresolved. Preserve identity when an edit
precedes a pad and shifts its text offset. Test repeated labels, deletions
and a changed input digest. Replay both the selected answer and the
whole-net outcome. Earlier cases should retain their original scoring scope.

## 3. Explain a revision in terms of affected circuits

**Reproduced with a deliberate track deletion on an isolated ELF copy.**
[Revision comparison](../pcb/revision.mbt) found **2,016 unchanged single
lands**, 29 ambiguous terminal groups and one missing bottom copper line.
No single terminal changed. Running the same TX inspection on both inputs
gave the consequence.

| Input | TX islands | P26:8 ↔ P4:21 |
|---|---:|---|
| Original conversion | 1 | 19 witnessed regions |
| Existing cut-segment fixture | 2 | One endpoint per island, no path |

**Proposed interaction.** Lead with “TX lost its path from P26:8 to P4:21”.
Open the exact before and after region, then the underlying plot event.
Keep a link from projected primitives back to all contributing source
objects. Use those objects to identify candidate nets for rechecking.
Compare each revision in its own coordinate and identity context. A CAM-only
difference without a design binding must remain an artwork observation.

**Acceptance.** Detect this break even when every single terminal agrees.
Use a second fixture that splits one straight segment into two touching
segments. Report the artwork change and preserved connectivity. Include
a moved via and changed fill. Ambiguous ownership or unsupported artwork
must lead to an explicit wider check. Never transfer a sign-off by proximity.

## 4. Teach from the local circuit, starting with R81 and R83

**A real example for the next lesson.** Start at P17 pins 15 and 16 on
the [derived ELF carrier](MOONWATT_PRODUCT_REVIEW.md#reproduce-the-baseline).
These observations come from the assigned pads in that file. Each row
describes corresponding parts of two branches. Each transistor remains a
component boundary.

| What to inspect | SCL branch | SDA branch |
|---|---|---|
| Module-side signal | P1:68, R81:2, Q8:2 | P1:58, R83:2, Q9:2, C71:1 |
| Resistor to VCC_3V3 | R81, 10 kΩ | R83, 10 kΩ |
| Pin 1 of the transistor | Q8:1 on VCC_3V3 | Q9:1 on NetC71_2, shared with R84:2 and C71:2 |
| Connector-side signal | P17:15, Q8:3, R82:2, DT13:1 | P17:16, Q9:3, R85:2, DT15:1 |
| Resistor to NetD5_2 | R82, 1.8 kΩ | R85, 1.8 kΩ |

R84 is labeled `1K_1%` and its other pin is on VCC_3V3. C71 is labeled
100 pF. The source puts R81 at L8979, R83 at L14584, R84 at L15411,
Q8 at L17957, Q9 at L28325 and C71 at L35406. These are reference-property
lines for this revision. The extra R84/C71 branch is a useful discovery
question. Pin function, transient response, the voltage on NetD5_2 and
module behavior require additional evidence.

**Proposed interaction.** Expand one component at a time, grouping pins
by their evidenced islands. Collapse shared power rails. Let the user
compare the two branches, see the extra components, then choose a bounded
simulation. Attach the source line, measured observation or stated model
assumption to each answer. Make this work by topology before adding
another board-specific lesson shortcut.

**Control one variable.** The current [DC record](../main/pcb_trial.mbt)
always uses the original resistor at high impedance as its baseline. The
saved R81 trial changed both the resistor and the load. Show the original
and substitute under the same load first.

| Ideal model, 3.3 V | 10 kΩ | 4.7 kΩ |
|---|---:|---:|
| High impedance | 3.3 V, 0 mA | 3.3 V, 0 mA |
| Low sink | 0 V, 0.330 mA | 0 V, 0.702 mA |

The difference at fixed low load is about **0.372 mA**. This is the
isolated resistor calculation. It makes no prediction about Q8 or Q9.
Save the two conditions and results together. Include removal at high
impedance as a floating-node test.

## 5. Remove repeated work in the common path

[Inspect](../pcb/schematic.mbt) rebuilds the contact graph, full schematic
and layer SVG on each endpoint request. On the tested derived GND query
P26:6 → P18:E1 L34418, the compact native JSON was **19,332,784 bytes**
excluding the terminal newline. The main SVG alone was **16,493,601 bytes**.
The four-region route object was 1,906,442 bytes. These are local serialized
sizes. They do not measure browser latency or network traffic.

- Retain the current net graph in the worker keyed by design digest, net
  and geometry settings. Reroute endpoints using that graph. A layer-only
  change affects the drawing. A different source or experiment copy
  invalidates the relevant geometry. Request the full schematic on demand.
- Verify with one cold GND analysis followed by switching between both E1
  lands ten times. Record scan count, response bytes, median time to the
  correct path and peak memory. Aim for one scan and no repeated full-board
  drawing in endpoint-only responses. Keep a cold-run equality check.
- Preserve trials as a short local history with an explicit question, one
  changed condition, expected result and evidence references. Today
  [case export](../main/pcb_handoff.mbt) samples the current state. A second
  trial can replace the first. A reviewer should be able to reopen the
  failed prediction and the corrected one together. Keep raw files local.

## Delivery order

1. **Evidence conflicts.** Start with the two photo cases and the
   three-land branch. Both change what a user can conclude today.
2. **Circuit understanding.** Reuse the endpoint comparison for revision
   impact. Build the R81/R83 explanation and controlled DC comparison
   around those same source objects.
3. **Repeatability and interaction cost.** Retain earlier trials and
   measure endpoint switching before and after worker reuse. Have a
   second person reproduce a result using the matching local inputs.

Defer adding more board catalogs, automatic part approval, photorealistic
detail and a general-purpose simulator until these tasks work on a second
unfamiliar board. Keep the [manufacturing hold](ELF_JLCPCB_REPLICA.md)
separate. These tests concern saved geometry and synthesized examples.
They supply no new hardware measurements or fabrication approval.

### Local reproduction

Build the existing adapter with `moon build --target native cmd/pcb`.
Use the [CLI guide](BOARD_WORKSPACE.md#reproduce-the-checks) with authorized
local files. Keep the full inputs and generated reports outside Git.

| Check | Inputs and command |
|---|---|
| Photo | Copy the registered front ledger. Append the manual TX/RX trace described above at (958,1441) and (940,1441), leaving the original 5 V link intact. Run `pcb reconstruct IMAGE COPY.json ORIGINAL`. Inspect the source matches, accepted links and exported nets. |
| Branch | Use `docs/examples/three-land-branch.kicad_pcb`. Run `pcb inspect BRANCH SENSE All` and pass the direct segment's reported start to `pcb experiment BRANCH segment SENSE 368`. Compare the two pad sets in `result.copy.result.islands`. |
| Revision | Run `pcb revision ORIGINAL CUT`, then `pcb inspect BOARD UART6--UART9--TX All` on each version. The fixture is `mutation-cut-segment.kicad_pcb` from the local ELF investigation. |
| Response size | Run `pcb inspect DERIVED GND All 563451 733659` on the derived board. Count the UTF-8 bytes of the compact output and the decoded top-level SVG separately. |

Original SHA-256 `6251b1e04417970c50053541265ccbd2d7930807e1d9ccd6bdb5454cc1190fce`.
Cut copy SHA-256 `3d8aed379bfe530544b0ed5ad26c10eaeb0143ea19577b3dbba6d978fbab36dc`.
