///|
/// Geometry hypotheses at an empty site. A pad and a conditional package
/// function coexist here without adding a component to the inventory.
#derive(Eq, Debug, ToJson)
pub(all) struct FitPin {
  land : String
  number : String
  signal : String
}

///|
#derive(Eq, Debug, ToJson)
pub(all) struct SwitchCheck {
  signal : String
  land : String
  area : String
  target_px : (Int32, Int32)
}

///|
#derive(Eq, Debug, ToJson)
pub(all) struct Fit {
  corner : String
  pins : Array[FitPin]
  checks : Array[SwitchCheck]
  rms_px : Int32
}

///|
#derive(Eq, Debug, ToJson)
pub(all) struct FitGroup {
  name : String
  numbers : Array[String]
  check : String
}

///|
/// Function groups for a hypothetical device, never a set of connected pads.
pub let f3_groups : Array[FitGroup] = [
  {
    name: "Control and reset",
    numbers: ["23", "24", "33", "34", "16", "32"],
    check: "Check SDA and SCL separately for pull-ups. Reset and IRQ are open-drain outputs. U4 is an alternative to H6. Its I2C1 clock options include 42 and 45, data 43 and 46. Controller and logic level unknown.",
  },
  {
    name: "Reference returns",
    numbers: ["EP", "3", "10", "20", "27"],
    check: "Compare the exposed pad with four ground sites. A mismatch challenges this orientation or part. A match alone cannot identify it.",
  },
  {
    name: "Buck inputs and feedback",
    numbers: ["30", "13", "14", "47", "48", "25", "29", "15", "46", "21"],
    check: "Separate each VP input from its switch pad and downstream sense point. FB1 may have a divider. Output voltage and destination are unknown.",
  },
  {
    name: "LDO inputs and outputs",
    numbers: [
      "41", "42", "40", "38", "18", "22", "19", "6", "4", "5", "7", "37",
    ],
    check: "INL1 supplies OUT5–7, INL2 supplies OUT8–9 and INL3 supplies OUT10–12. OUT13 is separate. Look for individual bypass capacitors.",
  },
]

///|
// Rev 13 pp. 4–6, pin order from above. The silicon options differ in
// their defaults. Identical function names are not continuity evidence.
let act_functions : Array[String] = [
  "SW3", "SW3", "GP3", "OUT10", "OUT11", "INL3", "OUT12", "VSELR2", "nPBSTAT", "GP2",
  "SW2", "SW2", "VP2", "VP2", "OUT2", "PWREN", "REFBP", "INL2", "OUT9", "GA", "OUT4",
  "OUT8", "SDA", "SCL", "VP4", "SW4", "GP14", "SW1", "FB1", "VP1", "nPBIN", "PWRHLD",
  "nRSTO", "nIRQ", "GPIO6", "GPIO5", "OUT13", "OUT7", "GPIO4", "OUT6", "INL1", "OUT5",
  "GPIO3", "GPIO2", "GPIO1", "OUT3", "VP3", "VP3",
]

///|
fn fit_f3(turn : Int32) -> Fit {
  let lands = pads(part("F3").unwrap())
  let pins : Array[FitPin] = []
  for i, signal in act_functions {
    let side = (i / 12 + 4 - turn) % 4
    let idx = if side < 2 { i % 12 + 1 } else { 12 - i % 12 }
    let land = ["W", "S", "E", "N"][side] + idx.to_string()
    pins.push({ land, number: (i + 1).to_string(), signal, })
  }
  pins.push({ land: "centre", number: "EP", signal: "EP / GND", })
  // Compare four switch centroids to four distinct nearby shapes. No
  // inductance, population, routing or switch identity is assumed.
  let targets = [
    ("west upper", 87, 1022),
    ("west lower", 87, 1065),
    ("U28", 275, 1010),
    ("U29", 272, 1098),
  ]
  let groups = [
    ("SW1", [28]),
    ("SW2", [11, 12]),
    ("SW3", [1, 2]),
    ("SW4", [26]),
  ]
  let centers = groups.map(g => {
    let pts = g.1.map(num => lands.filter(p => p.id == pins[num - 1].land)[0])
    let last = pts[pts.length() - 1]
    (pts[0].x + last.x, pts[0].y + last.y)
  })
  let mut best = 10000000
  let mut pick : Array[Int32] = []
  for a in 0..<4 {
    for b in 0..<4 {
      if b == a {
        continue
      }
      for c in 0..<4 {
        if c == a || c == b {
          continue
        }
        let order = [a, b, c, 6 - a - b - c]
        let mut score = 0
        for j, k in order {
          let (_, x, y) = targets[k]
          let dx = centers[j].0 - 2 * x
          let dy = centers[j].1 - 2 * y
          score += dx * dx + dy * dy
        }
        if score < best {
          best = score
          pick = order
        }
      }
    }
  }
  let checks : Array[SwitchCheck] = Array::makei(4, i => {
    let (area, x, y) = targets[pick[i]]
    let (signal, numbers) = groups[i]
    {
      signal,
      land: numbers.map(num => pins[num - 1].land).join("+"),
      area,
      target_px: (x, y),
    }
  })
  {
    corner: ["NW", "NE", "SE", "SW"][turn],
    pins,
    checks,
    rms_px: (best.to_double().sqrt() / 4.0 + 0.5).to_int(),
  }
}

///|
/// Four mutually exclusive overlays. Fit uses distances in rear-photo pixels.
pub let f3_fits : Array[Fit] = Array::makei(4, fit_f3)

///|
/// Convert a local contact to an optional *reference* pin under a chosen
/// rotation. The study never exposes these as F3 device terminals.
///
/// ```mbt check
/// test {
///   assert_eq(@pp002111.f3_lookup("NW", "S11").unwrap().signal, "SDA")
/// }
/// ```
pub fn f3_lookup(corner : String, land : String) -> FitPin? {
  for fit in f3_fits {
    if fit.corner == corner {
      for p in fit.pins {
        if p.land == land {
          return Some(p)
        }
      }
    }
  }
  None
}
