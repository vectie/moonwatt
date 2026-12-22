///|
/// All objective coordinates are costs. Gains enter as negative costs.
/// A missing constraint or a partial vector cannot join the frontier.
#derive(ToJson)
struct OptionPoint {
  name : String
  costs : Array[Double]
  constraints : Array[Bool?]
}

///|
fn OptionPoint::admissible(
  self : OptionPoint,
  axes : Int32,
  required : Int32,
) -> Bool {
  axes > 0 &&
  self.costs.length() == axes &&
  self.costs.all(x => x.abs() < 1.0e100) &&
  required > 0 &&
  self.constraints.length() == required &&
  self.constraints.all(c => c == Some(true))
}

///|
fn better_vector(a : Array[Double], b : Array[Double]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  let mut strict = false
  for i, v in a {
    if !(v <= b[i]) {
      return false
    }
    if v < b[i] {
      strict = true
    }
  }
  strict
}

///|
fn frontier(
  points : Array[OptionPoint],
  axes : Int32,
  required~ : Int32 = 1,
) -> Array[OptionPoint] {
  let viable = points.filter(p => p.admissible(axes, required))
  viable.filter(p => !viable.any(q => better_vector(q.costs, p.costs)))
}

///|
/// Same 0805 envelope and model parameters already used for CP01 / Rev P.
/// No evidence of production qualification is inferred from the substitution.
fn bank_option(p : @power.Pdn, uf : Int32, dense : Bool) -> @power.Pdn {
  {
    ..p,
    branches: p.branches.map(b => {
      if b.id == "CFB0" {
        {
          ..b,
          uf: match uf {
            47 => 32.0
            22 => 16.0
            _ => 8.5
          },
        }
      } else if dense && (b.id == "CF05" || b.id == "CF06") {
        { ..b, uf: 6, esr: 6, esl: 0.4, }
      } else {
        b
      }
    }),
  }
}

///|
fn bank_search(prefix : String) -> Json raise {
  let r = k_router(i_baseline(prefix))
  let base = q_model(r, l_sheet(r, prefix, 100))
  let points : Array[OptionPoint] = []
  let records : Array[Json] = []
  for uf in [10, 22, 47] {
    for dense in [false, true] {
      let model = bank_option(base, uf, dense)
      let cases = [0.5, 0.4, 0.35].map(f => power_corner(model, f))
      let costs = []
      let mut valid = true
      for i, c in cases {
        guard c
          is {
            "margin_mv": Number(m, ..),
            "phase_deg": Number(pm, ..),
            "loop_masks_outside": Number(l, ..),
            "voltage_masks_outside": Number(v, ..),
            ..
          } else {
          fail("Missing voltage or loop evidence")
        }
        costs.push(-m)
        costs.push(-pm)
        if i == 0 && (l != 0 || v != 0) {
          valid = false
        }
      }
      costs.push(uf.to_double() + (if dense { 20.0 } else { 6.9 }))
      let name = uf.to_string() + (if dense { "+dense" } else { "+stock" })
      points.push({ name, costs, constraints: [Some(valid)], })
      records.push({ "name": name, "cases": cases })
      println(records.last().unwrap().stringify())
    }
  }
  {
    "axes": [
      "-margin50", "-phase50", "-margin40", "-phase40", "-margin35", "-phase35",
      "nominal_changed_bank_uF",
    ],
    "points": points,
    "front": frontier(points, 7),
    "cases": records,
    "source": review_hash(prefix + "json"),
    "copper": review_hash(prefix + "copper.json"),
  }
}
