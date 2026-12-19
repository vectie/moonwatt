///|
fn prx_divider(net : String) -> (String, String, Double)? {
  match net {
    "PRX100.VCC3V3" => Some(("R434", "R437", 0.6))
    "PRX100.VCC1V8" => Some(("R440", "R443", 0.6))
    "PRX100.VCC1V" => Some(("R447", "R450", 0.6))
    "PRX100.VCC1V5_ALL" => Some(("R161", "R163", 0.6))
    "PRX100.NetC250_2" => Some(("R445", "R448", 0.765))
    _ => None
  }
}

///|
priv struct PowerLeg {
  name : String
  stage : String
  sheet : String
  input : String
  source : String
  ground : String
  volts : Double
  note : String
  inferred : Bool
  selector : String
}

///|
/// Input and source are independent schematic endpoints. A series part,
/// jumper or active converter is never unioned into a single net.
fn prx_legs(choices : Map[String, String]) -> Array[PowerLeg] {
  let rows : Array[PowerLeg] = []
  fn select_supply(
    page : String,
    title : String,
    id : String,
    left : Double,
    right : Double,
    ground : String,
  ) -> Double {
    let pick = choices.get(id).unwrap_or("")
    let value = if pick == "1" {
      left
    } else if pick == "3" {
      right
    } else {
      0.0
    }
    prx_add(
      rows,
      page,
      title,
      id,
      if pick == "" {
        ""
      } else {
        id + ":" + pick
      },
      id + ":2",
      ground,
      value,
      "The outer contacts are distinct nets. Pin 2 is the common. Actual shunt position and fitted state are unknown.",
      inferred=pick != "",
      selector=id,
    )
    value
  }
  prx_add(
    rows, "2", "DC jack", "J17", "", "J17:4", "J17:2", 12, "C241 and C242 bypass U19 VIN. L23 also connects this domain to the expansion edge.",
  )
  prx_add(
    rows,
    "2",
    "U19 local bias",
    "U19 · VREG5",
    "U19:8",
    "U19:3",
    "U19:5",
    5.5,
    "C259 bypasses the TPS54327 internal supply. Separate from L27 output. Requires EN. Do not treat this as a load port.",
    inferred=true,
  )
  prx_add(
    rows, "2", "External 5 V", "U19 · L27", "U19:8", "L27:2", "U19:5", 5, "TPS54327. SW 6 → L27 3.3 µH. R445 / R448 = 15 / 2.67 kΩ. C250 is feedback, C249 bootstrap. Output reaches J23:1.",
  )
  prx_add(
    rows, "5", "UART socket", "J3", "", "J3:1", "J3:4", 5, "UART VBUS reaches L1:1. Compare the other side with J23:3.",
  )
  prx_add(
    rows, "20", "CPU JTAG socket", "J16", "", "J16:1", "J16:4", 5, "J16 VBUS reaches L22:1. This is the USB source described in guide §2.",
  )
  prx_add(
    rows, "5, 20", "Shared USB supply", "L22 · L1", "L22:1", "L22:2", "J16:4", 5,
    "L1:2 and L22:2 share PC_USB5V with J23:3 and U2:7/8. The drawing does not establish isolation between sockets or safe simultaneous sourcing.",
  )
  prx_add(
    rows,
    "5",
    "UART bias",
    "U2",
    "U2:7",
    "U2:6",
    "U2:3",
    3.3,
    "CP2102 bias with C2. D1 also touches VCC3V3. Diode behavior and reverse current need confirmation.",
    inferred=true,
  )
  ignore(select_supply("2", "PWR_SEL", "J23", 5, 5, "U19:5"))
  prx_add(
    rows,
    "2",
    "Main 5 V",
    "PB8",
    "PB8:2",
    "PB8:1",
    "U17:9",
    5,
    "J23:2 reaches PB8:2/5. PB8:1/6 feed the converter inputs when closed. Switch position and actual voltage are unknown.",
    inferred=true,
    selector="J23",
  )
  prx_add(
    rows, "2", "Logic 3.3 V", "U17 · L25", "U17:7", "L25:2", "U17:9", 3.3, "RT8068A. L25 2.2 µH, R434 / R437 = 68 / 15 kΩ. EN uses R435 / C239. R436 is starred. No measured sequence.",
  )
  prx_add(
    rows, "2", "Auxiliary 1.8 V", "U18 · L26", "U18:7", "L26:2", "U18:9", 1.8, "RT8068A. L26 1.5 µH, R440 / R443 = 200 / 100 kΩ. U7:G14 (VCCBATT) also lands here.",
  )
  prx_add(
    rows, "2", "Core 1 V", "U20 · L2", "U20:7", "L2:2", "U20:9", 1, "RT8068A. L2 1.5 µH, R447 / R450 = 15 / 22 kΩ. C261 is starred on EN. Check startup separately from steady voltage.",
  )
  prx_add(
    rows, "2", "DDR3 1.5 V", "U22 · L31", "U22:7", "L31:2", "U22:9", 1.5, "RT8068A. L31 1.5 µH, R161 / R163 = 150 / 100 kΩ. Supplies U3, bank 13 and U21 VLDOIN.",
  )
  prx_add(
    rows, "11", "VCCINT · group 1", "L13", "L13:1", "L13:2", "U7:A6", 1, "Seven core balls on the L16-labelled domain. The series part is L13.",
  )
  prx_add(
    rows, "11", "VCCINT · group 2", "L12", "L12:1", "L12:2", "U7:A6", 1, "Six core balls on the L28-labelled domain. Keep separate across the bead.",
  )
  prx_add(
    rows, "11", "VCCBRAM", "L14", "L14:2", "L14:1", "U7:A6", 1, "U7 N13 / R13 / U13 / W13. The shared upstream 1 V rail does not establish identical ramp times.",
  )
  prx_add(
    rows, "11", "VCCAUX", "L15", "L15:2", "L15:1", "U7:A6", 1.8, "U7 auxiliary balls. DS181 recommends VCCINT → VCCBRAM → VCCAUX → VCCO. Capture all rails together to check timing.",
  )
  for
    (bank, bead, jumper) in [
      ("0", "L4", ""),
      ("12", "L6", ""),
      ("13", "L7", ""),
      ("14", "L9", ""),
      ("15", "L11", "J25"),
      ("16", "L3", ""),
      ("33", "L5", ""),
      ("34", "L8", "J10"),
      ("35", "L10", "J9"),
    ] {
    let volts = if jumper != "" {
      select_supply("10", "Bank " + bank + " select", jumper, 1.8, 3.3, "U7:A6")
    } else if bank == "13" {
      1.5
    } else {
      3.3
    }
    prx_add(
      rows,
      "10",
      "VCCO " + bank,
      bead,
      bead + ":2",
      bead + ":1",
      "U7:A6",
      volts,
      if jumper != "" {
        jumper +
        ":2 feeds this bead. A 3V3 suffix cannot verify the actual bank voltage."
      } else if bank == "13" {
        "DDR3 I/O domain on the 1.5 V supply. Check against U3 VDDQ."
      } else {
        "Fixed 3.3 V design feed through a separate bead. Check the local capacitor against the upstream rail."
      },
      selector=jumper,
    )
  }
  prx_add(
    rows, "24", "DDR reference input", "R158 · R159", "R158:1", "R158:2", "U21:8",
    0.75, "REFIN at U21:1. C306 is a divider filter. Treat the reference as a high-impedance node.",
  )
  prx_add(
    rows, "24", "DDR termination", "U21 · TPS51200", "U21:2", "U21:3", "U21:4",
    0.75, "VLDOIN is 1.5 V. VIN and EN use 3.3 V. VO and VOSNS share VTTDDR_PL. Real source/sink current and tracking are unknown.",
  )
  prx_add(
    rows,
    "23–24",
    "DDR VREF",
    "U21 · REFOUT",
    "U21:1",
    "U21:6",
    "U21:8",
    0.75,
    "U3:H1/M8 reference. Distinct from VTT. R156 and R157 are starred, population unknown.",
    inferred=true,
  )
  prx_add(
    rows, "9", "Analog 3.3 V", "FB1", "FB1:2", "FB1:1", "FB2:2", 3.3, "C36–C38 return to digital GND. The net export does not tie this directly to U9:1.",
  )
  prx_add(
    rows, "9", "Reference input", "U9:1", "", "U9:1", "U9:3", 0, "NetC33_2 contains U9:1 and C33:2. No feed is identified in the source nets. Do not assume a link to AVCC3V3.",
  )
  prx_add(
    rows,
    "9",
    "XADC reference",
    "U9 · REF3012",
    "U9:1",
    "U9:2",
    "U9:3",
    1.25,
    "Compare J8:4 against J8:3. Input feed and actual output remain unknown.",
    inferred=true,
  )
  prx_add(
    rows, "11", "XADC 1.8 V", "FB3", "FB3:2", "FB3:1", "U7:N11", 1.8, "C97 returns to GND. C98 and C99 return to XADCGND. FB2:1 / FB2:2 separates those grounds.",
  )
  ignore(select_supply("9", "PMOD 1 / 2", "J18", 5, 3.3, "P1:5"))
  ignore(select_supply("9", "PMOD 3 / 4", "J19", 5, 3.3, "P3:5"))
  prx_add(
    rows, "14", "Ethernet digital 3.3 V", "LB4", "LB4:2", "LB4:1", "U10:47", 3.3,
    "PHY I/O. Keep separate from the analog domain.",
  )
  prx_add(
    rows, "14", "Ethernet analog 3.3 V", "LB3", "LB3:2", "LB3:1", "U10:47", 3.3,
    "PHY analog domain after LB3.",
  )
  prx_add(
    rows,
    "14",
    "PHY switch output",
    "U10 · L16",
    "U10:15",
    "L16:2",
    "U10:47",
    1,
    "U10:48 → L16:1. Internal source domain and control remain uncertain.",
    inferred=true,
  )
  prx_add(
    rows, "14", "Ethernet digital 1 V", "LB1", "LB1:2", "LB1:1", "U10:47", 1, "Post-filter digital rail.",
  )
  prx_add(
    rows, "14", "Ethernet analog 1 V", "LB2", "LB2:2", "LB2:1", "U10:47", 1, "Post-filter analog rail.",
  )
  prx_add(
    rows,
    "15",
    "CH9350 bias",
    "U11:42",
    "U11:41",
    "U11:42",
    "U11:18",
    3.3,
    "VDD33 is bypassed by C162 and has no confirmed external drive. Keep it separate from VCC3V3.",
    inferred=true,
  )
  for (id, port) in [("F1", "J11"), ("F2", "J12")] {
    prx_add(
      rows,
      "15",
      port + " VBUS",
      id,
      id + ":2",
      id + ":1",
      port + ":4",
      5,
      "Fused port. Compare connector pin 1 with VCC5V0. The large input capacitors are upstream.",
    )
  }
  for
    (q, lb, f, j, g) in [
      ("Q11", "LB5", "F3", "J13", "LB6"),
      ("Q15", "LB7", "F4", "J14", "LB8"),
    ] {
    prx_add(
      rows,
      "16",
      j + " switch",
      q,
      q + ":2",
      q + ":3",
      g + ":2",
      5,
      "Gated USB supply. Actual enable and population unknown.",
      inferred=true,
    )
    prx_add(
      rows,
      "16",
      j + " filter",
      lb,
      lb + ":2",
      lb + ":1",
      g + ":1",
      5,
      "Local return via " + g + " from USB pin 4. Pin 5 is on GND.",
    )
    prx_add(
      rows,
      "16",
      j + " VBUS",
      f,
      f + ":1",
      f + ":2",
      j + ":4",
      5,
      "Pin 4 returns via " +
      g +
      ":1 → " +
      g +
      ":2. Fuse output is separate from the filter capacitor.",
    )
  }
  for
    (l, title, voltage) in [
      ("L17", "HDMI I/O", 3.3),
      ("L18", "HDMI digital", 1.8),
      ("L19", "HDMI PLL", 1.8),
      ("L20", "HDMI analog", 1.8),
    ] {
    prx_add(
      rows,
      "18",
      title,
      l,
      l + ":1",
      l + ":2",
      "U12:3",
      voltage,
      "U12 supply after " + l + ". Check this bank independently.",
    )
  }
  prx_add(
    rows, "18", "HDMI connector", "LB9", "LB9:2", "LB9:1", "U12:3", 5, "J15:18 supplies the HDMI interface.",
  )
  prx_add(
    rows, "19", "Edge 12 V", "L23", "L23:2", "L23:1", "P6:A4", 12, "This board-specific expansion edge is separate from PC PCIe. Power direction is unmeasured.",
  )
  prx_add(
    rows, "19", "Edge 3.3 V", "L24", "L24:1", "L24:2", "P6:A4", 3.3, "P6 expansion supply after L24.",
  )
  prx_add(
    rows, "20", "FT2232 PHY / PLL", "L21", "L21:1", "L21:2", "U14:5", 3.3, "U14:4 / 9. C217 and C218 are on the filtered side.",
  )
  prx_add(
    rows,
    "20",
    "FT2232 core",
    "U14 · VREGOUT",
    "U14:50",
    "U14:49",
    "U14:47",
    1.8,
    "VREGOUT supplies U14:12, 37 and 64. Internal regulation inferred.",
    inferred=true,
  )
  prx_add(
    rows, "21", "Audio 3.3 V", "FB4", "FB4:2", "FB4:1", "U13:12", 3.3, "Filtered codec supply. Compare at C201–C204.",
  )
  prx_add(
    rows,
    "21",
    "Microphone bias",
    "U13:32",
    "U13:13",
    "U13:32",
    "U13:12",
    0,
    "MICBIAS level and enable are unknown. C206 is a bias bypass.",
    inferred=true,
  )
  return rows
}

///|
fn prx_add(
  rows : Array[PowerLeg],
  page : String,
  title : String,
  device : String,
  input : String,
  source : String,
  gnd : String,
  v : Double,
  note : String,
  inferred~ : Bool = false,
  selector~ : String = "",
) -> Unit {
  rows.push({
    name: title,
    stage: device,
    sheet: page,
    input,
    source,
    ground: gnd,
    volts: v,
    note,
    inferred,
    selector,
  })
}
