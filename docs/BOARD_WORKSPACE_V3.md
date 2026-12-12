# MoonWatt · investigate a circuit and test an explanation

Implementation plan · 12 December 2026. Starting point
[post-v2 review](BOARD_WORKSPACE_NEXT.md) at `5b7ccec`.

A learner should be able to pick two physical lands, explain the evidence,
change one condition and recover both their prediction and the consequences.
Keep the source immutable. Preserve disagreements and unknowns. No hardware,
fabrication approval or automatic part decisions are part of this work.

| Phase | Deliverable | Check before shipping |
|---|---|---|
| 1 · Conflicting observations | Resolve source-supported groups before testing manual connections as a group. Preserve disputed paths for correction. | A false TX/RX link stays out of connectivity. Keep the genuine 5 V link, indirect conflicts, repeated anchors, split islands and photo-only cases distinguishable. |
| 2 · Route analysis | Share a prepared graph, reroute by physical ID and defer the large diagram. Separate pair reachability, lost lands and whole-net consequences. | Three-land bypass, UART open, short, uncertain geometry, shifted offsets and repeated names. Compare ten warm GND switches to cold results. |
| 3 · Revision impact | Connect before/after geometry to changed nets and physical endpoints. | A cut breaks TX with unchanged terminals. Equivalent segmentation keeps continuity. Cover moved vias, fills, ambiguous ownership and unbound artwork. |
| 4 · Local circuits | Follow pins across component boundaries, compare two neighborhoods and vary resistance under a fixed load. | Discover the R81/R83 difference, including R84/C71, on ELF. Use the same navigation on a different circuit. Check 10K vs 4K7 and floating removal. |
| 5 · Reproducible learning | Keep earlier predictions, model conditions and outcomes in a short local history. Rerun isolated calculations on matching inputs. | Restore both failed and corrected attempts in a new session. Retain old scoring for v2. Reject mismatched input and keep v1 selection. |
| 6 · Delivery | Update operator notes, exercise native and JS paths and validate the packaged browser. | Check real inputs and portable examples, review interfaces and generated files, commit and verify the remote main revision. |
