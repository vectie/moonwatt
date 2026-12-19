///|
let scope_rails : Array[String] = [
  "VCC12V_DCIN", "VCC_5V", "VCC_3V3", "VCC_1V8",
]

///|
#derive(Eq)
struct Dial {
  id : String
  label : String
  unit : String
  value : Double
  low : Double
  high : Double
  bank : String
}

///|
fn dial(
  id : String,
  label : String,
  unit : String,
  value : Double,
  low : Double,
  high : Double,
  bank~ : String = "",
) -> Dial {
  { id, label, unit, value, low, high, bank, }
}

///|
fn scope_round(x : Double) -> Double {
  (x * 1.0e6).round() / 1.0e6
}

///|
/// Shunts are selected by both ends of each actual pad pair. The feedback
/// capacitor and the bootstrap capacitor must never be counted as bypasses.
fn elf_dials() -> Array[Dial] {
  let parts : Array[Dial] = []
  for
    (id, label) in [
      ("L1", "U3 output"),
      ("L2", "U4 output"),
      ("R21", "U3 SW → FB"),
      ("R22", "5 V → FB"),
      ("R24", "U3 FB → GND"),
      ("C16", "5 V → FB"),
      ("R29", "3V3 → FB"),
      ("R32", "U4 FB → GND"),
    ] {
    let c = @lab.hardware_component(id).unwrap()
    let name = id + " · " + label
    if c.kind == "inductor" {
      let u = try! @string.parse_double(c.value.split("uH").to_array()[0])
      parts.push(dial(id, name, "µH", u, 0.2, 22))
    } else {
      let n = @lab.electrical_value(c.value, c.kind).unwrap()
      if c.kind == "resistor" {
        parts.push(dial(id, name, "kΩ", scope_round(n * 0.001), 1, 10000))
      } else {
        parts.push(dial(id, name, "pF", scope_round(n * 1.0e12), 0, 1000))
      }
    }
  }
  for rail in scope_rails {
    for c in @lab.elf_components() {
      guard c.kind == "capacitor" &&
        c.pins.length() == 2 &&
        c.pins.any(p => p.net == rail) &&
        c.pins.any(p => p.net == "GND") &&
        @lab.electrical_value(c.value, c.kind) is Some(f) else {
        continue
      }
      parts.push(
        dial(
          c.id,
          c.id + " · " + rail,
          "µF",
          scope_round(f * 1.0e6),
          0,
          470,
          bank=rail,
        ),
      )
    }
  }
  parts
}

///|
fn scope_parts(mode : String) -> Array[Dial] {
  let parts = if mode == "elf" {
    elf_dials() +
    [
      dial("vin", "P5 supply", "V", 12, 8, 15),
      dial("source", "Supply resistance", "mΩ", 60, 1, 400),
      dial("dcr1", "L1 DCR", "mΩ", 20, 1, 180),
      dial("dcr2", "L2 DCR", "mΩ", 16, 1, 180),
      dial("hs3", "U3 high Rds(on)", "mΩ", 38, 1, 180),
      dial("ls3", "U3 low Rds(on)", "mΩ", 15, 1, 180),
      dial("hs4", "U4 high Rds(on)", "mΩ", 22, 1, 180),
      dial("ls4", "U4 low Rds(on)", "mΩ", 14, 1, 180),
      dial("pass", "U1 pass resistance", "mΩ", 500, 100, 5000),
    ]
  } else {
    [
      dial("vin", "Input", "V", 5, 1, 12),
      dial("L", "Inductor", "µH", 10, 2, 47),
      dial(
        "C",
        "Output capacitor",
        "µF",
        if mode == "rlc" {
          10
        } else {
          47
        },
        1,
        470,
      ),
      dial("ron", "MOSFET Rds(on)", "mΩ", 30, 1, 500),
      dial("dcr", "Inductor DCR", "mΩ", 40, 1, 500),
      dial("vf", "Diode knee", "V", 0.4, 0.1, 1.2),
    ]
  }
  parts.push(dial("esr", "ESR per shunt capacitor", "mΩ", 5, 0, 100))
  parts.push(dial("esl", "ESL per shunt capacitor", "nH", 0.4, 0, 10))
  if mode == "boost" {
    parts.push(dial("ref", "Reference", "V", 1, 0.5, 2))
    parts.push(dial("top", "Upper divider", "kΩ", 80, 1, 300))
    parts.push(dial("bottom", "Lower divider", "kΩ", 10, 1, 100))
  }
  if mode == "rlc" {
    parts.push(dial("gate", "Gate drive", "V", 5, 0, 10))
  }
  parts
}

///|
fn scope_loads(mode : String, target : Int32) -> Array[Dial] {
  let ds = match mode {
    "rail" =>
      [
        dial("base", "Idle", "A", [0.04, 0.00001, 0.25, 0.08][target], 0, 10),
        dial(
          "pulse",
          "During pulse",
          "A",
          [0.15, 0.00005, 0.65, 0.32][target],
          0,
          10,
        ),
        dial("edge", "Rise / fall", "µs", 1, 0.05, 50),
      ]
    "elf" =>
      [
        dial("base12", "P3 load", "A", 0.5, 0, 4),
        dial("base5", "5 V load", "A", 1, 0, 5),
        dial("base33", "3.3 V load", "A", 0.8, 0, 4),
        dial("base18", "1.8 V load", "A", 0.08, 0, 0.5),
        dial(
          "pulse",
          "During pulse",
          "A",
          [1.8, 2.5, 2.0, 0.25][target],
          0,
          [4.0, 5.0, 4.0, 0.5][target],
        ),
      ]
    "boost" =>
      [
        dial("base", "Idle", "A", 0.35, 0.05, 1.5),
        dial("pulse", "During pulse", "A", 0.8, 0.05, 1.5),
      ]
    _ => [dial("R", "Load", "Ω", 5, 0.5, 100)]
  }
  ds +
  [
    dial("start", "Start", "µs", 40, 1, 170),
    dial("width", "Width", "µs", 80, 1, 175),
  ]
}

///|
fn scope_values(
  dials : Array[Dial],
  edits : Map[String, String],
  target : Int32,
) -> Map[String, Double] raise {
  let values : Map[String, Double] = { "target": target.to_double() }
  for d in dials {
    let message = "\{d.label} needs \{d.low}–\{d.high} \{d.unit}."
    let x = if edits.get(d.id) is Some(raw) {
      @string.parse_double(raw.trim()) catch {
        _ => raise @power.Invalid(message)
      }
    } else {
      d.value
    }
    if !x.is_finite() || x < d.low || x > d.high {
      raise @power.Invalid(message)
    }
    if d.bank == "" {
      values[d.id] = x
    } else {
      values[d.bank + "/" + d.id] = x
    }
  }
  values
}
