# MoonWatt

- This is an independent nested MoonBit module. Run Moon tools here, using
  this directory's `moon.work`, rather than building the parent native module.
- Keep catalogs, state, graph checks, scoring, and UI in MoonBit. Keep the
  browser renderer separate in `web/`.
- Use `.mbtx` for authored automation. Run `moon test --target js`, then
  `moon info --target js` and `moon fmt`; inspect generated interfaces.
- This application is an educational simulator. Do not add a hardware
  transport, reuse a physical execution receipt, open a servo connection,
  or turn Run/assembly/test-drive actions into physical commands.
- Preserve the ELF P26 provenance and the distinction between schematic
  verification and untested interface hardware. Never equate a netlist check
  with qualification of the physical circuit.
- Preserve unrelated concurrent changes in the parent repository.
