# MoonWatt board workspace · implementation plan

Follow one physical feature from observation to an explanation and a reproducible
review. The [product review](MOONWATT_PRODUCT_REVIEW.md) defines the acceptance
cases. This plan keeps the existing read-only source, local worker, MoonBit
analysis, browser I/O and optional 3D renderer. No device actions or factory
release are part of a digital review.

| Phase | Deliverable | How to decide it works |
|---|---|---|
| 1 · Identity | One per-design object index for copper, DRC, source text and component rows. Separate selection from the logical terminal and from editable photo marks. | Select both P18:E1 lands separately. A duplicate UUID or a different digest cannot silently resolve. Preserve layer, source span and any uncertainty. |
| 2 · Review | Filtered findings, focused geometry, round trips, inventory pages and exact part groups. Separate review data from rendering and input state. | Exercise all 259 saved ELF errors, 514 references and 243 distinct IDs. Retain all 468 positions including 437 fitted candidates in 132 research groups. Keep per-position evidence. |
| 3 · Learn | Bring a lab selection into inspection. Walk a witnessed route and its counterexamples. Explain a selected circuit and edit an isolated model. | P26:8 reaches P4:21. Cut and bridge exercises change the result without changing source labels. R81 removal floats the unloaded node, while a 10 kΩ pull-up into a low sink draws 0.33 mA. |
| 4 · Reconstruct | Independent front and back evidence, nearby candidate comparisons, uncertainty, observations and next steps. | A hidden or ambiguous contact stays unresolved. Reload a marked photo without leaking another side's observations. |
| 5 · Compare | Compare revisions, fabrication artwork and holes. Surface unsupported features and differences in layer ordering, registration, saved fills and exposure. | Challenge an aperture, a slot and a changed board. No automatic inheritance of source-bound observations. Exercise both ELF and the two-layer console contract. |
| 6 · Reopen | Export a small provenance record, reopen with the matching inputs and show missing or stale evidence. | Recover a review from a clean session. Keep the engineering hold, unresolved decisions, tool versions and dependencies explicit. |
| 7 · Ship | Update operator docs and tests, verify production interaction, commit and push main. | Run JS and native tests, inspect interface changes, format, build, verify an actual packaged session and compare the remote head. |

The counts above are regression observations for one saved input. A new design
or a new import can have different counts. Never use them as general release
criteria. Keep private inputs and full-board derivatives outside Git.

## Implementation and regression results · 12 December 2026

All seven phases now have a working path. See the [operator guide](BOARD_WORKSPACE.md)
for actual commands, handoff steps and limits. The manufacturing hold remains.

| Phase | Evidence |
|---|---|
| 1 | Source object index and individual spans. Both P18:E1 lands selected distinct records, lines 34408 and 34418. Clicking the neighboring ring on copper switched finding 2 to 1. Duplicate UUID and mismatched digest tests reject false matches. |
| 2 | 259 errors and 477 warnings remain accessible. All 514 error references map to 243 unique declarations. All 468 inventory rows remain, with 437 fitted candidates in 132 groups, 14 DNP and 17 mechanical. Six missing specifications and eleven split codes need research. |
| 3 | Both the portable excerpt and full derived board gave one connected TX island of 26 regions. A 19-region path joins P26:8 to P4:21 through a barrel. Cuts and via removal disconnected it, and the bridge shorted it. R81:2 shares the signal island with Q8:2 and P1:68. The isolated test gave 3.3 V, 0.33 mA under low drive and a floating input on removal. |
| 4 | Restored six landmarks, four front observations and one accepted connection on the original conversion. Switching to a blank back and returning preserved only front evidence. Overlapping references and non-connective measurement notes have synthetic regression tests. No back photo was assumed. |
| 5 | The original conversion and derived PCB agree on 2,016 single terminal observations. 29 repeated groups including blank contacts stay ambiguous. The catalog's 21 count excludes empty pins. 125 saved fill contours match the ELF plots. All 1,683 drill and slot matches fall within 0.0005 mm per axis and diameter. A nominal rounded coordinate differs at a half-grid tie. Both raw differences and residuals remain visible. Seven console outputs matched all 1,328 projected events. Changed aperture, moved slot, changed fill, polarity, units and moved-land tests are covered. |
| 6 | Reopened a P18 case after a clean page load. Replay stayed disabled until both the design and exact review were loaded. Checking thirteen CAM files accounted for thirteen further inputs. Replay returned to the same coordinates and source line. Notes are unverified and never change the release state. |
| 7 | Browser checks included the packaged worker, 3D links in both directions, board and photograph imports, schematic navigation, experimental changes, review, comparison and case replay. The 390 px and 1,280 px checks found no horizontal page overflow after layout fixes. |

### What the trials caught

The first manual switch from P18 to R81 left the earlier focus visible.
The first narrow sidebar overflowed its column. The first 3D link clicks
were intercepted by the default router. The fixes clear stale focus, constrain
grid children and use native cross-page navigation. Retests exercised actual
clicks, including the arrow on pin 8. The two saved P18 rows took about
0.32 and 0.30 seconds from click to visible selection in one local run.
Opening the UART excerpt from the lab took about 0.66 seconds to show the
path in another. These are single automation observations with local files,
not a benchmark. Neither task required retyping an identifier after selection.
Clean-session replay was automated. Independent human review is still open.

The artwork comparison is limited to the documented vector contracts.
Unmodeled graphic exposures, custom pads, mask and paste details, exact arc
rounding and the remaining manufacturing blockers prevent a claim of
complete image equivalence or order readiness.
