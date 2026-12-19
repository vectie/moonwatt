///|
/// Routed centreline only. Does not impute plane length, barrel depth
/// or propagation delay inside modules.
pub fn length(t : @t1.Track) -> Double {
  distance(t.x, t.y, t.u, t.v)
}

///|
pub fn distance(x : Int32, y : Int32, u : Int32, v : Int32) -> Double {
  let a = (x - u).to_double()
  let b = (y - v).to_double()
  (a * a + b * b).sqrt() / 1000
}

///|
pub fn is_signal(net : String) -> Bool {
  ![
    "GND", "CTRL_IN", "CTRL12", "SOM12", "AUX5", "RT5", "VIO", "A33", "B33", "HOST33",
    "FP10", "FP18", "FP33", "LOGIC33", "RF33", "VDD_SPI", "SW0", "SW1", "SW2", "SW3",
    "FPGA5", "FPGA_FEED", "RADIO5", "VBUS",
  ].contains(net)
}

///|
/// Distance to the closest through-ground barrel, including PTH lands.
pub fn nearest_ground(
  t : @t1.Track,
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
) -> (Int32, Int32, Double)? {
  let mut best = 1.0e6
  let mut point = None
  fn consider(x : Int32, y : Int32) {
    let gap = distance(x, y, t.x, t.y)
    if gap < best {
      best = gap
      point = Some((x, y, gap))
    }
  }
  for v in ts {
    if v.layer == "via" && v.net == "GND" {
      consider(v.x, v.y)
    }
  }
  for p in ps {
    for a in p.pads {
      if a.net == "GND" && a.drill > 0 {
        consider(a.x, a.y)
      }
    }
  }
  point
}

///|
pub fn reference_gap(
  t : @t1.Track,
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
) -> Double? {
  nearest_ground(t, ps, ts).map(a => a.2)
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Metrics {
  area : Int32
  total : Double
  vias : Int32
  transitions : Int32
  largest_gap : Double
  remote : Int32
  can_io : Double
  power : Double
  decoupling : Double
  slew : Double
}

///|
/// Pin-to-capacitor distances on the same rail. Sum over twelve bypass
/// pairs, six VCC and six VIO. This is not a PDN impedance estimate.
pub fn measure(
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
  w : Int32,
  h : Int32,
) -> Metrics {
  let mut total = 0.0
  let mut vias = 0
  let mut can_io = 0.0
  let mut power = 0.0
  let mut decoupling = 0.0
  let mut slew = 0.0
  let mut transitions = 0
  let mut remote = 0
  let mut largest_gap = 0.0
  for t in ts {
    if t.layer == "via" {
      vias += 1
      if is_signal(t.net) {
        transitions += 1
        let gap = reference_gap(t, ps, ts).unwrap()
        largest_gap = largest_gap.max(gap)
        if gap > 2.5 {
          remote += 1
        }
      }
      continue
    }
    let l = length(t)
    total += l
    if t.net == "SLEW" {
      slew += l
    }
    if !is_signal(t.net) && t.net != "GND" {
      power += l
    }
    if (
        t.net.length() == 3 &&
        (t.net.has_prefix("RX") || t.net.has_prefix("TX"))
      ) ||
      t.net.has_prefix("STB") {
      can_io += l
    }
  }
  for i in 0..<6 {
    let u = ps.iter().find_first(p => p.id == "U\{10+i}").unwrap()
    for k in 0..<2 {
      let c = ps.iter().find_first(p => p.id == "C\{30+i*2+k}").unwrap()
      let pin = u.pads[2 + 2 * k]
      let land = c.pads[0]
      decoupling += distance(pin.x, pin.y, land.x, land.y)
    }
  }
  {
    area: w / 1000 * (h / 1000),
    total,
    vias,
    transitions,
    largest_gap,
    remote,
    can_io,
    power,
    decoupling,
    slew,
  }
}

///|
/// Deterministic trade-off in equivalent mm. Re-rank routed candidates
/// without pretending the rule is a calibrated signal integrity model.
pub fn rank(m : Metrics, objective : String) -> Double {
  match objective {
    "can" => m.can_io
    "supply" => m.power
    "length" => m.total
    _ =>
      m.total +
      m.vias.to_double() * 3 +
      m.remote.to_double() * 50 +
      m.area.to_double() * 0.10 +
      m.power +
      m.decoupling * 2
  }
}
