# Routed two-layer carrier files

MoonWatt accepts explicit routed geometry in `moonwatt.pcb/v1`. MoonLink's
T1 console generator writes this JSON alongside its editable board. Coordinates
are in millimetres with the origin at the top-left corner of a rectangular
outline. Features are axis-aligned rectangular pads, circular pads and vias,
and straight constant-width round-ended segments. The source includes named
nets, pad identities and drills.

~~~sh
moon run --target native scripts/pcb-fabricate.mbtx -- <board.pcb.json> --check
moon run --target native scripts/pcb-fabricate.mbtx -- <board.pcb.json> <empty-output-dir>
~~~

The checker rejects disconnected nets, copper clearance below 0.20 mm,
insufficient soldermask web for 0.05 mm openings per side, board-edge clearance
below 0.30 mm, drill clearance below 0.25 mm, and plated lands with less than
0.15 mm radial annulus. Plated pads and vias join layers. Crossing segments on
opposite sides remain independent nets.

The exporter writes Gerber front/back copper, soldermask and profile, plus
separate plated and unplated Excellon drills. Gerber and drill coordinates use
the same bottom-left origin. The first release covers the carrier's routed
patterns. Edit routing in the source generator. Pours, arc routing, slots,
a graphical PCB editor and native silkscreen are still open. Inspect the
fabricator's CAM rendering before placing an order.
