///|
/// The module has an RF socket AND a printed antenna. WROOM-1 is a
/// comparison footprint, never the identity of this shield.
let s3_reference_pads : Array[String] = [
  "", "GND", "VCC_3V3", "EN", "GPIO4", "GPIO5", "GPIO6", "GPIO7", "GPIO15", "GPIO16",
  "GPIO17", "GPIO18", "GPIO8", "GPIO19", "GPIO20", "GPIO3", "GPIO46", "GPIO9", "GPIO10",
  "GPIO11", "GPIO12", "GPIO13", "GPIO14", "GPIO21", "GPIO47", "GPIO48", "GPIO45",
  "GPIO0", "GPIO35", "GPIO36", "GPIO37", "GPIO38", "GPIO39", "GPIO40", "GPIO41",
  "GPIO42", "GPIO44", "GPIO43", "GPIO2", "GPIO1", "GND",
]

///|
fn s3_pad(name : String) -> Int32? {
  for i in 1..<s3_reference_pads.length() {
    if s3_reference_pads[i] == name {
      return Some(i)
    }
  }
  None
}

///|
/// Conservative transcription of the original portrait. Reflection obscures
/// the upper left row. TX/RX text alone does not establish GPIO numbering.
fn s3_legible(owner : String, pin : String) -> Bool {
  let n = @string.parse_int(pin) catch { _ => return false }
  match owner {
    "S3.J1" => n >= 15 && n <= 22
    "S3.J3" => n == 1 || (n >= 11 && n <= 22)
    _ => false
  }
}

///|
fn s3_review(net : String, id : String) -> String {
  let note = match net {
    "S3.VCC_5V" =>
      return "5V is a carrier input. No 5V pad on the comparison module. Regulator and USB paths unknown."
    "S3.GND" =>
      return "WROOM-1 comparison · pads 1, 40 and exposed pad 41. Ground plane and return paths unknown."
    "S3.GPIO35" | "S3.GPIO36" | "S3.GPIO37" =>
      "Octal PSRAM may occupy this line. Availability unknown."
    "S3.GPIO19" => "USB D− candidate. USB-C socket assignment unknown."
    "S3.GPIO20" => "USB D+ candidate. USB-C socket assignment unknown."
    "S3.GPIO43" => "TX → bridge RX candidate. Bridge part unknown."
    "S3.GPIO44" => "RX ← bridge TX candidate. Bridge part unknown."
    "S3.GPIO48" | "S3.GPIO38" =>
      "RGB candidates differ by board. Neither is confirmed."
    "S3.GPIO0" => "BOOT switch candidate. Continuity unknown."
    "S3.EN" => "RST switch candidate. Continuity unknown."
    "S3.VCC_3V3" => "Regulator output candidate. Supply route unknown."
    _ => "Continuity unknown."
  }
  if net.has_prefix("S3.") && s3_pad(net[3:].to_owned()) is Some(pad) {
    return "WROOM-1 comparison · pad \{pad} inferred. " + note
  }
  match id {
    "S3.RGB" =>
      "GPIO48 and GPIO38 are alternatives on different boards. Data input and output pads are visible."
    "S3.USB_NATIVE" | "S3.USB_UART" =>
      "Two USB-C sockets. Trace D− / D+ to GPIO19 / GPIO20 or the bridge to determine their roles."
    "S3.RESET" => "EN is a candidate. Switch terminals unknown."
    "S3.BOOT" => "GPIO0 is a candidate. Switch terminals unknown."
    _ =>
      "S3-N16R8 · dual USB-C, printed antenna and RF socket. Maker and PCB revision unknown."
  }
}

///|
/// Rows are independent checks on a schematic, never physical tracks.
/// The key is a net within the 2021 schematic, with no prefix substitution.
struct PinReview {
  evidence : String
  pins : Array[String]
}

///|
fn prx_comparisons() -> Map[String, PinReview] {
  let entries : Map[String, PinReview] = Map([])
  fn add(net : String, source : String, pins : Array[String]) -> Unit {
    entries["PRX100." + net] = {
      evidence: source,
      pins: pins.map(a => "PRX100." + a),
    }
  }
  // Archived MIG project in port order, paired with the 2021 U3 bookmarks.
  // scripts/check-prx-revisions.mbtx reproduces these 47 U7/U3 pairs.
  let ddr = [
    ("DQ0", "Y25", "E3"),
    ("DQ1", "V24", "F7"),
    ("DQ2", "AA25", "F2"),
    ("DQ3", "U25", "F8"),
    ("DQ4", "Y26", "H3"),
    ("DQ5", "V26", "H8"),
    ("DQ6", "W25", "G2"),
    ("DQ7", "W26", "H7"),
    ("DQ8", "Y23", "D7"),
    ("DQ9", "AA22", "C3"),
    ("DQ10", "W23", "C8"),
    ("DQ11", "AA23", "C2"),
    ("DQ12", "V23", "A7"),
    ("DQ13", "AB25", "A2"),
    ("DQ14", "U22", "B8"),
    ("DQ15", "AA24", "A3"),
    ("A0", "W20", "N3"),
    ("A1", "V18", "P7"),
    ("A2", "U14", "P3"),
    ("A3", "T18", "N2"),
    ("A4", "V17", "P8"),
    ("A5", "T17", "P2"),
    ("A6", "V14", "R8"),
    ("A7", "U16", "R2"),
    ("A8", "T14", "T8"),
    ("A9", "U15", "R3"),
    ("A10", "W21", "L7"),
    ("A11", "V16", "R7"),
    ("A12", "W19", "N7"),
    ("A13", "T15", "T3"),
    ("BA0", "T19", "M2"),
    ("BA1", "W18", "N8"),
    ("BA2", "Y20", "M3"),
    ("DQS0_P", "AB26", "F3"),
    ("DQS1_P", "AB24", "C7"),
    ("DQS0_N", "AC26", "G3"),
    ("DQS1_N", "AC24", "B7"),
    ("DM0", "U26", "E7"),
    ("DM1", "Y22", "D3"),
    ("CK_P", "U21", "J7"),
    ("CK_N", "V21", "K7"),
    ("CKE_0", "Y21", "K9"),
    ("ODT0", "T20", "K1"),
    ("RAS_N", "U20", "J3"),
    ("CAS_N", "U19", "K3"),
    ("WE_N", "V19", "L3"),
    ("RST_N", "U24", "T2"),
  ]
  for (net, ball, memory) in ddr {
    add("PL_DDR_" + net, "MIG confirms U7 assignment · U3 from schematic", [
      "U7:" + ball,
      "U3:" + memory,
    ])
  }
  add("TTL_TX", "UART RX at FPGA · archived UART test", ["U2:26", "U7:L17"])
  add("TTL_RX", "UART TX at FPGA · archived UART test", ["U7:L18", "U2:25"])
  for net in ["NetCY1_3", "C10_50MCLK"] {
    add(net, "50 MHz input · XDC and schematic", [
      "CY1:3", "R114:1", "R114:2", "U7:D18",
    ])
  }
  for i, ball in ["M4", "L4", "L5", "K5", "R1", "P1", "R7"] {
    let resistor = 82 + i
    for net in ["NetC\{16-i}_2", "KEY\{i+1}"] {
      let note = if i == 0 {
        "MENU · XDC reset_n"
      } else {
        "Button · schematic"
      }
      add(net, note + " via R\{resistor}", [
        "PB\{i+1}:3",
        "R\{resistor}:1",
        "R\{resistor}:2",
        "U7:" + ball,
      ])
    }
  }
  // FII hardware guide v1.2, GPIO header and LCD tables (pp. 42–45).
  for
    i, ball in [
      "H9", "J8", "A5", "G9", "B5", "A4", "A3", "B4", "B2", "A2", "F4", "D5", "G6",
      "C4", "H4", "D4", "J4", "E3", "E5", "C2", "D3", "C3", "H6", "B1", "F3", "C1",
      "D1", "E2", "F2", "E1", "G4", "G2", "G1", "H3", "K7", "K6",
    ] {
    let net = if i < 34 {
      "GPIO_\{i}"
    } else if i == 34 {
      "IO22_P"
    } else {
      "IO22_N"
    }
    add(net, "GPIO · guide V1.2 + schematic", ["U7:" + ball, "J7:\{i+1}"])
  }
  for i, ball in ["N8", "M5", "P4", "N4", "U6", "U5", "R8", "P8"] {
    let resistor = if i == 0 { 344 } else { 345 + i }
    for net in ["GPIO_DIP_SW\{i}", "GPIO_R_DIP_SW\{i}"] {
      add(net, "SW\{i} via R\{resistor} · guide V1.2 + schematic", [
        "SW\{i}:3",
        "R\{resistor}:1",
        "R\{resistor}:2",
        "U7:" + ball,
      ])
    }
  }
  for i, ball in ["N17", "M19", "P16", "N16", "N19", "P19", "N24", "N23"] {
    add("LED\{i}", "LED\{i} · guide V1.2", ["U7:" + ball, "LED\{i}:2"])
  }
  add("TFT_CS", "LCD CS · guide V1.2", ["U7:H14", "U8:1"])
  add("TPEN_CS", "Touch CS · guide V1.2", ["U7:G15", "U8:33"])
  // The LCD guide names logical signals. Keep both sides of each series
  // part separate even if the fitted resistor might be a zero-ohm link.
  for
    i, (ball, resistor, lcd) in [
      ("B26", 183, 2),
      ("D24", 186, 3),
      ("C26", 188, 4),
      ("E21", 189, 5),
      ("B24", 197, 6),
      ("D21", 199, 7),
      ("A23", 200, 8),
      ("C22", 202, 9),
      ("B22", 205, 10),
      ("A22", 207, 11),
      ("C21", 208, 12),
      ("B21", 210, 13),
      ("A20", 211, 14),
      ("B20", 212, 15),
      ("A19", 214, 16),
      ("D20", 216, 17),
      ("D19", 218, 18),
      ("A18", 220, 19),
      ("C18", 222, 20),
      ("B17", 224, 21),
      ("A17", 227, 23),
      ("C17", 228, 29),
      ("F17", 230, 30),
      ("E17", 231, 31),
      ("G17", 234, 32),
      ("E16", 236, 34),
    ] {
    let line = if i < 4 {
      "I2S\{i}"
    } else if i == 25 {
      "D22"
    } else {
      "D\{i-4}"
    }
    let pins = ["U7:" + ball, "R\{resistor}:1", "R\{resistor}:2", "U8:\{lcd}"]
    for prefix in ["HDMI_R_", "HDMI_"] {
      add(prefix + line, "LCD via R\{resistor} · two nets, fit unknown", pins)
    }
  }
  entries
}

///|
let prx_review : Map[String, PinReview] = prx_comparisons()

///|
fn prx_revision(key : String, net : String) -> String {
  match key {
    "PRX100.C33:2" | "PRX100.U9:1" =>
      "2020 AVCC3V3 · 2021 NetC33_2. Check U9:1 to FB1:1 on V1.2."
    "PRX100.Q19:2" | "PRX100.Q19:3" | "PRX100.R15:1" =>
      "Q19 supply moves from pin 3 (2020) to 2 (2021). R15:1 changes sides. V1.2 unknown."
    _ if net == "PRX100.PL_DDR_ODT0" =>
      "2020 DOT0 → 2021 ODT0. Same four endpoints."
    _ if net == "PRX100.NetC33_2" || net == "PRX100.AVCC3V3" =>
      "U9:1 and C33:2 leave AVCC3V3 in the 2021 drawing. V1.2 unknown."
    _ if net == "PRX100.NetQ19_3" || net == "PRX100.VCC3V3" =>
      "Q19 supply pin differs between drawings. V1.2 unknown."
    _ => ""
  }
}

///|
fn board_review(
  emit : @rabbita.Emit[PcbMsg],
  id : String,
  pin : String,
  net : String,
) -> Html {
  if id.has_prefix("S3.") {
    return p(class="mw-source-note", s3_review(net, id))
  }
  let warning = prx_revision(id + ":" + pin, net)
  let check = prx_review.get(net)
  if warning == "" && check is None {
    return span("")
  }
  div(class="mw-source-note", [
    if warning != "" {
      p(warning)
    } else {
      span("")
    },
    if check is Some(row) {
      div([
        span(row.evidence),
        div(
          class="mw-sheet-ends",
          row.pins.map(key => {
            button(
              on_click=emit(Field("desk-part", key)),
              attrs=attrs([
                ("aria-pressed", (key == id + ":" + pin).to_string()),
              ]),
              power_short(key),
            )
          }),
        ),
      ])
    } else {
      span("")
    },
  ])
}
