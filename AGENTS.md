# MoonWatt

- This is the independent `vectie/moonwatt` repository. Run Moon tools here,
  using this directory's `moon.work`; MoonRobo remains a separate native project.
- Keep catalogs, state, graph checks, scoring, and UI in MoonBit. Keep the
  browser renderer separate in `web/`.
- Use `.mbtx` for authored automation. Run `moon test --target js`, then
  `moon info --target js` and `moon fmt`; inspect generated interfaces.
- This application has an educational simulator and read-only PCB inspection.
  For real boards, use `pcb/` evidence/geometry rather than treating the browser's
  educational catalog as measured geometry. Do not add a hardware
  transport, reuse a physical execution receipt, open a servo connection,
  or turn Run/assembly/test-drive actions into physical commands.
- Preserve the ELF P26 provenance and the distinction between schematic
  verification and untested interface hardware. Never equate a netlist check
  with qualification of the physical circuit.
- Read `docs/project/HANDOFF.md` and preserve unrelated concurrent work here
  and in sibling repositories.
