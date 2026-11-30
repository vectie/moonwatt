# Evidence-based PCB investigation

MoonWatt now has a source investigation package and a native CLI, written in
MoonBit. This is the first engineering-analysis layer alongside the educational
browser model. It is not yet a browser inspector or a registered MCP server.
REA in the sibling `rea` repository informed the tool design: bounded queries,
source identity, recoverable evidence, explicit uncertainty and a read-only
boundary. No REA runtime or code was imported.

## Start with design files

Run these from the independent MoonWatt checkout:

```console
moon build cmd/pcb --target native
moon run cmd/pcb --target native -- summary /path/to/board.kicad_pcb
moon run cmd/pcb --target native -- search /path/to/board.kicad_pcb UART
moon run cmd/pcb --target native -- component /path/to/board.kicad_pcb P26 0 50
moon run cmd/pcb --target native -- net /path/to/board.kicad_pcb UART6--UART9--TX 0 50
moon run cmd/pcb --target native -- evidence /path/to/board.kicad_pcb 630527 630759
moon run cmd/pcb --target native -- svg /path/to/board.kicad_pcb UART6--UART9--TX
```

The built executable is `_build/native/debug/build/cmd/pcb/pcb.exe`. It reads
files and writes results to stdout; it never edits the design or connects to
hardware. JSON errors have a nonzero exit status. `svg` writes an SVG document
on success; errors still use JSON. The binary can be invoked by an agent today.

Each JSON board result includes the input path, SHA-256, format version and
generator. Evidence spans reference the original decoded text: **zero-based,
half-open UTF-16 offsets**, plus one-based line/column. They are not UTF-8 byte
offsets. A BOM and CRLF remain part of the source identity. Read the hash before
reusing saved offsets after an edit. Evidence retrieval is limited to 16,384
UTF-16 code units per request; larger spans can be retrieved in adjacent chunks.

The parser accepts KiCad 6–10 syntax through board version `20260206`, including
legacy numeric net codes and newer net names. Missing or conflicting net
references fail instead of silently becoming ground or an empty-name net.
Unknown fields remain in the source. Quoted Unicode, escapes, comments and
resource limits are handled by the package's parser.

Component queries return source reference/value/footprint, original local pad
coordinates, transformed board anchors, pad types, shape declarations, drill
fields, layers and net assignments. Coordinates preserve the source decimal
lexemes and exact integer nanometres as JSON strings. Extra nonzero precision
beyond 1 nm is rejected. Cardinal rotations are exact; other rotations round
once to the nearest nanometre. The reported rounding is computational rounding,
**not board manufacturing accuracy**. Backside source coordinates are not
mirrored again; pad orientation is already in the board frame.

Net queries include pad membership and the original segment, arc, via, zone and
copper-graphic fields. Repeated pad numbers remain distinct records. Unknown or
unassigned nets stay null. A matching net name establishes declared membership,
not physical conduction. The current engine does not union copper shapes,
refill zones, run DRC or qualify a real board.

Queries paginate with offset/limit (default 50, maximum 100). `net` paginates
pads and copper independently and returns two next offsets. Source field trees
have a 256-node display budget, atoms a 2,048-unit budget, with explicit omission
counts and source spans. A truncated tree must not be interpreted as a complete
shape. The full original remains available through `evidence`.

## View actual routed evidence

`svg` draws real source segments at their declared width, vias at their declared
size/drill and pad **anchors**, with labels on the selected net. Background
routes give context; layers are superimposed. Yellow dots are anchors, not
evaluated pad copper. Curved tracks, zones/fills, copper graphics, pad shapes
and non-line outline items are explicitly counted as omitted. There are no
invented straight connections between pads. SVG text and attribute values are
escaped, and each route/anchor has a source-line tooltip.

For the existing ELF carrier, this command exports an investigation bundle and
checks all 40 P26 net assignments against the existing CAD catalog:

```console
moon run scripts/investigate-elf.mbtx /path/to/elf.kicad_pcb
```

It produces summary/P26/net JSON and TX/RX SVGs under
`_build/pcb-investigations/elf`. Raw input and derived full-board exports stay
outside Git. The original Altium file remains authoritative over its KiCad
conversion; this tool does not independently validate that conversion.

## Register photographs and record hypotheses

The photo path accepts PNG/JPEG headers and raw image bytes. It computes the
image hash and dimensions itself. It does **not** perform image decoding, OCR,
component detection or automatic trace recovery. Supply a landmark manifest:

```console
moon run cmd/pcb --target native -- photo /path/to/front.png /path/to/front-landmarks.json
```

The following manifest is an illustrative 1,000 × 1,000-pixel synthetic example,
not calibration data for the ELF carrier. Replace every datum and observation
with identified features from the actual image and measured/design coordinates:

```json
{
  "side": "front",
  "datum_source": "Describe the measured hole/pad centres, source revision, coordinate frame and units",
  "pixel_uncertainty": 0.5,
  "datum_uncertainty_mm": 0.05,
  "max_check_error_mm": 0.2,
  "landmarks": [
    {"id":"fit-a","pixel_x":100,"pixel_y":100,"board_x_mm":0,"board_y_mm":0,"check":false},
    {"id":"fit-b","pixel_x":900,"pixel_y":100,"board_x_mm":80,"board_y_mm":0,"check":false},
    {"id":"fit-c","pixel_x":900,"pixel_y":900,"board_x_mm":80,"board_y_mm":80,"check":false},
    {"id":"fit-d","pixel_x":100,"pixel_y":900,"board_x_mm":0,"board_y_mm":80,"check":false},
    {"id":"check-e","pixel_x":500,"pixel_y":500,"board_x_mm":40,"board_y_mm":40,"check":true}
  ],
  "observations": [
    {"id":"pad-candidate","pixel_x":300,"pixel_y":400,"basis":"observed_surface_feature","claim":"Visible pad centre; identity not yet established"},
    {"id":"trace-candidate","pixel_x":350,"pixel_y":400,"basis":"inferred_hypothesis","claim":"Possible same-net connection; needs design evidence or continuity measurement"}
  ]
}
```

A normalized planar homography fits at least four landmarks distributed around
the board. At least one independent check landmark is mandatory; use several
across the region of interest for real work. Both fitting and independent-check
errors must meet the supplied tolerance. Collinear or ill-conditioned layouts,
out-of-frame points and bad checks fail. A backside reflection comes from the
datums themselves; the tool does not apply an additional automatic flip.

Coordinates refer to raw encoded pixels; apply EXIF orientation before marking
landmarks and use those resulting image bytes. Lens distortion, tilted or raised
components and extrapolation outside the calibration region are unqualified.
The reported local error estimate combines pixel perturbation, declared datum
uncertainty and observed residuals; it is not a certified metrology bound.
Header validation establishes a coordinate frame, not complete image validity.
The manifest hash identifies canonical JSON serialization, not original file
whitespace. Keep the manifest alongside the report.

Observations preserve `observed_surface_feature` versus `inferred_hypothesis`.
Neither creates an electrical net. Hidden copper, BGA escapes, multilayer
connections and component internals require design files, imaging or independent
measurement. A reference board may suggest a hypothesis; it never replaces the
target board's evidence or merges ELF, ECB, ESP32 and Artix identities.

## Remaining analysis capabilities

The new layer provides precise source queries and calibrated manual annotation.
It does not yet reconstruct a schematic from photographs. Next work includes
copper connectivity with zone/custom-pad semantics, schematic/BOM cross-linking,
component identification with datasheet evidence, a measurement ledger and
browser/MCP adapters over these same MoonBit APIs. Those remain explicit gaps.

Coordinate/net semantics were checked against the
[KiCad format documentation](https://dev-docs.kicad.org/en/file-formats/sexpr-intro/),
[KiCad 10 parser](https://github.com/KiCad/kicad-source-mirror/blob/10.0/pcbnew/pcb_io/kicad_sexpr/pcb_io_kicad_sexpr_parser.cpp),
[footprint-relative position transform](https://github.com/KiCad/kicad-source-mirror/blob/10.0/pcbnew/board_item.cpp)
and [rotation implementation](https://github.com/KiCad/kicad-source-mirror/blob/10.0/libs/kimath/src/trigo.cpp).
No KiCad source code or vendor CAD was copied into this implementation.
