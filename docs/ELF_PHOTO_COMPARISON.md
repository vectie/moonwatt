# ELF photo correction · 26 November 2026

Superseded on 27 November by the [source-derived carrier rebuild](ELF_HARDWARE_REBUILD.md).
The comparisons below describe the earlier photo-only iteration. The
current carrier uses the actual PCB design, while the module and antenna remain
separate reconstructions.

Compared directly with the user's `~/Downloads/board.jpg`. The original
generic green ELF model did not represent the photographed hardware.

| Photo | Previous model | Corrected model |
| --- | --- | --- |
| Blue carrier with large blue core module | Small green board with a small green daughterboard | Dedicated blue carrier/core geometry |
| Diagonal RK3588 package; large black memory at upper left | Axis-aligned central chip | Diagonal SoC package and photo-based memory/component arrangement |
| Ethernet and stacked USB at left; buttons and sockets at right | Generic USB blocks on one edge | Separate left and right I/O assemblies |
| Long two-row header and shorter header along bottom | One vertical header on right | Both bottom-edge headers |
| Tall narrow sockets beside the core | Missing | Separate connector groups |
| Separate six-connector antenna panel, two black antennas, thin coax cables | Missing | Separate panel, connectors, antennas and cables |
| Core/carrier/antenna anatomy | Generic microcontroller/analog/crystal labels | ELF-specific part selection, assembly and quiz labels |

The photo defines visible layout and proportions. It does not qualify exact
dimensions, hidden circuitry, socket protocols, or physical pin orientation.
P26 electrical functions still come from the verified V1.2 schematic. Users
must locate the actual PCB pin-1 marker for physical wiring. The antenna panel
is distinct from the unbuilt automatic half-duplex servo interface lesson.

The private source photo was inspected locally and is not included in the
hosted application. The rendered replacement is procedural geometry.

Browser verification: corrected board inspected in top and isometric views, with
ELF-specific anatomical controls present and no captured console errors.
