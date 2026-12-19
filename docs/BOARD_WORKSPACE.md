# MoonWatt board workspace

The unit of work is a question about an exact board revision. The inspector runs
locally. The lab uses a separate educational catalog. Nothing in this workflow
connects to hardware, orders parts, waives findings or releases fabrication files.

Open [T1 Rev C](T1_REV_C.md) from the library to compare it with
[Rev B](T1_COMPUTE.md). Compare shows the same net at a common scale. Try
RX0 and SLEW, then switch revisions to inspect the full design. Green
markers indicate the nearest through-ground contacts. The optimizer ranks
the routed candidates locally. Only the selected Rev C has a review package.
Try U12 pin 6, switch between Copper and Circuit and find both ankle
ports and the unpopulated R32 termination. The Power tab uses editable current
allocations. Select Pilot to inject frame faults, check a timing CSV, and
compare the thermal and USB estimates with the actual desktop timing report.
The review package includes the refilled KiCad project, supplier files and checks.

### T1 copper drawings

Open **Net map** for one layer at a time. The origin is the top-left corner
of the carrier, in millimetres, with Y increasing down the page. All layers
use the same front projection. For example, open
`/?source=t1&view=nets&layer=B.Cu`
for bottom copper. In2.Cu shows the SOM12 and CTRL12 pours. Read the length
column as the sum of planar track segments on the visible layer. It excludes
via barrels, pads and filled area. An entry with only pads or vias has a dash.

Open **PCB layout** to compare front and back routing. Toggle either face,
the footprint drawings or pad labels. Click a pad, via, trace, poured region
or legend entry to follow its net. For example, select U12, use **Focus
selection**, enable **Pad numbers & nets**, and click pad 6. Use **Isolate
net** to follow CAN2_L. In Rev B, switch to Net map to see 18.520 mm on F.Cu and
11.794 mm on B.Cu, or choose Circuit to trace the terminals.

Use the wheel to zoom under the pointer and drag to pan. On touchscreens
use the zoom buttons and swipe. Turn off **Bold traces** to inspect drawn
widths. **Save SVG** always exports the complete drawing at design widths
with the current layer choices and a printable key. The drawing is an
inspection aid. Use the pilot package for KiCad and manufacturing review.

### ELF, ESP32-S3 and Artix-7 drawings

Open **Net map** or **PCB layout** from the board header. Select a net,
physical pad or logical endpoint. **Focus selection** centers its component.
**Isolate net** dims other nets. Open **Terminals** for the endpoint list.
Move to **Circuit**, **Copper** or **3D Board** to keep investigating that
selection. **Power** takes the selected terminal into the power study.

| Board | Verified scope | Inferred | Unknown |
| --- | --- | --- | --- |
| ELF 2 V1.2 | Design pad anchors, saved tracks, vias and poured copper where available | Footprint envelopes and optional endpoint guides on uncovered nets | Routing outside the excerpts, module interior and as-built behavior |
| ESP32-S3 N16R8 | 21 readable labels out of 44 header positions | Other 23 assignments, 39 module ports, 40 edge contacts under a WROOM-1 hypothesis | Maker, revision, actual pad numbers, USB roles and hidden copper |
| PRX100-D Artix-7 | V1.2 photo marking, 3,424 pins on 971 schematic nets and 47 DDR assignments matched to MIG | Placement, package envelopes and U7/U3 matrix orientation | Which Q19 and U9 variant is fitted, routing, vias and stack |

Open **Photo traces** on either drawing to compare front-face landmarks
and incomplete trace fragments in pixels. The original JPEG is optional.
Use **Match original JPEG** to overlay it after byte verification. Hiding
**Inferred** removes the comparison contacts and estimated lines. Isolating
a net removes all unassigned fragments. See the [source comparison](BOARD_SOURCE_REVIEW.md)
for exact revisions, matches, exceptions and a reproducible check.

The **Evidence** buttons independently control source features, inferred
guides and unknown markers. A dotted ring marks a missing route at the
selection. Dashed links are only visual guides between a selected terminal
and its peers, never measured paths or additional netlist connections.
Large nets with more than twelve peers use endpoint highlighting instead.
The S3 and PRX drawings have no physical ruler or copper-length readout.
Their face switches, where available, refer to estimated placements.

The default ELF view combines the UART excerpt with a separate set of
reviewed power witnesses. It remains partial. Choose **Open PCB** and import
the matching local ELF KiCad carrier to inspect the entire parsed board.
The worker uses only that file's regions in place of both excerpts. All four
layers share a front projection and board-relative millimetre ruler.
Length sums include the visible straight segments with centerline data.
Pours and vertical barrels are excluded. These are design checks only.

Try P26:8 on ELF, J3:15 on S3, or U7:L17 on PRX100-D. Toggle **Inferred**
and compare what remains. **Save SVG** preserves the visible evidence
and labels its source. For large net maps, the printed key shows a subset
and the SVG metadata includes the full color index.

Choose **Power** in any view of the ELF carrier, PRX100-D or ESP32-S3.
The [three-board study](STAGE03_POWER.md) keeps real ELF copper, PRX100
schematic contacts and S3 photo labels separate. Try **XADC 1.8 V** on
PRX100-D, compare C97 with C98, then open **Oscilloscope** to inspect
**Pad**, **Rail** and **Ground rise**. Select a header on S3 in Copper
and choose **View … in 3D** to locate it.

For the ELF carrier, start with C9,
follow its two paths in Copper and select the next stage in Circuit.
Open **Oscilloscope** to [simulate a load step](ELF_SIMULATION.md).
Use **Hold trace**, remove C9, then **Run**. **Locate C9 in power tree**
returns to the original pad pair. The scope keeps experiments in memory
and exports simulations separately from observed readings. On ELF choose
**Compare CSV** for [instrument setup and waveform comparison](ELF_BENCH.md).
At P26:2 and P26:6 on VCC_5V choose **Feed and return** to preview a
calibration or replay the current from an independent capture.
See the [ELF power study](ELF_POWER.md) and [T1 power plan](POWER_PLAN.md).
For [ELF power integrity](ELF_INTEGRITY.md), select the 5 V carrier rail and
P26:2 / P26:6. Trace C74 in any view, inspect the In1.Cu projection in Copper,
then open Impedance to compare the simulated rail with and without C74.

## Start with one route

In the **Board library**, select **ELF 2 V1.2** to open **3D Board** at
P26 pin 8. Switch to **Copper** to see the path to P4 pin 21. Expand the
layer group, then a region to read its
contact and source line. Choose **Circuit** to inspect the same probe or
change a model assumption. Back and Forward preserve edits in this tab.
Use **Open PCB** to replace the excerpt with your local design.

**More tools → Investigations** keeps the current board active for cases,
photos, reconstruction, comparisons and manufacturing review. For the full
audit workflow below choose **More tools → Advanced PCB inspector**.
In that tab select **Open ELF UART excerpt**, then **Trace P26:8**.
Alternatively select the ELF carrier in the 3D explorer and follow the arrow
next to pin 8 on P26. Open the excerpt or one of the two recognized ELF imports.
The short example contains only the TX and RX routes. Use the full local
design to investigate other nets and possible contacts.

1. Check the selected land, layer, source line and terminal assignment. A
   label from 3D is a search hint. Automatic handoff uses known file digests
   and checks for an unambiguous terminal with the expected assignment.
   Unknown revisions, repeated labels and partial component pages require
   manual selection. **Open in 3D lab** opens the catalog separately.
2. **Trace path** walks a breadth-first chain of actual geometric contacts.
   A step records a polygon contact point or a plated barrel. Pick a
   different destination for a branch. The full-stack route and the layer
   filter on the main drawing have different scopes. Search uses each real
   contact that joined two sets, plus a bounded set of shortcuts. The export
   samples up to 1,000 contacts independently. The route includes all of its
   own witnesses. This is one path in the saved geometry. Check omissions
   and uncertainty before interpreting a missing route.
3. In **Schematic**, choose a source line to return to that exact land.
   Repeated physical terminals stay separate. A repeated or unnamed terminal
   disables the logical netlist export to avoid joining distinct lands.
4. In **Change** choose a track or via and use **Experiment target** to pick
   a specific source line along the path. Predict whether the two selected
   lands stay connected. Read the surviving path or the separated islands,
   the lands no longer reached from the start and the whole-net status.
   Indeterminate paths remain unscored. Each via is one edit even
   when its barrel occurs on multiple layers. The P26 lesson also offers a
   TX/RX bridge. This asks about the whole TX net. A pair can stay connected
   even when a short appears. Run **Test prediction**. The worker
   edits a temporary source copy and rebuilds its geometry. Only original
   spans are selectable in the active design. The actual module ends at the
   socket for purposes of this investigation. Hidden routing is unknown.

**Reading a split net.** In the [three-land example](examples/three-land-branch.kicad_pcb)
the direct track at L6 also feeds a third land. After cutting it, J1:1 and
J1:2 share a four-region path. J1:3 is isolated. Select the lost land to
inspect its original source. A [saved case](examples/three-land-branch.case.json)
includes two competing predictions. Load it under **Compare & reopen**.
Replay both trials on the exact example board. Both calculations should
reproduce, including the first incorrect prediction.

## Follow a local circuit

Use **Local circuit** and enter one or two unique component references.
**Read circuit** groups each pin's neighbors by modeled island. **Follow**
replaces just that column. **Previous circuit** backs up one hop. Pin
and line buttons open the underlying evidence. **Check island** expands
individual lands when a net has over 12 lands or a component has over
eight pads. Each device is a boundary. A shared name alone creates no edge.

On a recognized full ELF design, **Compare R81 and R83**, then **Follow
Q8:2** on the left and **Follow Q9:2** on the right. Compare the first
pins. Q9:1 reaches R84:2 and C71:2. Q8:1 is assigned to VCC_3V3. This
finding comes from the active source. The shortcut only supplies names.

On the complete carrier, **Explain R81** opens the resistor, its source lines
and the signal net. The 3.3 V supply is an explicit assumption. A connection
to that rail suggests a pull-up. It does not prove processor configuration.
Compare high impedance, an ideal low sink, removal and a substitute such as
4K7. Original and edited values share the selected load. At an ideal low
sink the change from 10K to 4K7 adds about 0.372 mA. Removal at high
impedance leaves a floating node. **Keep comparison** adds both conditions
to the session. Reset clears the current edit. No simulated choice
alters the BOM, copper, lab lesson or real device.

## Follow through a resistor

On the full ELF carrier, choose **Local circuit → Trace R37 to R36 →
Model R37:1**. For a public example, import [two-hop](examples/two-hop.kicad_pcb),
enter R602 and R601, and choose **Read circuit → Model R602:1**.

1. The first result is floating. The model ends at the far pad of R37
   (R602 in the example). The other column by itself adds no branches.
2. Choose **Follow through R37** or **Follow through R602**. The probe
   stays in place. The next island includes a 20 kΩ branch to an assumed
   3.3 V rail. With no other load both nodes read 3.3 V. Remove either
   resistor to see the probe float, then restore it.
3. Choose **Set probe to 0 V**. The ideal sink draws 157.143 µA and the
   midpoint reads 0.157143 V. Clear the probe voltage to remove the sink.
   **Reset node model** clears this probe's settings and extensions. Switching
   probes on this board retains drafts until the next design import. Keep
   and export any trials you need after that.
4. Check **Outside this model** for omitted devices. Neither the module
   nor Q4 contributes a behavioral model. On P26 expand each pin individually.
   A floating GND probe can be explicitly assigned 0 V. A signal without
   supported passives needs a load or device model to predict its voltage.

When arriving from the ELF explorer, compare the proposed supply, jumpers
and edits in the model. Only an explicit **Apply** changes one local
substitution or removal. Matching requires a recognized design, one unique
reference, matching kind, marking, pin numbers and net assignments, and an
eligible populated position. Supplies and jumpers remain separate.

## Calculate at a physical land

1. In **Local circuit**, select **Explore R29 and R32** on the full ELF
   board. For a portable example import [tap](examples/tap.kicad_pcb),
   enter R501 and R502 and choose **Read circuit**.
2. Choose **Model R29:2** or **Model R501:2**. The selected copper island
   determines the branches. Check the far pad of each resistor and capacitor.
   The proposed GND and VCC_3V3 boundaries are ideal voltage sources.
   Each drive applies to its whole copper island. Clear a field to remove
   that drive. Another drive on the same island may still apply. Unmodeled
   device pins contribute no load. Check the source lines before using the result.
3. Change one resistor or remove it. The original calculation stays visible.
   At the ELF tap expect 0.597297 V. Removing R29 gives 0 V. Restore it
   and remove R32 for 3.3 V. U4 pin 3 has no behavioral model here.
   In the portable example expect 2.2 V. Reimport [the cut copy](examples/tap-cut.kicad_pcb)
   and model R501:2 again. Only the supply branch remains and it gives
   3.3 V even though both disconnected lands still name TAP.
4. Record **My prediction** and **My explanation**. Choose **Keep node trial**
   for every version you want to compare, then **Export current case**
   under **Compare & reopen** before switching source or closing the page.

For a conflict check, load [shared supply](examples/tap-shared.kicad_pcb),
model R501:2, leave R501 at 3.3 V and enter 0 for **R502 far pad**.
The app names the two conflicting terminals. Repeat with [split supply](examples/tap-split.kicad_pcb).
The assignments are identical but the two isolated sources give 2.2 V.

### Compare a DC observation

In a solved copper model open **Compare a DC observation**. Select the exact
driven reference land. Enter the observed voltage, absolute uncertainty
and supply, load and instrument conditions. Confirm matching DC conditions
only when they apply. The difference is observed voltage minus the modeled
probe-to-reference voltage. It is a signed residual, with no pass/fail
threshold. Missing context or a changed drive requires another check.
For a synthetic ELF example, 0.600 ± 0.005 V at R29:2 relative to R32:2
gives +0.002703 V. This entry never acts as a source. Use **Clear observation**
to remove it from your draft.

## Compare time steps

Choose **Copper & continuity → Open 100 ns RC example → Model R1:2**.
This [synthetic board](../public/examples/rc-step.kicad_pcb) starts at
zero capacitor voltage. Set **Time window** to 5τ. Refine **Integration
step** from τ to τ/100. The blue calculation approaches the amber
exponential. At 100 ns it changes from 1.65 V to 2.079953 V against
2.085998 V analytically. Removing R1 leaves the node floating at DC.
These assumptions apply to the example only.

To repeat the two runs, open [the saved case](examples/rc-step.case.json)
under **Compare & reopen**, load the RC example, return to **Compare &
reopen** and use **Rerun experiment** on each entry. **Inspect model**
opens one entry for editing. **Reopen local circuit** returns to the
last exported view, including the open R1 branch and the explanation.

To extend the case, choose **Continue from this case → Inspect model #1**.
Edit **My explanation**, keep the new trial and export. The two originals
are inherited and the third cites the parent. Reopen the file with the same
board to rerun each entry. **Export session only** excludes inherited
history. The session limit of 12 kept trials applies separately. Old models
retain independent terminals until you select **Start a copper model**.

## Follow a large net

For a larger test, import the full derived ELF board and analyze GND.
Choose P26:6 and each P18:E1 by source line in turn. The two lands at
L34408 and L34418 in the [tested revision](BOARD_WORKSPACE_V2.md) have
different paths. **Schematic** shows the selected path first on large nets.
For nets over 50 lands, the initial copper view uses enlarged markers
at pad centers. Pick a marker for source evidence. **Draw full copper**
loads polygons and saved fills. **Export copper SVG** always exports
the full drawing for the selected layer, even from the overview.
Use the numbered buttons to inspect each path source line. **Draw path context** adds the local drawing without clearing a
prediction. Expand the pin diagram separately to see all terminals.
Endpoint changes reuse the contact graph and layer drawing. Changing
layers redraws the copper. Changing boards discards the graph.

## Review a manufacturing package

Use the [local export workflow](ELF_JLCPCB_REPLICA.md). Import the derived
KiCad file and its manufacturing review JSON. The original conversion is
a separate source, even when the pad observations agree.

- Choose **Group errors by physical feature** on the matching board. Select
  a hole, zone or mask polygon. Rows retain their numbers. Individual checks
  include ambiguous or unsupported groups. Choose **All findings** to
  clear the feature and see warnings. The pink overlay represents a filled
  source polygon. Unsupported graphics stay explicit. Final mask exposure
  still needs independent review.
- Under **Manufacturing review**, choose a severity and rule, filter by
  report text, reference, net or UUID, then choose **Locate**. Every original
  row remains available, including warnings. Numbered markers frame both
  reported items. An anchor may differ from the actual minimum gap.
  Use **Source line**, **Also** and **Back to findings** to check the
  declaration, cycle related rows and return to the list. A missing or
  duplicated UUID remains unresolved. An absent shape is labeled explicitly.
- The component table provides keyboard access by source line. **Inventory**
  reuses the current reference. Page through all fitted, mechanical and DNP
  positions. A research group shares exactly the value, footprint, raw
  specification, internal stock code and symbol. It preserves all original
  position records. It grants no common purchasing decision.
- Select an individual position to record an unverified alternative or
  review note. Include manufacturer, part number, evidence and the position's
  package and orientation. Notes remain local to the session until case export.
  A mismatched report stays readable in isolation.

### Reuse parts research

Select **Research** beside a fitted candidate. Enter a candidate order code
and the supporting evidence. Add electrical limits, package details, a
model description, examples and alternate sources as available. These are
reference notes. No downloaded model or code runs. **Save candidate research**
stores an unverified record in this browser. Use **Export parts library**
and **Merge library** to move the records to another local installation.
To correct an entry, expand it in **Parts research**, remove the candidate
and save the corrected evidence. You can undo the most recent removal in
the current session. Changes leave the original assembly report intact.

An exact match requires the value, library footprint, specification, stock
code and symbol to agree. A missing value, footprint or specification limits
reuse to the original report and reference. Check pin 1, rotation, pad fit
and purchase identity at the individual position. Check **Resolve missing
specifications** for requests such as identifying U15 from its marking.

## Reconstruct a photograph

Choose the photographed side before importing its image. Each side has its own
bytes, calibration, evidence ledger and unfinished trace. Restore a ledger
on its original side and image. Switching back requires reconstruction so
the current PCB is checked again. An image alone cannot establish hidden
contacts or inner routing. Follow the [registration procedure](PCB_INVESTIGATION.md).

Use **Unknown feature** when the marking is unreadable. Reconstruct to view
the local estimate in millimetres and the approximate error ring on the
image. Select trace endpoints by mark ID. Two marks can have the same label.
Keep the editable ledger when a repeated or missing label blocks logical
netlist export.

The candidates panel searches all nearby footprints on the relevant side,
including through-hole contacts. Its search radius is the larger of the
estimated registration error and 0.25 mm. An overlapping alternative, identity
conflict or different source hash prevents a unique match. The line button
inspects a candidate. **Confirm** attaches one supported identification to
the mark. Reconstruct again to check it. A closer view or an independent check
can distinguish alternatives. Set a pad's "hidden" field to true in the
ledger for an obscured landmark. Measurement notes and hypotheses never
create electrical edges. A visible path remains a manual claim. A source
connection requires the correct board and geometric island.

**Before exporting photo connectivity**, inspect any disputed paths.
Manual paths are considered together after the source-supported links.
A conflicting group stays in the ledger and outside the exported networks.
Inspect the indicated source spans. Correct the observation or keep the
path as a hypothesis, then reconstruct again. See the
[reproduced TX/RX conflict](BOARD_WORKSPACE_NEXT.md#1-resolve-contradictory-observations-before-export).

## Compare and reopen

**Compare & reopen** accepts a second PCB without replacing the active one.
Single terminals are compared by side, footprint, value, assignment, position,
shape, size, angle and copper layers. Repeated terminals are listed with
both sets of spans. Compare stackup text hashes and layer order separately.
A different hash never receives the prior review automatically. Select a
terminal difference to compare coordinates, dimensions, angles and layers
side by side. The baseline line button returns to that specific source land.

Under **Circuit impact**, choose an affected net and a changed source
object. Read lost or gained pairs as examples of a change in terminal
grouping. **Compare this region** frames the same coordinates on both
boards. Amber marks the changed source geometry. Repeated or missing
owners, unsupported artwork and changed stackups require a wider review.
An unbound CAM difference alone cannot identify an electrical change.

Select all Gerber and drill files as one set, excluding job files and ZIPs.
Leave the first set empty for a direct comparison with the loaded ELF PCB.
Select two sets to compare exports without assuming that either is golden.
Export the comparison to retain the hashes and sample differences.

| Check | Scope and remaining uncertainty |
|---|---|
| Plot pair | Absolute metric 4.6 Gerber X2 with explicit XY and D codes. Multisets retain duplicate flashes, stroke widths, endpoints, arcs, region contours, polarity and file function. Ordered exposure fingerprints catch sequence and macro changes. Different segmentation can describe the same exposure. |
| ELF projection | Unshifted XY with inverted Y. Source comparison covers straight and arc strokes, supported pad and via shapes, saved polygon contours, explicit mask and paste expansion, layer roles and a 0.05 mm profile pen. Exact comparisons expose small arc rounding differences. Numeric events use a 1 nm grid. |
| Limits | RoundRect compares corner positions and radius. Unsupported macros, rotated or custom pads, footprint graphics, text, curved regions, clear exposures and plot-specific merges need review. No full Boolean image equivalence or independent zone refill is claimed. |
| Holes | Metric decimal Excellon and G85 slots. Compare diameter, plating and both endpoints. The ELF projection rounds to 0.001 mm. The independent source check also counts matches within half a micron per axis and diameter, with an overall 0.0011 mm matching tolerance. |
| Console | The separate native PCB v1 projection uses board height minus Y, two copper layers, 0.1 mm total mask expansion, a rectangular outline and both drill roles. It has no ELF paste or legend requirement. |

Export a case to retain input and output SHA-256 values, tool versions when
known, selected offsets, filters, notes, assumptions and open decisions.
The case does not embed source files, photos, SVGs or manufacturing packages.
In a clean session open the case, then import its exact design and any recorded
manufacturing review through the normal tabs. **Reopen selection** restores
the question. **Check file hashes** verifies additional files without
activating them. The case lists missing or changed bytes individually.
A local file hash establishes byte identity only. It cannot verify a supplier,
the physical assembly, the accuracy of someone's note or a release decision.

**Experiments for export** lists the last 12 distinct trials kept on this
board plus any current calculation. Predictions are retained automatically.
Use **Keep comparison** to retain a DC result before editing another value.
Export before changing designs or reloading the page. The v2 case carries
each question, model version, expected result and edits. Island cases
include both columns, expanded lands, probe, boundaries, omissions, RC
settings and written reasoning. Reloading reconstructs the evidence from
the matching PCB. Earlier v2 trials retain whole-net scoring and the original
high-impedance DC baseline. **Rerun experiment** computes on the matching source, independent
of **Reopen selection**. Inspect any difference between saved and fresh
results. Legacy v1 cases retain selection replay with no recorded experiment.

## Reproduce the checks

Run from MoonWatt. Supply only authorized local inputs. The last command
uses the saved ELF fixture and an extracted two-layer console package.

~~~sh
moon test --target js
moon test --target native pcb
moon test --target native passive_test.mbt
moon run scripts/verify-board-workspace.mbtx
moon run scripts/verify-board-workspace.mbtx _build/elf-replica CONSOLE.pcb.json CONSOLE_CAM_DIRECTORY
~~~

The native adapter also accepts the following commands after building
the native cmd/pcb executable.

~~~text
pcb review-index BOARD REVIEW.json
pcb locate BOARD SHA256 UUID [UUID]
pcb inspect BOARD NET All [START_UTF16 END_UTF16]
pcb experiment BOARD segment|via|bridge
pcb experiment BOARD segment|via NET OFFSET_UTF16 [START_UTF16 END_UTF16]
pcb experiment BOARD bridge UART6--UART9--TX -1 START_UTF16 END_UTF16
pcb neighborhood BOARD REFERENCE [SECOND_REFERENCE]
pcb route-profile BOARD NET START_UTF16 END_A_UTF16 END_B_UTF16
pcb revision BOARD OTHER_BOARD
pcb artwork BOARD CAM_DIRECTORY
pcb compare-plots FIRST_DIRECTORY SECOND_DIRECTORY
pcb console-artwork CONSOLE.pcb.json CAM_DIRECTORY
~~~

See the [first seven phases](BOARD_WORKSPACE_PLAN.md), [product review](MOONWATT_PRODUCT_REVIEW.md),
[v2 results](BOARD_WORKSPACE_V2.md), [circuit investigation checks](BOARD_WORKSPACE_V3.md),
[v4 simulation results](BOARD_WORKSPACE_V4.md) and [v5 physical models](BOARD_WORKSPACE_V5.md).
