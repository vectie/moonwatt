# MoonWatt Documentation Index

[T2 Rev T](T2_REV_T.md) compares J33 contact sharing, startup, leakage, dual-role capacitance and the thermal path to the enclosure with Rev S. It includes a calculator for eight individual contact resistances and a list of measurements required before assembly.

[T2 Rev S](T2_REV_S.md) compares U215 switch candidates, B9 contact resistance, return sharing and thermal margins with Rev R. It records the remaining USB-C off-state and assembly checks.

[T2 Rev R](T2_REV_R.md) compares J33 contact currents, switch and return losses, thermal sensitivity and engineering BOM decisions with Rev Q.

[T2 Rev Q](T2_REV_Q.md) compares the R309 launch against O and P and models J33 current sharing, drop and copper heating.

[T2 Rev P](T2_REV_P.md) compares J33 power distribution, return vias and SSRX1 against [Rev O](T2_REV_O.md) and [Rev N](T2_REV_N.md). It links the refilled copper, the MoonBit compiler and the review-only project.

[T2 Rev F](T2_REV_F.md) compares high-speed routing against Rev E and links to the via coordinates, refilled copper and engineering review package.

[T2 Rev E](T2_REV_E.md) compares clock placement, regulator loops and differential paths against Rev D. See the [cross-board review](MULTI_OBJECTIVE.md) and [53 expert cases](WOLONG_BOARD_REVIEW.md) for the evidence and remaining checks.

Start with the [English README](../README.md) or [中文文档](../README_CN.md) for quick-start commands and workflow links.

## Core Documents

| Document | Scope |
| --- | --- |
| [Product Contract](PRODUCT_CONTRACT.md) | Owned responsibilities, excluded scope, capability matrix, and limits |
| [Architecture](ARCHITECTURE.md) | Module layout, package boundaries, runtime data flow, and build outputs |
| [Design](DESIGN.md) | Three-page board navigation, shared selection state, and interaction rules |
| [Engineering Handoff](project/HANDOFF.md) | Operational notes, historical regressions, and verification records |
| [Verification](VERIFICATION.md) | Test coverage and browser verification checklist |
| [Unified Component Model](UNIFIED_COMPONENT_MODEL.md) | Shared component identity across catalog, board, copper, and circuit views |

## Board Workspace and Investigation Guides

- [Board-First Workflow](BOARD_FIRST.md): Traces one physical pin across 3D Board, Copper, and Circuit pages.
- [Board Workspace Guide](BOARD_WORKSPACE.md): Covers witnessed paths, isolated cut experiments, photo evidence, DRC locations, and saved cases.
- [PCB Investigation Guide](PCB_INVESTIGATION.md): Details copper continuity checks, whole-board audits, source inspection, and photo-to-schematic reconstruction.
- [PCB Fabrication](PCB_FABRICATION.md): Documents the two-layer routed carrier check, Gerber generation, and separate drill output.

## Workspace Evolution and Product Reviews

- [Workspace Plan](BOARD_WORKSPACE_PLAN.md) and [Product Review](MOONWATT_PRODUCT_REVIEW.md): Initial real-board investigation priorities and seven-phase regression findings.
- [Workspace v2](BOARD_WORKSPACE_V2.md) and [Post-v2 Review](BOARD_WORKSPACE_NEXT.md): Contact-graph decoupling, photo ledger marks, and follow-up review.
- [Workspace v3](BOARD_WORKSPACE_V3.md) and [Simulation Review](MOONWATT_SIMULATION_REVIEW.md): Multi-branch circuit tracking, dispute ledgers, and passive coverage audit.
- [Workspace v4](BOARD_WORKSPACE_V4.md) and [Model Scope Review](MOONWATT_MODEL_SCOPE_REVIEW.md): Full 329-position ELF passive coverage, RC step replay, and one-island boundary analysis.
- [Workspace v5](BOARD_WORKSPACE_V5.md): Multi-hop copper-bound studies, manual DC comparisons, and case continuation.

## Hardware Studies and Reference Audits

- [ELF Source Investigation](ELF_SOURCE_INVESTIGATION.md): Verified copper continuity and pad inventory for the ELF carrier source.
- [ELF JLCPCB Replica](ELF_JLCPCB_REPLICA.md): Native Altium comparison, BOM review, stackup checks, and current engineering hold.
- [ELF Hardware Rebuild](ELF_HARDWARE_REBUILD.md) and [ELF Photo Comparison](ELF_PHOTO_COMPARISON.md): Carrier CAD rebuild notes and assembled-board photo corrections.
- [PP002111.02](PP002111_REFERENCE.md) covers the two-photo T1 reference, opposite-face projection and unverified wiring.
- [ECB RK3588 Kit](ECB_RK3588.md): Separate reference kit notes and CAD bounds.
- [Reference Audit](REFERENCE_AUDIT.md): Reference crawl and learning workflow mapping.

## Bundled Fixtures

Sample boards and replayable cases live under `docs/examples/`, including `three-land-branch.kicad_pcb`, `three-land-branch.case.json`, `rc-step.case.json`, `two-hop.kicad_pcb`, and the `tap*.kicad_pcb` variants.
