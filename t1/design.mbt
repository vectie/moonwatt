///|
/// All coordinates are front-view micrometres. The electrical identity of
/// a land is the reference and physical pin, never its projected position.
#derive(Eq, ToJson, FromJson)
pub(all) struct Pad {
  id : String
  name : String
  net : String
  x : Int32
  y : Int32
  w : Int32
  h : Int32
  drill : Int32
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Part {
  id : String
  value : String
  mpn : String
  footprint : String
  group : String
  fit : String
  x : Int32
  y : Int32
  w : Int32
  h : Int32
  height : Int32
  pads : Array[Pad]
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Track {
  net : String
  layer : String
  x : Int32
  y : Int32
  u : Int32
  v : Int32
  width : Int32
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Zone {
  net : String
  layer : String
  polygon : Array[(Int32, Int32)]
}

///|
pub const WIDTH : Int32 = 172000

///|
pub const HEIGHT : Int32 = 126000

///|
pub fn planes() -> Array[Zone] {
  fn rect(net, layer, x, y, u, v) -> Zone {
    { net, layer, polygon: [(x, y), (u, y), (u, v), (x, v)], }
  }
  [
    rect("GND", "In1.Cu", 500, 500, 171500, 125500),
    rect("GND", "In4.Cu", 500, 500, 171500, 125500),
    rect("SOM12", "In2.Cu", 500, 500, 43000, 125500),
    rect("CTRL12", "In2.Cu", 43500, 500, 171500, 125500),
    {
      net: "AUX5",
      layer: "In3.Cu",
      polygon: [
        (500, 500),
        (96000, 500),
        (96000, 92000),
        (76000, 92000),
        (76000, 86400),
        (61000, 86400),
        (61000, 92000),
        (500, 92000),
      ],
    },
    {
      net: "RT5",
      layer: "In3.Cu",
      polygon: [
        (96500, 500),
        (171500, 500),
        (171500, 125500),
        (500, 125500),
        (500, 92500),
        (61500, 92500),
        (61500, 86900),
        (75500, 86900),
        (75500, 92500),
        (96500, 92500),
      ],
    },
  ]
}

///|
fn part(
  parts : Array[Part],
  id : String,
  value : String,
  mpn : String,
  pkg : String,
  group : String,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  height : Int32,
  fit~ : String = "FIT",
) -> Part {
  let p = {
    id,
    value,
    mpn,
    footprint: pkg,
    group,
    x,
    y,
    w,
    h,
    height,
    fit,
    pads: [],
  }
  parts.push(p)
  p
}

///|
fn Part::pin(
  p : Part,
  id : String,
  name : String,
  net : String,
  dx : Int32,
  dy : Int32,
  w : Int32,
  h : Int32,
  d~ : Int32 = 0,
) -> Unit {
  p.pads.push({ id, name, net, x: p.x + dx, y: p.y + dy, w, h, drill: d, })
}

///|
fn passive(
  parts : Array[Part],
  id : String,
  value : String,
  group : String,
  x : Int32,
  y : Int32,
  a : String,
  b : String,
  vertical~ : Bool = false,
  fit~ : String = "FIT",
) -> Unit {
  let (mpn, pkg, pitch, w, h) = match value {
    "10u/25V" => ("GRM32ER71E106KA12L", "1206", 3100, 1350, 1800)
    "10u/10V" => ("GRM21BR61A106KE19L", "0805", 2000, 1100, 1400)
    "100n" => ("GRM188R71H104KA93D", "0603", 1600, 900, 950)
    "1u" => ("GRM188R71C105KA12D", "0603", 1600, 900, 950)
    "2R2" => ("RC0603FR-072R2L", "0603", 1600, 900, 950)
    "10k" => ("RC0603FR-0710KL", "0603", 1600, 900, 950)
    "100k" => ("RC0603FR-07100KL", "0603", 1600, 900, 950)
    "47k" => ("RC0603FR-0747KL", "0603", 1600, 900, 950)
    "10n" => ("GRM188R71H103KA01D", "0603", 1600, 900, 950)
    "1k" => ("RC0603FR-071KL", "0603", 1600, 900, 950)
    "120R" => ("RC1206FR-07120RL", "1206", 3100, 1350, 1800)
    "1A PTC" => ("1206L100/16YR", "1206", 3100, 1350, 1800)
    "SS14" => ("SS14-E3/61T", "SMA", 4100, 2000, 1900)
    _ => ("RC0603JR-070RL", "0603", 1600, 900, 950)
  }
  let (pw, ph) = if vertical { (h, w) } else { (w, h) }
  let p = part(
    parts,
    id,
    value,
    mpn,
    pkg,
    group,
    x,
    y,
    if vertical {
      h
    } else {
      pitch + w
    },
    if vertical {
      pitch + w
    } else {
      h
    },
    if pkg == "SMA" {
      2400
    } else {
      1700
    },
    fit~,
  )
  for i, n in [a, b] {
    let d = (2 * i - 1) * pitch / 2
    p.pin(
      (i + 1).to_string(),
      if value == "SS14" {
        if i == 0 {
          "K"
        } else {
          "A"
        }
      } else {
        (i + 1).to_string()
      },
      n,
      if vertical {
        0
      } else {
        d
      },
      if vertical {
        d
      } else {
        0
      },
      pw,
      ph,
    )
  }
}

///|
fn header(
  parts : Array[Part],
  id : String,
  value : String,
  group : String,
  x : Int32,
  y : Int32,
  nets : Array[String],
  vh~ : Bool = false,
) -> Unit {
  let count = nets.length()
  let pitch = if vh { 3960 } else { 2500 }
  let p = part(
    parts,
    id,
    value,
    if vh {
      "B2P-VH(LF)(SN)"
    } else {
      "B\{count}B-XH-A(LF)(SN)"
    },
    if vh {
      "VH"
    } else {
      "XH"
    },
    group,
    x,
    y,
    (count - 1) * pitch + (if vh { 7700 } else { 5100 }),
    if vh {
      9200
    } else {
      6500
    },
    if vh {
      13300
    } else {
      8000
    },
  )
  for i, n in nets {
    let d = if vh { 3000 } else { 1750 }
    p.pin(
      (i + 1).to_string(),
      n,
      n,
      (2 * i + 1 - count) * pitch / 2,
      0,
      d,
      d,
      d=if vh { 1700 } else { 1000 },
    )
  }
}

///|
fn testpoint(
  parts : Array[Part],
  id : String,
  net : String,
  group : String,
  x : Int32,
  y : Int32,
) -> Unit {
  let p = part(
    parts,
    id,
    net,
    "PCB",
    "Test",
    group,
    x,
    y,
    1500,
    1500,
    0,
    fit="BARE",
  )
  p.pin("1", net, net, 0, 0, 1500, 1500)
}

///|
/// Boundary names and coordinates are tied to the actual four ELF sockets.
/// Only selected interfaces fan out. Unused SOM contacts have no carrier net.
fn sockets(parts : Array[Part]) -> Unit {
  for
    i, (x, y) in [
      (15000, 46000),
      (58000, 46000),
      (14500, 80000),
      (58500, 80000),
    ] {
    let id = "P\{i+1}"
    let p = part(
      parts,
      id,
      "FET3588-C mate",
      "Forlinx ELF SOCKET_100PIN_0.4MM_F / 1.5mm pair",
      "ELF_100",
      "Compute",
      x,
      y,
      4100,
      22700,
      1500,
      fit="HOLD",
    )
    let base = @lab.hardware_component(id).unwrap()
    for pad in base.pins {
      let net = match pad.net {
        "GND" => "GND"
        "VCC12V_DCIN" => "SOM12"
        "CARRIER_EN"
        | "RESET_L"
        | "SARADC_VIN1_RECOVERY"
        | "SARADC_VIN0_BOOT" => pad.net
        "UART6--UART9--TX" => "RK_TX"
        "UART6--UART9--RX" => "RK_RX"
        "UART0--UART2--TX_DEBUG" => "DEBUG_TX"
        "UART0--UART2--RX_DEBUG" => "DEBUG_RX"
        "USB3_HOST1_SSTX_P" => "TX_P"
        "USB3_HOST1_SSTX_N" => "TX_N"
        "USB3_HOST1_SSRX_P" => "RX_P"
        "USB3_HOST1_SSRX_N" => "RX_N"
        "USB2_HOST1_D_P" => "D_P"
        "USB2_HOST1_D_N" => "D_N"
        _ => ""
      }
      let hold = pad.x.abs() > 10
      p.pin(
        pad.number,
        if hold {
          "ANCHOR"
        } else {
          pad.net
        },
        net,
        (-pad.y * 1000).round().to_int(),
        (pad.x * 1000).round().to_int(),
        if hold {
          500
        } else {
          700
        },
        if hold {
          1000
        } else {
          200
        },
      )
    }
  }
}

///|
/// T1 compute carrier revision B. Each order row and pin is derived here.
///
/// ```mbt check
/// test {
///   let parts = @t1.carrier()
///   assert_eq(parts[0].pads.length(), 104)
/// }
/// ```

///|
pub fn carrier() -> Array[Part] {
  let parts = []
  sockets(parts)
  power(parts)
  host(parts)
  controllers(parts)
  buses(parts)
  for
    i, (x, y) in [
      (4500, 4500),
      (167500, 4500),
      (4500, 121500),
      (167500, 121500),
      (13500, 31000),
      (59500, 31000),
      (13500, 95000),
      (59500, 95000),
    ] {
    let som = i >= 4
    let screw = if som { "M2" } else { "M3" }
    let clearance = if som { 4600 } else { 7000 }
    let hole = if som { 2200 } else { 3200 }
    let p = part(
      parts,
      "H\{i+1}",
      screw,
      "PCB",
      "NPTH",
      "Mount",
      x,
      y,
      clearance,
      clearance,
      0,
      fit="BARE",
    )
    p.pin("1", screw, "", 0, 0, hole, hole, d=hole)
  }
  parts
}
