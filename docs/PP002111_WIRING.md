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
board signal or remote endpoint. The 201 local photo contacts are a
separate set.

## Package facts and candidate circuits

| Device | Documented function | Interpretation and unresolved alternatives |
| --- | --- | --- |
| U5 · LAN9500A | [Microchip DS00001875D](https://ww1.microchip.com/downloads/aemDocuments/documents/UNG/ProductDocuments/DataSheets/LAN950x-Data-Sheet-DS00001875D.pdf#page=22), tables 3-5, 3-6 and 3-9, sections 4 and 8.7. Pins 18/19 are XI/XO. | X2 is geometrically plausible. A 25 MHz crystal would span both pins. A driven clock would use XI with XO open. The [EVB circuit, sheet 2](https://ww1.microchip.com/downloads/en/DeviceDoc/evb9500alc_sch.pdf#page=2) shows the crystal option on a different assembly. |
| U5 · USB and Ethernet | Pins 11/12 carry the USB pair. Pin 54 has a PORT_SWAP function. Pin 34 selects PHY mode. | USB could reach H6 or another host. Check swapping before assigning D+/D−. Pins 2/3 and 5/6 are the internal PHY transmit and receive pairs. Neither the PHY mode nor the connector is known. |
| U5 · local support | The A revision specifies separate 12 kΩ ±1% returns for EXRES (8) and USBRBIAS (16). VDDPLL (10) and VDDUSBPLL (17) are specified to join VDDCORE (21/50). EP is VSS. | The two bias pins are distinct. No individual resistor, regulator, supply input or ground contact was identified. These are reference requirements awaiting continuity checks. |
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
The 18 selected configuration and JTAG functions were checked against
that file. The remaining 168 functions are drawn from the five other
package tables, including conditional identifications. No vendor archive
or photograph is included in the repository.

**Export reference JSON** keeps the following records separate.

| Field | Meaning |
| --- | --- |
| `visible_fragments` | 33 approximate line observations, with no assumed remote endpoint |
| `package_pinouts`, `sources` | 186 selected pin functions on six devices, identification conditions and 11 linked sources |
| `estimated_positions`, `u3_u7_geometry_only` | Alternative rotations and mirrored grid comparisons in screenshot pixels |
| `inferred_circuits` | 28 groups of possible signal roles and device requirements. Members of a group can be electrically distinct. |
| `unverified_block_links` | 12 proposed relationships, each with a basis, evidence category and next check |
| `verified_nets` | Empty. Promotion requires board-specific evidence for both ends. |

The most useful new evidence would be the matching design files, legible
pin-one and can markings, a confirmed H6 package map or independent
measurements between identified contacts on this revision. Record the
method and endpoints, including any intervening components. Keep a
schematic claim distinct from measured physical continuity. The study
provides no verified power pinout, fabrication release or T1 wiring change.
