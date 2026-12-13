# MoonWatt Product Contract

[English README](../README.md) | [中文文档](../README_CN.md)

## Component Class and Maturity

`vectie/moonwatt` (`0.1.0`, `Apache-2.0`, `preferred_target = "js"`) is a standalone MoonBit web application and library for electronics study, PCB copper inspection, and local circuit modeling. Its local `moon.work` file keeps it isolated from MoonRobo's native learning and hardware dependencies.

The project is an active, offline-capable browser workspace. MoonBit owns UI, state, catalogs, evidence graphs, electrical checks, and lessons. Automated checks cover both MoonBit logic (`moon test --target js`) and headless WebGL asset loading (`npm run test:renderer`).

## Owned Responsibilities

### Board-First Inspection Flow

MoonWatt starts in a board library (`http://127.0.0.1:5186/`) with bundled board studies (ELF 2 V1.2, ESP32-S3, PRX100-D), local KiCad `.kicad_pcb` imports, and saved investigation cases. One shared selection tracks the active board, source revision, physical land or pin, copper layer filter, and editable model draft across three linked pages: `3D Board` (`?view=board`), `Copper` (`?view=copper`), and `Circuit` (`?view=circuit`).

### PCB Evidence and Local Circuit Modeling

The `pcb`, `app/pcb_worker`, and `cmd/pcb` packages parse KiCad designs and resolve witnessed copper continuity from saved geometry with source-line citations. Users can cut tracks in isolated copies, compare revisions or CAM outputs, inspect DRC locations, maintain an editable dispute ledger for photo-to-schematic reconstruction, and export or replay JSON cases.

Local DC and RC modeling runs over evidenced routes. On the full ELF board it covers all 329 passive positions (including 13 marked DNP), multi-hop resistor chains, editable branch assumptions, and manual DC observation comparisons. The two-layer carrier workflow (`docs/PCB_FABRICATION.md`) checks explicitly routed geometry and emits Gerber files alongside separate drill files.

### Electronics Lab and Study Catalogs

Separate tabs host the learning lab (`?lab=1`), the Vectie T1 handheld console workbench (`?console=r2` / mission 13), and the standalone advanced PCB inspector (`?inspect=pcb`).

Bundled catalogs include eight reference boards, the ELF P26 study, PRX100-D (936 schematic identities, 3,424 pins), the dual USB-C S3-N16R8 photo model (35 reconstructed objects, 44 header contacts), the separate ECB RK3588 reference kit, eleven reference circuit missions, one ELF mission, free build netlist checks, and ten study robots with assembly, quizzes, and bounded test-drive animations. The ELF wiring atlas covers all 400 logical module-boundary contacts on carrier P1 to P4 with a separately labeled functional inference overlay.

### MoonBit-Owned Runtime and Build Scripts

JavaScript stays scoped to the local MoonRend WebGL 2 module (`web/moonrend-v1.mjs`), on-demand Meshopt decoding for five compressed GLB models, pointer picking, browser glue, animation, and optional synthesized audio. Production builds (`scripts/build.mbtx`) and isolated static site exports (`scripts/prepare-site.mbtx`) are authored in MoonBit `.mbtx`.

## Excluded Responsibilities

- Physical hardware transport stays out of scope. MoonWatt exposes zero serial, WebUSB, SSH, Bluetooth, JTAG, firmware flashing, motor write, or stored physical target endpoints.
- Circuit Run executes predefined behavioral lesson models. Displayed Arduino and MicroPython snippets serve as reference firmware and are never compiled or executed. Free build validates netlists without running arbitrary user firmware or HDL.
- Static electrical checks catch explicit-net shorts, output conflicts, obvious overvoltage, and motor/logic mixing. They do not replace SPICE analog simulation, thermal analysis, timing sign-off, or physical build readiness checks.
- Manufacturing review flags unresolved release issues. The current ELF carrier package is not ready to order, and neither proposals nor SOM overlays serve as fabrication drawings.
- Domain models and UI state stay in MoonBit. React applications and JavaScript domain logic are excluded.
- Missing vendor artifacts (including the FET3588-C internal schematic, BOM, and netlist, plus unresolved S3 internal wiring) stay explicitly labeled as unknown or "Not published."
- Robot test-drive motion is a bounded animation, not a validated dynamics engine or performance benchmark.

## Current Capability Matrix

| Capability | Surface / Package | Current Scope | Evidence and Limits |
| --- | --- | --- | --- |
| Board-first navigation | `main`, `web/moonrend-v1.mjs` | Library plus `3D Board`, `Copper`, and `Circuit` views sharing one selection | Local files stay in worker memory and must be reselected after reload |
| Copper continuity and diffs | `pcb`, `app/pcb_worker`, `cmd/pcb` | KiCad `.kicad_pcb` trace paths, source-line citations, cut experiments, revision and CAM diffs | Witnessed from saved geometry only. Missing source evidence stays explicit |
| Local DC/RC modeling | root package, `pcb` | Passive networks (329 ELF positions incl. 13 DNP), multi-hop chains, RC step trials, manual DC comparison | Predictions depend on editable assumptions. Unmodeled undriven devices remain unknown |
| Photo reconstruction | `pcb` (`photo*.mbt`) | Front/back board photo inspection and editable disputed-link ledger | Reconstructed links stay distinct from verified CAD copper |
| Two-layer fabrication export | `pcb`, `docs/PCB_FABRICATION.md` | Routed carrier geometry checks, Gerber output, separate drill files | Review output only. Does not certify manufacturing release |
| Board and robot lab | root package, `main` | 8 reference boards, ELF P26, PRX100-D, S3-N16R8, ECB kit, 12+ missions, T1 console, 10 robots | Behavioral lesson models and bounded kinematics animation only |
| Renderer asset checks | `web/renderer.test.mjs` | Headless checks of 5 GLB assets, CAD transforms, drilled outlines, and cable geometry | Accepts only packaged model IDs. Requires no physical device |

## Quick Start and Verification Commands

Run from `/Volumes/Vectie/Codespace/moonwatt`:

```sh
# Install dependencies and start local dev server (http://127.0.0.1:5186/)
moon update
npm ci
npm run dev

# Static checks, unit tests, interface sync, formatting, and production build
moon check --target js
moon test --target js
npm run test:renderer
moon info --target js
moon fmt
npm run build

# Preview production bundle on http://127.0.0.1:4186/
npm run preview

# Prepare isolated static export under _build/moonwatt-site/
moon run scripts/prepare-site.mbtx
```

After editing MoonBit sources while Vite is running, rebuild with `moon build --target js --release main` and reload the browser.

## Boundaries and Limitations

- Reloading the browser restores lab wiring and progress with Run stopped. Local PCB files stay on the user's machine and must be reselected after reload, so export a case JSON before switching designs or reloading.
- Evidence coverage varies by board. The ELF carrier has catalog geometry, a public UART excerpt, and a separate full local review board, while FET3588-C SOM internals are absent from the inventoried archive. PRX100-D schematic connectivity remains separate from reconstructed placement, and S3-N16R8 internal nets remain unverified.
- Functional inference overlays on the ELF wiring atlas stay visually separate and never participate in DC or RC calculations.
- English source names and physical units stay intact alongside keyboard alternatives to canvas picking, visible focus, light and dark themes, reduced motion, and narrow-screen layouts (`390 x 844` verified without horizontal overflow).
