# MoonWatt · from a physical board to an explanation

Start with the board in hand. Find a component by its printed reference,
point to the physical pin and follow the copper to an electrical result.
Every answer should lead back to the land, the drawing and the assumptions
that produced it.

The previous entry point selected an ELF example before the user identified
the board. Switching to advanced tools required another import. A long
list of region records made it hard to see where a route changed layers.
The library now makes source choice explicit. One session owns the probe.
The drawing and layer groups answer the first question, and the exact
source records are available on expansion.

## Delivery plan

| Phase | Change | Exit check |
| --- | --- | --- |
| P0 | Four independent high-fidelity screens using the real renderers and local fixtures | Review the library, 3D, copper and local model separately on desktop and phone |
| P1 | One session, a shared header, one selection and explicit source identity | Back and Forward change screens without importing again. A different source cannot inherit probe offsets or electrical edits |
| P2 | Board library and local import | Open ELF, S3 and PRX100-D. Distinguish user hardware, reference material, examples and saved investigations |
| P3 | Physical location and inspection | Match pin 1, front and back, zoom to a part, follow a pin by keyboard or pointer and return to the same board position |
| P4 | Copper navigation | Keep orientation, show board context, isolate a net, inspect individual layers and reveal the full contact evidence. Preserve coordinate-faithful exports |
| P5 | Local circuit | Show real branches, select and edit a part, extend a branch, compare baseline, prediction and optional observation |
| P6 | Investigations | Reach photos, source comparisons and case replay from the same session. Keep the original lab and inspector links |
| P7 | Verification and cleanup | Run MoonBit tests including the local ELF fixture, check interfaces, production build and rendered workflows, then push only the intended files |

## Four working screens

Use the physical board as the illustration. Board previews come from the
same model as inspection. These studies use working routes in the local
build so the drawing, labels, examples and selections stay reproducible.

### [01 · Board library](http://127.0.0.1:5186/)

An index of hardware, with the product mark and local import in the header.
The first row has three consistent projections, identity, extent of the
catalog and source limitations. A separate area offers a saved case,
learning examples and reference hardware. A return to the library keeps
the current investigation reachable. No file is imported at startup.

### [02 · 3D board](http://127.0.0.1:5186/?view=board)

One canvas, camera presets and a narrow inspector. Read the part number
on the board, search it or select its body. Match the physical arrangement
of P26, including pin 1. Collapse the inspector for maximum working area.
Keep the selected pin visible when another view opens.

### [03 · Copper](http://127.0.0.1:5186/?view=copper)

P26:8 to P4:21 on the public excerpt. The header names the active source.
Show the route on a quiet board field, with layers above and a short
sequence of layer changes beside it. Select a step for exact evidence.
The entire route and the visible layer have different scopes. Preserve
the source transform in exported artwork. A partial file can only show
the material it contains.

### [04 · Circuit](http://127.0.0.1:5186/?view=circuit)

Start with the same pin. Distinguish an established path from an unknown
voltage. Use the RC example to inspect R1 and C1, change 1 kΩ to 2 kΩ and
compare the 100 ns baseline with the 200 ns prediction. For the full ELF
case, follow R37:1 through R36 and explain the change from floating to
3.3 V. The calculation is conditional on the model boundary.

## Ground rules

- Preserve the separate 3D, copper and circuit pages. A phone shows tools
  below the drawing. Provide alternatives to canvas picking.
- MoonBit owns data, decisions, UI and tests. The browser provides local
  files, rendering, focus, history and input. No new hardware access.
- A photograph, a schematic assignment, a saved copper contact, an
  observation and a model prediction each answer a different question.
  Unknowns stay visible. The fabricator release remains on hold.
- Use catalog references only within their board family. ECB stays a
  separate reference. A different board with a familiar filename gets
  its own investigation. Local PCB and case contents stay out of URLs.

## What changed

| Responsibility | Where to look | Behavior |
| --- | --- | --- |
| Source selection | [Library](../main/board_library.mbt) and [session](../main/board_session.mbt) | A catalog model can identify a part without claiming the worker has a board file. Local sources are matched by digest. |
| Physical identity | [Desk](../main/board_desk.mbt) and [3D canvas](../main/board_canvas.mbt) | A printed pin needs a unique match. Repeated labels require an explicit land. Focus uses the mounted side. |
| Copper | [Drawing](../main/board_copper.mbt) and [background geometry](../pcb/board_backdrop.mbt) | Request the visible layer only when needed. Paint saved fills first, then fine tracks, vias and pads. Use integer micrometres only in the muted context. |
| Circuit | [Local diagram](../main/board_schematic.mbt) and [solver inputs](../main/pcb_node.mbt) | A symbol edits the same passive position as the detailed inspector. Island IDs are shared across branches. A fixed rail is a model assumption. |
| Investigation | [Case recovery](../main/pcb_handoff.mbt) | A case can open as history without its original inputs. Reopen the local circuit after matching the active source. |

## Reproduce the checks

1. Launch the [library](http://127.0.0.1:5186/) with `npm run dev`. Open
   each board. S3 identifies components and header labels. PRX100-D shows
   schematic assignments. Neither has a verified copper route from this
   catalog alone. ECB stays in the reference kit.
2. Open the ELF example. Pick P26:8 and switch to Copper. The path to
   P4:21 has 19 regions. Expand the two groups to see 16 on B.Cu and
   three on F.Cu. A layer filter changes the drawing only. In Circuit
   there is no supported passive prediction for this device pin.
3. If the full ELF review file is available locally, import it. Search
   for R37:1, focus it, switch to Copper and return. The camera should
   still face the underside. In Circuit select R37 and follow through
   it to include R36. The previously floating node becomes 3.3 V with
   the assumed supply and no device load. No physical voltage was read.
4. From the library open the 100 ns example and edit R1 to `2K`. Check
   the new 200 ns prediction, switch views and return. Reset the model
   for 100 ns. Enter measurements only as observations with their context.
5. In Investigations open the [RC case](examples/rc-step.case.json).
   Reopen requires the matching [source](../public/examples/rc-step.kicad_pcb).
   The historical trial has R1 removed. Resetting starts a fresh copper
   model. The original file is unchanged.

## Delivery checks

The packaged application was checked on a 1280 × 720 desktop and 375 and
390 px phone layouts. The checks covered selection, keyboard resizing,
search dismissal, orientation, local import, case recovery and edits.
The additional RX route from P26:10 to P4:23 yielded 20 regions.

The follow-up run passed 174 JS tests in both debug and release modes,
72 native PCB tests, two native passive tests and four renderer tests.
The [board journeys](../main/board_journey_wbtest.mbt) use parsed KiCad
examples and deliver results through the desk's JSON reply handler. They
also exercise selection across all 44 S3 header positions and 676 U7
balls. These checks verify catalog selection. Physical routing for those
two boards remains unknown.

With the complete ELF review file, the [carrier test](../main/pcb_elf_scope_wbtest.mbt)
follows P26:6 to both P18:E1 lands. The paths retain three and four
regions respectively through Copper, Circuit and 3D Board. Native replay
independently matched both paths and the TX barrel, cut, via and bridge
checks. The engineering release remains on hold.

The production preview reproduced both saved branch experiments. Their
results require returning to Saved cases after each run. See the
[reproduction steps](project/HANDOFF.md#saved-case-replay-in-the-board-workspace).

To repeat the checks, set `MOONWATT_ELF_REVIEW` to the path of the full
ELF review file when available. The public examples work without it.

```sh
moon check --target js
moon test --target js
moon test --target js --release
npm run test:renderer
moon test --target native pcb
moon test --target native passive_test.mbt
moon run scripts/verify-board-workspace.mbtx
moon info --target js
moon fmt
npm run build
```

The full carrier source, photographs and local investigation data stay
outside the distributable application.
