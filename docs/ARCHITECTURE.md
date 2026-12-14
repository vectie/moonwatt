# MoonWatt Architecture

MoonWatt (`vectie/moonwatt`) is a standalone MoonBit module (`preferred_target = "js"`) for electronics study, KiCad PCB copper inspection, and local circuit modeling. A local `moon.work` file isolates the module from MoonRobo's native learning and hardware dependencies.

For UI navigation and screen-level contracts, see [Design](DESIGN.md) and [Product Contract](PRODUCT_CONTRACT.md). For component identity across views, see [Unified Component Model](UNIFIED_COMPONENT_MODEL.md).

## Package Structure

| Package | Target | Responsibility |
| --- | --- | --- |
| Root (`vectie/moonwatt`) | Any (JS primary) | Pure domain models: board catalogs (`catalog.mbt`, `hardware.mbt`, `connected.mbt`, `ecb.mbt`), ELF wiring atlas (`elf_wiring.mbt`), passive parser (`passive.mbt`), static electrical checks (`electrical.mbt`), circuit netlists (`circuit.mbt`), lessons (`missions.mbt`), and robot test-drive kinematics (`drive.mbt`) |
| `pcb` | Any (JS + native) | Pure evidence engine: KiCad S-expression and Altium CFB parsing (`sexpr.mbt`, `altium_*.mbt`), copper extraction and conservative continuity (`copper_*.mbt`, `continuity.mbt`, `route.mbt`), local circuit neighborhood and experiments (`neighborhood.mbt`, `experiment.mbt`, `impact.mbt`), photo registration and dispute ledgers (`photo*.mbt`), revision/CAM/DRC checks (`revision.mbt`, `cam_check.mbt`, `placement_check.mbt`, `review*.mbt`), and SVG plotting (`plot*.mbt`, `board_plot.mbt`) |
| `main` | JS (`esm`) | Rabbita web application: board library, linked `3D Board`, `Copper`, and `Circuit` views (`board_*.mbt`), standalone lab (`explore.mbt`, `hardware_view.mbt`, `kit_view.mbt`), T1 console (`console_r2_*.mbt`), and advanced PCB inspector (`pcb_*.mbt`) |
| `app/pcb_worker` | JS (`esm`) | Dedicated browser Web Worker wrapping `pcb/` so KiCad parsing, copper topology solving, and experiment replay run off the main UI thread |
| `web/host` | JS | Thin MoonBit-to-browser JS FFI bindings shared by `main`, `app/pcb_worker`, and `web/viewport` |
| `web/viewport` | JS (`esm`) | MoonBit 3D scene controller for camera presets, orbit/zoom, pointer picking, selection projection, and Meshopt-compressed GLB loading |
| `cmd/pcb` | Native | Read-only native CLI for whole-board audits, source queries, and regression checks against `pcb/` |
| `cmd/console_electrical` | Native / JS | CLI runner for R01 handheld console DC fixtures using the root electrical solver |

## Runtime Data and Control Flow

```
Local .kicad_pcb / Case JSON / Bundled Catalog
        │
        ▼
┌───────────────────┐     JSON messages      ┌────────────────────┐
│  main (Rabbita)   │ ◄────────────────────► │   app/pcb_worker   │
│  Session & Views  │                        │   (Web Worker)     │
└────────┬──────────┘                        └─────────┬──────────┘
         │                                             │
         │ camera / selection / model ID               │ invokes
         ▼                                             ▼
┌───────────────────┐                        ┌────────────────────┐
│   web/viewport    │                        │    pcb (pure)      │
│  + moonrend-v1    │                        │  Copper & Circuit  │
│  (WebGL 2 / GLB)  │                        │  Evidence Engine   │
└───────────────────┘                        └────────────────────┘
```

1. **Session ownership**: `main` holds one shared session covering the active board, source digest, physical land selection, copper layer filter, and editable model draft. Switching between `?view=board`, `?view=copper`, `?view=circuit`, and `?view=investigations` mounts only the active view while keeping session state intact.
2. **Off-thread PCB analysis**: Local KiCad source bytes remain in `app/pcb_worker` memory. Every request and response carries the source digest and request token so delayed worker replies never overwrite a newer selection or board.
3. **3D viewport isolation**: `web/viewport` calls the versioned local WebGL 2 renderer (`web/moonrend-v1.mjs`) and on-demand Meshopt decoder for the five packaged GLB models. The loader accepts only packaged model IDs and never mutates circuit models or fabrication records.
4. **Native tooling parity**: `cmd/pcb` and `scripts/*.mbtx` import the same `pcb/` and root packages directly, keeping browser calculations and native audit scripts aligned.

## Key Boundaries

- **Pure logic vs. browser I/O**: Domain models, passive parsing, continuity solving, and UI state live in MoonBit. JavaScript stays limited to `web/moonrend-v1.mjs`, Vite bundling, and minimal browser host bindings (`web/host`, `main/pcb_browser.mbt`).
- **Evidence vs. inference**: Witnessed copper geometry carries source UTF-16 offsets and SHA hashes. Photo hypotheses, functional inference overlays on the ELF wiring atlas, and editable branch assumptions stay separated from verified CAD connectivity.
- **No physical hardware transport**: None of the packages expose serial, WebUSB, SSH, Bluetooth, JTAG, flashing, or motor write endpoints. Reloading a local file route clears worker memory and prompts the user to reselect the file.
- **Read-only manufacturing review**: Native scripts (`scripts/export-elf-jlc.mbtx`, `scripts/pcb-fabricate.mbtx`) coordinate external KiCad CLI plotting and run structural checks in MoonBit. Outputs land in ignored `_build/` directories and stay marked for review.

## Build and Packaging Pipeline

Build orchestration uses MoonBit `.mbtx` scripts under `scripts/`:

- `scripts/browser.mbtx` (`npm run predev`, `npm run verify:browser`): Compiles `main`, `app/pcb_worker`, and `web/viewport` for JS, bundles them with esbuild, and syncs packaged worker, viewport, and JSON catalog artifacts into `public/`.
- `scripts/build.mbtx` (`npm run build`): Runs browser packaging and Vite production bundling into `dist/`.
- `scripts/prepare-site.mbtx`: Emits a standalone static export under `_build/moonwatt-site/`.
- `scripts/verify-board-workspace.mbtx`: Exercises portable board-workspace regression fixtures.

Verification commands and known runtime pitfalls are recorded in [Engineering Handoff](project/HANDOFF.md).
