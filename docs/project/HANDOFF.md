# MoonWatt handoff

## Independent repository · 1 December 2026

- The checkout is `~/Workspace/moonwatt`, moved out of MoonRobo. Its remote is
  `git@github.com:vectie/moonwatt.git`. The existing `80ca469` history is retained.
  The former folder was untracked in MoonRobo, with no parent path history.
- The complete directory was moved, including ignored dependencies, build
  outputs and hosting configuration. A full local archive was taken first;
  the moved tree matched the extracted snapshot byte-for-byte before the
  relocation-related documentation and export-path changes.
- Run MoonBit and npm commands from this repository, using its `moon.work`.
  `scripts/prepare-site.mbtx` exports to `_build/moonwatt-site`, avoiding a
  dependency on a parent checkout or output directory.
- The latest console R2, PCB fabrication and Rabbita changes are included.
  Keep the existing source provenance, license records and board identities.
- This remains an educational browser simulator. Moving the repository does
  not authorize hardware transport, servo writes, flashing or physical motion.
- MoonRobo's neck runbook is linked by repository URL, not a former relative
  parent path. Unrelated MoonRobo and MoonLink changes stay separate.
- Relocation checks passed: 48 JS-target tests, production build including
  ELF/ECB source checks, isolated export, and HTTP loading of the built page,
  JavaScript entry and ELF GLB. The pre-existing main package interface is
  unchanged; MoonRobo's tracked working changes match the pre-move snapshot.

## PCB investigations · 1 December 2026

- `pcb/` is a pure MoonBit evidence layer; `cmd/pcb` is its native read-only CLI.
  It is separate from the browser simulator and adds no hardware transport.
  `docs/PCB_INVESTIGATION.md` defines its scope and remaining gaps.
- The existing ELF conversion uses KiCad 10 net names, whereas older board files
  use numeric net codes. Do not read the first `net` argument as a name for every
  version. Resolve code/name conflicts explicitly; absent nets stay unknown.
- KiCad footprint-local positions rotate in the board's Y-down frame. Do not
  mirror back-side coordinates a second time. Pad angles are already board-frame
  angles. Raw decimal coordinates use integer nanometres; arbitrary rotations
  round once, and that rounding is not manufacturing accuracy.
- Source offsets are UTF-16 units, not bytes. Preserve BOM/CRLF for source hashes.
  Appending isolated surrogate code units through StringBuilder corrupted emoji;
  the parser now appends complete quoted-string runs. Evidence chunks reject
  surrogate-splitting boundaries.
- MoonBit Option ToJson uses array encoding. Explicit nullable conversion is
  required for the report's JSON null/scalar fields; do not serialize Option
  directly into these contracts.
- Source queries preserve arcs, zones/fills, custom fields and evidence spans,
  but do not solve physical copper continuity. Net SVGs intentionally draw only
  supported segments/vias/anchors and line outlines and disclose omissions.
- ELF has 2,121 total pad records: 2,101 numbered plus 20 unnumbered. Earlier
  reports counted numbered pads only. The 40 P26 net assignments still match the
  existing CAD catalog. All investigation outputs remain in ignored `_build`;
  do not commit vendor source or full-board derivatives without license review.
- Photo registration uses manually supplied datums and independent checks. It
  does not decode image pixels, identify components or infer verified nets.
  Actual photo calibration remains unperformed; synthetic tests are not a real
  board measurement.
- macOS Quick Look generated a cropped square thumbnail for a rectangular SVG.
  The SVG itself rendered correctly in Chrome headless; inspect an actual SVG
  render instead of treating Quick Look cropping as source-geometry evidence.
- Validation: complete JS suite, native investigation suite, production build,
  original ELF source replay, P26 compatibility check, OS hash comparison and
  rendered source SVG inspection. Photo transforms have synthetic coverage;
  there is no independently surveyed real-photo accuracy result.
