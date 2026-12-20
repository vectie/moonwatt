///|
#derive(Eq, ToJson)
pub(all) struct RailBudget {
  aux : Double
  rt : Double
  logic : Double
  switched : Double
  input_w : Double
  losses_w : Double
  within : Bool
}

///|
/// DC allocation in mA. A common efficiency is applied once per buck.
/// J1 is separate from the switch. RT5 direct includes U5 and VIO.
pub fn budget_d(a : Array[Int32], fp10_v~ : Double = 1) -> RailBudget? {
  guard a.length() == 11 &&
    fp10_v > 0 &&
    fp10_v.is_finite() &&
    a.all(v => v >= 0 && v <= 20000) &&
    a[10] > 0 &&
    a[10] <= 100 else {
    return None
  }
  let b = a.map(i => i.to_double())
  let eff = b[10] / 100
  let logic = b[1] * 2 + b[2] + b[3]
  let rt = 6.0 * b[4] + b[5] + 3.3 * logic / (5.0 * eff)
  let aux = b[6] + (fp10_v * b[7] + 1.8 * b[8] + 3.3 * b[9]) / (5.0 * eff)
  let switched = (rt + aux) * 5 / (12.0 * eff)
  let input_w = (b[0] + switched) * 0.012
  let losses_w = switched * 0.012 -
    (
      3.3 * logic +
      5.0 * (6.0 * b[4] + b[5] + b[6]) +
      fp10_v * b[7] +
      1.8 * b[8] +
      3.3 * b[9]
    ) /
    1000
  let within = b[0] <= 3000 &&
    b[6] <= 900 &&
    [rt, aux, switched, logic, b[7], b[8], b[9]].all(v => v <= 2000)
  Some({ aux, rt, logic, switched, input_w, losses_w, within, })
}

///|
/// Nearest same-net shunt land in XY for every bank supply pin.
/// Deliberately exclude feedback dividers, series caps and DNP.
pub fn bypass_spans(
  ps : Array[@t1.Part],
  id : String,
  review~ : Bool = false,
) -> Array[(String, String, Double)] {
  guard ps.iter().find_first(p => p.id == id) is Some(chip) else { return [] }
  let spans = []
  for a in chip.pads {
    if !["FP10", "FP18", "FP33", "LOGIC33", "RF33", "VDD_SPI", "RT5", "AUX5"].contains(
        a.net,
      ) {
      continue
    }
    let mut best = 1000.0
    let mut cap = ""
    for c in ps {
      if !c.id.has_prefix("C") ||
        (c.fit != "FIT" && !(review && c.fit == "HOLD")) ||
        c.pads.length() != 2 ||
        c.pads[0].net != a.net ||
        c.pads[1].net != "GND" {
        continue
      }
      let v = distance(a.x, a.y, c.pads[0].x, c.pads[0].y)
      if v < best {
        best = v
        cap = c.id
      }
    }
    spans.push((a.id, cap, best))
  }
  spans
}
