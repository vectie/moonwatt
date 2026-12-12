# Verification

## User PRX100-D and ESP32-S3 boards · 27 November 2026

- Read-only `.191` USB/udev enumeration matched the historical PRX100
  Digilent identity. The two latest Downloads photographs confirmed the
  PRX100-D and S3-N16R8 dual USB-C board. No serial/JTAG connection,
  reset, firmware upload or physical programming was performed.
- Original Altium PDF bookmark trees yielded 936 PRX100 component identities,
  3,424 unique pins and zero conflicting net assignments. Multipart FPGA
  symbols merge into all 676 U7 balls. Netlist checks cover UART direction,
  50 MHz input, scoped source nets and exclusion of unresolved R/C values.
- The S3's 44 header positions follow photo labels compared with Espressif's
  DevKitC-1 table. The 35-object model is a photo reconstruction, so internal
  component nets, package pins, fitted values and RGB pin remain unverified.
- All 44 MoonBit tests pass. Added coverage includes source-graph identities,
  logical header boundaries, independent edits/jumpers, counter wrap/pause,
  controller-removal gating and stopped navigation.
- Browser checks: U7:L17 traces TTL_TX across three source components.
  Editing R9 to 4K7, wiring its pin 2 to U2:3/GND and applying a virtual
  3.3 V source at D_P yields 0.702 mA and 2.317 mW. Switching to S3 exposes
  zero PRX100 resistor/link models. Test edits/jumper were reset afterward.
- PRX100 SW0 + SW3 yields output 9, and S3 red + blue yields output 5. The
  virtual counter advances and pauses. Reload restores Stopped/output 0.
  Lessons are predefined behavioral models, not HDL/firmware execution.
- Both reconstructed boards were checked in top/isometric views. Camera
  framing uses their own bounds, and dark headers match the supplied photos.
  At 390 × 844, document width stays 390 px. No browser errors were captured.
  The viewport override was restored and lessons were left stopped.
- Unknown component placement/package/pad dimensions are clearly labeled.
  Known PRX100 net topology is not presented as recovered copper routing.
  Existing ELF and ECB source-verification checks continue to pass.

## ELF module boundary and modular robot proposal · 27 November 2026

- Full `/Volumes/VECTIE/ELF` tree inspected on the cluster Mac, including
  hidden entries, the vendor directory index, both SDK readmes, quick-start
  and build manuals. No SOM schematic, BOM, netlist, PCB or archive found.
  Folder 07 contains documentation indexes only, and the listed hardware tutorial
  is absent. Retained inventory and evidence hashes are in the wiring audit.
- 400 logical boundary contacts map to carrier P1–P4 pins 1–100: 292 named,
  108 unassigned. Mechanical pads 101–104 stay out of the module boundary.
  This uses carrier numbering, not verified Forlinx SOM pin designators.
- Exports contain 468 carrier footprint/value records, 2,101 numbered carrier
  pad records and 400 boundary contacts. Carrier parts are not a manufacturer
  purchasing BOM or proof of fitted/DNP state.
- All 39 MoonBit tests pass. New coverage checks unique boundary contacts,
  original power/ground identity, no ECB net leakage, unknown chip pin data,
  unchanged solver topology when hypotheses/profile selection changes,
  profile separation, source-net tracing and saved-state migration.
- `moon info --target js`, `moon fmt`, both source-verification scripts and
  the production build pass. Public API additions are the boundary contact
  and proposal records plus their access/classification functions.
- Browser: searching P3:91 returns the 12 V module input. Selecting the
  logical boundary shows all 100 contacts and traces 12 components on its
  original net. An explicit virtual 12 V source reads 12 V at CORE.J3:91.
- The optional dashed functional overlay, corrected connector alignment,
  top/exploded views and E1/T1 proposal switching were inspected. Inferred
  internal links do not participate in DC/RC analysis.
- At 390 × 844, the atlas and contact table stay within a 390 px document.
  UART9 search exposes P4:21 TX and P4:23 RX. The pin matrix scrolls within
  its panel. No captured browser errors. Viewport override was restored,
  inference overlay disabled and analysis left stopped after verification.

See [wiring evidence](../public/elf-wiring-audit.txt) and
[robot interface proposal](../public/robot-board-proposal.txt).

## ECB RK3588 kit · 27 November 2026

- All 35 MoonBit tests pass. New tests cover all 1,409 identities, the
  1,088-pad SoC, source net aliases, 380 connector joins, NC/ground
  boundaries, connector removal, explicit supply transfer, cross-board
  camera tracing, independent ELF/ECB edits and clean return to the ELF inspector.
- Production browser: all four CAD-derived boards load without console
  errors, and fitting the kit exposes 380 named-net contacts across six links.
- The camera lane traces six components across three board-local nets.
  Removing its cable immediately reduces this to four components/two nets.
- DC analysis applies 4 V on the carrier and measures 4 V at the core's
  `VCC4V0_SYS` through BTB1. Unmodeled signal outputs remain floating.
- Core stacking uses the common XY offset of all four source BTB positions.
  The exploded view separates the SOM and displays schematic connector
  guides. Both views were inspected in the production preview.
- At 390 × 844, all boards fit the scene, controls remain accessible, and
  the pin matrix scrolls within its panel without page-level overflow.
  Returning to Boards restores the ELF P26 inspector correctly.
- Filtering the SoC pins to AN30 exposes its source camera-lane net. A
  custom cross-board jumper from the core's 4 V rail to carrier ground
  reports a supply short. Resetting the edits removes that jumper.
- Removing BTB1 changes the fitted count to 5/6 and labels its link
  "Connector removed". Restoring it returns to 6/6, and DC again reads 4 V at
  the core. The final preview retains the connected, stopped configuration.

See `ECB_RK3588.md` for provenance, pin maps, licensing and model limits.

## Unified component editor and analysis · 27 November 2026

- All 30 MoonBit tests pass, including voltage dividers, value replacement,
  removed components, floating nets, contradictory sources, chained wire
  shorts, RC charge/discharge, real R81/C20 connectivity, bench resistor
  wiring, saved-state migration, lesson gating and analysis invalidation.
- `moon info --target js` and `moon fmt` pass. The generated public API adds
  component metadata/edits and electrical model/result types and functions.
  Existing public declarations are retained.
- Production build and source checks pass: 573 identities, 468 carrier
  footprints, 378 embedded bodies, 93 reconstructed core packages, original
  header net names and coordinates, 1,378 CAD primitives, 8,514,168 bytes.
  The board photograph asset is absent.
- Production preview: shared finishes and independent SOM meshes inspected
  in normal and component-focus views, with light and dark themes.
- Editing R81 to 4K7 clears computed readings. Removing/restoring it changes
  the resistor model count. A 25 V supply fails without advancing time.
- A jumper between R81:2 and C20:2 persists across component selection.
  Tracing follows both nets and six source components. RC analysis reports
  1.649 V after 1 ms, charging on the next step, then 1.237 V after switching
  the source off and stepping again. Current direction changes correctly.
- A 1K bench resistor wired through the inspector to P26:1 and P26:6 reads
  3.299 mA and 10.889 mW in the supplied source network.
- The original 11-wire ELF lesson runs with its virtual serial output and
  stops normally. All 40 P26 pin controls remain available.
- The 390 × 844 mobile workbench and component editor fit without page-level
  horizontal overflow, and voltage/current controls remain usable. Temporary
  viewport and theme overrides were restored. No captured console errors.

See `UNIFIED_COMPONENT_MODEL.md` for explicit unmodeled device behavior.

## ELF CAD rebuild · 27 November 2026

- All 16 MoonBit tests pass. `moon info --target js` and `moon fmt` pass.
  Both generated interfaces match the preceding published version.
- `scripts/verify-elf.mbtx` passes: 468 source footprints, 378 with embedded
  bodies, P26/P28 pad counts and original P26 pad coordinates, named GLB
  component nodes, 1,378 rendering primitives, 8,514,168-byte CAD asset.
- Production build succeeds and serves the CAD asset with
  `Content-Type: model/gltf-binary`.
- Production preview inspected in isometric, top, exploded and underside
  views. Underside lighting exposes the real bottom silkscreen and parts.
- At that revision, manual P1-to-3V3 wiring, all 11 reference connections, virtual Run/Stop,
  and stopped reload behavior pass with the imported model. The four
  interactive ELF pins use original numbered P26 pad coordinates.
- Ordered first-part assembly and all-eight-group completion pass.
- The narrow workbench fits the complete ELF/antenna/interface/servo scene
  after the camera was changed to use model bounds and viewport aspect.
- No captured browser console errors in these checks.

See `ELF_HARDWARE_REBUILD.md` for provenance and reconstruction limits.

## Automated

- `moon check --target js`
- `moon test --target js`: catalog, every reference mission, cyclic net
  traversal, invalid endpoints, shorts, motor/logic isolation, voltage
  mismatches, output conflicts, incomplete Run, undo, component removal,
  workspace reset, assembly ordering, and first-try/hint scoring.
  Kinematic tests cover bounded integration, stopping at the yard boundary,
  jump peak, and return to ground without automatic repetition.
- `moon info --target js` and `moon fmt` passed, and the generated API was reviewed.
- `npm run build`: MoonBit JS release and Vite production assets.

## Browser

Verified in the in-app browser at the default 1280 × 720 viewport and a
390 × 844 phone viewport:

- Original procedural ELF/interface/servo scene and front-facing robot.
- Manual ELF pin pair, reference netlist, Run/Stop and virtual serial output.
- Knob dimmer at 50% and keyboard End to 100%: ADC changes from 511 to 1023,
  PWM from 127 to 255, brightness from 50% to 100%.
- Reload preserves wiring/input/progress while Run returns to stopped.
- Robot workspace, ordered first-part placement, auto-build completion.
- Quiz correct answer, next question, hint feedback and scoring.
- Comparison sorting by mass puts Stretch first, while unpublished values remain
  explicitly marked.
- Virtual Run displays 120 cm/s and accumulated distance, stops at the
  300 cm yard edge, Jump records height, and Reset clears the virtual pose
  and readouts. No console errors during this flow.
- Compare-to-hangar navigation remounts a working canvas.
- Light/dark theme and phone layout verified, with no page-level horizontal overflow at
  390 px.
- No captured browser console errors during these flows.

These checks establish the educational application's behavior. They do not
qualify a physical circuit, validate robot dynamics, compile the displayed
reference firmware, or test the custom interface hardware.
