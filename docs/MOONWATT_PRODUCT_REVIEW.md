# MoonWatt product review · 12 December 2026

**Latest review.** [What circuit did we actually solve?](MOONWATT_MODEL_SCOPE_REVIEW.md)
follows P4 pin 33 through two real ELF resistors and compares the 3D lab
with the local model. It includes three portable examples and a proposed
sequence. [Workspace v4](BOARD_WORKSPACE_V4.md) records the shipped changes
from the [simulation review](MOONWATT_SIMULATION_REVIEW.md).

**Current results.** Both P26:6 to P18:E1 paths are now traceable. See the
[follow-up plan and acceptance results](BOARD_WORKSPACE_V2.md) and the
[operator guide](BOARD_WORKSPACE.md). This review preserves the original
proposal and the observations after the [first seven phases](BOARD_WORKSPACE_PLAN.md).
Fabrication and hardware authority are unchanged.

## The outcome

Pick a physical feature on a real board. Follow its connection, understand
what the design says it does, see how we know, and find the next observation
that would resolve an uncertainty. Keep that investigation when switching
between the photo, copper, schematic, 3D assembly and parts list.

The useful unit of work is a question someone can answer again on the same
revision. Examples include “Where does P26 pin 8 go?”, “Which of these two
lands is flagged?” and “Does the new export change the answer?” A lesson can
reuse that evidence. A simulated edit stays in a separate experiment.

## Before the refactor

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

## After the seven phases

**Baseline at `e69b408`.** On the full ELF carrier, select P26 pin 6. Trace
ground to each P18 shell land labeled E1. Keep the two destinations distinct
when inspecting a photograph, explaining a DRC finding and reopening the case.
A reviewer should be able to point to each contact that supports the answer
and identify what remains unknown.

The previous checks established that P18 selection and the short UART route
worked separately. Testing the two E1 lands on GND and in a synthetic photo
ledger exposed two gaps on 12 December 2026. The following observations and
proposals describe that baseline. [See what changed](BOARD_WORKSPACE_V2.md#results).

### 1. Trace large nets independently of report length

The native inspector found **one GND island, 5,495 regions and 508 physical
lands** in the saved geometry. The default M1:0 to DT4:2 walk returned six
regions. In the packaged browser the same net showed `connected` for both
tests below.

| From | To | Trace path |
|---|---|---|
| P26:6 · L26617 | P18:E1 · L34408 | Contact report limit reached |
| P26:6 · L26617 | P18:E1 · L34418 | Contact report limit reached |

[Continuity](../pcb/continuity.mbt) joins every proven contact but serializes
at most 1,000 edges. [The path search](../pcb/route.mbt) builds its graph
from that serialized sample. Only 173 distinct pad owners occur at either
end of those edges. The other **335 of 508**, including both E1 lands, cannot
appear in a walk between distinct lands. Even among the 173, a connecting
edge may be absent. This is a limit on explanation. It says nothing about a
physical open.

Keep compact region IDs and the actual contact that joined each pair of
previously separate sets in the worker. This gives a spanning forest with
at most 5,494 joining contacts for this island. Union-find parent pointers
alone cannot prove adjacent copper contact. Keep the bounded report for
inspection and serialize detailed witnesses for the requested path on
demand. Preserve a shorter existing path if available. Describe the result
as one geometric path, with no claim about current distribution.

**Accept when** both E1 routes terminate at their exact spans and every hop
has a copper overlap or modeled barrel. Check reachability from P26:6 to
the other 507 GND lands in one graph traversal. Keep the UART cut, missing
via and bridge cases, plus a synthetic chain longer than 1,000 contacts.
Changing the report limit must leave reachability unchanged. Show the
selected path first. The current [schematic](../pcb/schematic.mbt) for GND
is a 35,660-unit-tall SVG with 508 pin rows.

### 2. Let a photo record what is visible before assigning a pin

The [marking tool](../main/pcb_photo_model.mbt) requires a reference and pin.
The [reconstructor](../pcb/photo_reconstruct.mbt) uses that pair as the
observation ID. A negative test with two different pixel positions, both
labeled P18:E1, failed with `Duplicate photo pad identity P18:E1` before
registration. The labels were synthetic. No E1 visibility is claimed for
the assembled photo.

Give each mark its own ID within the image and side. Let the user mark
an unknown feature, compare nearby candidates with the local uncertainty
drawn on the photo, and attach a specific source span only when supported.
Store the observed label separately. Trace endpoints should refer to mark
IDs. Preserve existing unique-label projects on import.

**Accept when** the two marks survive export and reload with identical
labels, changing one leaves the other intact, and competing candidates
remain unresolved. A fresh close-up or an independent check can improve the
match. Never ask the user to invent pin numbers to make the data fit.

### 3. Turn repeated reports into a small number of review tasks

The [review index](../pcb/review.mbt) resolved all 514 error references.
Use the resolved objects to organize work. The counts below describe this
one saved report. They do not estimate the number of defects or fixes.

| Raw evidence | First thing to show | Acceptance test |
|---|---|---|
| 98 hole-clearance rows | 16 distinct non-plated holes, with local copper by layer | One P18 hole at L34198 has 15 rows. Rows 26–29 reference the same via and hole. Keep all four reports reachable. |
| 148 starved thermal rows | 55 distinct zones, then the affected pads | Every pad retains its original rule and finding. Separate zones with the same name stay distinct. |
| Six mask-bridge rows | Two bottom mask polygons on DT9 and DT10 | Show the relevant mask opening alongside the affected pad or segment. Flag an unsupported contour explicitly. |

Group within one source and report by rule and resolved physical object.
Use the source primitive type to choose that object. Item order varies and
report descriptions are localized. Keep all 259 errors and 477 warnings
accessible. Grouping grants no waiver. For a revised export, show changed
geometry at the affected location before asking someone to review it again.

### 4. Make parts research reusable and surface conflicts first

The largest ten of the 132 exact [inventory groups](../main/pcb_review_view.mbt)
cover 187 of 437 fitted candidates. A linked candidate datasheet can save
repeated research. Keep orientation, footprint fit and acceptance per
position. Two 100 nF groups share the Forlinx 0402C footprint. One has 32
X5R 25 V parts, the other has 14 X7R 16 V parts. Keep those specifications
separate. A third group of seven shares the first group's stock code but
uses a different library footprint. Compare the actual pads before reusing
a footprint decision.

Start the missing-specification queue with **P1–P4, P7 and U15**. U15 has
value `SGM2588C`, symbol `SGM2588D`, a blank specification and no verified
MPN. Show both fields and request a source BOM or legible marking before
deciding the variant. A library symbol may serve several parts. P1–P4
need mating evidence. A candidate on one position must never silently
populate the others. Keep the [remaining release questions](ELF_JLCPCB_REPLICA.md)
visible, including stackup, tooling and artwork equivalence.

### 5. Reproduce an experiment as well as a selection

The [UART exercise](../pcb/route.mbt) removes the middle matching track or
via in file order. The [case format](../main/pcb_handoff.mbt) records
selection and route endpoints. It omits the experiment edit, prediction,
resistance and load. Another reviewer can return to a pad and still have
to reconstruct the experiment by hand.

Let the learner select a particular route step and predict its effect.
Record the original span, edit, boundary conditions, solver version and
expected outcome. Replay on a fresh isolated copy and show the computed
difference. A changed source requires a fresh choice. A v1 case should
still open with the experiment marked as unrecorded.

**Accept when** a clean session can reproduce a cut on a chosen TX segment
and an R81 substitution under a specified load. Include a redundant path
where a cut leaves the endpoints connected. Check a second, non-ELF fixture
without hard-coded net names. Have another person reproduce the result
using the case and matching local inputs. Independent review remains open.

### Reproduce the baseline

Use the [local ELF export](ELF_JLCPCB_REPLICA.md). This review used PCB
SHA-256 `88d1d355e00f98e0229e377a48d6b95bfea8fbecf3a297ea4e008cce1b5ca65d`
and review `3d13579bd2c2956c701f3084abd41201ab88dd173adf6543899423d6031438f4`.
Keep full inputs and results local.

~~~sh
moon build --target native cmd/pcb
pcb=_build/native/debug/build/cmd/pcb/pcb.exe
dir=_build/elf-replica
"$pcb" inspect "$dir/elf-carrier-review.kicad_pcb" GND All > _build/ground-inspect.json
"$pcb" review-index "$dir/elf-carrier-review.kicad_pcb" "$dir/manufacturing-review.json" > _build/elf-index.json
~~~

Count distinct pad owners in both endpoints of `report.result.edges` and
compare with the offsets of `schematic.result.nodes`. In the app choose
**GND → Analyze copper**, select the two ends above, then **Trace path**.
For the review counts, join error item UUIDs to the index and verify hole
types in the original declarations. For the photo test, use a disposable
copy of a ledger with two distinct points, identical labels and no traces.
