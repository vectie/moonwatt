# MoonWatt · from observed feature to reproducible experiment

Plan and acceptance ledger · 12 December 2026. Builds on the
[review](MOONWATT_PRODUCT_REVIEW.md#after-the-seven-phases) at 4e67629.
A useful result is a question someone else can check on the same inputs.
Keep physical evidence, interpretation, simulated changes and purchasing
decisions separate. Use local MoonBit analysis and browser file I/O.

| Phase | Implementation | Acceptance |
|---|---|---|
| 1. Follow the copper | Retain proven contact edges independently of the bounded JSON sample. Put the selected path before the long schematic. | Trace P26:6 to both P18:E1 lands and reach the other 507 GND lands. Exercise a chain past 1,000 contacts and the existing UART negatives. |
| 2. Observe first | Address photo marks independently of labels. Allow unknown features, local uncertainty, candidate inspection and explicit identification. | Preserve duplicate labels and old ledgers on round trip. Ambiguous and hidden points cannot establish connections. |
| 3. Review by physical feature | Group related findings using the matching source objects. Keep every original report and show relevant geometry. | Check 16 holes, 55 zones, two mask polygons, all raw rows and unmatched evidence. |
| 4. Reuse parts research | Share documented component candidates across local projects with exact specification keys. Keep fit and decision at the individual position. | Verify the two 100 nF specifications and library variants stay distinct. Surface U15 and missing specifications. |
| 5. Reproduce changes | Choose the actual route step and rerun isolated edits and resistor scenarios from a saved case. | Verify a redundant path, a non-ELF net, a changed source, a legacy case and clean-session replay. |
| 6. Verify and ship | Exercise the packaged workspace and real inputs. Publish operator notes and commit to main. | Check JS and native tests, public interfaces, build, fresh browser sessions and the remote revision. |

Engineering review stays open. Keep originals and complete generated boards
out of Git. Do not change physical devices, supplier records or factory status.

## Results

The six phases have working implementations. These counts refer to the
[saved ELF PCB and review](MOONWATT_PRODUCT_REVIEW.md#reproduce-the-baseline).
Use the [operator guide](BOARD_WORKSPACE.md#reproduce-the-checks) for commands
and the [portable example](BOARD_WORKSPACE.md#start-with-one-route) without
private files.

| Phase | Result and remaining uncertainty |
|---|---|
| 1 | From P26:6 at L26617, 508 of 508 modeled GND lands were reachable. P18:E1 at L34408 took three regions, L34418 four. In the synthetic 1,004-region chain every hop retained a witness with 0, 1,000 and 2,000 exported contacts allowed. This shows one path through the saved copper. Current distribution is unknown. |
| 2 | A synthetic ledger on the ELF photograph loaded two P18:E1 observations as `legacy-1` and `legacy-2`. A third anonymous mark could be entered by keyboard. The two labels remained separate and logical netlist export was disabled. The original registered fixture retained four marks and one accepted connection. The synthetic points establish no visibility of E1. |
| 3 | The 514 error references resolved to 243 source objects. Of 259 error rows, 252 map to 16 holes, 55 zones and two mask polygons. Seven stay individual. All 477 warnings remain accessible. The P18 hole at L34198 exposed 15 rows. DT10 finding 254 showed the six-vertex mask at L50729. Terminal comparisons show both revisions and leave repeated terminals unpaired. |
| 4 | The assembly ledger retains 468 positions, including 437 to research in 132 groups. A test record at C12 matched the 32-position specification. The 14 different dielectric/voltage positions and the other footprint remain separate. Merging an exported library twice did not duplicate its candidate. P1–P4, P7 and U15 still need original specifications. U15 shows both SGM2588C and SGM2588D. |
| 5 | Clean browser sessions reproduced a cut at step 4 on the UART excerpt (B.Cu L24, connected → disconnected) and R81 at 4K7 with an ideal low sink (0 V and 0.702 mA). A non-ELF redundant path stayed connected after its direct track was removed. A v1 case preserves selection. A changed source cannot replay the experiment. |
| 6 | JS tests passed 129/129, native PCB tests 60/60. The packaged worker ran with local files. At 390 px, the UART cut, raw evidence and replay fit the viewport. At 1,280 px, manufacturing and photo views fit. Local checks covered 125 saved ELF fills and 1,683 drill/slot matches within the documented tolerance. The separate two-layer console check reported seven CAM files with no unmatched vector events. |

### How evidence moves

```mermaid
flowchart TD
  board[Local PCB] --> index[Source digest and object spans]
  index --> copper[Saved copper contact graph]
  copper --> path[Selected route and witnesses]
  photo[Image and datums] --> marks[Physical mark IDs and local error]
  marks --> candidates[Inspect nearby lands]
  index --> candidates
  candidates -->|Confirm or improve the observation| marks
  review[Matching DRC report and inventory] --> groups[Physical review groups]
  index --> groups
  groups -->|Locate exact span| path
  review --> parts[Exact specification lookup]
  parts -->|Candidate evidence only| position[Review each placement]
  path --> trial[Isolated edit or DC model]
  trial --> record[Local case with inputs and expected result]
  record -->|Reopen matching sources| index
  record -->|Recompute and compare| trial
```

### What changed in the implementation

- [Contact scanning](../pcb/continuity.mbt) records actual joining edges once.
  [Route search](../pcb/route.mbt) consumes them directly, independent of
  the size of the exported JSON sample. Raw experiment JSON is rendered
  on demand. The worker returns the requested endpoints, including automatic
  choices, so a late reply cannot overwrite a newer selection.
- [Photo identities](../pcb/photo_reconstruct.mbt) survive relabeling.
  A confirmed source span stays separate from the mark and its visible text.
  [Review grouping](../pcb/review_features.mbt) uses object types and UUIDs.
  Grouping never removes a report row or infers a root cause.
- [Research](../main/pcb_parts.mbt) and [experiments](../main/pcb_trial.mbt)
  have separate lifetimes. Research can cross revisions under a matching
  specification. A saved experiment requires its recorded inputs. The
  [inspector](../main/pcb_inspector_update.mbt) parses indexed controls once
  and delegates to the relevant workflow.

### Regression to repeat on a new build

Choose P26:6 and the first E1. During analysis switch to the second E1.
The old result must be discarded. Trace again, pick L34418 in the walk,
export a case and reload the page. Open the case before the PCB and report.
Replay must remain unavailable until both match. **Reopen selection** then
returned the single L34418 land, associated finding 2 and four-region path.
A paired finding may also involve an item on a different net. Keep the
selected path when opening it.

These checks were automated or performed in a local browser. Independent
human reproduction and hardware measurements remain open. The
[ELF manufacturing hold](ELF_JLCPCB_REPLICA.md) still applies, including
stackup, purchasing identity, DRC and artwork review. No board was ordered.
