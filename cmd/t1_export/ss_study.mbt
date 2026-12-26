///|
fn ss_span(r : RLoop) -> Double {
  1000.0 *
  (
    r.ground.fold(init=0.0, (s, x) => s.max(x)) -
    r.ground.fold(init=r.amps, (s, x) => s.min(x))
  )
}

///|
/// Hold the connector and load fixed. Separate the effect of artwork
/// from the change in device. The 105 mΩ value is a bound across Tj,
/// not a room-temperature sample to temperature-correct a second time.
fn ss_study(r : RModel, s : RModel, rc : RModel, sc : RModel) -> Json raise {
  let equal = Array::make(8, 10.0)
  let high = Array::make(8, 20.0)
  let sweep : Array[Json] = []
  for k, pair in [(r, s), (rc, sc)] {
    let (x, y) = pair
    let a = rr_loop(x, 1, 25, equal)
    let b = rr_loop(y, 1, 25, equal, switching=true, ron=70)
    guard ss_span(b) < ss_span(a) && ss_span(b) < 72.165 else {
      fail("Ground sharing regression")
    }
    for value in [10.0, 12.0, 15.0, 20.0, 25.0, 30.0, 40.0] {
      let contact = equal.copy()
      contact[3] = value
      let before = rr_loop(x, 1, 25, contact)
      let after = rr_loop(y, 1, 25, contact, switching=true, ron=70)
      if value == 20 {
        guard after.spread_ma < before.spread_ma else {
          fail("B9 contact regression")
        }
      }
      sweep.push({
        "pitch_um": if k == 0 {
          25
        } else {
          40
        },
        "b9_mohm": value,
        "b9_ma": [1000.0 * before.supply[3], 1000.0 * after.supply[3]],
        "spread_ma": [before.spread_ma, after.spread_ma],
        "ground_ma": [ss_span(before), ss_span(after)],
      })
    }
  }
  let same = rr_loop(s, 1, 25, equal)
  let fit = rr_loop(r, 1, 25, equal, switching=true, ron=70)
  let hot = rr_loop(s, 1.5, 50, high, switching=true, fixed=true, ron=105)
  let no_discharge = rr_loop(
    s,
    1.5,
    50,
    high,
    fixed=true,
    ron=121,
    package_rth=(220.4, 46.9),
    board_only=true,
  )
  let stressed = rr_loop(
    s,
    1.5,
    50,
    high,
    switching=true,
    fixed=true,
    ron=105,
    thermal_scale=1.2,
  )
  guard hot.rise_k[1] < 75 && stressed.rise_k[1] > hot.rise_k[1] else {
    fail("Package thermal check")
  }
  {
    "mpn": "TPS2069EDBVR",
    "theta_ja": 184.6,
    "theta_jb": 59.9,
    "nominal_mohm": 70,
    "hot_bound_mohm": 105,
    "limit_c": 125,
    "hot_margin_k": 75.0 - hot.rise_k[1],
    "sweep": sweep,
    "s_copper_r_switch": same,
    "r_copper_s_switch": fit,
    "thermal_120": stressed,
    "tps2069c_2_board_only": no_discharge,
  }
}

///|
/// Nominal direct capacitance. Do not infer biased capacitance, USB role
/// or the off-state impedance of the assembled port from this inventory.
fn ss_bulk(parts : Array[@t1.Part]) -> Double raise {
  let cs = parts.filter(p => {
    p.id.has_prefix("C") &&
    p.fit != "DNP" &&
    p.pads.any(a => a.net == "VBUS_TYPEC0")
  })
  guard cs.map(p => p.id) == ["C279", "C280", "C281"] &&
    cs.all(p => p.pads.any(a => a.net == "GND")) else {
    fail("J33 capacitor topology")
  }
  let mut total = 0.0
  for p in cs {
    total += match p.value {
      "22uF" => 22.0
      "100nF" => 0.1
      _ => fail("Unexpected J33 bypass value")
    }
  }
  total
}
