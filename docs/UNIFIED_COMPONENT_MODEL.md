# Unified component model

The ELF view has one selectable component registry: 468 original carrier
footprints, 93 reconstructed SOM packages, six SMA connectors and six board
or connector assemblies (573 identities). Imported CAD and constructed
meshes use the same physical material palette. There is no board photo
plane. Text labels use transparent glyph maps.

`web/elf-placements.json` retains carrier designators, values, footprints,
pad coordinates and original net names. `web/elf-core-parts.json` describes
reconstructed SOM meshes. `scripts/generate-hardware.mbtx` generates
`hardware_data.mbt` from these inputs, preventing renderer/editor identity
drift. CORE identities are approximate visual reconstructions; unavailable
SOM pins and values are explicitly absent rather than invented.

The inspector supports selection from the model or catalog, component
focus, presence changes, resistor/capacitor value edits, pin/net inspection,
net highlighting and removable pad-to-pad jumpers. A jumper can start on
one component and end on another. Tracing follows both original PCB nets
and added wiring. Bench resistor/capacitor modules participate in the same
analysis, using their A/B terminals. Existing lessons, assembly, quizzes,
robot views and reference wiring remain available.

## Electrical behavior

`electrical.mbt` solves linear nodal equations for resistors and capacitors.
DC opens capacitors. RC uses backward Euler at a fixed 1 ms simulation
step, preserving capacitor voltage between steps and pause/resume. The
100 ms interface timer deliberately slows playback; displayed analysis
time and waveform intervals are simulation time, not wall time.

Supply net and voltage are explicit boundary conditions relative to GND.
The inspector accepts 0–24 V and rejects invalid input. Changing a supply
pauses playback and marks readings stale until the next solve/step; the
previous capacitor state remains available for discharge experiments.
Topology/value changes clear old analysis. Reset analysis clears capacitor
history. Voltages, branch currents and resistor dissipation are reported;
floating networks remain unknown. Contradictory sources and wire/jumper
chains connecting different source voltages fail analysis.

Zero-ohm resistors and wires use a 1 mΩ approximation. Initial capacitor
voltages are zero. Values such as 4K7, 0R, 100nF and 1uF are parsed with
their SI scale. NC/DNP and unspecified source values are excluded.

The supplied material does not contain behavioral models for RK3588,
memory, regulators, USB, RF or other semiconductors. Those devices expose
known connectivity only, and their pin currents/outputs are unmodeled.
The application does not boot the SoC, execute its firmware or emulate
the complete board. Teaching missions use their existing behavioral
models and graph checks; essential ELF component removal blocks lesson
Run. Nothing in this application communicates with physical hardware.
