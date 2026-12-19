///|
/// FTG256 pin assignment, package top view. Unused user I/O is left NC.
/// The prototype is loaded by JTAG, M[2:0] = 101.
fn fabric(ps : Array[@t1.Part]) -> Unit {
  let p = device(
    ps, "U22", "Observer", "XC7A35T-1FTG256C", "FTG256", "Fabric", 83000, 16700,
    17400, 17400, 2100,
  )
  let balls : Map[String, (String, String)] = Map([])
  fn bank(ids : String, name : String, net : String) {
    for id in ids.split(" ") {
      balls[id.to_owned()] = (name, net)
    }
  }
  bank(
    "A1 A11 B8 C5 C15 D2 D12 E9 F6 F10 F16 G3 G9 G13 H6 J9 J11 K4 K6 K14 L1 L11 M8 N5 N15 P2 P12 R9 T6 T16",
    "GND", "GND",
  )
  bank("F7 F9 G6 H9 J6 K9 L8", "VCCINT", "FP10")
  bank("E10 F11", "VCCBRAM", "FP10")
  bank("G10 J10 K11 L10", "VCCAUX", "FP18")
  for
    suffix, ids in {
      "0": "L6",
      "14": "L16 M13 N10 P7 R14 T11",
      "15": "A16 B13 C10 E14 H15 J12",
      "34": "M3 R4 T1",
      "35": "A6 B3 D7 E4 F1 J2",
    } {
    bank(ids, "VCCO_" + suffix, "FP33")
  }
  for
    id, (name, net) in {
      "G7": ("GNDADC", "GND"),
      "G8": ("VCCADC", "FP18"),
      "J8": ("VREFP", "GND"),
      "J7": ("VN", "GND"),
      "H7": ("VREFN", "GND"),
      "H8": ("VP", "GND"),
      "F8": ("VCCBATT", "GND"),
      "K8": ("DXP", ""),
      "K7": ("DXN", ""),
      "E8": ("CCLK", ""),
      "M9": ("M0", "FP33"),
      "M10": ("M1", "GND"),
      "M11": ("M2", "FP33"),
      "E7": ("CFGBVS", "FP33"),
      "L15": ("PUDC_B", "FP33"),
      "H10": ("DONE", "DONE"),
      "K10": ("INIT_B", "INIT_B"),
      "L9": ("PROGRAM_B", "PROGRAM_B"),
      "L7": ("TCK", "TCK"),
      "N7": ("TDI", "TDI"),
      "N8": ("TDO", "TDO"),
      "M7": ("TMS", "TMS"),
      "N14": ("MRCC_14", "FP_CLK"),
      "T7": ("IO_L21P_14", "OBS_TICK"),
      "T8": ("IO_L21N_14", "OBS_A"),
      "T9": ("IO_L22P_14", "OBS_B"),
      "T10": ("IO_L22N_14", "OBS_CS"),
    } {
    balls[id] = (name, net)
  }
  for
    i, s in [
      "A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M", "N", "P", "R",
      "T",
    ] {
    for j in 0..<16 {
      let id = s + (j + 1).to_string()
      let (name, net) = balls.get(id).unwrap_or(("IO", ""))
      pad(p, id, name, net, j * 1000 - 7500, i * 1000 - 7500, 420, 420)
    }
  }
  for
    i, net in [
      "TCK", "GND", "TDI", "TDO", "TMS", "FP33", "PROGRAM_B", "DONE", "INIT_B",
    ] {
    probe(ps, net, 76000 + i * 1800, 5100)
  }
  for i, n in ["PROGRAM_B", "DONE", "INIT_B", "TMS", "TDI", "TCK"] {
    two(
      ps,
      "RF\{i}",
      if i == 1 {
        "330R"
      } else {
        "4k7"
      },
      "Config",
      70100,
      11500 + i * 2200,
      n,
      if n == "TCK" {
        "GND"
      } else {
        "FP33"
      },
    )
  }
  clock_source(ps, "YF", "FP_CLK", "FP33", "50 MHz", 94800, 20600)
  // Offset lands into interstitial spaces. Power and ground use individual barrels.
  for k, rail in ["FP10", "FP18", "FP33"] {
    let sites = match k {
      0 =>
        [
          (-2500, -3000),
          (-500, -3000),
          (-2500, -1000),
          (-500, -1000),
          (-2500, 1000),
          (-500, 1000),
          (-500, 3000),
        ]
      1 => [(1500, -2000), (1500, 0), (2500, 2000), (1500, 4000)]
      _ =>
        [
          (-6500, -6000),
          (-2500, -6000),
          (3500, -6000),
          (6500, -4000),
          (-6500, -2000),
          (6500, 0),
          (-6500, 3000),
          (6500, 4000),
          (-4500, 6000),
          (-500, 6000),
          (3500, 6000),
        ]
    }
    for i, (dx, dy) in sites {
      two(
        ps,
        "CF\{k}\{i}",
        if i % 3 == 0 {
          "470n"
        } else {
          "100n"
        },
        "FPGA bypass",
        p.x + dx,
        p.y + dy,
        rail,
        "GND",
        back=true,
      )
    }
    two(
      ps,
      "CFB\{k}",
      "10u",
      "FPGA bulk",
      75700 + k * 6200,
      26900,
      rail,
      "GND",
      back=true,
    )
  }
}

///|
fn radio(ps : Array[@t1.Part]) -> Unit {
  let p = device(
    ps, "U23", "Telemetry", "ESP32-S3FN8", "QFN56_EP", "Radio", 109000, 21600, 8300,
    8300, 1000,
  )
  quad(
    p,
    "LNA_IN VDD3P3 VDD3P3 CHIP_PU GPIO0 GPIO1 GPIO2 GPIO3 GPIO4 GPIO5 GPIO6 GPIO7 GPIO8 GPIO9 GPIO10 GPIO11 GPIO12 GPIO13 GPIO14 VDD3P3_RTC XTAL32P XTAL32N GPIO17 GPIO18 GPIO19 GPIO20 GPIO21 SPICS1 VDD_SPI SPIHD SPIWP SPICS0 SPICLK SPIQ SPID SPICLK_N SPICLK_P GPIO33 GPIO34 GPIO35 GPIO36 GPIO37 GPIO38 MTCK MTDO VDD3P3_CPU MTDI MTMS U0TXD U0RXD GPIO45 GPIO46 XTAL_N XTAL_P VDDA VDDA",
    {
      "LNA_IN": "RF_IN",
      "VDD3P3": "RF33",
      "CHIP_PU": "ESP_EN",
      "GPIO0": "ESP_BOOT",
      "GPIO17": "RADIO_RX",
      "VDD3P3_RTC": "LOGIC33",
      "VDD3P3_CPU": "LOGIC33",
      "VDDA": "LOGIC33",
      "GPIO45": "STRAP45",
      "GPIO46": "STRAP46",
      "VDD_SPI": "VDD_SPI",
      "XTAL_N": "XN",
      "XTAL_P": "XP",
      "U0TXD": "ESP_TX",
      "U0RXD": "ESP_RX",
    },
    400,
    3500,
    900,
    200,
  )
  pad(p, "57", "EP", "GND", 0, 0, 4800, 4800)
  for i, n in ["ESP_TX", "ESP_RX", "ESP_EN", "ESP_BOOT"] {
    probe(ps, n, 106000 + i * 2100, 32000)
  }
  for i, n in ["ESP_EN", "ESP_BOOT", "STRAP45", "STRAP46"] {
    two(
      ps,
      "RE\{i}",
      "10k",
      "Boot",
      if i < 2 {
        102000
      } else {
        114800
      },
      if i < 2 {
        22600 + i * 1600
      } else {
        13900 + (i - 2) * 1600
      },
      n,
      if i < 2 {
        "LOGIC33"
      } else {
        "GND"
      },
    )
  }
  two(ps, "CE0", "1u", "Reset", 102000, 25900, "ESP_EN", "GND")
  two(
    ps,
    "LE1",
    "2nH",
    "RF feed",
    103500,
    20700,
    "LOGIC33",
    "RF33",
    vertical=true,
  )
  two(ps, "CE1", "10u", "RF feed", 101500, 20100, "RF33", "GND", vertical=true)
  two(
    ps,
    "CE2",
    "100n",
    "RF feed",
    104200,
    20400,
    "RF33",
    "GND",
    vertical=true,
    back=true,
  )
  for
    i, (x, y) in [
      (107000, 26900),
      (110500, 16400),
      (106000, 16400),
      (114300, 24400),
    ] {
    let rail = if i == 3 { "VDD_SPI" } else { "LOGIC33" }
    two(ps, "CE\{3+i}", "100n", "RF bypass", x, y, rail, "GND", back=i != 3)
    two(
      ps,
      "CE\{7+i}",
      "1u",
      "RF bypass",
      x,
      y + 1100,
      rail,
      "GND",
      back=i != 3,
    )
  }
  let xt = device(
    ps, "Y3", "40 MHz", "TBD CL", "XTAL3225", "Radio", 107400, 13900, 3600, 3000,
    1000,
  )
  for i, n in ["XP", "GND", "XN", "GND"] {
    pad(
      xt,
      (i + 1).to_string(),
      n,
      n,
      if i == 0 || i == 3 {
        -1100
      } else {
        1100
      },
      if i < 2 {
        850
      } else {
        -850
      },
      1100,
      1000,
    )
  }
  two(ps, "CX1", "12p", "Crystal", 104400, 14800, "XP", "GND")
  two(ps, "CX2", "12p", "Crystal", 110500, 13100, "XN", "GND")
  two(
    ps,
    "CM1",
    "TUNE",
    "Match",
    104200,
    17900,
    "RF_IN",
    "GND",
    vertical=true,
    fit="DNP",
  )
  two(ps, "LM1", "TUNE", "Match", 102600, 17200, "RF_IN", "RF_OUT", fit="DNP")
  two(
    ps,
    "CM2",
    "TUNE",
    "Match",
    101000,
    16500,
    "GND",
    "RF_OUT",
    vertical=true,
    fit="DNP",
  )
  let j = device(
    ps, "J6", "External antenna", "TBD 50R", "Coax", "Radio", 101000, 11700, 3600,
    3800, 2600,
  )
  pad(j, "1", "RF", "RF_OUT", 0, 1550, 1000, 1000)
  for s in [-1, 1] {
    pad(j, if s < 0 { "2" } else { "3" }, "GND", "GND", s * 1500, 0, 900, 2100)
  }
}
