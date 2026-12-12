# MoonWatt board workspace

The unit of work is a question about an exact board revision. The inspector runs
locally. The lab uses a separate educational catalog. Nothing in this workflow
connects to hardware, orders parts, waives findings or releases fabrication files.

## Start with one route

Open **Inspect PCB** and **Open ELF UART excerpt**, then **Trace P26:8**.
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
   filter on the main drawing have different scopes. Absence of a retained
   path cannot establish a physical open. Check coverage and the witness limit.
3. In **Schematic**, choose a source line to return to that exact land.
   Repeated physical terminals stay separate. A repeated or unnamed terminal
   disables the logical netlist export to avoid joining distinct lands.
4. Predict the result of a cut, a removed via or a TX/RX bridge. The worker
   edits a temporary source copy and rebuilds its geometry. Only original
   spans are selectable in the active design. The actual module ends at the
   socket for purposes of this investigation. Hidden routing is unknown.

On the complete carrier, **Explain R81** opens the resistor, its source lines
and the signal net. The 3.3 V supply is an explicit assumption. A connection
to that rail suggests a pull-up. It does not prove processor configuration.
Compare high impedance, an ideal low sink, removal and a substitute such as
4K7. The existing MoonBit DC solver handles just the modeled resistor and
boundaries. Reset the experiment to discard the edit. No simulated choice
alters the BOM, copper, lab lesson or real device.

## Review a manufacturing package

Use the [local export workflow](ELF_JLCPCB_REPLICA.md). Import the derived
KiCad file and its manufacturing review JSON. The original conversion is
a separate source, even when the pad observations agree.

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

## Reconstruct a photograph

Choose the photographed side before importing its image. Each side has its own
bytes, calibration, evidence ledger and unfinished trace. Restore a ledger
on its original side and image. Switching back requires reconstruction so
the current PCB is checked again. An image alone cannot establish hidden
contacts or inner routing. Follow the [registration procedure](PCB_INVESTIGATION.md).

The candidates panel searches all nearby footprints on the relevant side,
including through-hole contacts. Its search radius is the larger of the
estimated registration error and 0.25 mm. An overlapping alternative, identity
conflict or different source hash prevents a unique match. The candidate
buttons inspect the source only. A closer view or a nearby independent check
can distinguish alternatives. Set a pad's "hidden" field to true in the
ledger for an obscured landmark. Measurement notes and hypotheses never
create electrical edges. A visible path remains a manual claim. A source
connection requires the correct board and geometric island.

## Compare and reopen

**Compare & reopen** accepts a second PCB without replacing the active one.
Single terminals are compared by side, footprint, value, assignment, position,
shape, size, angle and copper layers. Repeated terminals are listed with
both sets of spans. Compare stackup text hashes and layer order separately.
A different hash never receives the prior review automatically.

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

## Reproduce the checks

Run from MoonWatt. Supply only authorized local inputs. The last command
uses the saved ELF fixture and an extracted two-layer console package.

~~~sh
moon test --target js
moon test --target native pcb
moon run scripts/verify-board-workspace.mbtx
moon run scripts/verify-board-workspace.mbtx _build/elf-replica CONSOLE.pcb.json CONSOLE_CAM_DIRECTORY
~~~

The native adapter also accepts the following commands after building
the native cmd/pcb executable.

~~~text
pcb review-index BOARD REVIEW.json
pcb locate BOARD SHA256 UUID [UUID]
pcb inspect BOARD NET All
pcb experiment BOARD segment|via|bridge
pcb revision BOARD OTHER_BOARD
pcb artwork BOARD CAM_DIRECTORY
pcb compare-plots FIRST_DIRECTORY SECOND_DIRECTORY
pcb console-artwork CONSOLE.pcb.json CAM_DIRECTORY
~~~

See the [phase plan and results](BOARD_WORKSPACE_PLAN.md) and the
[original product review](MOONWATT_PRODUCT_REVIEW.md).
