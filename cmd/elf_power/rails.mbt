///|
/// Reviewed ELF 2 V1.2 drawing. The input land is on the parent net.
/// A regulator or series element separates it from the output source.
/// Every site below is checked independently against carrier copper.
priv struct Rail {
  name : String
  sheet : String
  stage : String
  input : String
  source : String
  ground : String
  loads : Array[(String, String)]
  detail : String
  hypothesis : String
}

///|
fn branches() -> Array[Rail] {
  let rows = []
  fn add(
    name : String,
    sheet : String,
    stage : String,
    input : String,
    source : String,
    ground : String,
    loads : Array[(String, String)],
    detail : String,
    hypothesis : String,
  ) {
    rows.push(Rail::{
      name,
      sheet,
      stage,
      input,
      source,
      ground,
      loads,
      detail,
      hypothesis,
    })
  }
  add(
    "12 V · PD input",
    "02–03",
    "P5 · U2 CH224K",
    "",
    "P5:A4/B9",
    "P5:A1/B12",
    [
      ("P3:91", "P3:96"),
      ("U3:1", "U3:2"),
      ("DT1:2", "DT1:1"),
      ("P5:B4/A9", "P5:B1/A12"),
      ("P3:93", "P3:96"),
      ("P3:95", "P3:96"),
      ("P3:97", "P3:96"),
      ("P3:98", "P3:96"),
      ("P3:99", "P3:96"),
      ("P3:100", "P3:96"),
    ],
    "P5 VBUS feeds DT1, P3 and U3 directly. U2 negotiates via CC1/CC2. R17 + R18 set CFG1. C1/C2 sit at the module boundary, C9–C11 at U3. 12 V is the PD design target.",
    "P3 may feed local conversion inside FET3588-C. Internal rails and the negotiated voltage on this unit are unknown.",
  )
  add(
    "PD controller bias",
    "03",
    "R16 · 1 kΩ",
    "R16:1",
    "R16:2",
    "U2:11",
    [("U2:1", "C7:1")],
    "R16 feeds CH224K VDD. C7 bypasses this node. R19 feeds the separate VBUS sense pin 8.",
    "",
  )
  add(
    "5 V · carrier",
    "03",
    "U3 MP8765 · L1",
    "U3:1",
    "L1:2",
    "U3:2",
    [
      ("P26:2", "P26:6"),
      ("P26:4", "P26:6"),
      ("P28:2", "P28:4"),
      ("P15:1", "P15:5"),
      ("U17:26", "U17:24"),
      ("U15:5", "U15:2"),
      ("U19:3", "U19:1"),
      ("U16:12", "U16:8"),
    ],
    "U3 SW pin 9 → L1 2.2 µH → 5 V. R22/R24 feed FB. C8 is bootstrap, C16 feedback. C3/C13–15 are output reservoirs. C22 bypasses U4 VIN. P3:87 CARRIER_EN and P2:100 RESET_L act via Q1/Q2 on U3:13.",
    "Check whether the 5 V ramp follows carrier enable before 3.3 V appears. The start delay is unmeasured.",
  )
  add(
    "U3 local bias",
    "03",
    "U3 VCC",
    "U3:1",
    "U3:11",
    "U3:14",
    [("R26:2", "U3:2")],
    "C19 bypasses VCC. R26 connects it to PG. This is a local bias node.",
    "",
  )
  add(
    "3.3 V · logic",
    "03",
    "U4 MP2147 · L2",
    "U4:8",
    "L2:2",
    "C22:1",
    [
      ("P26:1", "P26:6"),
      ("P26:17", "P26:14"),
      ("P28:1", "P28:3"),
      ("P9:2", "P9:1"),
      ("P24:2", "P24:1"),
      ("U1:1", "U1:2"),
      ("U10:1", "U10:2"),
      ("U11:1", "U11:2"),
      ("U12:1", "U12:2"),
      ("U18:1", "U18:2"),
      ("U16:3", "U16:8"),
      ("U7:30", "C36:1"),
    ],
    "U4 SW pins 1/9 → L2 0.68 µH → 3.3 V. R30 pulls EN toward 5 V. R29/R32 set feedback. C23/C24 buffer the output. U21 and C142/C143 are DNP.",
    "Compare local C23 against P26 or the M.2 input during a load step to separate distribution drop from regulator response.",
  )
  add(
    "1.8 V · logic",
    "03",
    "U1 RT9013",
    "U1:1",
    "U1:5",
    "U1:2",
    [("U23:12", "U23:6"), ("U24:12", "U24:6")],
    "R15 pulls EN up. C5 is the input bypass, C6 the output capacitor. U23 and U24 translate header signals. The codec has a different 1.8 V net.",
    "",
  )
  add(
    "3.3 V · microSD",
    "04",
    "Q3 AO3401",
    "Q3:2",
    "Q3:3",
    "C23:1",
    [("P11:4", "P11:6")],
    "Q3 switches card power. Q4, R36 and R37 control the gate. C28 is gate-to-source, outside the output bypass bank.",
    "",
  )
  add(
    "RTC backup input",
    "04",
    "P7",
    "",
    "P7:1",
    "P7:2",
    [("D3:2", "U6:4")],
    "Backup input to D3. No cell chemistry, fitted battery or voltage is established.",
    "",
  )
  add(
    "RTC supply",
    "04",
    "D3 BAT54C",
    "D3:1",
    "D3:3",
    "C23:1",
    [("U6:8", "U6:4")],
    "D3 pin 1 takes 3.3 V and pin 2 takes P7 backup. The common output feeds RX8010SJ. Voltage depends on the conducting leg.",
    "",
  )
  add(
    "Debug USB input",
    "04",
    "P10",
    "",
    "P10:A4/B9",
    "P10:A1/B12",
    [("F2:1", "P10:B1/A12")],
    "Separate USB VBUS input. P5 powers the main board. Keep the two VBUS domains distinct.",
    "",
  )
  add(
    "5 V · debug",
    "04",
    "F2 · 0.5 A",
    "F2:1",
    "F2:2",
    "P10:A1/B12",
    [("U5:7", "U5:3"), ("U5:8", "U5:3")],
    "F2 feeds the CP2102N supply. DEBUG_5V is independent of VCC_5V.",
    "",
  )
  add(
    "CP2102N VDD",
    "04",
    "U5 VDD",
    "U5:7",
    "U5:6",
    "U5:3",
    [("R38:1", "C32:1")],
    "C34 bypasses VDD. R38 and C31 belong to the reset network.",
    "",
  )
  add(
    "Ethernet analog",
    "05",
    "FB1",
    "FB1:1",
    "FB1:2",
    "C36:1",
    [("U7:1", "C38:1"), ("U7:12", "C39:1")],
    "FB1 filters 3.3 V for PHY AVDD33. Keep both sides of the bead separate.",
    "",
  )
  add(
    "Ethernet digital",
    "05",
    "U7 LX · L3",
    "U7:31",
    "L3:2",
    "C36:1",
    [("U7:22", "C42:1"), ("FB2:1", "C43:1")],
    "U7:32 LX drives L3 2.2 µH. Its output feeds DVDDL and FB2. No DC level assigned from the net name.",
    "",
  )
  add(
    "Ethernet AVDDL",
    "05",
    "FB2",
    "FB2:1",
    "FB2:2",
    "C42:1",
    [("U7:4", "C44:1"), ("U7:9", "C45:1"), ("U7:47", "C46:1")],
    "Three AVDDL pins share the post-bead rail. C44–46 return to GND.",
    "",
  )
  add(
    "PHY I/O · 1.8 V",
    "05",
    "U7 DVDD_RGMII",
    "U7:30",
    "U7:29",
    "C36:1",
    [("R62:2", "C40:1")],
    "C40/C41 bypass U7:29. Sheet 05 shows CFG_LDO options. This net is separate from U1.",
    "The label suggests 1.8 V. Confirm PHY straps and output before assuming its actual level.",
  )
  add(
    "Camera · 1.2 V",
    "06",
    "U10 XC6227",
    "U10:1",
    "U10:5",
    "U10:2",
    [("FB4:1", "C59:1")],
    "R78 pulls EN up. The digital camera feed continues through FB4.",
    "",
  )
  add(
    "Camera DVDD",
    "06",
    "FB4",
    "FB4:1",
    "FB4:2",
    "U10:2",
    [("P14:25", "P14:26")],
    "Post-bead digital feed to camera pin 25.",
    "",
  )
  add(
    "Camera · 2.8 V",
    "06",
    "U11 RT9013",
    "U11:1",
    "U11:5",
    "U11:2",
    [("P14:24", "P14:26"), ("FB3:1", "C58:1")],
    "R79 pulls EN up. Pin 24 takes the analog supply directly. The focus feed passes through FB3.",
    "",
  )
  add(
    "Camera AF",
    "06",
    "FB3",
    "FB3:1",
    "FB3:2",
    "U11:2",
    [("P14:23", "P14:26")],
    "C60 bypasses the filtered autofocus branch.",
    "",
  )
  add(
    "Camera · 1.8 V",
    "06",
    "U12 RT9013",
    "U12:1",
    "U12:5",
    "U12:2",
    [("P14:22", "P14:26"), ("X2:4", "X2:2")],
    "R80 pulls EN up. This output feeds camera I/O and the 24 MHz oscillator.",
    "",
  )
  add(
    "Camera · P16",
    "06",
    "FB5",
    "FB5:1",
    "FB5:2",
    "C37:1",
    [("P16:1", "P16:6")],
    "Filtered 3.3 V branch at the 15-pin camera connector.",
    "",
  )
  add(
    "HDMI supply",
    "07",
    "D7 MBR0540",
    "D7:1",
    "D7:2",
    "C74:1",
    [("P17:18", "P17:17")],
    "Pin 18 follows the diode output. Allow for load-dependent forward drop.",
    "",
  )
  add(
    "HDMI pull-ups",
    "07",
    "D5 LMBR140",
    "D5:1",
    "D5:2",
    "C74:1",
    [("R82:1", "P17:17"), ("R85:1", "P17:17")],
    "D5 serves R82/R85 separately from D7 and HDMI pin 18.",
    "",
  )
  add(
    "USB-C VBUS",
    "08",
    "U15 SGM2588C",
    "U15:5",
    "U15:1",
    "U15:2",
    [("P18:A4", "P18:A1"), ("U16:2", "U16:8")],
    "U15 switches the carrier 5 V onto P18. R103 connects PWREN to pin 4. U16 senses VBUS. Port role and external sourcing affect the observed voltage.",
    "",
  )
  add(
    "Codec · 1.8 V",
    "09",
    "U18 RT9013",
    "U18:1",
    "U18:5",
    "U18:2",
    [("U17:13", "U17:12"), ("U17:14", "U17:12")],
    "R125 pulls EN up. U17 VDDC and VDDB share this output. Sheet 09 requires VDDA and VDDB ≥ VDDC.",
    "",
  )
  add(
    "Codec · 3.3 V",
    "09",
    "U19 SGM2034",
    "U19:3",
    "U19:2",
    "U19:1",
    [("U17:31", "U17:28")],
    "U19 derives analog VDDA from 5 V. U17:26 takes 5 V for the speaker driver.",
    "",
  )
  add(
    "Codec VREF",
    "09",
    "U17 VREF",
    "U17:31",
    "U17:27",
    "U17:28",
    [],
    "C112/C113 filter the codec reference. Treat it as a bias node.",
    "",
  )
  add(
    "Microphone bias",
    "09",
    "U17 MICBIAS",
    "U17:31",
    "U17:32",
    "U17:28",
    [("R122:2", "U17:12")],
    "C114 bypasses microphone bias. No external load capacity assumed.",
    "",
  )
  add(
    "USB hub · 3.3 V",
    "10",
    "FB6",
    "FB6:1",
    "FB6:2",
    "C126:1",
    [("U20:20", "C121:1")],
    "The hub has its own post-bead net. USB port power branches from 5 V separately.",
    "",
  )
  add(
    "USB-A · P22.1",
    "10",
    "F3 · 0.5 A",
    "F3:2",
    "F3:1",
    "C125:1",
    [("P22:1", "P22:4")],
    "P22 pin 1 VBUS. The fuse marking is not a measured current.",
    "",
  )
  add(
    "USB-A · P22.5",
    "10",
    "F4 · 0.5 A",
    "F4:2",
    "F4:1",
    "C127:1",
    [("P22:5", "P22:8")],
    "P22 pin 5 VBUS. Independent fuse from pin 1.",
    "",
  )
  add(
    "USB 3 · P8",
    "10",
    "F5 · 1 A",
    "F5:2",
    "F5:1",
    "C129:1",
    [("P8:1", "P8:4")],
    "P8 VBUS. Its GND pin is distinct from the shield lands.",
    "",
  )
  rows
}
