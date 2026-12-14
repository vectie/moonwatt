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

## Working style

- Work from first principles: establish the real user goal, constraints, and
  success criteria before choosing an implementation. Use the existing task
  context to resolve routine choices and continue authorized work.
- Fix bugs at the root cause; do not cover symptoms with unrelated patches.
- Read `docs/project/HANDOFF.md` before each new task when it exists, and record
  newly discovered pitfalls there. Create it when there is a pitfall to record.
- Include performance cost in production design and acceptance, including
  startup, rendering, interaction latency, and build/link time where relevant.
- Use focused checks while iterating. Complete the required checks for the
  finished change; broaden or repeat testing when a failure, new change, or
  unresolved risk warrants it.

## UI/UX

- Avoid unnecessary secondary labels and descriptions; let the layout explain
  relationships and the next action.
- Every element must serve a clear user purpose. Remove slogans, decoration,
  duplicate information, and repeated status or counts.
- Show explanations for abnormal states or required actions. Put secondary
  details behind progressive disclosure, close to the work they explain.
  Keep errors, recovery actions, and consequential choices visible.
- Stay consistent with existing screens. Prefer removing or simplifying over
  adding; a local change should not trigger a whole-page redesign.
- A first-time user should understand what to click next and what will happen.
  Keep task, sources, and output connected; open related tools locally and
  provide a clear return path when navigation is necessary.
- Follow `../moonvis/docs/ICON_LANGUAGE.md`. Use this project's existing shared styles and icon
  helpers; refer to MoonDesk's
  `../moondesk/ui/rabbita-desk/styles/type-hierarchy.css` for the shared control
  hierarchy. Align typography, control heights, spacing, corners, and row/column
  baselines across pages, drawers, and dialogs.
- Use the established icon set for familiar, repeated actions, with localized
  accessible names and tooltips. Keep meaningful names and necessary form
  labels; do not make users guess an unfamiliar action from an icon.
- Localize system labels consistently in the selected language. Preserve
  actual filenames, paths, identifiers, and user-authored content.
- Give empty, loading, and error states distinct behavior with concise copy.
  Avoid duplicate empty messages, filters with nothing to filter, and actions
  that only open an empty surface.
- Verify changed layouts and interactions in the relevant UI states. When the
  task includes a packaged-app update, install the new resources and verify
  the actual app as well as the browser preview.
