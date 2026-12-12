# Real-board inspection in MoonWatt

Open **Inspect PCB** from the lab, or visit `/?inspect=pcb`. Parsing, geometry,
image feature candidates, reconstruction and UI state are MoonBit. A dedicated
worker keeps analysis off the browser's main thread. JavaScript handles browser
file/image APIs, worker messages, coordinates and downloads. Files are processed
on the device, without an upload service or hardware control.

The **Manufacturing review** tab imports the native ELF export's BOM, source
comparison, stackup, CAM/drill/placement checks and unresolved release issues.
See [the ELF JLCPCB investigation](ELF_JLCPCB_REPLICA.md) for the reproducible
workflow and its current engineering hold. A connected-net report is not a
fabrication release.

```console
npm run dev
```

The local inspector is at `http://127.0.0.1:5186/?inspect=pcb`. Development and
production builds both compile the worker. The bundled ELF UART excerpt contains
two components and two routes, so it is explicitly incomplete. Import the original
`elf.kicad_pcb` for the complete board and cross-net context. Complete vendor CAD
and original photographs remain outside the repository.

## Inspect copper

1. Choose a `.kicad_pcb` and press **Import local design**. Check the filename,
   hash, component count and omitted-geometry count.
2. Filter/select a net, choose a display layer, then **Analyze copper**. Layer
   selection filters the picture, while continuity uses the complete copper stack.
3. Inspect islands, short contacts, witnesses and uncertainty below the picture.
   Click a pad to open its component. Its table shows board coordinates in mm,
   declared nets and source lines. Select a line for original text. Large
   components paginate.
4. Use **Audit all nets** for the whole-board table. Progress appears above the
   workspace. Individual reports and the complete audit export as JSON.
5. In **Schematic**, choose **Selected copper net** and export its SVG or
   reconstructed netlist. Each bus represents a geometric island, and equal labels
   on separate islands do not create a connection.

The view draws copper pad shapes, drill voids, segments, vias, custom primitives
and saved zone fills. File SHA-256 and source locations identify the evidence.

| Result | Meaning |
| --- | --- |
| `connected` | All selected-net copper regions share a modeled island; no unresolved candidate contact or relevant omission remains. |
| `disconnected` | Separate islands remain outside the approximation envelope. |
| `short_detected` | Copper with different declared net names overlaps; contact evidence is recorded. |
| `indeterminate` | Unsupported geometry, unknown flashing or a sub-resolution possible contact could change the answer. |
| `no_copper` | The declaration has no modeled copper. |
| `not_evaluated` | A bounded audit query could not finish; this is neither a pass nor an open. |

The engine uses a spatial index, conservative contour intersection and union-find.
Labels select the investigation but never create edges. Layers join only through
modeled plated through-holes or via barrels. NPTH holes do not bridge layers, and
drilled voids are removed from planar copper. Blind-via intervals use copper-stack
order, not numeric layer IDs.

Only **stored filled polygons** count as zone copper. Boundaries and keepouts do
not. Doubled serialization bridges linking polygon holes are excluded from
conductive boundaries. Custom pad pieces require actual overlap. Repeated pad
numbers alone do not join them. Component internals, including zero-ohm resistors
and SOM circuitry, are not treated as bare-board copper.

Source decimal coordinates preserve exact integer nanometres. Curves use a
nominal 0.0005 mm chord budget. Arc strokes inset for centerline approximation
and drill contours expand conservatively. Possible contacts within the reported
envelope, normally up to 0.002002 mm, remain uncertain unless another proven path
already joins those regions. This is computational resolution, not manufacturing
accuracy. Unsupported primitives, conditional padstacks, missing fills, partial
annular coverage and invalid geometry are explicit issues. ELF has zero omissions.

Input size, regions, vertices, spatial-index entries and geometry comparisons are
bounded. Cancellation terminates the worker. Reimport the source and photos
to recover. Editable ledgers remain and active analysis is cleared.
Late results cannot overwrite a
changed net/layer selection or newly edited evidence.

This analyzes saved source copper. It does not refill zones, run KiCad DRC,
verify the Altium conversion, measure hardware, calculate impedance or qualify
power. Stored fills may be stale and a manufactured board may differ.

## Reconstruct from a photograph

This is a working **evidence-assisted** workflow. Feature detection proposes
metal/silkscreen regions, and it does not invent identities or hidden wires.

1. Import the matching design first when available. In **Photo reconstruction**
   select the side before importing its PNG/JPEG. Raw encoded pixels are used,
   normalize EXIF orientation before annotation if necessary.
2. Choose **Fitting datum**, enter board X/Y in mm and mark the feature. Use at
   least four spread-out points. Use actual **pad/hole centres**, not footprint
   origins. The component inspector provides these coordinates.
3. Reserve at least one separate **Independent check datum**. Reusing a fitting
   feature is rejected. Fitting/check residuals must meet `max_check_error_mm`.
   A rejected fit reports individual residuals.
4. Use **Unknown feature** to mark something without a name. After registration,
   reconstruct and inspect the candidates. Dashed rings on the photograph
   approximate local error in pixels. Check the numeric estimate in mm.
   **Identified pad** accepts a manual reference, pin and observed value.
   Mark a new centre or apply that label to an existing mark. Pixel coordinates
   provide a keyboard alternative. Inspect mode never adds records.
5. Select **From mark** and **To mark**, an evidence note and a connection
   basis. Each new mark has an independent ID within this image and side.
   A repeated terminal label cannot act as a unique trace endpoint.

| Basis | Behavior |
| --- | --- |
| Matched source copper path | Photo pads must match source coordinates uniquely, image/source hashes must match, and resolved copper must connect the exact source owners. |
| Manually inspected visible trace | Confirm both identities and record an image polyline meeting the two pad centres. This remains an analyst observation, not a measurement. |
| Unverified hypothesis | Drawn separately as a dashed bus; excluded from connected networks and netlist export. |
| Measurement note | Retained as a separate observation. It cannot create a modeled connection. |

6. Press **Reconstruct schematic**. Inspect errors, source matches, accepted links
   and unresolved pins. MoonWatt checks source-supported connections first,
   then tests whole groups of proposed manual paths. A disputed group stays
   outside exported connectivity. Review the indicated anchor lines, correct
   the ledger or keep an uncertain path as a hypothesis and reconstruct.
   Photo-only links remain manual observations when no board is bound.
   Export SVG, reconstructed `.net` connectivity and editable
   JSON evidence. Unknown or repeated terminal labels disable logical netlist
   export. Keep the ledger for those physical marks. Generic external-pin
   symbols describe the available terminals. Vendor library symbols and
   component internals remain unknown.

The **Edit evidence…** ledger permits editing/deleting datums, pads, paths,
tolerances and notes. Metadata autosaves locally by exact image hash and side.
Reimporting that photograph on that side restores its ledger. Browser storage
does not include the image bytes.
Export JSON for portability. A project must match the photograph's SHA-256.
Changing boards preserves the ledger, invalidates the old result and requires
the matching source hash. **Bind current design to case** is for unbound
projects. A different existing pairing stays historical. Coordinate matching
and copper proof still apply. See the [workspace guide](BOARD_WORKSPACE.md)
for competing candidates and case replay.

A normalized planar homography handles perspective and backside reflection.
Lens distortion, raised-component parallax and unsampled/extrapolated regions
remain unqualified. Local error estimates combine pixel perturbation, declared
datum uncertainty and residuals. They are not certified bounds. Neighboring source
pads within that uncertainty make matching ambiguous. Hidden layers, BGA escapes
and obscured contacts stay unresolved unless independent evidence establishes
them. See the [actual ELF photo check](ELF_SOURCE_INVESTIGATION.md).

## CLI and reusable MoonBit APIs

`pcb/` is pure MoonBit. `cmd/pcb` is its native adapter, and the browser worker uses
the same engine. The sibling REA project informed bounded, evidence-based queries,
and no REA runtime was imported.

```console
moon build cmd/pcb --target native
moon run cmd/pcb --target native -- component /path/to/board.kicad_pcb P26 0 50
moon run cmd/pcb --target native -- continuity /path/to/board.kicad_pcb UART6--UART9--TX
moon run cmd/pcb --target native -- audit /path/to/board.kicad_pcb
moon run cmd/pcb --target native -- inspect /path/to/board.kicad_pcb UART6--UART9--TX B.Cu
moon run cmd/pcb --target native -- reconstruct /path/to/photo.jpg /path/to/project.json /path/to/board.kicad_pcb
```

`Board` retains declarations, and its legacy `net`/`net_svg` queries do not run the
solver. `Copper` exposes `continuity`, `audit`, `inspect`, `schematic`, `view_svg`,
`coverage` and `catalog`. Photo APIs provide identity, feature candidates,
registration and ledger reconstruction. See [tested API examples](../pcb/README.mbt.md).

KiCad 6–10 syntax through `20260206` includes older numeric codes and newer net
names. Code/name conflicts fail. Source identity retains BOM/CRLF. Evidence uses
zero-based half-open **UTF-16 offsets** and one-based line/column, not byte offsets.
Compare hashes before reusing spans. Evidence chunks are limited to 16,384 units
and cannot split surrogate pairs. Declaration queries paginate (maximum 100), and
source trees disclose 256-node/2,048-unit atom display budgets.

Reproduce the private-input checks:

```console
moon run scripts/investigate-elf.mbtx /path/to/elf.kicad_pcb
moon run scripts/audit-elf-copper.mbtx /path/to/elf.kicad_pcb
moon run scripts/verify-elf-continuity.mbtx /path/to/elf.kicad_pcb
moon run scripts/check-elf-photo.mbtx /path/to/elf.kicad_pcb /path/to/board-and-antenna-reference.jpg
```

Reports and deliberately mutated copies stay in ignored `_build/pcb-investigations/elf`.
Originals are never changed. Verification removes a real segment/via with labels
unchanged and adds a cross-net bridge, testing opens and shorts instead of
label agreement.

Semantics were checked against [KiCad's format documentation](https://dev-docs.kicad.org/en/file-formats/sexpr-intro/),
the [KiCad 10 parser](https://github.com/KiCad/kicad-source-mirror/blob/10.0/pcbnew/pcb_io/kicad_sexpr/pcb_io_kicad_sexpr_parser.cpp),
[pad geometry](https://github.com/KiCad/kicad-source-mirror/blob/10.0/pcbnew/pad.cpp)
and [rotation](https://github.com/KiCad/kicad-source-mirror/blob/10.0/libs/kimath/src/trigo.cpp).
No KiCad implementation or complete vendor source was copied into this engine.
