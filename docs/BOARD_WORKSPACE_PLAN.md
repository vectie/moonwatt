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
