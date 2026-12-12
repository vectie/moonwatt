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
SOM pins and values stay explicitly absent and are never invented.

The inspector supports selection from the model or catalog, component
focus, presence changes, resistor/capacitor value edits, pin/net inspection,
net highlighting and removable pad-to-pad jumpers. A jumper can start on
one component and end on another. Tracing follows both original PCB nets
and added wiring. Bench resistor/capacitor modules participate in the same
analysis, using their A/B terminals. Existing lessons, assembly, quizzes,
robot views and reference wiring remain available.

## Electrical behavior

`electrical.mbt` solves linear nodal equations for resistors and capacitors.
DC opens capacitors. RC uses backward Euler. **RC window · 80 samples**
offers steps from 1 ns to 10 ms and defaults to 1 ms. Each interface tick
advances one step. Pause and resume preserve capacitor voltage. Changing
the window resets the history so a trace has one time scale. The inspector
also compares a grounded single-capacitor step with its analytic response
in [Local circuit](BOARD_WORKSPACE.md#calculate-at-a-physical-land).

Supply net and voltage are explicit boundary conditions relative to GND.
The inspector accepts 0–24 V and rejects invalid input. Changing a supply
pauses playback and marks readings stale until the next solve/step. The
previous capacitor state remains available for discharge experiments.
Topology/value changes clear old analysis. Reset analysis clears capacitor
history. Voltages, branch currents and resistor dissipation are reported, while
floating networks remain unknown. Contradictory sources and wire/jumper
chains connecting different source voltages fail analysis.

Zero-ohm resistors and wires use a 1 mΩ approximation. Initial capacitor
voltages are zero. Values such as 4K7, 0R, 100nF and 1uF are parsed with
their SI scale. The shared [passive reader](../passive.mbt) preserves
tolerance separately from nominal value. Use explicit mΩ and MΩ for
milliohms and megohms. Bare lowercase m on a resistor is ambiguous.
The catalog panel lists exclusions by reason. Select a part to compare
the original marking with an override. DNP, NC and unspecified source
values remain outside the default calculation.

The supplied material does not contain behavioral models for RK3588,
memory, regulators, USB, RF or other semiconductors. Those devices expose
known connectivity only, and their pin currents/outputs are unmodeled.
The application does not boot the SoC, execute its firmware or emulate
the complete board. Teaching missions use their existing behavioral
models and graph checks. Essential ELF component removal blocks lesson
Run. Nothing in this application communicates with physical hardware.
