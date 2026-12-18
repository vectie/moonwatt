# PP002111.02 · wiring investigation

**No end-to-end net has been verified for this board.** The best candidates
to investigate first are the clock network below U5, the clock options at
U4 and the eMMC interface at U6. These have identifiable device pins and
testable alternatives. The other end of every candidate remains unverified.

## Search outcome

I searched the exact silkscreen `PP002111.02`, its base number, English
and Chinese schematic and repair terms, plus combinations of XC7A75T,
LAN9500A, H6 V100 and the memory package markings. I found no public
schematic, layout, netlist, boardview or matching teardown for this revision.
I also found no reliable H6 ball map. The product identity remains open.

The [WM231 teardown](https://github.com/o-gs/dji-firmware-tools/wiki/WM231-Main-Core-Processor-board/3e3791ca27b520bb435b076a2ebed1aa7e8bea09) describes
**P001529.04**, where H6 V100 appears with H9HCNNN8KUML and KLMAG1JETD.
The [WM232 teardown](https://github.com/o-gs/dji-firmware-tools/wiki/WM232-Main-Core-Processor-board) describes **PP002283.01**,
where H6 appears with KLMAG1JETD and D9WRB. Both report that hardware
schematics are unavailable. The functional diagram in the latter concerns
a battery. The comparisons support a possible host family only. No wiring,
component IDs or connector pin assignments were transferred.

## DJI study in Circuit and Copper

Choose **DJI study** in either view. **H6** follows a candidate to the
numbered end on a peripheral. **Ports** compares locations, **F3** tests
a package at an empty site and **Rails** lists voltage conditions. Choose
**Verified · 0** to hide the comparisons. None of them modifies the T1 harness.

### H6 V100

[DJI’s platform description, §1 and table 1](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp4352.pdf#page=4)
identifies H6 as Eagle. Its module interface table describes software
interfaces. The [H6 rework fixture](https://www.amaoe.com/archives/6264)
shows tooling without ball names. The stencil thickness gives no ball pitch.
Sharing a holder with H3 establishes no electrical compatibility.
A [third teardown](https://m.x-techcon.com/article/183453.html) reports
H6 with SK hynix memory and ACT8846. Its product identification is tentative.

The 141 signal candidates below count **peripheral functions**. There are
zero assigned H6 balls. The two memory banks might have different hosts.

| Starting point | Candidate H6 role | Evidence needed to identify the other end |
| --- | --- | --- |
| U6 M6, M5, A3 | eMMC clock source, command and DAT0 peer. Eight more candidates cover DAT1–7 and strobe. | Follow these three first. Establish bus width and mode separately. Leave K5 reset open. |
| U3 and U7, 64 signals each | Possible LPDDR4 controllers. Look for separate clock, address and data groups per memory channel. | Determine both device variants, A1 corners, swaps and actual hosts before pairing lanes. |
| U5 11 and 12 | Possible upstream USB host on H6. The cable-host case remains open. | Determine PORT_SWAP at 54 and VBUS_DET at 20. Follow both escapes independently. |
| F3 control group | A processor might manage power over I²C. No assigned host or signal count. | First identify the device. The candidate MCU also supports I²C1 with SCL on 42 or 45 and SDA on 43 or 46. |

### Connector signal checks

[DJI’s development kit tables 1–4](https://github.com/dji-sdk/Payload-SDK-Doc/blob/master/source/quickstart/device-connection.md)
illustrate why a cable map cannot be transplanted. SkyPort V2 uses 17–20
for high-speed data on Port 1 and 23, 25, 29, 31 on Port 2. The adapter
uses J10 for UART and J40 for networking. These names, positions and all
supply contacts belong to that hardware. DJI’s STM32F407 example uses
PA2/PA3. [ST tables 8–9](https://www.st.com/resource/en/datasheet/stm32f401cb.pdf#page=38)
show USART2 on those ports of the possible F401 here.

**Ports** compares the projected centre of a signal group against contiguous
runs of the same width on one photo row. It reports the shortest distance
for each connector in rectified drawing units. There are six families,
four rotations per source and four connectors, giving 96 comparisons.
Spacing, return contacts, a hidden row or a different via route can defeat
this heuristic. The displayed range has no signal ordering or polarity.
Open **Nearby pad checks** where available for independent physical clues.

| Device-side hypothesis | Example regions to inspect | What could reject it |
| --- | --- | --- |
| U5 NW, internal PHY 2/3 and 5/6 | J2 B9–B12 and J1 C11–C14 | Pin 34 high selects an external PHY. Check the four individual 49.9 Ω branches to VDD33A and locate magnetics before assuming cable pairs. |
| U5 NW, upstream USB 11/12 | J2 B10–B11 and J1 C13–C14 | An on-board host could consume the port. The overlap with the PHY windows illustrates the ambiguity. |
| U4 SE, USART1 30/31, USB 32/33 or SWD 34/37 | All three point near J2 B14–B15 and J1 C1–C2 | MCU functions depend on configuration. Debug may terminate at separate pads. Compare USART2 12/13 independently. |

For example, changing U5 from NW to NE moves the PHY window on J2 from
B9–B12 to B3–B6. Even the nearest pair of connectors faces opposite sides
of the same region. These distances give no independent electrical evidence.

### F3 on the rear face

Both WM231 and WM232 report 8846QM. The
[ACT8846 pin table](https://www.mouser.com/datasheet/3/1081/1/ACT8846%20Data%20Sheet.pdf#page=5)
and [package drawing](https://dtsheet.com/doc/1429099/act8846-datasheet---active-semi)
give a plausible footprint. Each visible row spans 73–74 px across 11
intervals. At 0.4 mm pitch this implies 16.6–16.8 px/mm, consistent with
the nearby U6 body. The 70 px centre corresponds to about 4.2 mm. Several
other packages can fit. F3 remains empty in the photo inventory.

For each rotation the study compares the four switch group centres with
two western shapes and the U28 and U29 bodies. It tests all 24 one-to-one
pairings and reports the minimum root mean square distance in rear-photo
pixels. These objects might have other functions. The score depends on
choosing them and does not estimate routing length or likelihood.

| Assumed pin 1 | RMS | SW1 | SW2 | SW3 | SW4 | SDA / SCL |
| --- | ---: | --- | --- | --- | --- | --- |
| NW | 59 | E9 | W11+W12 | W1+W2 | E11 | S11 / S12 |
| NE | 80 | S4 | N2+N1 | N12+N11 | S2 | W11 / W12 |
| SE | 48 | W4 | E2+E1 | E12+E11 | W2 | N2 / N1 |
| SW | 80 | N9 | S11+S12 | S1+S2 | N11 | E2 / E1 |

With **SE**, SW1 faces the lower western body, SW4 the upper one, SW2
faces U28 and SW3 faces U29. Inspect the exposed centre against E10, E3,
N5 and W3 (GP3, GP2, GA and GP14). A mismatch challenges the fit. Check
the six visible mask fragments independently. For instance S9 and S10
would be GPIO1 and OUT3 in SE, versus OUT4 and OUT8 in NW. The model
makes no continuity claim at either end of these fragments.

### Power boundaries

- [Microchip’s checklist, pp. 6–7 and 12](https://ww1.microchip.com/downloads/aemDocuments/documents/OTH/ProductDocuments/SupportingCollateral/LAN9500AQFNRevASchematicChecklist.pdf#page=6)
  places two separate ferrites between the internal core supply and the
  PLL branches. A third feeds the analog supply. Low DC resistance across
  a bead can obscure a real circuit boundary. The U5 core is local to U5.
- [AMD DS181, table 2](https://docs.amd.com/api/khub/documents/iAkxxTOk96ANLJqYf2hgrQ/content#page=2)
  recommends a common source for VCCINT and VCCBRAM at equal operating
  voltages. The low-voltage 0.9 V core option still uses 1.0 V BRAM.
  Keep the supply groups separate until the variant and feeds are known.
- [ST operating conditions](https://www.st.com/resource/en/datasheet/stm32f401cb.pdf#page=59)
  depend on reset supervision. The model uses the internal-reset range.
  U4 VDDA and the VCAP node need separate checks.
- Use **Rails** for device limits. Check U6 VCCQ independently of VCC
  and distinguish LPDDR4 from LPDDR4X before interpreting VDDQ. No
  H6 core voltage, F3 output setting, connector return or power input
  has been established. Do not energize the assembly from this study.

## Inspect the evidence

Open [Circuit](http://127.0.0.1:5186/?view=circuit&source=pp002111) after
starting MoonWatt. Use **Find a part or pin** and try the following.

| Search | What to check |
| --- | --- |
| `U5:18` | Expand **25 MHz reference** for both possible clock circuits. Choose **Estimate on photo** and change the assumed first corner. |
| `U4:5` | Compare the high-speed candidate with `U4:3` for the low-speed alternative. |
| `U6:M6` | Open **Minimum eMMC interface** for the candidate host and supporting documents. |
| `U3:J8` | In Copper, compare the opposite row at `U7:P8`. Change the assumed A1 corner to check the dependency on orientation. |
| `U1:H12` | Inspect the FPGA's dedicated TCK function. No connector location has been assigned. |
| `F1:P8` | Compare a visible contact and mask fragment with the entirely separate package-pin evidence above. |

The **Datasheet pin or ball** selector never sets a copper probe. A full
package name in the inspector means that the *device document* defines
that terminal. It does not certify the part's identity, fitted orientation,
board signal or remote endpoint. The 264 local photo contacts are a
separate set.

## Pin map and coverage

**Pin map** is the default in Circuit. Search for `U5.CORE` to find a node,
or `U5:10` for a terminal. Select a row to follow that terminal
through **Show in Copper**. Gold dashes join estimated members of the
selected node. The spine shows membership only. Actual routing, layers and
vias remain unknown. Solid cyan and gold fragments are separate mask
observations. A hollow endpoint in Circuit has no physical pin assignment.
The **Verified · 0** filter hides all wiring hypotheses in both views.

| Inspection | What is modeled | Remaining uncertainty |
| --- | --- | --- |
| `U5.CORE` | Pins 21 and 50 share the core candidate. Pins 10 and 17 have separate filtered nodes. `U5.VDD33IO` includes TEST1 (49). `U5.VSS` includes TEST2 (13), TEST3 (33) and EP. | [Microchip tables 3-4 through 3-6](https://ww1.microchip.com/downloads/aemDocuments/documents/UNG/ProductDocuments/DataSheets/LAN950x-Data-Sheet-DS00001875D.pdf#page=19) specify the design requirements. Confirm their implementation on this board. |
| `U1.VCCINT` | Thirteen FPGA core balls. BRAM, auxiliary, MGT groups, individual VCCO banks and device ground are separate. | The [FGG676 outline](https://docs.amd.com/api/khub/documents/kHyYQ6XzXnQwR2O~gaV~MQ/content#page=271) gives 27 mm and 1 mm pitch. Rotation, feeds, unused banks and logic remain conditional. |
| `U6.CLK` | M6 and an unresolved H6 host role. CMD, DAT0–7 and strobe are separate cases. VCC and VCCQ never merge. | [Samsung figure 2](https://atta.szlcsc.com/upload/public/pdf/source/20200701/C499919_1E98C18F4E9ED964C0713726F297C380.pdf#page=6) gives 0.50 mm pitch in a 13 × 11.5 mm body. K5 reset and bus mode are unresolved. |
| `U3.CK_t_A` | Per-device LPDDR4 lanes are indexed separately, including both halves of each differential pair. | Each H6 role refers to a proposed memory-side function. No controller ball, channel order or lane swap is assigned. |
| `L3.SW`, `L3.OUT` | Four proposed switching stages. U8/L3, U9/L4, U15/L1 and U16/L2 face possible filter banks represented by P227, P230, P43 and P46 respectively. | Proximity only. No switch pin, coil orientation, capacitor terminal, load or input voltage is established. Winding resistance can make the two sides look continuous. |

Of 199 candidates, **34 of 36 local supply or return groups** have at least two
numbered package endpoints. The other 165 candidates carry an unknown end or an
unlocated component role. The two ways of assigning X1 are alternatives.
Question marks denote unresolved roles. A leading question mark identifies
a placeholder without a part ID in the photos. No program should merge
unlocated roles by name. The local groups cover 630 package terminals.
The other 584 package terminals and all 264 photo contacts stay unassigned,
including NC and DNU entries. A package NC label describes only that device.

### Possible ties between rails

Nine **Rail tie** cases compare two numbered terminals already present
on distinct local nodes. Four compare representative returns across U1,
U4, U5, U6 and U3. Four compare opposed memory rails. One compares U1 J11 and N13
for a common core and BRAM source. These tests imply
neither a direct trace nor a shared plane. With both A1 marks at lower
left, the back-photo offsets below are modeled centre minus projected
centre. A violet cross marks the projection in Copper. Change either
package orientation independently to see the effect.

| Case | Front | Back | Δx, Δy in px |
| --- | --- | --- | --- |
| DRAM.VDD1 | U3:U1 | U7:F1 | +3, 0 |
| DRAM.VDD2 | U3:AB4 | U7:A4 | +2, 0 |
| DRAM.VDDQ | U3:AA3 | U7:B3 | +3, 0 |
| DRAM.VSS | U3:AB3 | U7:A3 | +2, 0 |

The shared registration and package assumptions drive all four offsets.
For example, changing only U3 to upper right shifts the VDD2 offset to
−223, +65 px. The alignment gives no independent electrical evidence.

### Connector checks

The 93 local connector sites index visible repetitions. Reflections,
occluded rows and perspective limit the count. C numbers increase to the
right on the horizontal combs and down on J4. They do not follow a mating
connector specification. No contact has an assigned input, return or signal.

| Connector | Local positions in the original photo | Geometry checks |
| --- | --- | --- |
| J1 | Front C1–C30, x 705–901 at y 916 | 12 columns within 2 px of the adjacent P131–164 bank |
| J2 | Rear A1–A15 and B1–B15 | 15 B-row springs compared in order with visible solder tails. Check A and the actual ordering first. |
| J3 | Rear C1–C25, x 758–919 at y 1662 | 5 columns within 2 px of the P369–382 bank |
| J4 | Rear C1–C8, x 975 at y 965–1025 | C6 aligns with TB14 in the model |

Violet dotted pairs only suggest sites for a continuity check. The passive
bank positions are approximate, so alignment may be coincidental. The
connector tests do not populate the electrical node columns.

## Package facts and candidate circuits

| Device | Documented function | Interpretation and unresolved alternatives |
| --- | --- | --- |
| U5 · LAN9500A | [Microchip DS00001875D](https://ww1.microchip.com/downloads/aemDocuments/documents/UNG/ProductDocuments/DataSheets/LAN950x-Data-Sheet-DS00001875D.pdf#page=22), tables 3-4, 3-5, 3-6 and 3-9, sections 4 and 8.7. Pins 18/19 are XI/XO. | X2 is geometrically plausible. A 25 MHz crystal would span both pins. A driven clock would use XI with XO open. The [EVB circuit, sheet 2](https://ww1.microchip.com/downloads/en/DeviceDoc/evb9500alc_sch.pdf#page=2) shows the crystal option on a different assembly. |
| U5 · USB and Ethernet | Pins 11/12 carry the USB pair. Pin 54 has a PORT_SWAP function. Pin 34 selects PHY mode. | USB could reach H6 or another host. Check swapping before assigning D+/D−. Pins 2/3 and 5/6 are the internal PHY transmit and receive pairs. Neither the PHY mode nor the connector is known. |
| U5 · local support | The A revision specifies separate 12 kΩ ±1% returns for EXRES (8) and USBRBIAS (16). VDDPLL (10) and VDDUSBPLL (17) each have their own ferrite feed from VDDCORE (21/50). EP is VSS. | The two bias pins are distinct. No individual resistor, regulator, supply input or ground contact was identified. These are reference requirements awaiting continuity checks. |
| U4 · likely STM32F401CCU6 | [ST DS9716](https://www.st.com/resource/en/datasheet/stm32f401cb.pdf#page=33), figure 11 and tables 8–9, UFQFPN48. PH0/PH1 are 5/6, PC14/PC15 are 3/4. | X1 could be used by either oscillator pair. The [example schematic](https://cricklewoodelectronics.com/Datasheets/STM32F401CCU6-schematic.pdf) illustrates one PH0/PH1 arrangement. The position alone cannot decide frequency. USB, UART and SWD capabilities say nothing about which external devices are attached. |
| U6 · KLMAG1JETD-B041 | [Samsung, pp. 4–5](https://atta.szlcsc.com/upload/public/pdf/source/20200701/C499919_1E98C18F4E9ED964C0713726F297C380.pdf#page=5). Start with M6 CLK, M5 CMD and A3 DAT0. | Test A4/A5/B2 separately for DAT1–3 and B3–B6 for DAT4–7. H5 strobe and K5 reset are mode-dependent. C2 is an internal regulator node. H6 is plausible but no H6 pin has been assigned. |
| U1 · Artix-7 XC7A75T | [AMD package archive](https://www.amd.com/en/developer/resources/adaptive-socs-and-fpgas/package-pinout-files/artix-7-package-device-pinout-files.html). M0/M1/M2 are AB7/Y9/W9, CCLK is H13, PROGRAM_B is AE16, INIT_B is V11 and DONE is W10. | Check configuration mode before inferring serial boot. JTAG functions do not identify a test header. A U1 to U2 data path and U4 control path remain speculative. No application I/O or HDL assignments recovered. |
| U8/U9/U15/U16 | Repeated placement near L3/L4/L1/L2 and partial markings only. | These are possible regulator stages. The BAFCRC reading did not yield a reliable match. No switch pin, output side, voltage or current limit has been assigned. |

### What the clock placements tell us

The table gives the distance in front-photo pixels from the midpoint of a
candidate pair to the centre of a nearby can. The estimator uses the
observed body rectangle, nominal QFN dimensions and an approximate 0.5 mm
contact pitch. Each column tests a different first-pin corner in top view.
The distances use rounded pin centres. They are independent of the
electrical graph and give no trace length.

| Pair and can | Upper left | Upper right | Lower right | Lower left |
| --- | ---: | ---: | ---: | ---: |
| U5 18/19 and X2 | **53.3** | 149.4 | 195.2 | 136.5 |
| U4 5/6 and X1 | 184.5 | 132.9 | **65.1** | 144.0 |
| U4 3/4 and X1 | 186.4 | 118.3 | **68.2** | 159.9 |

The two U4 alternatives differ by only about three pixels at the closest
orientation. Check the original mask and can markings before favouring
one. The default corners for these two packages show the closest case.
That choice cannot serve as independent confirmation of a connection.

### Opposed memory packages

The [SK hynix HR series datasheet](https://cdn.icstop.com/upload/pdfs/63/12/63126c069c4b6c59e2de283fd4a56e01.pdf#page=6), section 2.1.1,
supports 8 Gbit dual-channel LPDDR4 for U3 if the HR family is correct.
For U7, the [Micron part record](https://www.farnell.com/datasheets/3916655.pdf) requires the **B** suffix in D9WRB.
That character is obscured. The [200-ball Micron drawing](https://www.uttc.com.tw/wp-content/uploads/2025/12/200b-x32-LPDDR4LPDDR4X-SDRAM_MT53E_Rev.-B-518-EN_Data-sheet.pdf#page=20),
figures 3 and 4, supports the selected ball functions only for the matching
x32 package. Both drawings have 0.65 mm row and 0.8 mm column pitch.

With A1 assumed lower left in each photograph, U3 J8 (CK_t_A) projects
to (274, 1555) in photo 2. The corresponding mirrored grid position U7
P8 (CK_t_B) is estimated at (279, 1555). The 14 selected paired positions
differ by 3–6 pixels horizontally and up to 2 vertically. All depend on
the same assumed body dimensions, orientation and registration. They
are correlated predictions and do not demonstrate shared clocks, parallel
DQ lines or a controller bus width. The model also permits the opposite
A1 corner. The reset ball has no assigned counterpart.

## Reproducibility and verification threshold

The [AMD archive](https://download.amd.com/adaptive-socs-and-fpgas/developer/adaptive-socs-and-fpgas/package-pinout-files/a7packages/a7all.zip) member
`a7all/xc7a75tfgg676pkg.txt` and the [individual package file](https://www.xilinx.com/support/packagefiles/a7packages/xc7a75tfgg676pkg.txt)
matched byte for byte. Their SHA-256 is
`7262b3a07b16e7d4389fc2a026527c48f922d23e52d2c4de750e1a0b5278330c`.
All 676 FPGA locations were checked against that file. General I/O
is reduced to bank identity apart from the named configuration functions.
The two conditional 200-ball grids, 48 U4 pins, 57 U5 terminals including
EP and 33 eMMC functions bring the total to 1,214. No vendor archive
or photograph is included in the repository.

**Export reference JSON** keeps the following records separate.

| Field | Meaning |
| --- | --- |
| `visible_fragments` | 33 approximate line observations, with no assumed remote endpoint |
| `package_pinouts`, `sources` | 1,214 terminal entries on six devices, identification conditions and 20 linked sources |
| `estimated_positions`, `u3_u7_geometry_only` | Alternative rotations and mirrored grid comparisons in screenshot pixels |
| `inferred_circuits` | 30 groups of possible signal roles and device requirements. Members of a group can be electrically distinct. |
| `unverified_block_links` | 12 proposed relationships, each with a basis, evidence category and next check |
| `inferred_nets` | 199 independent conditional nodes. Empty `pin` indicates an unresolved end. |
| `possible_rail_ties` | 9 independent comparisons between local supply or return nodes |
| `geometric_test_pairs` | 33 possible checks, each with a contact and search area |
| `unassigned_terminals` | 848 terminal and local contact records without a proposed electrical node |
| `reference_studies` | H6 role index, six signal families, 96 geometric windows, device requirements and four F3 overlays. Both `h6_ball_assignments` and `connector_assignments` are empty. |
| `verified_nets` | Empty. Promotion requires board-specific evidence for both ends. |

**Export pin study CSV** writes one row for each of the 1,478 indexed
terminals and photo contacts. Filter by `inferred_node` for all members.
The other columns separate possible ties, site checks and verified nets.
CSV positions always use the default orientations. JSON includes the
alternative projections.

The most useful new evidence would be the matching design files, legible
pin-one and can markings, a confirmed H6 package map or independent
measurements between identified contacts on this revision. Record the
method and endpoints, including any intervening components. Keep a
schematic claim distinct from measured physical continuity. The study
provides no verified power pinout, fabrication release or T1 wiring change.
