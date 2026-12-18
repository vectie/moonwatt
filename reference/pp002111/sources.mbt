///|
/// Chip documents can establish pin functions. Comparator boards only
/// establish that a combination of markings has appeared elsewhere.
#derive(Eq, ToJson, Debug)
pub(all) struct Source {
  key : String
  title : String
  url : String
  section : String
}

///|
pub let sources : Array[Source] = [
  {
    key: "amd",
    title: "AMD · XC7A75T FGG676",
    url: "https://www.amd.com/en/developer/resources/adaptive-socs-and-fpgas/package-pinout-files/artix-7-package-device-pinout-files.html",
    section: "Artix 7 package archive, xc7a75tfgg676pkg.txt, 2013-10-04. Selected configuration and JTAG balls.",
  },
  {
    key: "st",
    title: "ST · STM32F401xB/C",
    url: "https://www.st.com/resource/en/datasheet/stm32f401cb.pdf#page=33",
    section: "DS9716 Rev 11, figure 11, tables 8–9 and section 6.3.2. UFQFPN48 column.",
  },
  {
    key: "st-example",
    title: "STM32F401CCU6 example",
    url: "https://cricklewoodelectronics.com/Datasheets/STM32F401CCU6-schematic.pdf",
    section: "Reference schematic only. PH0/PH1 crystal circuit.",
  },
  {
    key: "lan",
    title: "Microchip · LAN9500A",
    url: "https://ww1.microchip.com/downloads/aemDocuments/documents/UNG/ProductDocuments/DataSheets/LAN950x-Data-Sheet-DS00001875D.pdf#page=22",
    section: "DS00001875D, tables 3-5, 3-6 and 3-9. See also power connections and section 8.7 on clocks.",
  },
  {
    key: "evb",
    title: "Microchip · EVB schematic",
    url: "https://ww1.microchip.com/downloads/en/DeviceDoc/evb9500alc_sch.pdf#page=2",
    section: "LAN9500A example only. Sheet 2 shows the crystal, two bias resistors, USB and PHY circuits.",
  },
  {
    key: "sec",
    title: "Samsung · KLMAG1JETD",
    url: "https://atta.szlcsc.com/upload/public/pdf/source/20200701/C499919_1E98C18F4E9ED964C0713726F297C380.pdf#page=5",
    section: "KLMAG1JETD-B041, pp. 4–5. Density and 153-ball signal table.",
  },
  {
    key: "hyn",
    title: "SK hynix · H9HCNNN8KUMLHR",
    url: "https://cdn.icstop.com/upload/pdfs/63/12/63126c069c4b6c59e2de283fd4a56e01.pdf#page=6",
    section: "Series Rev 1.1, ordering table and §2.1.1, 200-ball LPDDR4. The speed suffix remains uncertain.",
  },
  {
    key: "code",
    title: "Micron · D9WRB decoder",
    url: "https://www.farnell.com/datasheets/3916655.pdf",
    section: "MT53E256M32D2DS-053 WT:B, 8 Gbit LPDDR4. Conditional on the last letter.",
  },
  {
    key: "dram",
    title: "Micron · 200-ball LPDDR4",
    url: "https://www.uttc.com.tw/wp-content/uploads/2025/12/200b-x32-LPDDR4LPDDR4X-SDRAM_MT53E_Rev.-B-518-EN_Data-sheet.pdf#page=20",
    section: "Rev B 05/2018, figure 3. Selected pins for the x32 dual-channel, single-rank variant only.",
  },
  {
    key: "wm231",
    title: "WM231 · P001529.04",
    url: "https://github.com/o-gs/dji-firmware-tools/wiki/WM231-Main-Core-Processor-board/3e3791ca27b520bb435b076a2ebed1aa7e8bea09",
    section: "Teardown only. H6 V100, H9HCNNN8KUML and KLMAG1JETD markings on another board.",
  },
  {
    key: "wm232",
    title: "WM232 · PP002283.01",
    url: "https://github.com/o-gs/dji-firmware-tools/wiki/WM232-Main-Core-Processor-board",
    section: "Teardown only. H6 V100, D9WRB and KLMAG1JETD markings. No processor schematic.",
  },
]

///|
pub fn source(key : String) -> Source? {
  for item in sources {
    if item.key == key {
      return Some(item)
    }
  }
  None
}

///|
/// Never a photo pad, measurement, routable endpoint or T1 pin.
#derive(Eq, ToJson, Debug)
pub(all) struct Terminal {
  number : String
  signal : String
}

///|
#derive(Eq, ToJson, Debug)
pub(all) struct Pinout {
  owner : String
  condition : String
  refs : Array[String]
  terminals : Array[Terminal]
}

///|
fn numbered(signals : Array[String]) -> Array[Terminal] {
  Array::makei(signals.length(), i => {
    number: (i + 1).to_string(),
    signal: signals[i],
  })
}

///|
fn balls(pairs : Array[(String, String)]) -> Array[Terminal] {
  pairs.map(p => { number: p.0, signal: p.1, })
}

///|
// Cross-checked separately against SK hynix §2.1.1 and Micron figures 3–4.
// The selected ball functions agree. A matching footprint implies no net.
fn dram_pins() -> Array[Terminal] {
  balls([
    ("J8", "CK_t_A"),
    ("J9", "CK_c_A"),
    ("H4", "CS0_A"),
    ("J4", "CKE0_A"),
    ("P8", "CK_t_B"),
    ("P9", "CK_c_B"),
    ("R4", "CS0_B"),
    ("P4", "CKE0_B"),
    ("D3", "DQS0_t_A"),
    ("E3", "DQS0_c_A"),
    ("W3", "DQS0_t_B"),
    ("V3", "DQS0_c_B"),
    ("B2", "DQ0_A"),
    ("AA2", "DQ0_B"),
    ("T11", "RESET_n"),
  ])
}

///|
pub let pinouts : Array[Pinout] = [
  {
    owner: "U1",
    refs: ["amd"],
    condition: "Selected FGG676 balls. Data and select functions depend on configuration mode. User logic and strap levels are unknown.",
    terminals: balls([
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
    ]),
  },
  {
    owner: "U3",
    refs: ["hyn"],
    condition: "Assumes H9HCNNN8KUMLHR, a dual-channel 8 Gbit LPDDR4 family. The suffix and speed grade remain unclear.",
    terminals: dram_pins(),
  },
  {
    owner: "U4",
    refs: ["st"],
    condition: "Assumes the partly covered marking is STM32F401CCU6, UFQFPN48. Alternate functions need firmware configuration.",
    terminals: numbered([
      "VBAT", "PC13", "PC14 / OSC32_IN", "PC15 / OSC32_OUT", "PH0 / OSC_IN", "PH1 / OSC_OUT",
      "NRST", "VSSA / VREF−", "VDDA / VREF+", "PA0", "PA1", "PA2", "PA3", "PA4",
      "PA5", "PA6", "PA7", "PB0", "PB1", "PB2", "PB10", "VCAP_1", "VSS", "VDD", "PB12",
      "PB13", "PB14", "PB15", "PA8", "PA9 / USART1_TX", "PA10 / USART1_RX", "PA11 / OTG_FS_DM",
      "PA12 / OTG_FS_DP", "PA13 / SWDIO", "VSS", "VDD", "PA14 / SWCLK", "PA15", "PB3",
      "PB4", "PB5", "PB6", "PB7", "BOOT0", "PB8", "PB9", "VSS", "VDD",
    ]),
  },
  {
    owner: "U5",
    refs: ["lan"],
    condition: "LAN9500A QFN56. Strap states, pair swapping, PHY mode and external destinations are unresolved.",
    terminals: [
      ..numbered([
        "nPHY_INT", "TXN", "TXP", "VDD33A", "RXN", "RXP", "NC", "EXRES", "VDD33A",
        "VDDPLL", "USBDM", "USBDP", "TEST2", "NC", "VDD33A", "USBRBIAS", "VDDUSBPLL",
        "XI", "XO", "VBUS_DET", "VDDCORE", "MDC / GPIO2", "MDIO / GPIO1", "nRESET",
        "VDD33IO", "nFDX_LED / GPIO8", "nLNKA_LED / GPIO9", "nSPD_LED / GPIO10",
        "EECLK / PWR_SEL", "EECS", "EEDO / AUTOMDIX_EN", "EEDI", "TEST3", "PHY_SEL",
        "VDD33IO", "nTRST / RXD0", "TDO / nPHY_RST", "TCK / RXD1", "TMS / RXD2",
        "TDI / RXD3", "RXCLK", "RXDV", "TXEN", "RXER", "CRS / GPIO3", "COL / GPIO0",
        "TXCLK", "VDD33IO", "TEST1", "VDDCORE", "VDD33IO", "VDD33IO", "TXD3 / GPIO7 / EEP_SIZE",
        "TXD2 / GPIO6 / PORT_SWAP", "TXD1 / GPIO5 / RMT_WKP", "TXD0 / GPIO4 / EEP_DISABLE",
      ]),
      { number: "EP", signal: "VSS", },
    ],
  },
  {
    owner: "U6",
    refs: ["sec"],
    condition: "153-ball KLMAG1JETD-B041. Listed signal and supply balls only. Actual bus width, reset use and speed mode are unknown.",
    terminals: balls([
      ("M6", "CLK"),
      ("M5", "CMD"),
      ("A3", "DAT0"),
      ("A4", "DAT1"),
      ("A5", "DAT2"),
      ("B2", "DAT3"),
      ("B3", "DAT4"),
      ("B4", "DAT5"),
      ("B5", "DAT6"),
      ("B6", "DAT7"),
      ("H5", "Data strobe"),
      ("K5", "RSTN"),
      ("C2", "VDDi"),
      ("C6", "VCCQ"),
      ("M4", "VCCQ"),
      ("N4", "VCCQ"),
      ("P3", "VCCQ"),
      ("P5", "VCCQ"),
      ("E6", "VCC"),
      ("F5", "VCC"),
      ("J10", "VCC"),
      ("K9", "VCC"),
      ("J5", "VSS"),
      ("A6", "VSS"),
      ("C4", "VSS"),
      ("E7", "VSS"),
      ("G5", "VSS"),
      ("H10", "VSS"),
      ("K8", "VSS"),
      ("N2", "VSS"),
      ("N5", "VSS"),
      ("P4", "VSS"),
      ("P6", "VSS"),
    ]),
  },
  {
    owner: "U7",
    refs: ["code", "dram"],
    condition: "Conditional on D9WRB and the 200-ball x32 package. The photo does not resolve the final letter.",
    terminals: dram_pins(),
  },
]

///|
pub fn pinout(owner : String) -> Pinout? {
  for item in pinouts {
    if item.owner == owner {
      return Some(item)
    }
  }
  None
}

///|
pub fn terminal(owner : String, number : String) -> Terminal? {
  guard pinout(owner) is Some(pkg) else { return None }
  for item in pkg.terminals {
    if item.number == number {
      return Some(item)
    }
  }
  None
}
