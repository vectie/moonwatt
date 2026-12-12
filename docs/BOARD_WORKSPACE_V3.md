# MoonWatt · investigate a circuit and test an explanation

Implementation plan and results · 12 December 2026. Starting point
[post-v2 review](BOARD_WORKSPACE_NEXT.md) at `5b7ccec`.

A learner should be able to pick two physical lands, explain the evidence,
change one condition and recover both their prediction and the consequences.
Keep the source immutable. Preserve disagreements and unknowns. No hardware,
fabrication approval or automatic part decisions are part of this work.

| Phase | Deliverable | Check before shipping |
|---|---|---|
| 1 · Conflicting observations | Resolve source-supported groups before testing manual connections as a group. Preserve disputed paths for correction. | A false TX/RX link stays out of connectivity. Keep the genuine 5 V link, indirect conflicts, repeated anchors, split islands and photo-only cases distinguishable. |
| 2 · Route analysis | Share a prepared graph, reroute by physical ID and defer the large diagram. Separate pair reachability, lost lands and whole-net consequences. | Three-land bypass, UART open, short, uncertain geometry, shifted offsets and repeated names. Compare ten warm GND switches to cold results. |
| 3 · Revision impact | Connect before/after geometry to changed nets and physical endpoints. | A cut breaks TX with unchanged terminals. Equivalent segmentation keeps continuity. Cover moved vias, fills, ambiguous ownership and unbound artwork. |
| 4 · Local circuits | Follow pins across component boundaries, compare two neighborhoods and vary resistance under a fixed load. | Discover the R81/R83 difference, including R84/C71, on ELF. Use the same navigation on a different circuit. Check 10K vs 4K7 and floating removal. |
| 5 · Reproducible learning | Keep earlier predictions, model conditions and outcomes in a short local history. Rerun isolated calculations on matching inputs. | Restore both failed and corrected attempts in a new session. Retain old scoring for v2. Reject mismatched input and keep v1 selection. |
| 6 · Delivery | Update operator notes, exercise native and JS paths and validate the packaged browser. | Check real inputs and portable examples, review interfaces and generated files, commit and verify the remote main revision. |

## What changed in the workflow

```mermaid
flowchart LR
  board[Local design and digest] --> copper[Physical regions and source spans]
  copper --> net[Current net and contact witnesses]
  net --> path[Selected lands and route]
  path --> copy[Predict and edit an isolated copy]
  copy --> answer[Pair, lost lands and whole net]
  copper --> neighbors[Follow neighboring pins]
  neighbors --> dc[Compare one resistor under a fixed load]
  photo[Photo ledger and registration] --> groups[Check proposed connections]
  copper --> groups
  groups -->|disputed| photo
  groups -->|accepted| output[Reconstructed connectivity]
  copper --> revision[Compare affected terminal groups]
  other[Second design and digest] --> revision
  answer --> history[Session trials and case export]
  dc --> history
  history -->|recompute on matching inputs| path
  history -->|recompute on matching inputs| dc
```

The source file stays immutable. Each owner is identified by its position
within one exact revision. Labels help a person find a part. The geometry
determines which lands can reach one another. A changed revision, a drawing
and a physical measurement have different evidentiary limits.

The cleanup removes repeated graph construction, manual comparison of
island lists, a second variable in the DC baseline and the need to save a
case after every prediction. The native CLI and the browser worker call
the same MoonBit analysis. The UI retains the active drawing and record.
A separate library of board-specific wiring rules would duplicate the
source and make the lesson difficult to apply to another design.

## Phase results

1. **Conflicting observations** · [photo groups](../pcb/photo_links.mbt).
   A deliberate manual P26:8–10 link on a copy of the registered ELF ledger
   produced one dispute, one accepted P26:2–4 link and three networks.
   Both source lines were available to inspect. Keeping the disputed line as
   a hypothesis preserved the observation. Tests cover transitive disagreement,
   repeated anchors, separated islands and unbound photo-only work.
2. **Route analysis** · [workspace](../pcb/net_workspace.mbt) and
   [edits](../pcb/experiment.mbt). Cutting L6 of SENSE leaves J1:1 and
   J1:2 connected by four regions and loses J1:3. Removing a witnessed ELF
   TX track or via opens the selected pair. Bridging TX to RX preserves
   the original path and reports the short separately, with the two regions
   and contact coordinates. A missing path under incomplete geometry stays
   unscored. Physical offsets survive edits before the selected pads.
3. **Revision impact** · [source ownership and partitions](../pcb/impact.mbt).
   In the [ELF cut fixture](BOARD_WORKSPACE_NEXT.md#3-explain-a-revision-in-terms-of-affected-circuits),
   the missing bottom track at L159001 breaks P4:21 ↔ P26:8. All 2,016
   single lands agree. The 29 repeated terminal groups stay explicit.
   Replacing a track with two touching segments preserves the modeled
   terminal grouping. Via moves, fill changes and overlapping owners
   have separate regression tests. Witness pairs illustrate partition
   changes without enumerating all possible terminal pairs.
4. **Local circuits** · [one-hop exploration](../pcb/neighborhood.mbt).
   On the full carrier, R81:2 reaches Q8:2 and P1:68. R83:2 also leads
   to C71:1 on the SDA side. Q9:1 reaches R84:2 and C71:2. Q8:1 is
   assigned to VCC_3V3. The 10K and 4K7 comparison at a shared ideal low
   sink gives 0.330 and 0.702 mA. Removal with a high-impedance input
   gives a floating node. These are isolated DC model results. No transistor
   model, transient response or module function was inferred.
5. **Reproducible learning** · [trial records](../main/pcb_trial.mbt).
   The last 12 distinct predictions and explicitly kept DC comparisons
   stay in memory per active board. Export includes current results too.
   The case envelope remains `moonwatt.case.v2`. New `saved-copper/3`
   trials retain both scopes and the question. `moonwatt-linear-dc/2`
   retains the common load. Prior solvers replay with their original
   whole-net scoring and high-impedance baseline. v1 selection still works.
6. **Delivery** · [repeatable checks](../scripts/verify-board-workspace.mbtx).
   Passed 137 JS-target tests and 67 native PCB tests. The local regression
   also accounted for 514 DRC error items, 468 assembly positions and
   132 research groups. It matched 125 saved fills and 1,683 drill/slot
   observations. The separate console fixture matched all seven CAM files.
   Existing warnings remain for SVG insertion via `inner_html` and large
   production bundles. Replayed records supply settings and expected data.
   They cannot supply executable code or displayed SVG.

## Repeated GND query

Run the [native adapter](BOARD_WORKSPACE.md#reproduce-the-checks) on the
same derived ELF design. On macOS the command below also reports maximum RSS.

```sh
/usr/bin/time -l _build/native/debug/build/cmd/pcb/pcb.exe route-profile \
  _build/elf-replica/elf-carrier-review.kicad_pcb GND 563451 733418 733659
```

| Local native observation | Result |
|---|---:|
| Previous full response | 19,332,784 bytes |
| Initial response with deferred pin diagram | 19,082,817 bytes |
| Each of ten alternating endpoint responses | 1,901,202 or 1,906,587 bytes |
| Workspace contact scans including the initial query | 1 |
| Exact matches to separately computed cold paths | 10 of 10 |
| Median switch including JSON serialization | 121 ms |
| Peak resident memory including cold controls | 490,225,664 bytes |

Both P18:E1 lands are reachable from P26:6, with three and four regions
respectively. The endpoint responses are about 90% smaller. They still
include the route drawing. The first drawing remains large. Measurements
are for the native adapter on this machine and exclude browser rendering.

## Reproduce without private board files

1. In **Inspect PCB → Compare & reopen**, open the
   [example case](examples/three-land-branch.case.json). Rerun controls
   are disabled without the matching source.
2. In **Copper & continuity**, import the
   [three-land board](examples/three-land-branch.kicad_pcb). Return to
   **Compare & reopen** and rerun both trials. Both should reproduce.
   Only the second prediction agrees with the selected pair.
3. Reopen the selection and choose L6. Trace the alternative route, then
   explain why the third land was lost. In **Local circuit** read J1.
   The original three lands still have the original neighbors.
4. Run `moon run scripts/verify-board-workspace.mbtx` to compare the browser
   case with a fresh native result. The optional full inputs are described
   in the [operator guide](BOARD_WORKSPACE.md#reproduce-the-checks).

The packaged browser was exercised in a fresh session, including export,
reopen, both predictions, a mismatched board, the ELF branch comparison at
1280 and 390 pixels, DC removal, the revision drawings and dispute correction.
The original photo ledger was restored byte for byte. This exercise covers
one operator. An independent person's repeat run is still unverified.
No new physical measurements were taken. The [ELF manufacturing
hold](ELF_JLCPCB_REPLICA.md) remains in place.
