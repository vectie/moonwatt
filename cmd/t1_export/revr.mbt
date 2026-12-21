///|
/// ELF geometry is an input library. Carrier net labels, module functions
/// and T1 net names are deliberately different namespaces.
#derive(FromJson)
struct RLand {
  number : String
  at : Array[String]
  size : Array[String]
  drill : Array[String]
  net : String
}

///|
#derive(FromJson)
struct RSource {
  source_id : String
  value : String
  at : Array[String]
  pads : Array[RLand]
  layer : String
  footprint : String
}

///|
let r_groups : Array[String] = [
  "LAN0", "LAN1", "Display", "Imaging", "Stereo", "HDMI", "TypeC", "Service", "Host0",
  "Storage", "Media power", "Audio", "Audio bias", "HDMI bias",
]

///|
fn r_column(g : String) -> Int32 {
  for i, name in r_groups {
    if g == name {
      return 11 + i
    }
  }
  10
}

///|
fn r_num(n : String) -> Int32 {
  @string.parse_int(n) catch {
    _ => abort("Invalid ELF pin " + n)
  }
}

///|
fn r_um(n : String) -> Int32 {
  let v = @string.parse_double(n) catch {
    _ => abort("Invalid ELF dimension " + n)
  }
  (v * 1000 + (if v < 0 { -0.5 } else { 0.5 })).to_int()
}

///|
fn r_rotate(x : Int32, y : Int32, deg : Int32) -> XY {
  match (deg + 1080) % 360 {
    90 => (y, -x)
    180 => (-x, -y)
    270 => (-y, x)
    0 => (x, y)
    _ => abort("Non-orthogonal reference")
  }
}

///|
fn r_angle(a : Array[String]) -> Int32 {
  if a.length() > 3 {
    r_num(a[3])
  } else {
    0
  }
}

///|
/// P4.38…62 are GPIO on ELF. Table 8 of FET3588-C V1.6
/// assigns the same twelve balls to RGMII1, in RGMII0 bus order.
fn r_override(source_id : String, pin : Int32) -> String? {
  match (source_id, pin) {
    ("P1", 86) => Some("HOST0_P")
    ("P1", 88) => Some("HOST0_N")
    ("P1", 64) => Some("SSD_PERST_L")
    ("P1", 74) => Some("SSD_WAKE_L")
    ("P1", 78) => Some("SSD_CLKREQ_L")
    ("P2", 19) => Some("GMAC1_INT")
    ("P2", 21) => Some("GMAC1_RESET")
    ("P3", 4) => Some("SERVICE_N")
    ("P3", 6) => Some("SERVICE_P")
    ("P4", 5) => Some("GMAC1_MDIO")
    ("P4", 7) => Some("GMAC1_MDC")
    ("P4", n) if n >= 38 && n <= 62 && n % 2 == 0 && n != 50 => {
      let i = (n - 38) / 2
      Some(
        "GMAC1_" +
        [
          "TXD3", "TXD2", "TXD1", "TXD0", "TXCTL", "TXCLK", "RXD3", "RXD2", "RXD1",
          "RXD0", "RXCTL", "RXCLK",
        ][if i > 6 {
          i - 1
        } else {
          i
        }],
      )
    }
    _ => None
  }
}

///|
fn r_net(n : String, group : String, source_id : String) -> String {
  if group == "LAN1" {
    if n == "ETH0_VDDIO_1.8V" || (n == "VCC_1V8" && source_id == "R70") {
      return "IO33"
    }
    if n == "VCC_3V3" && source_id == "R71" {
      return "GND"
    }
    if n.has_prefix("Net") {
      return "B_" + n
    }
    if n.has_prefix("GMAC0") {
      return n
        .replace_all(old="GMAC0", new="GMAC1")
        .replace_all(old="_M0", new="")
    }
    if n.has_prefix("ETH0") || n.has_prefix("PHY0") {
      return n
        .replace_all(old="/", new="_")
        .replace_all(old="ETH0", new="ETH1")
        .replace_all(old="PHY0", new="PHY1")
    }
  }
  match n {
    "VCC12V_DCIN" => "SOM12"
    "VCC_5V" => "IO5"
    "VCC_3V3" => "IO33"
    "VCC_1V8" => "IO18"
    "USB2_D2_N" => "HOST0_N"
    "USB2_D2_P" => "HOST0_P"
    "USB30" => "VBUS_A2"
    "DEBUG_D_N" => "SERVICE_N"
    "DEBUG_D_P" => "SERVICE_P"
    "NetF2_1" => "VBUS_SERVICE"
    "NetC135_2" => "SSD_PERST_L"
    "NetP24_52" => "SSD_CLKREQ_L"
    "NetP24_54" => "SSD_WAKE_L"
    "GPIO4_C1--GPIO1_A5--HPDIN" => "HDMI_HPD_18"
    "GPIO0_A5--GPIO1_B0--TYPEC0_INT" => "TYPEC0_INT"
    "GPIO0_D1--GPIO0_D0--PWREN" => "TYPEC0_PWREN"
    "GPIO0_C5--GPIO3_C0--MIPI_DSI_INT" => "DSI_INT"
    "GPIO0_D0--GPIO3_B7--MIPI_DSI_RESET" => "DSI_RESET"
    "GPIO0_C6--GPIO3_B2--MIPI_DSI_EN" => "DSI_EN"
    "GPIO2_B0--GPIO4_B1--HDMI_ON" => "HDMI_ON"
    "GPIO4_C0--GPIO4_C1--HDMI_CEC" => "HDMI_CEC"
    "GPIO4_C3--GPIO4_C0--HDMI_SDA" => "HDMI_SDA"
    "GPIO4_C2--GPIO4_B7--HDMI_SCL" => "HDMI_SCL"
    "GPIO3_D6--GPIO1_C6--CAM1_nRST" => "CAM1_RST_L"
    "GPIO4_B1--GPIO1_D3--CAM1_PWRDN" => "CAM1_PWDN"
    "GPIO2_B5--GPIO4_B6--GPIO" => "CAM2_GPIO"
    "GPIO2_B3--GPIO4_A2--EN" => "CAM2_EN"
    "GPIO0_D3--GPIO1_B2--HP_DET_L" => "HP_DET_L"
    "PWM0--PWM5" => "PWM5"
    _ =>
      n
      .replace_all(old="I2S1--I2S0--", new="I2S0_")
      .replace_all(old="I2C2--I2C2--", new="I2C2_")
      .replace_all(old="I2C3--I2C3--", new="I2C3_")
      .replace_all(old="I2C7--I2C5--", new="I2C5_")
      .replace_all(old="PCIE0_", new="PCIE20_1_")
      .replace_all(old="/", new="_")
  }
}

///|
fn RSource::part(
  s : RSource,
  group : String,
  id : String,
  x : Int32,
  y : Int32,
  rear : Bool,
  turn : Int32,
) -> @t1.Part {
  let pads : Array[@t1.Pad] = []
  let mut w = 0
  let mut h = 0
  let mut height = 950
  let ids : Set[String] = Set([])
  for j, a in s.pads {
    if s.source_id == "P16" {
      if j < 15 {
        pads.push({
          id: a.number,
          name: a.net,
          net: r_net(a.net, group, s.source_id),
          x: x + (j - 7) * 500,
          y: y - 1750,
          w: 260,
          h: 1300,
          drill: 0,
        })
      }
      continue
    }
    let (dx, dy) = r_rotate(r_um(a.at[1]), r_um(a.at[2]), r_angle(s.at))
    let (u, v) = r_rotate(
      dx,
      if rear != (s.layer == "B.Cu") {
        -dy
      } else {
        dy
      },
      turn,
    )
    let (pw, ph) = r_rotate(
      r_um(a.size[1]),
      r_um(a.size[2]),
      r_angle(a.at) + turn,
    )
    if s.source_id == "P18" && a.drill.length() > 2 && a.drill[2] == "1.2" {
      continue
    }
    let drill = if a.drill.length() == 0 {
      0
    } else if a.drill[1] == "oval" {
      r_um(a.drill[2]).min(r_um(a.drill[3]))
    } else {
      r_um(a.drill[1])
    }
    let mut pin = if a.number == "" { "NP" + j.to_string() } else { a.number }
    if ids.contains(pin) {
      pin = pin + "_" + j.to_string()
    }
    ids.insert(pin)
    let net = if s.source_id == "P8" &&
      a.net.has_prefix("USB3") &&
      a.net != "USB30" {
      ""
    } else {
      r_net(a.net, group, s.source_id)
    }
    pads.push({
      id: pin,
      name: net,
      net,
      x: x + u,
      y: y + v + (if s.source_id == "P8" { 5280 } else { 0 }),
      w: if s.source_id == "P18" && pin == "B12" {
        790
      } else {
        pw.abs()
      },
      h: ph.abs(),
      drill,
    })
    w = w.max(2 * u.abs() + pw.abs())
    h = h.max(2 * v.abs() + ph.abs())
  }
  let (bw, bh, bz) = match s.source_id {
    "P13" =>
      (
        if turn == 90 {
          17000
        } else {
          21100
        },
        if turn == 90 {
          21100
        } else {
          17000
        },
        14000,
      )
    "P17" => (10500, 16500, 6500)
    "P18" | "P10" => (8200, 10400, 3500)
    "P8" => (14800, 16900, 7900)
    "P24" => (9600, 22700, 4200)
    "P21" =>
      (
        if turn == 90 {
          9100
        } else {
          11900
        },
        if turn == 90 {
          11900
        } else {
          9100
        },
        5800,
      )
    "P19" => (6000, 5000, 5500)
    "P20" => (6500, 6500, 5200)
    "P16" => (12200, 5400, 2000)
    "P14" | "P15" => (4800, 4800, 5400)
    "L1" | "L2" | "L3" => (4200, 4200, 2800)
    _ =>
      (
        0,
        0,
        if s.source_id.has_prefix("U") || s.source_id.has_prefix("Q") {
          1400
        } else {
          950
        },
      )
  }
  height = height.max(bz)
  let val = if s.source_id == "P16" {
    "CSI 15p 0.5 mm SMT review"
  } else if ["R156", "R158"].contains(s.source_id) {
    "100nF"
  } else if s.source_id == "P8" {
    "USB-A 2.0 host"
  } else {
    s.value
  }
  {
    id,
    value: val,
    mpn: val + " / ELF " + s.source_id + " · " + s.footprint,
    footprint: "R_" + id,
    group: (if rear { "Rear " } else { "" }) + group,
    fit: "HOLD",
    x,
    y,
    w: w.max(bw),
    h: h.max(bh),
    height,
    pads,
  }
}

///|
fn r_move(p : @t1.Part, x : Int32, y : Int32) -> @t1.Part {
  {
    ..p,
    x,
    y,
    pads: p.pads.map(a => { ..a, x: a.x + x - p.x, y: a.y + y - p.y, }),
  }
}

///|
/// The library repeats EP numbers for the thermal drill array. Keep
/// those obstacles during routing, then emit a single terminal and real
/// barrels. The through drills are not additional connector pins.
fn r_thermal(r : Router) -> Unit {
  for i, p in r.parts {
    if !["U207", "U407", "U217"].contains(p.id) {
      continue
    }
    let ep = if p.id == "U217" { "33" } else { "49" }
    let pad = p.pads
      .iter()
      .find_first(a => a.drill == 0 && a.net == "GND" && a.w >= 3600)
      .unwrap()
    let pads = []
    for a in p.pads {
      if a.drill == 300 && a.net == "GND" {
        guard (a.x - pad.x).abs() * 2 + a.w <= pad.w &&
          (a.y - pad.y).abs() * 2 + a.h <= pad.h else {
          abort("Thermal barrel outside EP")
        }
        r.line("GND", "via", (a.x, a.y), (a.x, a.y), 600)
      } else {
        pads.push(if a == pad { { ..a, id: ep, } } else { a })
      }
    }
    r.parts[i] = { ..p, pads, }
  }
}

///|
fn r_design(dir : String) -> Router raise {
  let q = i_baseline("public/t1-q/T1-Q.")
  let base = q.parts.length()
  let f = r_floor(
    q,
    @json.from_json(
      @json.parse(
        @fs.read_file_to_string("web/elf-placements.json").replace_all(
          old="\"ref\":",
          new="\"source_id\":",
        ),
      ),
    ),
  )
  let r = f.r
  let gaps = r_route(r, base)
  r_thermal(r)
  @fs.write_string_to_file(
    dir + "/T1-R.gaps.json",
    @json.to_json(gaps).stringify(),
  )
  @fs.write_string_to_file(
    dir + "/T1-R.sites.json",
    @json.to_json(f.log).stringify(),
  )
  let counts : Map[String, Int32] = Map([])
  for p in r.parts {
    for a in p.pads {
      counts[a.net] = counts.get(a.net).unwrap_or(0) + 1
    }
  }
  for n, k in counts {
    if k == 1 {
      fail("Orphan: " + n)
    }
  }
  r
}
