///|
/// Self-powered 5 V DRP. Only the attached source drives IO5 onto
/// VBUS. The sink senses the partner and cannot recharge IO5. This
/// function is an executable policy, not a driver for FUSB302B.
#derive(Eq)
priv enum TTRole {
  Reset
  Search
  Debounce(Int32)
  Source
  Sink
  Drain(Int32)
  Fault
}

///|
fn tt_tick(
  old : TTRole,
  ready : Bool,
  rd : Bool,
  rp : Bool,
  bus : Double,
  fault : Bool,
) -> TTRole {
  // One tick per ms. Ambiguous CC, lost I2C and explicit faults remove EN.
  if fault ||
    old == Fault ||
    (rd && rp) ||
    !bus.is_finite() ||
    bus < 0 ||
    bus > 5.5 {
    return Fault
  }
  if !ready {
    return Reset
  }
  match old {
    Source => if rd { Source } else { Drain(0) }
    Drain(ms) =>
      if bus <= 0.8 {
        Search
      } else if ms >= 649 {
        Fault
      } else {
        Drain(ms + 1)
      }
    _ =>
      if rp && bus >= 4.75 {
        Sink
      } else if !rd || bus > 0.8 {
        Search
      } else {
        match old {
          Debounce(n) => if n >= 119 { Source } else { Debounce(n + 1) }
          _ => Debounce(1)
        }
      }
  }
}

///|
/// Backward Euler for the two capacitor nodes, including C601.
/// Units V, kΩ, µF, ms. Positive leakage sources current onto VBUS.
/// There is no external partner after detach.
fn tt_decay(
  cap : Double,
  leak : Double,
  dt~ : Double = 0.05,
  temp~ : Bool = false,
) -> (Double, Double) raise {
  guard cap.is_finite() &&
    leak.is_finite() &&
    cap > 0 &&
    dt > 0 &&
    dt <= 650 &&
    leak >= 0 else {
    fail("Invalid release corner")
  }
  // Full-range screen adds 25 ppm/K × 100 K and X7R +15%.
  let factor = if temp { 1.0025 } else { 1.0 }
  let top = 1.0 / (36.036 * factor)
  let bottom = 1.0 / (54.054 * factor)
  let a = cap / dt
  let b = 0.0242 * (if temp { 1.15 } else { 1.0 }) / dt
  let det = (a + top) * (b + top + bottom) - top * top
  let mut v = 5.5
  let mut sense = 3.3
  let mut crossing = 0.0
  for i in 1..<=(650.0 / dt).to_int() {
    let first = a * v + leak / 1000.0
    let second = b * sense
    v = (first * (b + top + bottom) + top * second) / det
    sense = (second * (a + top) + top * first) / det
    if v <= 0.8 && crossing == 0 {
      crossing = i.to_double() * dt
    }
  }
  (crossing, v)
}

///|
#derive(ToJson)
priv struct TTControl {
  cap_uf : Double
  upper_uf : Double
  passive_k : Double
  leakage_budget_ua : Double
  low_v : Double
  high_v : Double
  sense_ms : Double
  decay_ms : Double
  residual_v : Double
  full_uf : Double
  full_ms : Double
  injected_ms : Double
  max_injection_ua : Double
  rd_ms : Int32
  measured : Bool
}

///|
fn tt_port(parts : Array[@t1.Part]) -> TTControl raise {
  fn check(id : String, value : String, nets : Array[String]) -> Unit raise {
    guard parts.filter(p => p.id == id) is [p] &&
      p.value == value &&
      p.fit != "DNP" &&
      p.pads.map(a => a.net) == nets else {
      fail("Type-C wiring " + id)
    }
  }
  let bus = "VBUS_TYPEC0"
  let detect = "USB2_OTG0_VBUSDET"
  check("R301", "2.2k", ["GND", "NetR101_2"])
  check("R303", "1K_1%", ["TYPEC0_PWREN", "NetR101_2"])
  check("R302", "4.7K", ["NetR102_1", "IO33"])
  check("R601", "36k 0.1%", [bus, detect])
  check("R315", "54k 0.1%", [detect, "GND"])
  check("C601", "22nF", ["GND", detect])
  check("U215", "SGM2594B", [bus, "GND", "NetR102_1", "NetR101_2", "IO5"])
  check("U216", "FUSB302BMPX", [
    "TYPEC0_CC2", bus, "IO33", "IO33", "TYPEC0_CC_INT", "I2C2_SCL", "I2C2_SDA", "GND",
    "GND", "TYPEC0_CC1", "TYPEC0_CC1", "IO5", "IO5", "TYPEC0_CC2", "GND",
  ])
  guard parts.any(p => p.id == "U215" && p.mpn == "SGM2594BXN5G/TR") &&
    parts.any(p => {
      p.id == "P4" && p.pads.any(a => a.id == "4" && a.net == "TYPEC0_PWREN")
    }) &&
    parts.filter(p => p.pads.any(a => a.net == "NetR101_2")).length() == 3 &&
    parts.filter(p => p.pads.any(a => a.net == bus)).length() == 8 &&
    parts.filter(p => p.id == "J33") is [j] &&
    j.mpn == "10163749-00022LF" else {
    fail("Unexpected VBUS or EN branch")
  }
  let expected = [
    [
      "GND", "TYPEC0_TX1_P", "TYPEC0_TX1_N", bus, "TYPEC0_CC1", "TYPEC0_OTG_P", "TYPEC0_OTG_N",
      "TYPEC0_AUX_P", bus, "USB3_OTG0_SSRX2_N", "USB3_OTG0_SSRX2_P", "GND",
    ],
    [
      "GND", "TYPEC0_TX2_P", "TYPEC0_TX2_N", bus, "TYPEC0_CC2", "TYPEC0_OTG_P", "TYPEC0_OTG_N",
      "TYPEC0_AUX_N", bus, "TYPEC0_RX1_N", "TYPEC0_RX1_P", "GND",
    ],
  ]
  guard j.pads.length() == 30 &&
    j.pads.filter(p => p.id.has_prefix("E") && p.net == "GND").length() == 4 else {
    fail("J33 shield")
  }
  for k, row in ["A", "B"] {
    for i in 1..<=12 {
      let sign = if row == "A" { 1 } else { -1 }
      let first = if row == "A" { 66370 } else { 71620 }
      let x = if row == "A" { 6838 } else { 5538 }
      guard j.pads.filter(p => p.id == row + i.to_string()) is [p] &&
        p.x == x &&
        p.y == first + sign * 500 * (i - 1) &&
        p.drill == 0 &&
        p.h == 300 &&
        p.w == (if p.id == "B12" { 790 } else { 950 }) &&
        p.net == expected[k][i - 1] else {
        fail("J33 pin field")
      }
    }
  }
  guard j.pads.filter(p => p.drill > 0).map(p => (p.x, p.y)) ==
    [
      (4863, 65600),
      (4863, 72400),
      (6213, 64680),
      (6213, 73320),
      (1662, 64680),
      (1662, 73320),
    ] else {
    fail("J33 hold downs")
  }
  let mut cap = 0.0
  for p in parts {
    if p.id.has_prefix("C") && p.fit != "DNP" && p.pads.any(a => a.net == bus) {
      guard p.pads.any(a => a.net == "GND") else {
        fail("Unexpected VBUS coupling")
      }
      cap += match (p.id, p.value) {
        ("C279" | "C280", "1uF") => 1.0
        ("C281", "100nF") => 0.1
        _ => fail("Unexpected DRP capacitance")
      }
    }
  }
  guard cap == 2.1 else { fail("Missing DRP bypass") }
  let upper = cap * 1.1 + 0.1
  let (decay, residual) = tt_decay(upper, 3)
  let full = cap * 1.1 * 1.15 + 0.1
  let (stable, _) = tt_decay(full, 2, temp=true)
  let (adverse, _) = tt_decay(full, 3, temp=true)
  let mut lo = 0
  let mut hi = 8000
  while hi - lo > 1 {
    let n = (lo + hi) / 2
    let (time, _) = tt_decay(full, n.to_double() / 1000, temp=true)
    if time > 0 && time + 30 <= 650 {
      lo = n
    } else {
      hi = n
    }
  }
  // Boot leakage budget 100 µA. Driven high at 2.4 V. Use 1% corners
  // and include the switch's typical 1.2 MΩ EN pull-down when high.
  let low = 0.1 * 2.222
  let load = 1.0 / (1.0 / 2.178 + 1.0 / 1200)
  let high = 2.4 * load / (1.01 + load)
  let mut state = Reset
  for _ in 0..<120 {
    state = tt_tick(state, true, true, false, 0, false)
  }
  let passive = 90.0 * 0.999 * 0.9975
  guard state == Source &&
    tt_tick(state, true, false, false, 5, false) == Drain(0) &&
    low < 0.3 &&
    high > 1.2 &&
    full < 10 &&
    passive > 72.4 &&
    adverse > 0 &&
    adverse + 30 < 650 &&
    stable > 0 &&
    stable + 30 < 650 &&
    decay > 0 &&
    decay + 30 < 650 else {
    fail("DRP timing or EN")
  }
  {
    cap_uf: cap,
    upper_uf: upper,
    passive_k: passive,
    leakage_budget_ua: 5000.0 / 72.4 - 5000.0 / passive,
    low_v: low,
    high_v: high,
    sense_ms: 21.6 * 0.022,
    decay_ms: decay,
    residual_v: residual,
    full_uf: full,
    full_ms: stable,
    injected_ms: adverse,
    max_injection_ua: lo.to_double() / 1000,
    rd_ms: 120,
    measured: false,
  }
}
