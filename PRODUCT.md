# MoonWatt

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

Robot builders and learners investigating their own boards, designing circuits
and explaining a result to another person.

## Product Purpose

Start with a real board. Choose a part or pin once and follow the same
selection through 3D, copper inspection and a local circuit model. Make it
possible to tell what an answer depends on and reproduce it.

## Operating Context

The browser can explore a board catalog, read a local KiCad design, inspect
a photograph and reopen an exported case. Lab lessons, simulations and robot
exploration remain available. Real boards may have incomplete source data.

## Capabilities and Constraints

MoonBit owns state, evidence, models and UI. The renderer handles geometry
and picking. This is an offline-capable inspection and simulation workflow.
No action controls hardware or approves fabrication.

## Evidence on Hand

The ELF carrier has catalog geometry, a public UART excerpt and a separate
full local review board. The module internals remain unknown. ESP32-S3 and
PRX100-D have different evidence coverage. ECB remains a separate reference.
See [board investigations](docs/BOARD_WORKSPACE.md).

## Product Principles

- Keep the active board, source revision and selected land identifiable.
- Make assumptions editable and keep observations separate from predictions.
- Require real evidence for electrical connections. Explain gaps and offer
  a way to inspect them.
- Keep user files local and preserve reproducible results.

## Accessibility & Inclusion

Keep the existing English interface, source names and units. Retain
keyboard alternatives to picking on the canvas, visible focus, light
and dark themes, reduced motion and narrow-screen access.
