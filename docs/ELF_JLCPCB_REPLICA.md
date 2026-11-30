# ELF carrier manufacturing investigation

Status on 1 December 2026: **engineering review only; not released for ordering**.
The workflow generates actual Gerber X2 files, Excellon drills and placement
tables. Generating those files does not resolve the source and purchasing gaps
listed below. The complete replica has not been qualified for fabrication.

## Reproduce and inspect

Use the original `05-1 源文件` directory, containing the PcbDoc and all eleven
SchDoc sheets. Originals remain outside this repository and are never modified.
Use KiCad CLI 10.0.8 or a separately validated compatible version:

```console
moon run scripts/export-elf-jlc.mbtx /path/to/05-1-source /path/to/kicad-cli
moon run scripts/verify-elf-replica.mbtx
```

This creates `_build/elf-replica/`:

| File | Purpose |
| --- | --- |
| `manufacturing-review.json` | Import into **Inspect PCB → Manufacturing review** |
| `ELF-carrier-ENGINEERING-REVIEW.zip` | Local review bundle, including the explicit `NOT_FOR_ORDER.txt` notice |
| `elf-carrier-review.kicad_pcb`, `.kicad_pro` | Derived source and documented screening rules |
| `source-comparison.json` | Independent original-to-import component/primitive/stack evidence |
| `assembly-ledger.json` | Complete component specifications and schematic evidence |
| `bom-review.csv` | Inventory with population and purchasing status; not an orderable JLC BOM |
| `placement-review.csv` | JLC-style column names; explicit DNP/mechanical positions excluded |
| `kicad-placement.csv`, `placement-check.json` | Independent unfiltered placement export and source transform check |
| `cam/` | Eleven Gerbers, PTH/NPTH drill files and Gerber job metadata |
| `cam-check.json`, `drill-report.txt` | Structural CAM checks and complete drill/slot comparisons |
| `drc-jlc-review.json` | Unexcluded DRC findings under the recorded screening configuration |
| `import-report.json`, logs | KiCad layer mapping, limitations and command results |

Existing CAM directories and ZIPs are retained with numbered previous-run names.
The archive includes the hashed artifacts listed in its review; CAM files are
flattened to their original basenames so the Gerber job references remain valid.
The ZIP container is tested after creation. Complete vendor design derivatives
stay local in ignored `_build`; the repository contains the engine, workflow,
tests, UI and this findings record.

The verification script checks every local artifact and corresponding ZIP entry
against the manifest, then changes drill diameters and removes a placement row
in separate negative-test copies. Both corruptions must fail their checks; the
original generated files must retain their hashes afterward.

The report viewer preserves its source hash separately from the currently
imported PCB and warns about a mismatch. Load the generated
`elf-carrier-review.kicad_pcb` for matching geometry inspection. Importing a report
does not attest that its referenced artifact bytes are present or unchanged;
use the local manifest and check workflow for that verification.

## Independent original-file comparison

The source PcbDoc SHA-256 is
`8350edae0c39a67b1477fef7e15093886ea1147981d9b459d585572d30be2608`.
`pcb/` now reads its CFB FAT/DIFAT/mini-FAT and directory streams directly in
MoonBit. This is independent of KiCad's import result. It extracts Altium
parameter records, component ownership, primitive coordinates/nets and stackup
parameters. Binary data is never executed.

| Check | Actual result |
| --- | ---: |
| Footprint origins, rotations, sides and normalized patterns | 468 / 468 match |
| Copper track endpoints, widths, layers and nets | 7,028 / 7,028 match |
| Vias, including component-owned vias | 1,534 / 1,534 match |
| Original pad anchors, assigned nets and drill/slot dimensions | 2,073 / 2,073 match |
| Independently exported placement rows | 468 / 468 match |
| Exported holes/slots versus the derived PCB | 1,683 / 1,683 match |
| Required Gerber layer functions | All eleven present |

The primitive tolerance is 0.000015 mm, accommodating source unit conversion and
import translation rounding. It is a computational comparison tolerance, not
fabrication accuracy. The earlier 1,491-via count covers standalone KiCad vias:
43 original component-owned vias become footprint through-hole pads. Those
positions, dimensions, drills and nets were checked explicitly. NPTH pin labels
may be dropped by the importer; identity checks account for that only on NPTH
holes with matching geometry. Round versus slot drills are compared separately.

KiCad removes the library-prefix portion before `/` in the original DT1 pattern
`SMB/DO-214AA_D`; this name normalization is recorded by the comparison rather
than treated as a physical footprint discrepancy. The derived outline removes
only the three previously identified sub-micrometre outline fragments. Electrical
copper is preserved. These checks do not validate every pad contour, shape-based
region, mask opening, paste primitive or imported rule.

## Stackup recovered from the original

The unusual thickness is present in the original Altium stack; it is not merely
a KiCad display default:

| Layer | Thickness, mm | Material / nominal relative permittivity |
| --- | ---: | --- |
| Top mask | 0.01016 | Solder resist, 3.5 |
| L1 signal | 0.03556 | Copper |
| Dielectric | 0.07112 | PP-006, 4.1 |
| L2 ground | 0.0350012 | Copper |
| Dielectric | 0.32004 | FR-4, 4.8 |
| L3 signal | 0.0350012 | Copper |
| Dielectric | 0.07112 | PP-006, 4.1 |
| L4 signal | 0.03556 | Copper |
| Bottom mask | 0.01016 | Solder resist, 3.5 |

The source sum is 0.6237224 mm including mask. KiCad reports 0.6234 mm after
layer-value rounding. This does not establish the measured thickness of the
existing board. A JLCPCB stackup code, corresponding dielectric/copper dimensions
and impedance review are still required. Substituting a standard 1.6 mm stack
while keeping the high-speed routing would be an unvalidated redesign.

## Assembly inventory and unresolved purchasing

All assembly positions now match component-owned parameters from the original
schematics: **437 assembly positions, 14 explicit DNP positions and 17 mechanical
footprints**. Every assembly position has schematic evidence. Specifications
include capacitance, voltage, tolerance and dielectric where supplied, as well
as IC model strings and some connector/inductor identifiers.

The schematics use internal Forlinx stock codes and `规格型号` fields, not a
completed supplier BOM. No purchasing MPN is promoted solely from a stock code
or display value. The current ledger therefore has **437 positions whose final
manufacturer/order code and supplier matching are not verified**; this does not
mean all their electrical specifications are unknown.

Concrete unresolved examples include:

- P1–P4: `SOCKET_100PIN_0.4MM_F`, with functional display values such as
  `3576_LEFT_DOWN`. No exact socket manufacturer/order code is supplied. The
  module specification says 4 × 100 contacts, 0.4 mm pitch, 1.5 mm mating height;
  pitch and contact count alone do not select a mating connector.
- P8: a Foxconn USB 3.0 connector without an exact order code in the recovered
  specification; its shell/peg geometry must match the existing footprint.
- P22: a generic stacked USB-A receptacle specification without an exact variant.
- U5: `CP2102N-A02-G` and a QFN28 footprint need a complete order code/package
  match; purchasing a similarly named variant is insufficient.

The review CSV preserves all values and population decisions. It deliberately
does not supply invented LCSC numbers. `placement-review.csv` uses
`Designator,Mid X,Mid Y,Layer,Rotation`, millimetres, absolute source X and negated
source Y, with no bottom-X mirror. Its origin/rotation transforms match KiCad's
independent export. Part-library centroid and pin-1 rotation conventions remain
an assembly qualification task.

## Remaining physical and manufacturing issues

The latest screening run reports **259 errors**: four annular-width issues, 98 hole
clearance issues, three track-crossing reports, 148 starved thermal reports and six
solder-mask bridge reports. No exclusion suppresses them. These are reported
entries under the saved screening configuration; KiCad can cap categories.
Warnings, including unavailable footprint libraries, remain in the full report.
Repeated fresh imports produced 257–259 reported errors, differing in the
zero-length-track crossing candidates. Fresh imports also assign different
UUIDs. The package records each run's actual report and hashes; the counts are
not treated as a stable physical-defect count or a manufacturing acceptance test.

Examples are retained with source UUIDs and positions:

- Four P18 Type-C shell-slot pads report zero annular width. The original pad
  shape/slot geometry and connector drawing must be reconciled before changing
  copper or drill dimensions.
- A hole-clearance example beside the P24 mounting hole reports 0.1577 mm against
  the active 0.25 mm hole-clearance rule. Track/copper and NPTH rules must be
  reviewed against a selected fabrication process, not disabled to obtain a pass.
- Many thermal reports concern saved Altium fill geometry with one apparent
  spoke against KiCad's two-spoke expectation. Refill changes and their topology
  have not been qualified; the exports retain saved copper.
- DT9 has bottom solder-mask openings shared across different nets. This needs
  package drawing and mask-web review.
- One crossing report concerns a zero-length 0.10922 mm track at
  `(115.013505,132.261510)` and a distant DSI track. Its geometric interpretation
  needs a documented disposition rather than an automatic deletion or exclusion.
- M5–M8 are tooling holes outside the 120 × 75 mm carrier profile. Their intended
  panel rails and the importer's unmapped Mechanical 46 have not been validated.
  The Gerber job's 120.05 × 75.05 mm size includes the 0.05 mm profile stroke;
  profile centreline dimensions and panel treatment need explicit CAM review.

The generated Gerbers are checked for four copper layers, both masks, both
legends, both paste layers, profile, metric 4.6 coordinates and file termination.
Drill verification matches every centre, slot endpoint, diameter and plating
class within 0.0011 mm to account for the three-decimal Excellon export. These
checks do not constitute copper/mask raster equivalence, full DFM, electrical
qualification or a guarantee that an assembled board boots.

## Toolchain and references

CFB parsing, original comparisons, assembly inventory, CSV generation/checking,
CAM structural/drill checks, UI and orchestration are MoonBit. **KiCad CLI is the
external importer, DRC engine and manufacturing plotter.** It is not presented
as a MoonBit Gerber exporter. The run used the existing cached official KiCad
10.0.8 distribution; no Altium executable or imported CAD kernel was added.

- [KiCad 10 CLI](https://docs.kicad.org/10.0/en/cli/cli.html)
- [JLCPCB fabrication outputs](https://jlcpcb.com/help/article/how-to-generate-gerber-and-drill-files-in-kicad-6)
- [JLCPCB BOM/CPL conventions](https://jlcpcb.com/help/article/how-to-generate-the-bom-and-centroid-file-from-kicad)
- [JLCPCB manufacturing capabilities](https://jlcpcb.com/capabilities/Capabilities)
- [JLCPCB impedance calculator guidance](https://jlcpcb.com/help/article/user-guide-to-the-jlcpcb-impedance-calculator)

No files were uploaded to JLCPCB and no order was submitted. Release requires
resolving the actual source/DFM issues above, completing purchasing and assembly
geometry matching, and obtaining a suitable fabrication stackup/impedance build.

Validation: 105 JS-target tests, 50 native PCB tests, production build and actual
input/ZIP verification passed. Packaged-browser checks imported the generated
PCB and matching manufacturing report, inspected original comparisons/stackup,
filtered the inventory and downloaded the review/BOM/placement data. The captured
browser error log was empty. These checks verify the tooling, not PCB release.
