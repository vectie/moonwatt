# ECB RK3588 kit · 27 November 2026

The RK3588 kit uses SuperPixelElectronics' PixelCard design from
[`vectie/ecb`](https://github.com/vectie/ecb/tree/69064b647bad5d2a34caebd172718c8dbe3fe998/RK3588),
commit `69064b647bad5d2a34caebd172718c8dbe3fe998`. The cluster checkout is
`/home/jiaanguo/Workspace/ecb` on `192.168.2.191`. A fresh shallow checkout
was created because the expected checkout was absent, then updated using
`git pull --ff-only origin main`.

This is a separate design from the Forlinx ELF carrier and FET3588-C SOM.
No plug compatibility with the ELF hardware is asserted. The app keeps both
models and their identities separate.

## Imported design

| Board | Altium PCB | Footprints |
| --- | --- | ---: |
| Core | `RK3588核心板/0.PCB1.PcbDoc` | 570 |
| Carrier | `RK3588底板/0.PCB1.PcbDoc` | 715 |
| Display adapter | `5.5寸MIPI屏幕/PCB1.PcbDoc` | 38 |
| Camera | `IMX415摄像头/PCB1.PcbDoc` | 82 |

The 1,405 footprints plus four board assemblies produce 1,409 selectable
identities. The original SoC footprint has 1,088 numbered pads. Its actual
pad-to-net assignments are available, including memory, power, MIPI and
other interfaces. These establish connectivity, not chip behavior.
The inspector searches components by reference, value, footprint or net,
and large pin tables have a separate pin/net filter.

KiCad 10.0.8 imported the Altium files. Raw inputs and intermediate files
remain outside the application under
`/Users/kq/moonsuite/inputs/ecb-rk3588-20261127/`. Import reports record
unmapped compound constraint expressions and through-hole pad flag
warnings. GLB export also reports some self-intersecting copper shapes.
These are visual/source import limitations, not a DRC or fabrication signoff.

The browser preserves source board outlines, pads, traces, silkscreen and
available embedded CAD. Mesh/material merging and Meshopt position
quantization reduce the four assets to about 24 MB. Components without
usable CAD use package meshes at their source position, side and rotation.
Outlying footprints and their copper outside the board bounds are omitted
from the rendered scene, while their original metadata is retained. Text labels
use glyph maps. No board photograph is used.

## Connector wiring

```mermaid
flowchart LR
  Core[RK3588 core] <-->|BTB_1…4 · 100 pins each| Base[Matching carrier]
  Base <-->|J14 1…30 ↔ FPC1 1…30| LCD[MIPI display adapter]
  Base <-->|J1 1…24 ↔ FPC1 1…24| Camera[IMX415 camera]
```

All links preserve numbered contacts: pin n connects to pin n. The four
core BTB connectors are on B.Cu, with their carrier counterparts on F.Cu.
Their centers all differ by exactly +8.76916 mm in X and +11.26562 mm in Y.
The assembled view applies the corresponding opposite translation to the
core. Vertical mating height is approximate, and exploded spacing and cable
routes are schematic.

There are 454 numbered contacts. Only 380 have named nets on both ends.
NC positions stay open in the solver. Mechanical FPC mounting pads 31/32
and 25/26 are excluded from the 30- and 24-contact cable maps. Important
aliases include `core.VCC_3V3_S3` ↔ `base.CORE_VCC_3V3_S3` at BTB1:8,
`base.MIPI_DPHY0_TX_D2P` ↔ `lcd.MIPI_DSI_DP2` at display pin 17, and
`base.MIPI_DPHY0_RX_D1P` ↔ `camera.MIPI_CSI_D1P` at camera pin 7.

The source schematics support these pin maps. Physical FFC selection must
preserve the numbered-contact map. Same/opposite-side exposed contacts are
not inferred from a curved cable drawing. The supplied design reports
tested display/camera interfaces, HDMI instability/failure, and other
untested interfaces in its README.

Each board's nets, including GND, are prefixed `ECB.<board>.` so equal text
does not connect two unplugged boards. Fitting connectors adds explicit
pad-to-pad links. Removing a connector or cable removes those links.
Net tracing, source passive edits and pad jumpers feed the same linear
DC/RC solver as the ELF view. A 4 V boundary source on the carrier reaches
the core's 4 V rail only after the corresponding connector is fitted.

The app does not implement RK3588 execution, regulator sequencing, DDR
timing, MIPI/USB/PCIe/HDMI protocols or signal integrity. Those pins remain
unmodeled electrically beyond source connectivity. Existing teaching
missions remain behavioral simulations, and all operations are browser-only.

## Reproduction and attribution

1. Import the four source PCBs with `kicad-cli pcb import --format altium`.
2. Extract footprint/pad metadata with `scripts/inspect-pcb.mbtx` into
   `<input>/<board>-parts/all.json`.
3. Run `moon run scripts/import-ecb.mbtx <input>` to generate shared JSON,
   the MoonBit component catalog, the 454-contact CSV and license copy.
4. Export GLBs with tracks, pads, silkscreen and solder mask. Merge using
   `scripts/merge-cad.mbtx`, then apply Meshopt medium compression with
   16-bit position quantization.
5. Ordinary builds regenerate the catalog and CSV from committed shared
   JSON and run `scripts/verify-ecb.mbtx`. They do not need the raw Altium
   checkout.

Original hardware copyright © 2026 SuperPixelElectronics. The RK3588
directory uses **CC BY-NC-SA 4.0**, with its complete license retained at
`public/licenses/ecb-rk3588.txt`. The imported/modified hardware data and
mesh derivatives retain that license and attribution. Changes comprise
format conversion, mesh merging/compression, shared visual materials,
off-board visual clipping, namespaced net data and interactive wiring.
Application code remains separate from the licensed hardware derivatives.
