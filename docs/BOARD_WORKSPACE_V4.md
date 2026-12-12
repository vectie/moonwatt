# MoonWatt · from a land to a reproducible calculation

12 December 2026 · starting at `a057d82`. The [simulation review](MOONWATT_SIMULATION_REVIEW.md)
provides the baseline and counterexamples. Keep all edits in the model,
reuse the MoonBit solver and preserve the distinction between a source
assignment, a physical island, a model assumption and a measurement.

| Phase | Work | Exit check |
|---|---|---|
| 1 · Coverage | One passive reader for the catalog, editor and inspector. Explain every exclusion. | ELF 173 R and 143 C included, 13 DNP excluded. Reject malformed input. Keep PRX100 unresolved values and S3 boundaries explicit. |
| 2 · Local model | Extract branches at a selected physical island. Preview boundaries and omitted devices. Edit values, remove branches and solve. | R29/R32 nominal and both removals, R84 and C71, a renamed divider and a cut with unchanged net labels. |
| 3 · Reasoning | Record the selected columns and pins, model assumptions, prediction and explanation. Rebuild evidence when reopening. | Recover an edited calculation in a clean session, rerun the original and edited values, block mismatched inputs, retain legacy cases. |
| 4 · Time | Select a physical time window, distinguish display refresh from numerical steps, compare against an analytic reference. | A 100 ns RC example converges on refinement. Preserve the 1 ms lesson. |
| 5 · Rendering | Separate path evidence from the heavy drawing. Make context available on demand. | Ten GND switches match the cold witnesses. Measure response size, memory and time to visible path. Preserve export and land picking. |

Run the portable suite and native adapter, repeat the checks on local ELF
data, verify the packaged application on wide and narrow screens and review
the generated interfaces. Keep original designs and build products local.
