///|
fn power(ps : Array[Part]) -> Unit {
  header(
    ps,
    "J1",
    "12V compute",
    "Input",
    16000,
    111000,
    ["SOM12", "GND"],
    vh=true,
  )
  header(
    ps,
    "J2",
    "12V control",
    "Input",
    96000,
    82700,
    ["CTRL_IN", "GND"],
    vh=true,
  )
  // TPS22810 DBV. QOD is open by design. EN is driven by the weak
  // 10 kΩ pull-up on P3.87; R13 keeps both enables low without the SOM.
  let sw = part(
    ps, "U6", "12V slew control", "TPS22810DBVR", "SOT23_6", "Input", 96400, 74350,
    4000, 3000, 1500,
  )
  for i, n in ["CTRL_IN", "GND", "CARRIER_EN", "SLEW", "", "CTRL12"] {
    sw.pin(
      (i + 1).to_string(),
      ["VIN", "GND", "EN", "CT", "QOD", "VOUT"][i],
      n,
      if i < 3 {
        -1400
      } else {
        1400
      },
      ((if i < 3 { i } else { 5 - i }) - 1) * 950,
      1300,
      600,
    )
  }
  passive(ps, "R13", "100k", "Input", 100500, 70500, "CARRIER_EN", "GND")
  passive(
    ps,
    "C22",
    "10n",
    "Input",
    100400,
    75000,
    "SLEW",
    "GND",
    vertical=true,
  )
  for i, x in [92300, 87900, 83200] {
    passive(
      ps,
      "C\{23+i}",
      "10u/25V",
      "Input",
      x,
      74700,
      "CTRL_IN",
      "GND",
      vertical=true,
    )
  }
  for i, x in [81500, 111000] {
    let net = if i == 0 { "AUX5" } else { "RT5" }
    let p = part(
      ps,
      "U\{i+1}",
      "5V 2A",
      "TSR 2-2450",
      "SIP3",
      net,
      x,
      82000,
      10500,
      8200,
      14500,
    )
    for k, n in ["CTRL12", "GND", net] {
      p.pin((k + 1).to_string(), n, n, 2540 * (k - 1), 0, 1800, 1800, d=1000)
    }
    passive(ps, "C\{i+3}", "10u/25V", net, x - 3000, 87800, "CTRL12", "GND")
    passive(ps, "C\{i+5}", "10u/10V", net, x + 3000, 87800, net, "GND")
    testpoint(ps, "TP\{i+1}", net, net, x + 7100, 87750)
  }
  for i, x in [11500, 17700] {
    passive(ps, "C\{i+1}", "10u/25V", "Compute", x, 99200, "SOM12", "GND")
  }
  testpoint(ps, "TP3", "SOM12", "Compute", 14500, 102000)
  testpoint(ps, "TP4", "GND", "Compute", 17700, 102000)
  testpoint(ps, "TP5", "CTRL12", "Input", 94400, 89000)
  testpoint(ps, "TP6", "GND", "Input", 97700, 89000)
}

///|
fn host(ps : Array[Part]) -> Unit {
  let port = part(
    ps,
    "J3",
    "USB3 host",
    "GSB311131HR",
    "USB3A",
    "Vision",
    35000,
    9390,
    15200,
    17000,
    7900,
    fit="HOLD",
  )
  for p in @lab.hardware_component("P8").unwrap().pins {
    let n = match p.number {
      "1" => "VBUS"
      "2" => "D_N"
      "3" => "D_P"
      "5" => "SSRX_N"
      "6" => "SSRX_P"
      "8" => "SSTX_N"
      "9" => "SSTX_P"
      _ => "GND"
    }
    let tab = p.number == "0"
    let d = if tab { 3200 } else { 1200 }
    port.pin(
      if tab {
        if p.x < 0 {
          "S1"
        } else {
          "S2"
        }
      } else {
        p.number
      },
      n,
      n,
      (p.x * 1000).round().to_int(),
      (p.y * 1000).round().to_int(),
      d,
      d,
      d=if tab { 2400 } else { 700 },
    )
  }
  passive(ps, "F1", "1A PTC", "Vision", 46400, 10000, "VBUS", "AUX5")
  passive(ps, "C7", "10u/10V", "Vision", 45500, 13300, "VBUS", "GND")
  let reservoir = part(
    ps, "C21", "220u/10V", "EEU-FR1A221", "Radial_6.3", "Vision", 47200, 18200, 6900,
    6900, 12500,
  )
  reservoir.pin("1", "+", "VBUS", -1250, 0, 1600, 1600, d=800)
  reservoir.pin("2", "-", "GND", 1250, 0, 1600, 1600, d=800)
  for i, n in ["RX_N", "RX_P", "TX_N", "TX_P"] {
    passive(
      ps,
      ["R1", "R2", "C8", "C9"][i],
      if i < 2 {
        "2R2"
      } else {
        "100n"
      },
      "Vision",
      [31000, 33000, 37000, 39000][i],
      20500,
      "SS" + n,
      n,
      vertical=true,
    )
  }
  // Keyed separately from the three-contact CAN harness.
  header(ps, "J4", "Debug TTL", "Compute", 49600, 25300, [
    "DEBUG_TX", "DEBUG_RX", "", "GND",
  ])
  for
    i, n in [
      "CARRIER_EN", "RESET_L", "SARADC_VIN0_BOOT", "SARADC_VIN1_RECOVERY",
    ] {
    let (x, y) = [(8200, 87000), (64400, 55900), (19800, 42000), (19800, 45000)][i]
    // Keep the SOM volume clear. Bring out strap probes beyond the edge.
    testpoint(ps, "TP\{7+i}", n, "Compute", if i >= 2 { 6100 } else { x }, y)
  }
  // P4.21/23 are UART9_M2 at 3.3 V. Gate the host side separately
  // so the RT5 discharge tail cannot hold the SOM receiver high.
  for i, y in [72100, 79100] {
    let u = part(
      ps,
      "U\{3+i}",
      "UART translator",
      "SN74LVC1T45DBVR",
      "SOT23_6",
      "Link",
      69100,
      y,
      4000,
      3000,
      1500,
    )
    for
      j, n in [
        "VIO",
        "GND",
        if i == 0 {
          "RK_TX"
        } else {
          "RK_RX"
        },
        if i == 0 {
          "A_RX"
        } else {
          "A_TX"
        },
        if i == 0 {
          "VIO"
        } else {
          "GND"
        },
        "A33",
      ] {
      u.pin(
        (j + 1).to_string(),
        ["VCCA", "GND", "A", "B", "DIR", "VCCB"][j],
        n,
        if j < 3 {
          -1400
        } else {
          1400
        },
        ((if j < 3 { j } else { 5 - j }) - 1) * 950,
        1300,
        600,
      )
    }
    passive(
      ps,
      "C\{10+i*2}",
      "100n",
      "Link",
      64900,
      y,
      "VIO",
      "GND",
      vertical=true,
    )
    passive(
      ps,
      "C\{11+i*2}",
      "100n",
      "Link",
      73200,
      y,
      "A33",
      "GND",
      vertical=true,
    )
  }
  let ldo = part(
    ps, "U5", "3.3V gated", "TLV75533PDBVR", "SOT23_5", "Link", 68000, 88800, 4200,
    3100, 1500,
  )
  // EN can draw extra current while RT5 is still low (TLV755P, Enable).
  // Do not allow that load to prevent U6 from starting.
  passive(ps, "R14", "47k", "Link", 67700, 93300, "CARRIER_EN", "IO_EN")
  for j, n in ["RT5", "GND", "IO_EN", "", "HOST33"] {
    ldo.pin(
      (j + 1).to_string(),
      ["IN", "GND", "EN", "NC", "OUT"][j],
      n,
      if j < 3 {
        -1400
      } else {
        1400
      },
      [-950, 0, 950, 950, -950][j],
      1300,
      600,
    )
  }
  passive(ps, "C14", "1u", "Link", 63700, 88800, "RT5", "GND", vertical=true)
  passive(ps, "C15", "1u", "Link", 72300, 88800, "HOST33", "GND", vertical=true)
  passive(ps, "R4", "0R", "Link", 71100, 84500, "VIO", "HOST33")
  testpoint(ps, "TP11", "VIO", "Link", 63700, 84400)
  // The unpowered translator supply must not float during bring-up.
  passive(ps, "R5", "10k", "Link", 75200, 84900, "VIO", "GND", vertical=true)
}

///|
fn controllers(ps : Array[Part]) -> Unit {
  // USB end north. Two 24-way rows. Port names below are board GPIO
  // numbers, not BGA numbers and not Arduino sequential header ordinals.
  for i, x in [113000, 142000] {
    let role = if i == 0 { "A" } else { "B" }
    let u = part(
      ps,
      "M\{i+1}",
      "RT " + role,
      "TEENSY41",
      "DIP48_RT",
      "Control",
      x,
      32500,
      18300,
      61300,
      8300,
    )
    let group = i * 3
    for k in 0..<48 {
      let row = k % 24
      let pin = if k < 24 {
        if k == 0 {
          -1
        } else if k == 14 {
          -2
        } else if k <= 13 {
          k - 1
        } else {
          k + 9
        }
      } else if row < 3 {
        [-3, -1, -2][row]
      } else if row == 14 {
        -1
      } else if row < 14 {
        26 - row
      } else {
        56 - row
      }
      let name = match pin {
        -1 => "GND"
        -2 => "3V3"
        -3 => "VIN"
        _ => "D\{pin}"
      }
      let n = match pin {
        -3 => "RT5"
        -2 => role + "33"
        -1 => "GND"
        22 => "TX\{group}"
        23 => "RX\{group}"
        1 => "TX\{group+1}"
        0 => "RX\{group+1}"
        31 => "TX\{group+2}"
        30 => "RX\{group+2}"
        2 | 3 | 4 => "STB\{group+pin-2}"
        7 => if i == 0 { "A_RX" } else { "AB" }
        8 => if i == 0 { "A_TX" } else { "BA" }
        16 if i == 0 => "BA"
        17 if i == 0 => "AB"
        20 if i == 0 => "MON_TX"
        10 if i == 0 => "IMU_CS"
        11 if i == 0 => "IMU_MOSI"
        12 if i == 0 => "IMU_MISO"
        13 if i == 0 => "IMU_SCK"
        5 => "TICK"
        6 => role + "_EVENT"
        _ => ""
      }
      u.pin(
        if k < 24 {
          "L\{row+1}"
        } else {
          "R\{row+1}"
        },
        name,
        n,
        if k < 24 {
          -7620
        } else {
          7620
        },
        row * 2540 - 29210,
        1700,
        1700,
        d=1000,
      )
    }
    passive(
      ps,
      "C\{16+i}",
      "10u/10V",
      "Control",
      x + 11500,
      5200,
      "RT5",
      "GND",
      vertical=true,
    )
  }
  header(ps, "J5", "IMU SPI", "Control", 125800, 72700, [
    "A33", "IMU_SCK", "IMU_MISO", "IMU_MOSI", "IMU_CS", "GND",
  ])
  passive(ps, "C18", "1u", "Control", 120000, 77700, "A33", "GND")
  passive(ps, "R6", "10k", "Control", 132000, 77700, "A33", "IMU_CS")
  // Radio can observe the stream but there is no return from D6.
  let s = part(
    ps, "M3", "ESP32-S3", "Seeed 113991114", "XIAO", "Telemetry", 61200, 10900, 17800,
    21000, 6500,
  )
  for k in 0..<14 {
    let n = match k {
      7 => "RADIO5"
      8 => "GND"
      13 => "RADIO_RX"
      _ => ""
    }
    s.pin(
      (k + 1).to_string(),
      [
        "D0", "D1", "D2", "D3", "D4", "D5", "D6", "5V", "GND", "3V3", "D10", "D9",
        "D8", "D7",
      ][k],
      n,
      if k < 7 {
        -7620
      } else {
        7620
      },
      (k % 7 - 3) * 2540,
      1700,
      1700,
      d=1000,
    )
  }
  passive(ps, "D1", "SS14", "Telemetry", 74300, 4100, "RADIO5", "AUX5")
  passive(ps, "C19", "10u/10V", "Telemetry", 73800, 7400, "RADIO5", "GND")
  passive(ps, "R7", "1k", "Telemetry", 73900, 18600, "RADIO_RX", "MON_TX")
  // Cmod A7: rotate the DIP view by 180 degrees to put USB at the edge.
  let f = part(
    ps, "M4", "Artix-7", "Digilent 410-328-35", "DIP48_A7", "Timing", 87500, 36200,
    18000, 70300, 9600,
  )
  for k in 1..<=48 {
    let n = match k {
      24 => "FPGA5"
      25 => "GND"
      26 => "OBS_TICK"
      27 => "OBS_A"
      28 => "OBS_B"
      29 => "OBS_CS"
      _ => ""
    }
    f.pin(
      k.to_string(),
      if k == 24 {
        "VU"
      } else if k == 25 {
        "GND"
      } else if k == 15 || k == 16 {
        "ADC"
      } else {
        "IO\{k}"
      },
      n,
      if k <= 24 {
        7620
      } else {
        -7620
      },
      (if k <= 24 { 24 - k } else { k - 25 }) * 2540 - 29210,
      1700,
      1700,
      d=1000,
    )
  }
  passive(
    ps,
    "D2",
    "SS14",
    "Timing",
    99500,
    4600,
    "FPGA5",
    "FPGA_FEED",
    vertical=true,
  )
  passive(ps, "R8", "0R", "Timing", 73800, 11300, "AUX5", "FPGA_FEED")
  passive(
    ps,
    "C20",
    "10u/10V",
    "Timing",
    99500,
    9500,
    "FPGA5",
    "GND",
    vertical=true,
  )
  for
    i, (to, source) in [
      ("OBS_TICK", "TICK"),
      ("OBS_A", "A_EVENT"),
      ("OBS_B", "B_EVENT"),
      ("OBS_CS", "IMU_CS"),
    ] {
    passive(ps, "R\{9+i}", "1k", "Timing", 75300, 23800 + i * 2900, to, source)
  }
}
