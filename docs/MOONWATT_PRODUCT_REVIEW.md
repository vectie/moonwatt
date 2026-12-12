# MoonWatt product review · 12 December 2026

**Original proposal and evidence from the ELF 2 V1.2 carrier.** This document
preserves the pre-refactor findings and acceptance criteria. See the
[implementation and regression results](BOARD_WORKSPACE_PLAN.md) and the
[current workspace guide](BOARD_WORKSPACE.md). Fabrication and hardware
authority are unchanged.

## The outcome

Pick a physical feature on a real board. Follow its connection, understand
what the design says it does, see how we know, and find the next observation
that would resolve an uncertainty. Keep that investigation when switching
between the photo, copper, schematic, 3D assembly and parts list.

The useful unit of work is a question someone can answer again on the same
revision. Examples include “Where does P26 pin 8 go?”, “Which of these two
lands is flagged?” and “Does the new export change the answer?” A lesson can
reuse that evidence. A simulated edit stays in a separate experiment.

## Where people currently have to join the results

- [The educational catalog](UNIFIED_COMPONENT_MODEL.md) connects selectable
  meshes, edits, jumper wires and a bounded DC/RC solver. [The PCB inspector](PCB_INVESTIGATION.md)
  runs in a separate entry point with its own design, photo and report state.
  The lab link opens the inspector without the selected component.
- [Copper picking](../pcb/copper_view.mbt) passes reference and pin through
  [browser I/O](../web/pcb-inspector.js). The [update handler](../main/pcb_inspector_update.mbt)
  requests a component by reference. The source viewer can already display
  exact spans, but the click does not carry the individual pad's source span.
- The [manufacturing view](../main/pcb_fabrication_view.mbt) already warns on
  a mismatched design. It exposes DRC details as JSON and shows at most 100
  filtered placement records at once. The export includes the complete table.
  Locating a specific error or researching repeated items still takes manual work.
- Copper continuity, a declaration in a source file, an observed marking,
  a simulated voltage and a manufacturing decision answer different questions.
  A single green board status would lose the distinctions that matter most.

## First milestone · select once, follow the evidence

Deliver a narrow path through the existing inspector before connecting every
view. Use two cases that exercise different failure modes.

### P18 · find the exact pad behind a report

The saved ELF manufacturing review contains **259 error rows**, **514 item
references** and **243 distinct item UUIDs**. In the matching derived KiCad
file, each of those UUIDs resolved to one declaration. Four reports concern
the two E1 and two E2 shell lands on P18. The two E1 rows share a logical
label but have different positions and source lines. This is a useful test of
selection even if the final interpretation of those rules changes.

1. Add a list of findings grouped by rule with a filter for reference or net.
   Keep every original report row, including both sides of a paired finding.
2. On a matching board, select a row to frame both reported items, highlight
   the relevant layers, and show their source lines, the rule and its reported
   values. Allow cycling through findings on the same object. Keep the raw
   evidence available on demand.
3. Keep the selected object when moving between the finding, component table
   and copper view. Going back restores the list, filter and scroll position.
   Keyboard selection should reach the same object as pointer picking.
4. Keep a report from a different source readable in isolation. Disable
   cross-selection and show which design to import. If an object cannot be
   resolved or drawn, show the reported coordinates and explain the missing
   geometry. A coordinate can be an object anchor, not the location of the
   minimum gap.

**Acceptance.** Selecting either E1 row opens a different pad and selecting it
on copper returns to the same row. The saved case retains all 259 rows.
Selecting a different file, a duplicate ID or an unresolved item never picks
the first plausible match. A future export can legitimately have a different
count. Grouping findings cannot waive them or establish a root cause.

### P26 · teach a route from actual geometry

On the original conversion and the derived manufacturing PCB, the footprint
UUID and file hashes differ. The 40 P26 pin numbers and net assignments agree
with the lab catalog. All 40 board anchors agree between these two files.
The derived board's TX check found one island of 26 copper regions with
endpoints **P26:8 and P4:21**. This comparison covers the named observations
only. It cannot transfer approval or photo calibration to the other file.

- Let someone select P26:8 in the lab, load a matching source and follow a
  highlighted path to P4:21. Offer steps for pads, tracks, layer transitions
  and the module boundary. Explain each step using the existing contact
  witnesses. Select one supported path while keeping branches accessible.
- Show the source label, the geometric connection and the role assigned by
  the lesson separately. Stop at the FET3588-C boundary. The assembled photo
  cannot show the hidden socket. An alternate label or a related ECB board
  cannot supply the missing evidence.
- Turn the existing [continuity counterexamples](ELF_SOURCE_INVESTIGATION.md)
  into a lesson. Have the learner predict an outcome, then compare unchanged
  net names with a cut track, a removed via and a TX/RX bridge. Explain why
  the result changes. Use a small redistributable example for normal tests.

**Acceptance.** No retyping the designator or net between views. The intact
case is connected, each cut disconnects it and the bridge produces a short.
An abbreviated example identifies its limited scope. A missing source, an
unknown contact or an exhausted computation budget stays explicit.

## From a route to an explanation · why is R81 here?

Once selection works, the most useful teaching feature is a small circuit
around a selected part. Reuse the inspector's external-pin schematic and
the lab's solver. Show three kinds of answer together.

| Question | Example on the derived ELF carrier |
|---|---|
| What is in the source? | R81 is a 10 kΩ 0402 resistor. Pin 1 is assigned to `VCC_3V3`. Pin 2 shares one modeled copper island with Q8:2 and P1:68 on `GPIO4_C2--GPIO4_B7--HDMI_SCL`. |
| What role does that suggest? | This connection is consistent with a pull-up. Show the resistor between two separate nets and label the role as an inference. Do not infer the configured pin function, Q8 behavior or module internals from the label. |
| What would change if I removed it? | In an isolated teaching copy, drive the rail at 3.3 V. Compare a high-impedance input and an ideal low sink. The ideal low case draws 0.33 mA through R81. With R81 removed and no other modeled path, the high-impedance node floats. The actual board can have additional paths. |

**Acceptance.** Every factual sentence links to the selected source object
or check. The simulator lists modeled components, omitted loads and boundary
conditions. Removing R81 never changes the original copper or the assembly
ledger. A floating voltage displays as unknown. This lets a learner test
an explanation without pretending the processor is running.

## Identity and implementation boundaries

- Keep the exact design digest as the boundary for evidence. Within it, use
  object kind and a unique UUID or source span. Preserve layer and geometry
  fragment for display. Logical terminals can have multiple physical lands.
  The ELF catalog has 21 repeated nonempty reference/pin combinations,
  including 17 pad records for U7:49. Never add copper edges by label.
- A revised file starts a separate investigation. Offer a comparison using
  design lineage, side, footprint, pin, net, geometry and anchors. Require an
  explicit resolution for ambiguity. Recompute dependent checks. Never silently
  rebind a photograph, hand annotation, DRC disposition or purchase decision.
- Keep imported geometry read-only. Proposed jumpers, substitutions or removals
  live in a reversible overlay. Show exactly which solver can evaluate the
  edit, which results became stale and which devices lack behavioral models.
  Leave lessons and the original source unchanged when exiting the experiment.
- Use MoonBit in `pcb/` for object lookup and comparisons. Let the worker
  build a per-design index once, returning small selections and visible rows
  to `main/`. Avoid parsing a full review or rendering all witnesses on every
  keystroke. Load the 3D scene on demand. Browser code handles I/O and drawing.
- Keep the educational catalog, imported ELF carrier, reconstructed SOM,
  ESP32-S3, PRX100-D and ECB reference identities separate. MoonLink owns
  product integration, MoonMold mechanical geometry and MoonRobo robot execution.

## What follows, in order

| Priority | User decision | Proposed change and acceptance test |
|---|---|---|
| 2 | What can I infer from this photo? | Register front and back independently. Show local uncertainty and competing pad matches. Distinguish visible copper, source-derived links, measured observations and hypotheses. A photo-only project must leave inner layers and hidden contacts unresolved. Ask for the next specific view or observation that distinguishes alternatives. |
| 3 | Which parts need independent research? | Group populated positions by exact value, footprint, raw specification, internal stock code and schematic symbol. In the reviewed ELF input, 437 placements form 132 search groups. Preserve 437 unique positions, 14 DNP and 17 mechanical entries. Flag six missing specifications and eleven valid stock codes split across groups. A group shares lookup work only. Keep manufacturer, package, per-position orientation and purchasing review separate. |
| 4 | What changed between two exports? | Compare the actual copper, drill and slot geometry, mask, paste, profile, layer order and saved fills against the corresponding design. Start with a changed aperture and a shifted slot as negative fixtures. Expose uncovered shapes and units. Existing structural CAM checks alone cannot answer this question. |
| 5 | Can I hand off the result? | Produce a compact, local review record with source and output digests, tool versions, assumptions, unresolved decisions and the specific changes requiring recheck. Open it in a clean workspace with authorized inputs. Missing bytes must be named, and stale evidence must stay historical. |

The [ELF manufacturing hold](ELF_JLCPCB_REPLICA.md) stays in effect. The
two-layer [console carrier exporter](PCB_FABRICATION.md) has a different
geometry contract. Use it as a second case for the workflow rather than
assuming a four-layer import or a console simulation qualifies it.

## How to judge the change

For the same two tasks, record time to the correct physical object, manual
identifier re-entry, wrong-object selections and whether a second reviewer
can reproduce the conclusion from the recorded inputs. Preserve failed trials.
The first target is zero wrong selections and zero repeated typing on the
matched P18 and P26 paths. A new board catalog or richer rendering alone
does not demonstrate that outcome.
