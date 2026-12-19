# PP002111.02 · T1 layout reference

Open **Board library → Examples & references → PP002111.02 · T1 design reference**
or the [local board view](http://127.0.0.1:5186/?view=board&source=pp002111)
after starting `npm run dev`. MoonWatt builds the assembly from individual
meshes. Both photos are optional for viewing the reconstruction.

**This is a photo study with zero verified electrical nets.** Its local
identifiers stay outside the T1 BOM, harness, simulation and controller.
No fabrication dimensions, connector power assignments or measured voltages are available.

The [wiring investigation](PP002111_WIRING.md) covers sourced package pins,
clock alternatives, mirrored memory rows and the limits of the evidence.
Search for `U5:18`, `U6:M6` or `U3:J8` to inspect the device documents.

## Three ways to inspect the board

1. **3D Board** — Use Top for the FPGA face and Bottom for the Samsung face.
   Click a package or search for `XC7A75T`, `U3`, `F1:P8` or `F3:S3`.
   Focus part moves the camera to the selected body. J1, J3 and J4 use
   local C numbers for visible positions. J2 uses photo rows A and B.
2. **Copper** — Select Front fan-out, then P8. The gold line follows one
   possible mask trace to the last readable bend. The open circle marks
   the limit of the drawing. The other indexed lines are cyan. Choose the
   original PNG in Photo overlay and select Compare photo to check the
   line against the screenshot. The hash identifies the face. Drawing
   switches back to the vector view. Opposite side projects the other
   face in purple. Select a purple ID to turn the board over.
   Select **Wiring candidates** for dashed logical connections, separate
   violet test pairs or a possible tie between local rails.
3. **Circuit** — In **Pin map**, select `U5.CORE`, choose an endpoint
   and open **Show in Copper**. Try **Verified · 0** to hide hypotheses.
   **Blocks** retains the functional overview. For an unassigned connector
   choose a contact to inspect its test pair where one is available.

In Copper or Circuit, open **DJI study**. **H6** lists possible peripheral
signals. **Ports** ranks nearby contact regions and links to photo checks.
**Rails** shows conditional device supplies. In **F3**, choose an assumed
pin-one corner and compare the empty footprint with the ACT8846 pin table.
Try SE and select N2 under **Control and reset**. On the back photo the
highlight marks the conditional SDA site. Rotate the assumption to see how
the same land changes function. No F3 device or H6 ball has been assigned.
See the [comparison method and limits](PP002111_WIRING.md#dji-study-in-circuit-and-copper).

Open **Probe guide** in Copper or Circuit. Select **H6 → H01**. Load the
original front and back PNGs one at a time with **Compare photo**. Amber A
and cyan B mark the two positions in separate enlargements. Try **Board**
to orient the assembly, then **Detail** to locate the dot or solder joint.
Enter the shorted-lead reference and resistance in both directions. Use
**Save reading** to add the pair to **Readings**. Open the log in Copper
to see the measured sites or Circuit to compare competing explanations.
**Export probe worksheet** includes saved values for the 296 presets and
any additional custom pairs. Of the presets, 144 cable comparisons use
proximity alone to select the test region. See the
[probe sequence and limitations](PP002111_WIRING.md#probe-guide).
The guide uses the original screenshot coordinates. A point may be covered
or recessed on the real board. Skip any metal you cannot clearly identify.

**Export reference JSON** saves the inventory, local pad centres, outlines,
mounting pairs, projected centres, trace fragments and proposed links.
The separate `reference_studies` object holds all rotations, connector
regions and component limits. The separate `probe_guide` object indexes
399 surface locations, suggested comparisons and access limits.
`probe_readings` holds the saved entries and `probe_findings` holds
conditional interpretations. **Export readings JSON** saves a smaller
backup for use with **Readings → Import readings** on the same specimen.
**Export pin study CSV** lists 1,478 conditional terminals and local
contacts using the default photo orientations.
`verified_nets` is empty. The export contains no photographs.

## What the photographs support

| Local ID | Reading | Limits |
| --- | --- | --- |
| U1 | Xilinx Artix-7 XC7A75T, FGG676 | The package hides the ball grid. |
| U2 | H6 V100, exposed die | A [different module teardown](https://github.com/o-gs/dji-firmware-tools/wiki/WM232-Main-Core-Processor-board) documents similar markings. The exact product and manufacturer of this assembly remain unknown. |
| U3 | SK hynix H9HCNNN8KUML | The HR series supports LPDDR4. Suffix and board interface remain uncertain. |
| U4 | STM32F401 family | Paint obscures part of the marking. |
| U5 | SMSC LAN9500A | [Microchip identifies the USB to Ethernet bridge](https://www.microchip.com/en-us/product/LAN9500A). Its USB host is unknown. |
| U6 | Samsung KLMAG1JETD-B041 | The [Samsung part table, page 4](https://atta.szlcsc.com/upload/public/pdf/source/20200701/C499919_1E98C18F4E9ED964C0713726F297C380.pdf#page=4) lists 16 GB eMMC. |
| U7 | Micron D9WR… | If the obscured last character is B, the [D9WRB part record](https://www.farnell.com/datasheets/3916655.pdf) indicates 8 Gbit LPDDR4. |
| J1–J4, F1–F6 | Connector areas and exposed footprints | Local visual numbering only. Original mating parts and pin functions unknown. |

There are 834 indexed features, including 727 estimated small two-terminal
bodies, 51 circular pads and six exposed footprints. The other features are
31 IC-like packages, four connector areas, six inductor-like packages, five
metal cans and four square bodies. Many positions use approximate spacing
within a bank. A feature can represent an empty land or an uncertain body.
An accurate placement or purchasing count would require assembly records.
The 264 individually indexed photo contacts include large anchor pads. A local
label such as `F3:S3` means the third position along the lower edge in photo 2.

The 59 short paths describe line-like features in the solder mask. Twenty-five
start near named lands. Neither contact with that land nor the remote
endpoint has been electrically verified. The 12 dashed links group plausible
device functions. Each hypothesis has its own basis and a check. No other
board supplied nets, FPGA constraints or connector assignments.

## Registration and use for T1

Coordinates refer to full 1080 × 2400 screenshots, origin at the upper left,
including the black bands. The FPGA face defines the shared board frame.
The [geometry model](../reference/pp002111/geometry.mbt) fits each view to
the same four mounting holes, including the staggered corner. The smaller
opening below that corner was held out. The front observation (192, 928)
projects to (877, 821) versus (876, 821) observed on the back. This local
check gives no tolerance guarantee elsewhere. Perspective, uncertain edges,
component height and lens distortion all affect alignment.

| Selection | Projected centre in the other image | Useful comparison for T1 |
| --- | --- | --- |
| U3 → U7 | (247, 1576), near U7 at (252, 1575) | Check memory escape space, return paths and cooling clearance on both sides. |
| J1 → J2 | (244, 808), near J2 at (231, 812) | Budget mating height, cable access and strain relief on both faces. |
| U6 → front | (606, 1133), near the MCU and clock area | Check both sides before reserving room for a shield, standoff or test fixture. |

These are placement observations. Electrical verification would require
matching design files or layer imagery, identifiable endpoints and independent
continuity measurements. BGA escape routing, internal planes, regulator
outputs, passive values and connector power assignments remain unresolved.
Do not use this model to power a board or order a replica.

## Local photo check

The importer matches the original PNG bytes by SHA-256. Renaming a file
preserves the match. Cropping, resizing or re-encoding changes it. The
browser keeps comparison images in local object URLs for this session.
Reopen the originals after reloading the page.

| Face | SHA-256 |
| --- | --- |
| FPGA | `934f8767b7100a0972e12ab7dfa6ecaf5c557767898c63b000cfe65536f2de1d` |
| Samsung | `a4d912aae448cc968dc61e554eb9d92180440234c40df44e31e78425ebaa1553` |
