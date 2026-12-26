<img align="right" src="assets/moonwatt.svg" width="88" height="88" alt="MoonWatt" />

# MoonWatt

[中文文档](README_CN.md) | [Product Contract](docs/PRODUCT_CONTRACT.md)

An independent MoonBit repository: explore electronics, connect
circuits, assemble study models, and learn how robots work. The name is
`moon` + `watt` (four letters).

Repository: [vectie/moonwatt](https://github.com/vectie/moonwatt).
The local checkout is `~/Workspace/moonwatt`, separate from MoonRobo.

Start in the [board library](http://127.0.0.1:5186/). Choose ELF 2 V1.2,
ESP32-S3 or PRX100-D, open your own KiCad design, or resume a case.
The [board-first workflow](docs/BOARD_FIRST.md) follows one physical
pin from its location to its saved copper and local circuit model.
The **ELF 2 V1.2 neck interface** mission stays in the lab. This educational
application has no robot transport or physical execution endpoint.

## Run

Use MoonBit, Node.js 22.13 or later and npm. From this directory run

```sh
moon update
npm ci
npm run dev
```

For a quick UART study open [3D Board](http://127.0.0.1:5186/?view=board),
[Copper](http://127.0.0.1:5186/?view=copper) or
[Circuit](http://127.0.0.1:5186/?view=circuit). Use the header to move
between the three pages with the same selection, layer and model draft.
Use **Open PCB** to load a local design. Choose **Investigations** for
photos, reconstruction, revision comparison and case replay in the same
session. Export a case before switching designs or reloading. Local files
must be reselected after a reload.

**More tools** opens [the lab](http://127.0.0.1:5186/?lab=1), the T1
console and [the PCB inspector](http://127.0.0.1:5186/?inspect=pcb)
in separate tabs. `predev` compiles the application, worker and viewport.
After editing MoonBit or the packaged renderer, run `moon run scripts/browser.mbtx`
and reload the browser. Vite updates CSS changes.

```sh
moon check --target js
moon test --target js
moon info --target js
moon fmt
npm run build
npm run verify:browser
```

The production site is emitted to `dist/`. `npm run preview` serves that
output on port 4186. All authored build orchestration is MoonBit `.mbtx`.
The repository's `moon.work` keeps this module independent of MoonRobo's native
learning and hardware dependencies.

`moon run scripts/prepare-site.mbtx` prepares an isolated source/static export
under `_build/moonwatt-site/` within this checkout.

The [two-layer PCB fabrication workflow](docs/PCB_FABRICATION.md) checks
explicitly routed carrier geometry and writes Gerbers and separate drill files.

Open **More tools → Advanced PCB inspector**, or follow a pin from the lab. Start with
**Open ELF UART excerpt** and **Trace P26:8**. The
[board workspace guide](docs/BOARD_WORKSPACE.md) covers witnessed paths,
isolated experiments, front and back evidence, DRC locations, parts research,
revision and CAM comparisons, and reopening a local case. The
[investigation guide](docs/PCB_INVESTIGATION.md) covers measurement limits,
whole-board audits, source inspection and photo-to-schematic reconstruction.
See the [verified ELF results](docs/ELF_SOURCE_INVESTIGATION.md).
The **Manufacturing review** tab imports the native
[ELF carrier export investigation](docs/ELF_JLCPCB_REPLICA.md), including original
Altium comparisons, BOM specifications, stackup and checked fabrication outputs.
The current package has unresolved release issues and is not ready to order.

The [workspace plan and results](docs/BOARD_WORKSPACE_V2.md) follow the
[product review](docs/MOONWATT_PRODUCT_REVIEW.md#after-the-seven-phases).
On the tested ELF carrier, trace P26 pin 6 to either P18:E1 land by source
line. With just the bundled UART excerpt, choose a track to cut in a copy,
predict the result, then export and rerun the experiment on the same design.
The [circuit investigation update](docs/BOARD_WORKSPACE_V3.md) follows
the [post-v2 review](docs/BOARD_WORKSPACE_NEXT.md). Follow both branches
of R81 and R83 in **Local circuit** on the full ELF design. Disputed
photo links stay in the editable ledger. Revision comparison shows the
terminals affected by a changed copper event. Try the [three-land example](docs/examples/three-land-branch.kicad_pcb)
to see how a network can split while the selected pair stays connected.

The [simulation review](docs/MOONWATT_SIMULATION_REVIEW.md) found 65 skipped
ELF resistors. The [five completed phases](docs/BOARD_WORKSPACE_V4.md)
account for all 329 passive positions, including 13 marked DNP. On the
full ELF board choose **Local circuit → Explore R29 and R32 → Model R29:2**.
Change a branch, explain the result and reopen it on the same source.
Without a private board, choose **Open 100 ns RC example** or replay
the [two recorded trials](docs/examples/rc-step.case.json).

[What circuit did we actually solve?](docs/MOONWATT_MODEL_SCOPE_REVIEW.md)
explains why two views can give different answers for the same ELF land.
The [v5 plan and results](docs/BOARD_WORKSPACE_V5.md) show how to extend
that calculation. On the full ELF board choose **Local circuit → Trace R37
to R36 → Model R37:1 → Follow through R37**. Or import the
[two-resistor chain](docs/examples/two-hop.kicad_pcb) and follow R602
from R602:1. The unloaded probe goes from floating to 3.3 V. Set the probe
to 0 V and inspect the midpoint. You can now compare a manual DC observation
and continue a saved case with its original trials intact.

## Included workflows

- **Your boards:** PRX100-D Artix-7 and the user's dual USB-C S3-N16R8
  photo board, each with its own mesh components, catalog, pins, edits,
  jumpers and isolated source graph. PRX100 has 936 schematic identities
  and 3,424 pins. The S3 model has 35 reconstructed objects and 44 header
  contacts. Virtual switch/counter and RGB lessons remain browser-only.
- [Connected-board sources and fidelity](public/connected-boards-evidence.txt)
  distinguishes original PRX100 schematic connectivity from reconstructed
  placement and unresolved S3 internal wiring. ECB is a separate reference.
- Eight reference boards plus the ELF P26 study, with original procedural 3D models,
  six camera presets, orbit, zoom, exploded views, and part selection.
- Eleven reference circuit missions, one ELF mission, and free build.
- The [Vectie T1 handheld console workbench](http://127.0.0.1:5186/#workspace=circuits&page=workbench&mission=13)
  models the Feather carrier inputs and their pull-ups. See the
  [electrical concept](public/t1-console-r0.txt) for the pin assignment.
- Searchable parts, pin-to-pin wiring, wire removal, undo, reference wiring,
  static electrical checks, progress, reference firmware, and a virtual serial
  panel with adjustable inputs.
- Ten robots, sortable comparisons, eight-part assembly, part quizzes with
  hints and first-try scoring, and virtual test-drive modes with bounded
  kinematics, direction controls, speed, distance, and jump readouts.
- Light/dark theme, optional synthesized ambience, full screen, keyboard pin
  controls, responsive layouts, saved workspace/progress, and shareable routes.
- ELF wiring atlas: all 400 module-boundary contacts, source net tracing,
  downloadable carrier parts/netlist and a separately labeled functional
  inference overlay. The FET3588-C internal schematic/BOM/netlist is absent
  from the fully inventoried supplied archive, so unknowns remain explicit.
- A modular robot-board proposal with shared compute/sensor/supervisor modules
  and distinct E1 and T1 motor-interface/power profiles. See the downloadable
  [interface proposal](public/robot-board-proposal.txt) and
  [ELF evidence audit](public/elf-wiring-audit.txt).

The application, worker, viewport, pointer picking, animation, and audio are
authored in MoonBit. [Browser packaging](scripts/browser.mbtx) combines
compiler output and local ESM dependencies with esbuild. The generated
worker, viewport and catalog in `public/` are build artifacts. Run
`npm run verify:browser` after a build to check all three byte-for-byte.

The browser uses the versioned local MoonRend module
[`web/moonrend-v1.mjs`](web/moonrend-v1.mjs) and WebGL 2. The on-demand viewport
includes the standalone [Meshopt decoder](public/meshoptimizer-LICENSE.md)
for the five compressed GLBs. The board loader accepts only the
packaged model IDs. `npm run test:renderer` checks all five assets, CAD
transforms, drilled outlines and cable geometry without opening a device.

## API example

```mbt check
///|
test "ELF study has separate motor and logic nets" {
  let lesson = @moonwatt.mission(0)
  assert_true(@moonwatt.ready(lesson, lesson.nodes, lesson.wires))
  assert_true(!@moonwatt.connected(lesson.wires, "elf.P1", "pan.VMOTOR"))
}
```

## Fidelity and limits

This reimplements the references' learning workflows in MoonRobo's design.
It does not copy their source code, music, or meshes. Models represent part
groups. ELF's carrier and the separate ECB kit use supplied CAD, with
reconstructed bodies where source geometry is unavailable. SOM internal
wiring and the future robot-board proposal are not fabrication drawings. Robot movement
is an animation, not a validated dynamics engine or a benchmark. Missing
source specifications remain “Not published.”

Circuit Run executes a predefined behavioral lesson model. The displayed
Arduino/MicroPython examples are reference firmware, not programs compiled
or executed by this application. Free build checks the netlist but does not
execute arbitrary firmware. The checker detects explicit-net shorts, output
conflicts, obvious overvoltage, and motor/logic mixing. It does not establish
analog behavior, loading, timing, thermal limits, or physical build readiness.

Reload restores wiring and progress while leaving Run stopped. No serial,
WebUSB, SSH, Bluetooth, motor writes, or stored physical targets are exposed.
The ELF automatic-direction interface remains a study of the recorded design.
Its physical assembly and electrical bring-up were not verified by this task.

See [reference crawl and feature mapping](docs/REFERENCE_AUDIT.md),
[design decisions](docs/DESIGN.md), [ELF photo comparison](docs/ELF_PHOTO_COMPARISON.md),
and [verification](docs/VERIFICATION.md).
