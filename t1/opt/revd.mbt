///|
/// Board datum stays at the top left when viewing either copper face.
/// Only surface mounts have an assembly side. All through holes are shared.
pub fn rear(p : @t1.Part) -> Bool {
  p.group.has_prefix("Rear ")
}

///|
fn flip(p : @t1.Part) -> @t1.Part {
  {
    ..p,
    group: "Rear " + p.group,
    pads: p.pads.map(a => { ..a, x: 2 * p.x - a.x, }),
  }
}

///|
pub const D_WIDTH : Int32 = 122000

///|
pub const D_HEIGHT : Int32 = 113000

///|
/// Keep the two supply entries, regulated 5 V regions and SOM escape.
/// In1 and In6 stay continuous under the two outer routing layers.
pub fn d_planes() -> Array[@t1.Zone] {
  let w = D_WIDTH - 500
  let h = D_HEIGHT - 500
  fn rect(net, layer, x, y, u, v) -> @t1.Zone {
    { net, layer, polygon: [(x, y), (u, y), (u, v), (x, v)], }
  }
  let old = zones(D_WIDTH, D_HEIGHT)
  [
    old[0],
    { ..old[1], layer: "In6.Cu", },
    old[2],
    rect("CTRL12", "In2.Cu", 43500, 41000, w, h),
    rect("FP33", "In2.Cu", 60000, 500, 98000, 40500),
    {
      net: "AUX5",
      layer: "In3.Cu",
      polygon: [(500, 500), (96000, 500), (96000, 84800), (500, 84800)],
    },
    {
      net: "RT5",
      layer: "In3.Cu",
      polygon: [
        (96500, 500),
        (w, 500),
        (w, h),
        (500, h),
        (500, 85300),
        (96500, 85300),
      ],
    },
    rect("FP10", "In4.Cu", 60000, 500, 98000, 40500),
    rect("FP18", "In5.Cu", 60000, 500, 98000, 40500),
    {
      net: "LOGIC33",
      layer: "In5.Cu",
      polygon: [
        (500, 41000),
        (98500, 41000),
        (98500, 500),
        (w, 500),
        (w, h),
        (500, h),
      ],
    },
  ]
}

///|
fn device(
  ps : Array[@t1.Part],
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
) -> @t1.Part {
  let p : @t1.Part = {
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
  ps.push(p)
  p
}

///|
fn pad(
  p : @t1.Part,
  id : String,
  name : String,
  net : String,
  dx : Int32,
  dy : Int32,
  w : Int32,
  h : Int32,
) -> Unit {
  p.pads.push({ id, name, net, x: p.x + dx, y: p.y + dy, w, h, drill: 0, })
}

///|
fn two(
  ps : Array[@t1.Part],
  id : String,
  value : String,
  group : String,
  x : Int32,
  y : Int32,
  a : String,
  b : String,
  back~ : Bool = false,
  vertical~ : Bool = false,
  fit~ : String = "FIT",
) -> Unit {
  let (pkg, w, h, dx, land, span) = match value {
    "1uH" => ("L3030", 3600, 3200, 1200, 1100, 2800)
    "10u" | "22u" => ("0805", 2900, 1500, 900, 950, 1300)
    _ => ("0402", 1600, 800, 500, 550, 600)
  }
  let p = device(
    ps,
    id,
    value,
    "TBD " + pkg + " " + value,
    pkg,
    group,
    x,
    y,
    w,
    h,
    if pkg == "0402" {
      600
    } else {
      1600
    },
    fit~,
  )
  pad(p, "1", "1", a, -dx, 0, land, span)
  pad(p, "2", "2", b, dx, 0, land, span)
  let q = if vertical { place(p, x, y, turns=1) } else { p }
  ps[ps.length() - 1] = if back { flip(q) } else { q }
}

///|
fn probe(ps : Array[@t1.Part], net : String, x : Int32, y : Int32) -> Unit {
  let p = device(
    ps,
    "TP_" + net,
    net,
    "PCB",
    "Probe1",
    "Probe",
    x,
    y,
    1300,
    1300,
    0,
    fit="BARE",
  )
  pad(p, "1", "1", net, 0, 0, 1000, 1000)
}

///|
fn quad(
  p : @t1.Part,
  names : String,
  nets : Map[String, String],
  pitch : Int32,
  edge : Int32,
  w : Int32,
  h : Int32,
) -> Unit {
  let all = names.split(" ").to_array()
  let count = all.length() / 4
  for i, label in all {
    let n = label.to_owned()
    let d = i % count * pitch - (count - 1) * pitch / 2
    let (x, y) = match i / count {
      0 => (-edge, d)
      1 => (d, edge)
      2 => (edge, -d)
      _ => (-d, -edge)
    }
    let side = i / count % 2 == 0
    pad(
      p,
      (i + 1).to_string(),
      n,
      nets.get(n).unwrap_or(""),
      x,
      y,
      if side {
        w
      } else {
        h
      },
      if side {
        h
      } else {
        w
      },
    )
  }
}

///|
fn clock_source(
  ps : Array[@t1.Part],
  id : String,
  net : String,
  rail : String,
  frequency : String,
  x : Int32,
  y : Int32,
) -> Unit {
  let p = device(
    ps, id, frequency, "TBD CMOS 3V3", "XO3225", "Clock", x, y, 3600, 3000, 1400,
  )
  pad(p, "1", "OE", rail, -1100, 850, 1100, 1000)
  pad(p, "2", "GND", "GND", 1100, 850, 1100, 1000)
  pad(p, "3", "OUT", net, 1100, -850, 1100, 1000)
  pad(p, "4", "VDD", rail, -1100, -850, 1100, 1000)
  two(ps, "C" + id, "100n", "Clock", x - 1200, y - 2100, rail, "GND")
}

///|
/// AF9 FDCAN1/2, AF11 FDCAN3, AF7 USART1/2, AF5 UART4/SPI1.
/// Each controller owns three independent PHYs. Keep the SWD pins free.
fn realtime(ps : Array[@t1.Part], first : Bool, trial : DPlacement) -> Unit {
  let (x, y, id, tag, k) = if first {
    (trial.ax, trial.ay, "U20", "A", 0)
  } else {
    (trial.bx, trial.by, "U21", "B", 3)
  }
  let rail = "LOGIC33"
  let p = device(
    ps,
    id,
    "RT " + tag,
    "STM32G474RET6",
    "LQFP64",
    "Realtime",
    x,
    y,
    13300,
    13300,
    1600,
  )
  let pins : Map[String, String] = {
    "VBAT": rail,
    "VDD": rail,
    "VDDA": rail,
    "VREF+": rail,
    "VSSA": "GND",
    "VSS": "GND",
    "PA11": "RX\{k}",
    "PA12": "TX\{k}",
    "PB12": "RX\{k+1}",
    "PB13": "TX\{k+1}",
    "PB3": "RX\{k+2}",
    "PB4": "TX\{k+2}",
    "PC6": "STB\{k}",
    "PC7": "STB\{k+1}",
    "PC8": "STB\{k+2}",
    "PA13": tag + "_SWDIO",
    "PA14": tag + "_SWCLK",
    "NRST": tag + "_RST",
    "PB8": tag + "_BOOT",
    "PF0": tag + "_HSE",
    "PC0": "TICK",
    "PC1": tag + "_EVENT",
    "PA9": if first {
      "AB"
    } else {
      "BA"
    },
    "PA10": if first {
      "BA"
    } else {
      "AB"
    },
  }
  if first {
    for
      key, n in {
        "PA2": "A_TX",
        "PA3": "A_RX",
        "PC10": "MON_TX",
        "PA5": "IMU_SCK",
        "PA6": "IMU_MISO",
        "PA7": "IMU_MOSI",
        "PA4": "IMU_CS",
      } {
      pins[key] = n
    }
  }
  quad(
    p, "VBAT PC13 PC14 PC15 PF0 PF1 NRST PC0 PC1 PC2 PC3 PA0 PA1 PA2 VSS VDD PA3 PA4 PA5 PA6 PA7 PC4 PC5 PB0 PB1 PB2 VSSA VREF+ VDDA PB10 VSS VDD PB11 PB12 PB13 PB14 PB15 PC6 PC7 PC8 PC9 PA8 PA9 PA10 PA11 PA12 VSS VDD PA13 PA14 PA15 PC10 PC11 PC12 PD2 PB3 PB4 PB5 PB6 PB7 PB8 PB9 VSS VDD",
    pins, 500, 5750, 1500, 280,
  )
  clock_source(ps, "Y" + tag, tag + "_HSE", rail, "16 MHz", x - 8900, y - 1950)
  for j, s in ["_SWDIO", "_SWCLK", "_RST"] {
    probe(ps, tag + s, x + 1800 * j, y - 8700)
  }
  two(ps, "R" + tag, "10k", "Boot", x - 3600, y - 8000, tag + "_BOOT", "GND")
  two(ps, "C" + tag, "100n", "Reset", x - 8000, y + 500, tag + "_RST", "GND")
  for
    j, (dx, dy) in [
      (-4100, -3750),
      (-4100, 3750),
      (3750, 4100),
      (4100, -3750),
      (-3750, -5200),
      (1800, 4100),
    ] {
    two(
      ps,
      "C" + tag + j.to_string(),
      "100n",
      "MCU bypass",
      x + dx,
      y + dy,
      rail,
      "GND",
      back=true,
    )
  }
  two(ps, "C" + tag + "6", "10u", "MCU bypass", x, y, rail, "GND", back=true)
  two(
    ps,
    "C" + tag + "7",
    "1u",
    "VDDA",
    x + 1900,
    y + 2900,
    rail,
    "GND",
    back=true,
  )
}

///|
#derive(Eq, ToJson)
pub(all) struct DPlacement {
  ax : Int32
  ay : Int32
  bx : Int32
  by : Int32
}

///|
pub fn placements_d() -> Array[DPlacement] {
  let candidates = []
  for
    (ax, ay) in [(78500, 52750), (76500, 55550), (76500, 56550), (79300, 56550)] {
    for
      (bx, by) in [
        (104500, 52750),
        (101000, 57150),
        (101000, 60550),
        (103000, 60550),
      ] {
      candidates.push({ ax, ay, bx, by, })
    }
  }
  candidates
}

///|
pub const D_SELECTED : Int32 = 6

///|
pub fn rev_d(index~ : Int32 = D_SELECTED) -> Array[@t1.Part] {
  let trial = placements_d()[index]
  let base = candidate({
    width: D_WIDTH,
    height: D_HEIGHT,
    a: 111000,
    b: 141500,
    top: 14400,
    slots: [1, 0, 4, 3, 2, 5],
    cost: 0,
  })
  let ps = []
  for original in base {
    let p = {
      ..original,
      pads: original.pads.map(a => {
        if a.net == "A33" || a.net == "B33" {
          { ..a, net: "LOGIC33", }
        } else {
          a
        }
      }),
    }
    if p.group.has_prefix("CAN") {
      let i = try! @string.parse_int(p.group[3:])
      let anchor = base.iter().find_first(u => u.id == "U\{10+i}").unwrap()
      let x = [28200, 39900, 52400, 73500, 85400, 104000][i]
      let y = 91500
      let q = if p.id.has_prefix("J") {
        place(
          p,
          (if i == 2 { 56000 } else if i == 5 { 102500 } else { x }) +
          p.x -
          anchor.x,
          107600,
        )
      } else {
        let dy = if p.id.has_prefix("D") {
          10000
        } else if p.id == "R32" {
          7000
        } else {
          p.y - anchor.y
        }
        let dx = p.x - anchor.x
        flip(place(p, x - dx, y + dy))
      }
      ps.push(q)
      continue
    }
    match p.id {
      "M1"
      | "M2"
      | "M3"
      | "M4"
      | "C16"
      | "C17"
      | "C19"
      | "C20"
      | "D1"
      | "D2"
      | "R8" => continue
      "C5" => ps.push(place(p, 81200, 75200))
      "TP1" => ps.push(place(p, 81300, 72700))
      "J5" =>
        ps.push(
          place(p, trial.ax - 100, if trial.ay > 53000 { 66800 } else { 65000 }),
        )
      "C18" => ps.push(place(p, trial.ax - 8500, trial.ay + 6400))
      "R6" => ps.push(place(p, trial.ax + 8400, trial.ay + 6400))
      "R7" => ps.push(place(p, 110000, 38100))
      "R9" | "R10" | "R11" | "R12" =>
        ps.push(
          place(
            p,
            90400,
            43500 + 2500 * (try! (@string.parse_int(p.id[1:]) - 9)),
          ),
        )
      _ => ps.push(p)
    }
  }
  realtime(ps, true, trial)
  realtime(ps, false, trial)
  fabric(ps)
  radio(ps)
  supplies(ps)
  ps
}
