///|
// Derived from AMD xc7a75tfgg676pkg.txt. Preserve named configuration
// functions and reduce other programmable pins to their I/O bank.
fn artix_pins() -> Array[Terminal] {
  let pins = balls([
    ("H12", "TCK"),
    ("H11", "TMS"),
    ("H10", "TDI"),
    ("J10", "TDO"),
    ("AB7", "M0"),
    ("Y9", "M1"),
    ("W9", "M2"),
    ("AB15", "CFGBVS"),
    ("AE16", "PROGRAM_B"),
    ("V11", "INIT_B"),
    ("W10", "DONE"),
    ("H13", "CCLK"),
    ("R14", "D00 / MOSI"),
    ("R15", "D01 / DIN"),
    ("P14", "D02"),
    ("N14", "D03"),
    ("P18", "FCS_B"),
    ("P15", "PUDC_B"),
  ])
  fn group(signal : String, ids : String) {
    for id in ids.split(" ") {
      pins.push({ number: id.to_owned(), signal, })
    }
  }
  group("VCCBATT_0", "G14")
  group("VN_0", "P11")
  group("VREFP_0", "P12")
  group("GNDADC_0", "M11")
  group("VCCADC_0", "M12")
  group("DXP_0", "R12")
  group("VP_0", "N12")
  group("VREFN_0", "N11")
  group("DXN_0", "R11")
  group(
    "I/O bank 13", "U24 U25 U26 V26 W26 AB26 AC26 W25 Y26 Y25 AA25 V24 W24 AA24 AB25 AA22 AA23 AB24 AC24 V23 W23 Y22 Y23 U22 V22 U21 V21 W21 Y21 T20 U20 W20 Y20 T19 U19 V19 W19 V18 W18 T14 T15 T17 T18 U15 U16 U14 V14 V16 V17 U17",
  )
  group(
    "I/O bank 14", "M19 P16 N16 N17 R16 R17 N18 K25 K26 M20 L20 L24 L25 M24 M25 L22 L23 M21 M22 N21 N22 P20 P21 N23 N24 P19 N19 P23 P24 R20 R21 R25 P25 N26 M26 T24 T25 R26 P26 T22 R22 T23 R23 R18",
  )
  group(
    "I/O bank 15", "K18 K15 J16 J14 J15 K16 K17 M14 L14 M15 L15 M16 M17 J19 H19 L17 L18 K20 J20 J18 H18 G20 G21 K21 J21 H21 H22 J23 H23 G22 F22 J24 H24 F23 E23 K22 K23 G24 F24 E25 D25 E26 D26 H26 G26 G25 F25 J25 J26 L19",
  )
  group(
    "I/O bank 16", "H17 H14 H15 G17 F17 F18 F19 G15 F15 G19 F20 H16 G16 C17 B17 E16 D16 A17 A18 B19 A19 E17 E18 D18 C18 D19 C19 E20 D20 B20 A20 C21 B21 B22 A22 E21 D21 C22 C23 B25 A25 A23 A24 C26 B26 C24 B24 D23 D24 E22",
  )
  group(
    "I/O bank 34", "N8 K3 J3 M7 L7 M4 L4 L5 K5 N7 N6 M6 M5 K1 J1 L3 K2 N1 M1 H2 H1 M2 L2 N3 N2 R3 P3 P4 N4 R1 P1 T4 T3 T2 R2 U2 U1 P6 P5 T5 R5 U6 U5 R8 P8 R7 R6 T8 T7 U4",
  )
  group(
    "I/O bank 35", "J8 E6 D6 H8 G8 H7 G7 F8 F7 H6 G6 H9 G9 J6 J5 L8 K8 J4 H4 K7 K6 G4 F4 G5 F5 E5 D5 D4 C4 B5 A5 B4 A4 D3 C3 F3 E3 C2 B2 A3 A2 C1 B1 F2 E2 E1 D1 G2 G1 H3",
  )
  group("MGTPTXP3_213", "AE7")
  group("MGTPTXN3_213", "AF7")
  group("MGTPTXP2_213", "AC8")
  group("MGTPTXN2_213", "AD8")
  group("MGTPTXP1_213", "AE9")
  group("MGTPTXP0_213", "AC10")
  group("MGTPRXP3_213", "AE11")
  group("MGTPRXP0_213", "AC12")
  group("MGTPRXP1_213", "AE13")
  group("MGTPRXP2_213", "AC14")
  group("MGTREFCLK0N_213", "AB13")
  group("MGTREFCLK0P_213", "AA13")
  group("MGTPTXN1_213", "AF9")
  group("MGTPTXN0_213", "AD10")
  group("MGTPRXN3_213", "AF11")
  group("MGTPRXN0_213", "AD12")
  group("MGTPRXN1_213", "AF13")
  group("MGTPRXN2_213", "AD14")
  group("MGTREFCLK1P_213", "AA11")
  group("MGTREFCLK1N_213", "AB11")
  group("MGTRREF_213", "AF15")
  group("MGTPTXP2_216", "B9")
  group("MGTPTXP3_216", "D10")
  group("MGTPRXP0_216", "B11")
  group("MGTPRXP3_216", "D12")
  group("MGTPRXP2_216", "B13")
  group("MGTPRXP1_216", "D14")
  group("MGTREFCLK0P_216", "F11")
  group("MGTREFCLK0N_216", "E11")
  group("MGTRREF_216", "A15")
  group("MGTPTXN2_216", "A9")
  group("MGTPTXN3_216", "C10")
  group("MGTPRXN0_216", "A11")
  group("MGTPRXN3_216", "C12")
  group("MGTPRXN2_216", "A13")
  group("MGTPRXN1_216", "C14")
  group("MGTREFCLK1N_216", "E13")
  group("MGTREFCLK1P_216", "F13")
  group("MGTPTXP1_216", "D8")
  group("MGTPTXN1_216", "C8")
  group("MGTPTXP0_216", "B7")
  group("MGTPTXN0_216", "A7")
  group("MGTAVCC_G11", "D11 D13 D9 F10 F12")
  group("MGTAVCC_G10", "AA10 AA12 AC11 AC13 AC9")
  group("MGTAVTT_G11", "B10 B12 B14 B8 C15 C7")
  group("MGTAVTT_G10", "AD15 AD7 AE10 AE12 AE14 AE8")
  group(
    "GND", "AE15 B15 A10 A12 A14 A16 A26 A6 A8 AA14 AA16 AA26 AA6 AB10 AB12 AB14 AB23 AB3 AA9 AB8 AC15 AC20 AC7 AD11 AD13 AD6 AD9 AD16 AE24 AE4 AE6 AF1 AF10 AF12 AF14 AF16 AF21 AF6 AF8 B16 B23 B3 B6 C11 C13 C16 C20 C6 C9 D15 D17 D7 E10 E12 E14 E24 E4 E7 E8 E9 F1 F14 F21 F9 G10 G11 AB9 G13 Y12 G18 G12 H25 H5 J12 J2 J22 K11 K13 K19 K9 L10 L12 L16 L26 L6 M13 M23 M3 M9 N10 N20 P13 P17 P7 P9 R10 R24 R4 T1 T11 T13 T21 T9 U10 U12 U18 U8 V15 V25 V5 E15 W12 W2 W22 Y11 Y10 Y13 Y19 V13",
  )
  group("VCCINT", "J11 J13 K10 K12 L11 L13 M10 P10 T10 T12 U11 V10 V12")
  group("VCCAUX", "L9 N9 R9 U9 J9")
  group("VCCO_0", "Y14 W11")
  group("VCCO_12", "AA21 AB18 AD22 AE19 AF26 W17")
  group("VCCO_13", "AC25 T16 T26 U23 V20 Y24")
  group("VCCO_14", "K24 L21 N15 N25 P22 R19")
  group("VCCO_15", "F26 G23 H20 J17 K14 M18")
  group("VCCO_16", "A21 B18 C25 D22 E19 F16")
  group("VCCO_33", "AA1 AC5 AD2 U3 W7 Y4")
  group("VCCO_34", "K4 L1 M8 N5 P2 T6")
  group("VCCO_35", "A1 C5 D2 F6 G3 J7")
  group("VCCBRAM", "N13 R13 U13 W13")
  group(
    "NC", "AA15 AA17 AA18 AA19 AA2 AA20 AA3 AA4 AA5 AA7 AA8 AB1 AB16 AB17 AB19 AB2 AB20 AB21 AB22 AB4 AB5 AB6 AC1 AC16 AC17 AC18 AC19 AC2 AC21 AC22 AC23 AC3 AC4 AC6 AD1 AD17 AD18 AD19 AD20 AD21 AD23 AD24 AD25 AD26 AD3 AD4 AD5 AE1 AE17 AE18 AE2 AE20 AE21 AE22 AE23 AE25 AE26 AE3 AE5 AF17 AF18 AF19 AF2 AF20 AF22 AF23 AF24 AF25 AF3 AF4 AF5 U7 V1 V2 V3 V4 V6 V7 V8 V9 W1 W14 W15 W16 W3 W4 W5 W6 W8 Y1 Y15 Y16 Y17 Y18 Y2 Y3 Y5 Y6 Y7 Y8",
  )
  pins
}

///|
// Shared 200-ball x32 single-rank layout. The gap is columns 6/7 and
// rows L/M. The two halves are mirrored except for the special pins.
fn dram_pins() -> Array[Terminal] {
  let pins : Array[Terminal] = []
  let columns = [1, 2, 3, 4, 5, 8, 9, 10, 11, 12]
  fn half(top : String, bottom : String, signals : String) {
    for i, name in signals.split(" ").to_array() {
      let col = columns[i].to_string()
      for (row, channel) in [(top, "A"), (bottom, "B")] {
        let signal = match (row, col) {
          ("AB", "5" | "8") => "VSS"
          ("T", "11") => "RESET_n"
          _ if name.has_suffix("_") => name.to_owned() + channel
          _ => name.to_owned()
        }
        pins.push({ number: row + col, signal, })
      }
    }
  }
  half("A", "AB", "DNU DNU VSS VDD2 ZQ0 NC VDD2 VSS DNU DNU")
  half("B", "AA", "DNU DQ0_ VDDQ DQ7_ VDDQ VDDQ DQ15_ VDDQ DQ8_ DNU")
  half("C", "Y", "VSS DQ1_ DMI0_ DQ6_ VSS VSS DQ14_ DMI1_ DQ9_ VSS")
  half("D", "W", "VDDQ VSS DQS0_t_ VSS VDDQ VDDQ VSS DQS1_t_ VSS VDDQ")
  half("E", "V", "VSS DQ2_ DQS0_c_ DQ5_ VSS VSS DQ13_ DQS1_c_ DQ10_ VSS")
  half("F", "U", "VDD1 DQ3_ VDDQ DQ4_ VDD2 VDD2 DQ12_ VDDQ DQ11_ VDD1")
  half("G", "T", "VSS ODT_CA_ VSS VDD1 VSS VSS VDD1 VSS NC VSS")
  half("H", "R", "VDD2 CA0_ NC CS0_ VDD2 VDD2 CA2_ CA3_ CA4_ VDD2")
  half("J", "P", "VSS CA1_ VSS CKE0_ NC CK_t_ CK_c_ VSS CA5_ VSS")
  half("K", "N", "VDD2 VSS VDD2 VSS NC NC VSS VDD2 VSS VDD2")
  pins
}
