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
