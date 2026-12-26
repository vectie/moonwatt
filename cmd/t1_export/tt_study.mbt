///|
/// Independent datasheet and copper comparisons. 110 mΩ is a
/// temperature bound at 200 mA, extrapolated to load for screening.
/// At nominal load retain R's 0.004/K slope as a sensitivity assumption.
fn tt_heat(
  m : RModel,
  amp : Double,
  air : Double,
  pins : Array[Double],
  hot~ : Bool = false,
  cooling~ : Double = 1.0,
  shell_path_kw~ : Double = 0.0,
) -> RLoop raise {
  rr_loop(
    m,
    amp,
    air,
    pins,
    ron=if hot { 110 } else { 66 },
    fixed=hot,
    package_rth=(190, 46.2),
    thermal_scale=cooling,
    shell_path_kw~,
  )
}

///|
fn tt_s_heat(
  m : RModel,
  amp : Double,
  air : Double,
  pins : Array[Double],
  hot~ : Bool = false,
) -> RLoop raise {
  rr_loop(
    m,
    amp,
    air,
    pins,
    ron=if hot { 105 } else { 70 },
    switching=true,
    fixed=hot,
  )
}

///|
/// Independently perturb every power contact, including simultaneous
/// mismatches. These are sampled corners, not guarantees between them.
fn tt_corners(m : RModel, hi : Double) -> Json raise {
  let mut supply = 0.0
  let mut ground = 0.0
  let mut pin = 0.0
  let mut worst = 0
  let mut linked_hot = 0.0
  let mut linked_tj = 0.0
  let mut fallback_hot = 0.0
  let mut linked_drop = 0.0
  let mut b9_floor = 1000.0
  let mut linked_pin = 0.0
  for mask in 0..<256 {
    let rc = Array::makei(8, i => if (mask & (1 << i)) == 0 { 10.0 } else { hi })
    let v = tt_heat(m, 1, 25, rc)
    let full = tt_heat(m, 1.5, 50, rc, hot=true, cooling=1.2, shell_path_kw=100)
    let limited = tt_heat(m, 0.9, 50, rc, hot=true, cooling=1.2)
    for k in 2..<11 {
      linked_hot = linked_hot.max(50 + full.rise_k[k])
      fallback_hot = fallback_hot.max(50 + limited.rise_k[k])
    }
    linked_tj = linked_tj.max(50 + full.rise_k[1])
    linked_drop = linked_drop.max(full.mv.fold(init=0.0, (x, y) => x + y))
    for amp in full.supply + full.ground {
      linked_pin = linked_pin.max(amp * 1000)
    }
    b9_floor = b9_floor.min(v.supply[3] * 1000)
    if v.spread_ma > supply {
      supply = v.spread_ma
      worst = mask
    }
    ground = ground.max(ss_span(v))
    for amps in v.supply + v.ground {
      pin = pin.max(amps * 1000)
    }
  }
  {
    "high": hi,
    "supply": supply,
    "ground": ground,
    "pin": pin,
    "mask": worst,
    "linked_hot": linked_hot,
    "linked_tj": linked_tj,
    "linked_pin": linked_pin,
    "linked_drop": linked_drop,
    "fallback_hot": fallback_hot,
    "b9_floor": b9_floor,
  }
}

///|
fn tt_report(
  prior : Geometry,
  g : Geometry,
  parent : String,
  prefix : String,
) -> Json raise {
  let control = tt_port(g.parts)
  let x = rr_model(prior, parent, 25)
  let y = rr_model(g, prefix, 25)
  let a = rr_model(prior, parent, 40)
  let b = rr_model(g, prefix, 40)
  let equal = Array::make(8, 10.0)
  let high = Array::make(8, 20.0)
  let rows : Array[Json] = []
  fn run(
    amp : Double,
    air : Double,
    pins : Array[Double],
    hot : Bool,
  ) -> Unit raise {
    let prev = tt_s_heat(x, amp, air, pins, hot~)
    let now = tt_heat(y, amp, air, pins, hot~)
    guard now.ambient_c + now.rise_k[1] < 125 &&
      now.spread_ma <= prev.spread_ma &&
      (
        hot ||
        now.mv.fold(init=0.0, (s, v) => s + v) <
        prev.mv.fold(init=0.0, (s, v) => s + v)
      ) else {
      fail(
        "T load " +
        @json.to_json([prev.spread_ma, now.spread_ma, now.rise_k[1]]).stringify(),
      )
    }
    rows.push({ "prior": prev, "now": now, "ron": if hot { 110 } else { 66 } })
  }
  run(1, 25, equal, false)
  run(0.5, 25, equal, false)
  run(1.5, 25, equal, false)
  run(1.5, 50, equal, false)
  run(1, 25, high, false)
  run(1, 25, equal, true)
  for i in 0..<8 {
    let pins = equal.copy()
    pins[i] = 20
    run(1, 25, pins, false)
  }
  run(1.5, 50, high, true)
  let sweep : Array[Json] = []
  for k, pair in [(x, y), (a, b)] {
    let (s, t) = pair
    for r in [10.0, 12, 15, 20, 25, 30, 40, 50] {
      let pins = equal.copy()
      pins[3] = r
      let prev = tt_s_heat(s, 1, 25, pins)
      let now = tt_heat(t, 1, 25, pins)
      if r == 20 || r == 10 {
        guard now.spread_ma < prev.spread_ma else {
          fail("B9 sharing @ grid " + k.to_string())
        }
      }
      sweep.push({
        "pitch_um": if k == 0 {
          25
        } else {
          40
        },
        "b9_mohm": r,
        "b9_ma": [prev.supply[3] * 1000, now.supply[3] * 1000],
        "spread_ma": [prev.spread_ma, now.spread_ma],
        "ground_ma": [ss_span(prev), ss_span(now)],
      })
    }
  }
  let coarse = [tt_s_heat(a, 1, 25, equal), tt_heat(b, 1, 25, equal)]
  let corners = []
  for upper in [12.0, 20, 40, 50] {
    corners.push(tt_corners(y, upper))
  }
  let stress : Array[Json] = []
  for rc in [10.0, 20, 40, 50] {
    let pins = Array::make(8, rc)
    let hot = tt_heat(y, 1.5, 50, pins, hot=true)
    let poor = tt_heat(y, 1.5, 50, pins, hot=true, cooling=1.2)
    let mut lo = 0
    let mut hi = 1501
    while hi - lo > 1 {
      let mid = (hi + lo) / 2
      let h = tt_heat(
        y,
        mid.to_double() / 1000,
        50,
        pins,
        hot=true,
        cooling=1.2,
      )
      if h.rise_k[1] < 75 &&
        h.rise_k[2] < 35 &&
        h.rise_k[3:].to_owned().all(v => v < 35) {
        lo = mid
      } else {
        hi = mid
      }
    }
    // Additional link to a cool chassis, including all interfaces.
    // Retain the unassisted corner and solve the weakest acceptable link.
    fn link(kw : Double) -> RLoop raise {
      tt_heat(y, 1.5, 50, pins, hot=true, cooling=1.2, shell_path_kw=kw)
    }
    let linked = link(100)
    let mut pass = 0
    let mut stop = 1001
    while stop - pass > 1 {
      let k = (pass + stop) / 2
      let v = link(k.to_double())
      if v.rise_k[1] < 75 && v.rise_k[2:].to_owned().all(t => t < 35) {
        pass = k
      } else {
        stop = k
      }
    }
    stress.push({
      "sink_junction": 50.0 + linked.rise_k[1],
      "sink_hottest": 50.0 +
      linked.rise_k[2:].to_owned().fold(init=0.0, (x, t) => x.max(t)),
      "max_kw": pass,
      "rc": rc,
      "junction": 50.0 + hot.rise_k[1],
      "shell": 50.0 + hot.rise_k[2],
      "weak": 50.0 + poor.rise_k[1],
      "screen_ma": lo,
    })
  }
  {
    "cases": rows,
    "coarse": @json.to_json(coarse),
    "measured": false,
    "pg0": rr_pg0(g.parts),
    "dual_study": {
      "supply_matrix": @json.to_json(y.vbus),
      "ground_matrix": @json.to_json(y.gnd),
      "control": control,
      "sweep": sweep,
      "corners": corners,
      "stress": stress,
    },
  }
}
