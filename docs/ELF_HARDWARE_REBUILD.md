# ELF source rebuild · 27 November 2026

The carrier now uses the supplied Altium design instead of approximate
boxes positioned by eye. Source files were copied read-only from the
cluster Mac through the cluster. The raw copy remains outside this project
at `/Users/kq/moonsuite/inputs/elf2-hardware-20261127/`.

## Source and scope

- `05-1 源文件/ELF 2 V1.2.PcbDoc`: SHA-256
  `8350edae0c39a67b1477fef7e15093886ea1147981d9b459d585572d30be2608`.
- Carrier outline: 120 × 75 mm, corner radius 3 mm. Engineering bounds
  X 88.501105–208.501105, Y 67.5036–142.5036 mm.
- 468 footprints, including mechanical and fiducial footprints, of which 378 carry
  embedded STEP bodies. Original front/back placements, rotation, pad
  geometry, outer copper tracks/vias and silkscreen are retained.
- The importer did not map Mechanical 46. Three redundant outline
  segments shorter than 0.001 mm were omitted in a derived copy so the
  outline closes cleanly. Primary source files remain unchanged.
- Bodies absent from the embedded collection are simplified, located at
  the actual footprint. This includes the board-to-board sockets, buttons,
  HDMI and OTG connector bodies. The imported stack-up is not a separately
  measured mechanical thickness specification.

The FET3588-C is not in the carrier PCB design. Its 50 × 68 mm outline comes
from [Forlinx's specification, page 3](https://www.forlinx.com/activity/FET3588-C_FET3588J-C_Product_spec.pdf).
The earlier photograph plane has been removed. All 93 visible packages now
have independent mesh geometry, including ceramic bodies, metal terminals,
inductors, QFN pads and the RK3588 lid. Package positions, heights and
underside connectors are reconstructed from `board.jpg` and remain
approximate. `CORE.*` names identify these reconstructed objects. They are
not verified SOM designators. No SOM BOM or internal netlist was supplied.
The antenna panel, SMA connectors, antennas and cables are also mesh
reconstructions from the photo, with approximate dimensions and cable paths.

## Geometry pipeline

1. `kicad-cli pcb import --format altium` imports into a raw-input checkout.
2. `moon run scripts/inspect-pcb.mbtx --clean INPUT OUTPUT` removes the
   three degenerate outline segments from that derived copy.
3. `moon run scripts/inspect-pcb.mbtx CLEAN OUTPUT_DIRECTORY` extracts the
   original footprint, pad, value and net metadata. Its `all.json` becomes
   `web/elf-placements.json`.
4. `kicad-cli pcb export glb --include-tracks --include-pads
   --include-silkscreen --include-soldermask` exports the derived PCB.
5. `moon run scripts/merge-cad.mbtx INPUT.glb MERGED.glb` merges face
   primitives within each mesh/material. Nodes, transforms and vertex
   coordinates remain unchanged: 109,731 primitives become 1,378.
6. `gltf-transform meshopt MERGED.glb public/models/elf-carrier.glb
   --level medium --quantize-position 16` produces an 8,514,168-byte asset.
   Compression introduces bounded position quantization per mesh. This is
   a visual model, not a fabrication export.
7. `moon run scripts/verify-elf.mbtx` checks the asset, named CAD nodes,
   footprint population, P26/P28 pad counts, P26 pad orientation and the
   render budget. The production build runs this check automatically.
8. `moon run scripts/generate-hardware.mbtx` generates the MoonBit catalog
   from the same carrier metadata and `web/elf-core-parts.json` used by the
   renderer. The catalog includes 573 identities. Shared PBR materials
   unify imported CAD and reconstructed components without photograph maps.

The browser transforms millimetres at 0.04 scene units/mm, rotates the PCB
180° around the vertical axis to match the supplied photo, and preserves
the named anatomical groups. The first P26 pad is at (96.871105, 72.2606)
in source coordinates, hence the right end of the photographed header.

## Verification

The rebuilt model was inspected in top, isometric, exploded and underside
views. Assembly selection and the wiring lesson use the same source model.
Component selection, value/presence editing, PCB net tracing and jumper
wiring now use its component registry. All 40 P26 pads are available.
See `UNIFIED_COMPONENT_MODEL.md` for solver coverage and limitations.
Domain tests, source-asset checks and the production build are recorded in
`VERIFICATION.md`. The model does not qualify physical pin orientation or
the unbuilt automatic half-duplex interface electrically.
