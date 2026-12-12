# MoonWatt · from a physical board to an explanation

The first decision is which board is on the bench. The second is where to
look. An electrical answer should be traceable to the selected physical
land, the exact drawing and any assumptions used in the calculation.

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

## Four design studies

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
