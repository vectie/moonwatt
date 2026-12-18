///|
/// One known end, grouped by role. A peer is a candidate part in the photo,
/// never a remote pin assignment. Empty peers have no proposed component.
/// Requirements from example circuits remain conditional on device and mode.
#derive(Eq, ToJson, Debug)
pub(all) struct Expectation {
  owner : String
  pins : Array[String]
  peer : String
  role : String
  limit : String
  refs : Array[String]
}

///|
pub let expectations : Array[Expectation] = [
  {
    owner: "U1",
    pins: ["AB7", "Y9", "W9", "AB15"],
    peer: "",
    role: "Configuration straps",
    limit: "Mode levels and bank voltage are unknown. Identify the strap network before inferring a boot interface.",
    refs: ["amd"],
  },
  {
    owner: "U1",
    pins: ["H13", "R14", "R15", "P14", "N14", "P18"],
    peer: "",
    role: "Possible serial configuration",
    limit: "These multiplexed functions allow an SPI configuration hypothesis. No flash or MCU connection is established.",
    refs: ["amd"],
  },
  {
    owner: "U1",
    pins: ["AE16", "V11", "W10"],
    peer: "",
    role: "Configuration handshake",
    limit: "PROGRAM_B, INIT_B and DONE are candidates for supervision. No controller has been identified on these signals.",
    refs: ["amd"],
  },
  {
    owner: "U1",
    pins: ["H12", "H11", "H10", "J10"],
    peer: "",
    role: "JTAG",
    limit: "Dedicated package functions. None of the exposed test pads or connectors can be assigned to them.",
    refs: ["amd"],
  },
  {
    owner: "U4",
    pins: ["5", "6"],
    peer: "X1",
    role: "Possible HSE crystal",
    limit: "PH0 and PH1 could flank a crystal. A driven input uses PH0 alone. The internal clock and a separate low-speed resonator are alternatives.",
    refs: ["st", "st-example"],
  },
  {
    owner: "U4",
    pins: ["3", "4"],
    peer: "",
    role: "Low-speed oscillator alternative",
    limit: "PC14 and PC15 can also serve a crystal. Determine the can marking and orientation before choosing a clock pair.",
    refs: ["st"],
  },
  {
    owner: "U4",
    pins: ["22"],
    peer: "",
    role: "Core regulator capacitor",
    limit: "The single VCAP package calls for local stabilization in regulator mode. Value and nearby component ID are unknown.",
    refs: ["st"],
  },
  {
    owner: "U4",
    pins: ["34", "37", "7"],
    peer: "",
    role: "SWD and reset",
    limit: "SWDIO, SWCLK and NRST are useful identification points. No test pad mapping or reset driver is visible.",
    refs: ["st"],
  },
  {
    owner: "U4",
    pins: ["30", "31"],
    peer: "",
    role: "USART1 alternative",
    limit: "Only an alternate function. No evidence selects UART over other possible U4 to U2 protocols.",
    refs: ["st"],
  },
  {
    owner: "U4",
    pins: ["12", "13"],
    peer: "",
    role: "USART2 alternative",
    limit: "PA2 and PA3 can serve USART2. DJI uses these port names on a different F407 development kit. Board function, firmware and remote contact unknown.",
    refs: ["st", "psdk"],
  },
  {
    owner: "U4",
    pins: ["42", "43", "45", "46"],
    peer: "",
    role: "Power control alternatives",
    limit: "I2C1 clock could use PB6 or PB8, data PB7 or PB9. PB6 and PB7 could also serve USART1. Check the F3 part and pin orientation before comparing either pair.",
    refs: ["st", "act"],
  },
  {
    owner: "U4",
    pins: ["32", "33"],
    peer: "",
    role: "USB FS alternative",
    limit: "PA11 and PA12 can carry USB. Their existence does not identify the host of U5.",
    refs: ["st"],
  },
  {
    owner: "U5",
    pins: ["18", "19"],
    peer: "X2",
    role: "25 MHz reference",
    limit: "A crystal would span XI and XO. A driven reference would reach XI only, leaving XO open. X2 type and marking unresolved.",
    refs: ["lan", "evb"],
  },
  {
    owner: "U5",
    pins: ["11", "12", "54"],
    peer: "U2",
    role: "USB data and pair swap",
    limit: "11 and 12 are the data pair. Pin 54 is a separate PORT_SWAP strap. Check the strap and configuration before assigning D+ or D−. Host may be off-board.",
    refs: ["lan"],
  },
  {
    owner: "U5",
    pins: ["34", "2", "3", "5", "6"],
    peer: "",
    role: "Ethernet PHY choice",
    limit: "Check PHY_SEL first. The internal PHY uses TXN/TXP and RXN/RXP. External PHY mode changes the path. Magnetics and destination unresolved.",
    refs: ["lan", "evb"],
  },
  {
    owner: "U5",
    pins: ["8"],
    peer: "",
    role: "PHY bias",
    limit: "EXRES calls for its own 12 kΩ ±1% resistor to ground for the A revision. No resistor ID assigned.",
    refs: ["lan", "evb"],
  },
  {
    owner: "U5",
    pins: ["16"],
    peer: "",
    role: "USB bias",
    limit: "USBRBIAS calls for a separate 12 kΩ ±1% resistor to ground. Do not merge the two bias nodes.",
    refs: ["lan", "evb"],
  },
  {
    owner: "U5",
    pins: ["10", "17", "21", "50"],
    peer: "",
    role: "Core and PLL supplies",
    limit: "VDDPLL and VDDUSBPLL each have a separate ferrite feed from VDDCORE in the reference circuit. The board implementation is unknown.",
    refs: ["lan", "lan-check"],
  },
  {
    owner: "U5",
    pins: ["EP"],
    peer: "",
    role: "Exposed pad return",
    limit: "The package calls for VSS. This gives no ground assignment for a connector, shield or mounting hole.",
    refs: ["lan"],
  },
  {
    owner: "U6",
    pins: ["M6", "M5", "A3"],
    peer: "U2",
    role: "Minimum eMMC interface",
    limit: "Host clock, command and DAT0 are the first signals to trace. H6 is a candidate. Its ball locations remain unknown.",
    refs: ["sec", "wm231", "wm232"],
  },
  {
    owner: "U6",
    pins: ["A4", "A5", "B2"],
    peer: "U2",
    role: "Additional 4-bit lanes",
    limit: "DAT1–3 extend the bus if routed. Bus width cannot be determined from the package.",
    refs: ["sec"],
  },
  {
    owner: "U6",
    pins: ["B3", "B4", "B5", "B6"],
    peer: "U2",
    role: "Additional 8-bit lanes",
    limit: "DAT4–7 are needed for 8-bit operation. Their presence in the ball map does not establish use.",
    refs: ["sec"],
  },
  {
    owner: "U6",
    pins: ["H5", "K5"],
    peer: "",
    role: "Strobe and reset",
    limit: "Check mode and reset topology separately. Neither ball implies a mandatory connection to the candidate host.",
    refs: ["sec"],
  },
  {
    owner: "U6",
    pins: ["C2", "E6", "C6"],
    peer: "",
    role: "Three supply functions",
    limit: "C2 is the internal regulator node. E6 and C6 are examples of distinct VCC and VCCQ functions. Their rail sources and voltages are unknown.",
    refs: ["sec"],
  },
  ..["U3", "U7"].map(owner => {
    let refs = if owner == "U3" {
      ["hyn", "wm231"]
    } else {
      ["code", "dram", "wm232"]
    }
    Expectation::{
      owner,
      pins: ["J8", "J9", "P8", "P9"],
      peer: "U2",
      role: "Candidate LPDDR4 clock pairs",
      limit: "The A and B pairs are separate. Trace each pair to a controller independently. Opposing balls do not imply a shared clock.",
      refs,
    }
  }),
  ..["U3", "U7"].map(owner => {
    let refs = if owner == "U3" { ["hyn"] } else { ["code", "dram"] }
    Expectation::{
      owner,
      pins: ["H4", "J4", "R4", "P4"],
      peer: "U2",
      role: "Channel select and enable",
      limit: "CS0 and CKE0 functions exist per channel. Chip-select topology, address mapping and controller pins are unknown.",
      refs,
    }
  }),
  ..["U3", "U7"].map(owner => {
    let refs = if owner == "U3" { ["hyn"] } else { ["code", "dram"] }
    Expectation::{
      owner,
      pins: ["B2", "D3", "E3", "AA2", "W3", "V3"],
      peer: "U2",
      role: "Data and strobe samples",
      limit: "Selected DQ0 and DQS0 pairs for two channels. Byte routing and lane swaps require a controller ball map.",
      refs,
    }
  }),
]
