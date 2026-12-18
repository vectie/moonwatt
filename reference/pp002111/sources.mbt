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
    key: "eagle",
    title: "DJI · Eagle H6 platform",
    url: "https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp4352.pdf#page=4",
    section: "DJI platform description, §1 and table 1. The interfaces in table 3 are internal to the module.",
  },
  {
    key: "stencil",
    title: "AMAOE · DJI H6 fixture",
    url: "https://www.amaoe.com/archives/6264",
    section: "Tool photograph, May 2023. The stencil has no signal legend. The shared H6/H3 holder does not establish a common pinout.",
  },
  {
    key: "teardown",
    title: "Third H6 teardown · model uncertain",
    url: "https://m.x-techcon.com/article/183453.html",
    section: "H6, S1, memory, eMMC and ACT8846 reported together. Product identity tentative. No ball assignments.",
  },
  {
    key: "psdk",
    title: "DJI · X-Port and SkyPort V2",
    url: "https://github.com/dji-sdk/Payload-SDK-Doc/blob/master/source/quickstart/device-connection.md",
    section: "Payload SDK development kit 2.0, tables 1–4. Includes a separate STM32F407 example. J numbers are local to that kit.",
  },
  {
    key: "act",
    title: "Qorvo · ACT8846QM",
    url: "https://www.mouser.com/datasheet/3/1081/1/ACT8846%20Data%20Sheet.pdf#page=5",
    section: "Rev 13, pp. 3–6. Ordering options, top view and pin functions. No ordering suffix or orientation identified here.",
  },
  {
    key: "act-size",
    title: "Active-Semi · TQFN66-48",
    url: "https://dtsheet.com/doc/1429099/act8846-datasheet---active-semi",
    section: "Package drawing, p. 38. 6 mm body, 0.400 mm pitch, 4.15–4.40 mm exposed pad.",
  },
  {
    key: "lan-check",
    title: "Microchip · LAN9500A schematic checklist",
    url: "https://ww1.microchip.com/downloads/aemDocuments/documents/OTH/ProductDocuments/SupportingCollateral/LAN9500AQFNRevASchematicChecklist.pdf#page=6",
    section: "QFN Rev A, pp. 2–7 and 12. PHY terminations, three separate supply filters and mode straps.",
  },
  {
    key: "ds181",
    title: "AMD · Artix 7 supply limits",
    url: "https://docs.amd.com/api/khub/documents/iAkxxTOk96ANLJqYf2hgrQ/content#page=2",
    section: "DS181 table 2, pp. 2–3. Speed grades, VCCINT and BRAM condition, individual VCCO and filtered GTP supplies.",
  },
  {
    key: "amd",
    title: "AMD · XC7A75T FGG676",
    url: "https://www.amd.com/en/developer/resources/adaptive-socs-and-fpgas/package-pinout-files/artix-7-package-device-pinout-files.html",
    section: "Artix 7 package archive, xc7a75tfgg676pkg.txt, 2013-10-04. Supplies, configuration, transceivers and I/O banks.",
  },
  {
    key: "ug475",
    title: "AMD · FGG676 outline",
    url: "https://docs.amd.com/api/khub/documents/kHyYQ6XzXnQwR2O~gaV~MQ/content#page=271",
    section: "UG475, Artix-7 FGG676. Nominal 27 mm body, 1 mm ball pitch.",
  },
  {
    key: "st",
    title: "ST · STM32F401xB/C",
    url: "https://www.st.com/resource/en/datasheet/stm32f401cb.pdf#page=33",
    section: "DS9716 Rev 11, figure 11, tables 8–9, sections 3.14 and 6.3. UFQFPN48 column.",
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
    section: "DS00001875D, tables 3-4, 3-5, 3-6 and 3-9. See also power connections and section 8.7 on clocks.",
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
    section: "KLMAG1JETD-B041, pp. 4–6. Signal table and 0.50 mm pitch package drawing.",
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
    section: "Rev B 05/2018, figure 3. Ball map for the x32 dual-channel, single-rank variant only.",
  },
  {
    key: "wm231",
    title: "WM231 · P001529.04",
    url: "https://github.com/o-gs/dji-firmware-tools/wiki/WM231-Main-Core-Processor-board/3e3791ca27b520bb435b076a2ebed1aa7e8bea09",
    section: "H6 V100, SK hynix memory, KLMAG1JETD and 8846QM. Interface tables unfinished.",
  },
  {
    key: "wm232",
    title: "WM232 · PP002283.01",
    url: "https://github.com/o-gs/dji-firmware-tools/wiki/WM232-Main-Core-Processor-board",
    section: "H6 V100, two D9WRB devices, KLMAG1JETD and 8846QM. The battery diagram is unrelated.",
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
pub let pinouts : Array[Pinout] = [
  {
    owner: "U1",
    refs: ["amd", "ug475", "ds181"],
    condition: "FGG676. General I/O is grouped by bank. Configuration mode, user logic and strap levels are unknown.",
    terminals: artix_pins(),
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
      "NRST", "VSSA / VREF−", "VDDA / VREF+", "PA0", "PA1", "PA2 / USART2_TX",
      "PA3 / USART2_RX", "PA4", "PA5", "PA6", "PA7", "PB0", "PB1", "PB2", "PB10",
      "VCAP_1", "VSS", "VDD", "PB12", "PB13", "PB14", "PB15", "PA8", "PA9 / USART1_TX",
      "PA10 / USART1_RX", "PA11 / OTG_FS_DM", "PA12 / OTG_FS_DP", "PA13 / SWDIO",
      "VSS", "VDD", "PA14 / SWCLK", "PA15", "PB3", "PB4", "PB5", "PB6 / I2C1_SCL / USART1_TX",
      "PB7 / I2C1_SDA / USART1_RX", "BOOT0", "PB8 / I2C1_SCL", "PB9 / I2C1_SDA",
      "VSS", "VDD",
    ]),
  },
  {
    owner: "U5",
    refs: ["lan", "lan-check"],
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
