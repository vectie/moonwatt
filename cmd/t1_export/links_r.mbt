///|
/// A second, connector-side contract. Neither a matching net count nor
/// successful DRC detects a polarity swap across a coupling component.
fn r_contract(port : String) -> Map[String, String] {
  let pins : Map[String, String] = Map([])
  fn expect(part : String, pin : String, net : String) {
    pins[part + ":" + pin] = net
  }
  fn line(part : String, first : Int32, names : String) {
    for i, n in names.split(" ").collect() {
      if n != "-" {
        expect(part, (first + i).to_string(), n.to_owned())
      }
    }
  }
  fn pair(part : String, start : Int32, root : String) {
    expect(part, start.to_string(), root + "_P")
    expect(part, (start + 1).to_string(), root + "_N")
  }
  match port {
    "J30" | "J31" => {
      let bus = if port == "J30" { 0 } else { 1 }
      let part = if bus == 0 { "U207" } else { "U407" }
      let rail = if bus == 0 { "ETH0_VDDIO_1.8V" } else { "IO33" }
      for k in 0..<4 {
        let n = "ETH\{bus}_TRX\{k}"
        pair(port, [7, 9, 3, 5][k], n)
        pair(part, [2, 5, 7, 10][k], n)
      }
      let offset = if bus == 0 { 200 } else { 400 }
      let cfg = "ETH\{bus}_LED"
      expect(part, "29", rail)
      for i in 0..<2 {
        let net = cfg + (i + 1).to_string() + "_CFG_LDO" + i.to_string()
        expect(part, (36 + i).to_string(), net)
        line(
          "R" + (offset + 72 - i).to_string(),
          1,
          net + (if bus == 0 && i == 1 { " IO33" } else { " GND" }),
        )
      }
      for i, reg in [49, 50, 51, 53, 55, 57, 58, 59, 60, 61, 63, 64] {
        let resistor = "R" + (offset + reg).to_string()
        let host = r_mac(bus, i)
        let stub = (if bus == 0 { "" } else { "B_" }) + "NetR\{reg}_2"
        line(resistor, 1, host + " " + stub)
        expect(part, (16 + i + (if i >= 6 { 1 } else { 0 })).to_string(), stub)
        expect(
          "P4",
          (10 + 28 * bus + 2 * i + (if i >= 6 { 2 } else { 0 })).to_string(),
          host,
        )
      }
    }
    "J3" => {
      line(port, 1, "VBUS D_N D_P GND SSRX_N SSRX_P GND SSTX_N SSTX_P")
      line("R1", 1, "SSRX_N RX_N")
      line("R2", 1, "SSRX_P RX_P")
      line("C8", 1, "SSTX_N TX_N")
      line("C9", 1, "SSTX_P TX_P")
    }
    "J32" => line(port, 1, "VBUS_A2 HOST0_N HOST0_P GND")
    "J33" => {
      for i, side in ["A", "B"] {
        let tx = (i + 1).to_string()
        let rx = (2 - i).to_string()
        for
          j, n in [
            "GND",
            "TYPEC0_TX" + tx + "_P",
            "TYPEC0_TX" + tx + "_N",
            "VBUS_TYPEC0",
            "TYPEC0_CC" + tx,
            "TYPEC0_OTG_P",
            "TYPEC0_OTG_N",
            "TYPEC0_AUX_" + (if i == 0 { "P" } else { "N" }),
            "VBUS_TYPEC0",
            "TYPEC0_RX" + rx + "_N",
            "TYPEC0_RX" + rx + "_P",
            "GND",
          ] {
          expect(port, side + (j + 1).to_string(), n)
        }
        for j, sign in ["_N", "_P"] {
          line(
            "C" + (286 + 2 * i + j).to_string(),
            1,
            "USB3_OTG0_SSTX" + tx + sign + " TYPEC0_TX" + tx + sign,
          )
          line(
            "R" + (309 + 2 * i + j).to_string(),
            1,
            "USB3_OTG0_SSRX" + tx + sign + " TYPEC0_RX" + tx + sign,
          )
        }
      }
      line("U215", 1, "VBUS_TYPEC0 GND - - IO5")
      line("R601", 1, "VBUS_TYPEC0 USB2_OTG0_VBUSDET")
      line("R315", 1, "USB2_OTG0_VBUSDET GND")
      line("R307", 1, "USB2_OTG0_D_N TYPEC0_OTG_N")
      line("R308", 1, "USB2_OTG0_D_P TYPEC0_OTG_P")
    }
    "J34" => {
      for side in ["A", "B"] {
        expect(port, side + "6", "SERVICE_P")
        expect(port, side + "7", "SERVICE_N")
        expect(port, side + "5", "NetP10_" + side + "5")
      }
      line("R234", 1, "GND NetP10_A5")
      line("R235", 1, "GND NetP10_B5")
      line("R336", 1, "VBUS_SERVICE USB2_OTG1_VBUSDET")
      line("R335", 1, "USB2_OTG1_VBUSDET GND")
    }
    "J35" => {
      for i in 0..<4 {
        let channel = [2, 1, 0, 3][i]
        let n = "HDMI_TX\{channel}"
        line(port, 1 + i * 3, n + "_P GND " + n + "_N")
        for k, sign in ["_N", "_P"] {
          line(
            "C" + (263 + (channel + 1) % 4 * 2 + k).to_string(),
            1,
            "HDMI_TX_D\{channel}" + sign + " " + n + sign,
          )
        }
      }
      line(port, 15, "HDMI_TX_SCL_PORT HDMI_TX_SDA_PORT GND VCC5V_HDMI_TX0")
    }
    "J36" => {
      for i, n in ["D3", "D2", "CLK", "D1", "D0"] {
        pair(port, 11 + 3 * i, "MIPI_DPHY_DSI_TX_" + n)
      }
      line(port, 26, "I2C2_SCL I2C2_SDA - DSI_RESET DSI_INT")
    }
    "J37" => {
      for i, n in ["CLK", "D0", "D1", "D2", "D3"] {
        pair(port, 2 + 3 * i, "MIPI_DPHY_CSI0_RX_" + n)
      }
      line(
        port, 17, "I2C3_SDA I2C3_SCL CAM1_RST_L CAM1_PWDN CAM1_MCLK VCC1V8_CAM",
      )
      line("X202", 3, "CAM1_MCLK VCC1V8_CAM")
    }
    "J38" => {
      for i, n in ["CLK", "D1", "D0"] {
        pair(port, 7 + 3 * i, "MIPI_DPHY_CSI2_RX_" + n)
      }
      line(port, 2, "I2C5_SDA I2C5_SCL CAM2_GPIO CAM2_EN")
    }
    "J39" => {
      for i, n in ["RX", "TX", "CLK"] {
        for j, sign in ["_N", "_P"] {
          let socket = "S_PCIE_" + n + sign
          let host = "PCIE20_1_" + (if i == 2 { "REFCLK" } else { n }) + sign
          expect(port, (41 + 6 * i + 2 * j).to_string(), socket)
          line(
            [["R360", "R359"], ["R358", "R356"], ["R354", "R353"]][i][j],
            1,
            socket + " " + host,
          )
        }
      }
      line(port, 50, "SSD_PERST_L GND SSD_CLKREQ_L - SSD_WAKE_L")
      for pin in [2, 4, 12, 14, 16, 18, 70, 72, 74] {
        expect(port, pin.to_string(), "IO33")
      }
    }
    "J40" => {
      line("J40", 1, "LMIC_P - HP_R - HP_L")
      line("J41", 1, "NetC122_2 NetC111_2")
      line("MK1", 1, "RMIC_P GND")
      line("U217", 16, "I2C3_SCL I2C3_SDA")
      line("U217", 23, "RSPKOUT GND LSPKOUT IO5")
    }
    "U203" => {
      line("U203", 1, "SOM12 GND")
      expect("U203", "7", "IO5")
      expect("U204", "8", "IO5")
      expect("U204", "2", "IO33")
      line("U201", 1, "IO33 - - - IO18")
    }
    "P4" => {
      for i in 0..<6 {
        line("J" + (10 + i).to_string(), 1, "CAN\{i}_L CAN\{i}_H GND")
      }
      line("J5", 1, "LOGIC33 IMU_SCK IMU_MISO IMU_MOSI IMU_CS GND")
      line("P4", 21, "RK_TX - RK_RX")
    }
    _ => ()
  }
  pins
}

///|
fn r_mac(bus : Int32, i : Int32) -> String {
  let channel = [
      "TXD3", "TXD2", "TXD1", "TXD0", "TXCTL", "TXCLK", "RXD3", "RXD2", "RXD1", "RXD0",
      "RXCTL", "RXCLK",
    ][i]
  "GMAC\{bus}_" + channel + (if bus == 0 { "_M0" } else { "" })
}

///|
/// RGMII uses single-ended buses with a clock per direction. Combine both
/// sides of the series resistor, but do not give an open bus a skew figure.
fn RAudit::rgmii(r : RAudit, g : Geometry) -> Unit {
  for bus in 0..<2 {
    let bank = if bus == 0 { 200 } else { 400 }
    for start in [0, 6] {
      let legs = []
      for i in start..<(start + 6) {
        let part = "R" +
          (bank + [49, 50, 51, 53, 55, 57, 58, 59, 60, 61, 63, 64][i]).to_string()
        let n = r_mac(bus, i)
        let other = r.pins.get(part + ":2").unwrap_or("")
        let tracks = g.traces.filter(t => t.net == n || t.net == other)
        let missing = other == "" ||
          r.pins.get(part + ":1") != Some(n) ||
          r.opens.contains(n) ||
          r.opens.contains(other) ||
          !tracks.any(t => t.net == n) ||
          !tracks.any(t => t.net == other)
        let vias = tracks.filter(t => t.layer == "via").length()
        legs.push((n, part, k_sum(tracks), vias, missing))
      }
      let (_, _, clock, _, broken) = legs[5]
      for i, (n, part, len, vias, missing) in legs {
        let timing = if missing || broken {
          "clock comparison incomplete"
        } else if i == 5 {
          "clock reference"
        } else {
          "Δ to CLK " + r_fmt(len - clock) + " mm"
        }
        r.add(
          "RGMII",
          n,
          part +
          " · " +
          r_fmt(len) +
          " mm including branches · \{vias} vias · " +
          timing,
          if missing {
            "Open"
          } else if broken {
            "Risk"
          } else {
            "Review"
          },
          part + ":1",
          n,
        )
      }
    }
  }
}
