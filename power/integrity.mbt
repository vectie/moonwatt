///|
/// The transient and small-signal solves share precisely these series branches.
/// span is projected pad separation (both legs), never extracted inductance.
priv struct Shunt {
  id : String
  remote : Bool
  uf : Double
  nh : Double
}

///|
fn shunts(values : Map[String, Double]) -> Array[Shunt] raise SimulationError {
  fn read(k : String, fallback : Double) -> Double raise SimulationError {
    let n = values.get(k).unwrap_or(fallback)
    guard n.is_finite() && n >= 0 else { raise Invalid("Check " + k) }
    n
  }
  let retain = read("retain", 100)
  guard retain <= 100 else {
    raise Invalid("Use 0–100% retained capacitance.")
  }
  let spread = read("spread", 0)
  let esl = read("esl", -1)
  let branches : Array[Shunt] = []
  for key, _ in values {
    let remote = key.has_prefix("remote/")
    if !remote && !key.has_prefix("shunt/") {
      continue
    }
    let id = key[if remote { 7 } else { 6 }:].to_owned()
    let scale = if id == "extra" { 1.0 } else { retain / 100 }
    let uf = read(key, 0) * scale
    if uf > 0 {
      branches.push({
        id,
        remote,
        uf,
        nh: esl + spread * read("span/" + id, 0),
      })
    }
  }
  branches
}

///|
/// Complex impedance. A series resonance can give a zero impedance.
priv struct Phasor {
  re : Double
  im : Double
}

///|
fn Phasor::magnitude(z : Phasor) -> Double {
  (z.re * z.re + z.im * z.im).sqrt()
}

///|
fn Phasor::parallel(z : Phasor, b : Phasor) -> Phasor raise SimulationError {
  let re = z.re + b.re
  let im = z.im + b.im
  let d = re * re + im * im
  guard d > 0 else {
    if z.magnitude() == 0 {
      return z
    }
    raise Invalid("Undamped resonance. Set a finite capacitor ESR.")
  }
  let x = z.re * b.re - z.im * b.im
  let y = z.re * b.im + z.im * b.re
  { re: (x * re + y * im) / d, im: (y * re - x * im) / d, }
}

///|
/// Samples in Hz and milliohms, not a measured impedance spectrum.
/// The voltage allowance and load swing are user-supplied study inputs.
#derive(Eq, ToJson)
pub(all) struct ImpedanceSweep {
  hz : Array[Double]
  milliohms : Array[Double]
  target : Double?
  first_over : Int32?
  peak : Int32
  peaks : Array[Int32]
  effective_uf : Double
  resonances : Map[String, Double]
}

///|
/// AC load port of the rail model, with the ideal source shorted.
/// Remote shunts bypass only the feed. Local ones span both legs.
/// 48 intervals per decade from 1 kHz through 100 MHz.
///
/// ```mbt check
/// test {
///   let z = @power.rail_impedance(
///     { "rf": 40, "rr": 20, "lf": 0, "lr": 0, "esl": 0, "esr": 0 },
///     10,
///     0.1,
///   )
///   assert_eq(z.target, Some(100.0))
///   assert_true(z.milliohms.all(v => v == 60))
/// }
/// ```
pub fn rail_impedance(
  values : Map[String, Double],
  allowance_mv : Double,
  delta_a : Double,
) -> ImpedanceSweep raise SimulationError {
  fn value(k : String) -> Double raise SimulationError {
    guard values.get(k) is Some(v) && v.is_finite() && v >= 0 else {
      raise Invalid("Check " + k)
    }
    v
  }
  let rf = value("rf")
  let rr = value("rr")
  let lf = value("lf")
  let lr = value("lr")
  let esr = value("esr")
  guard rf > 0 &&
    rr > 0 &&
    allowance_mv.is_finite() &&
    allowance_mv >= 0 &&
    delta_a.is_finite() else {
    raise Invalid("Check the voltage budget, load swing and loop resistance.")
  }
  let target = if allowance_mv > 0 && delta_a.abs() > 1.0e-12 {
    Some(allowance_mv / delta_a.abs())
  } else {
    None
  }
  let caps = shunts(values)
  let hz : Array[Double] = []
  let milliohms : Array[Double] = []
  let mut peak = 0
  let mut first_over = None
  let mut effective_uf = 0.0
  let resonances : Map[String, Double] = Map([])
  let tau = 6.283185307179586
  for c in caps {
    effective_uf += c.uf
    if c.nh > 0 {
      resonances[c.id] = 1 / (tau * (c.nh * c.uf * 1.0e-15).sqrt())
    }
  }
  for k in 0..<241 {
    let f = 1000.0 * @math.pow(10.0, k.to_double() / 48)
    let w = tau * f
    let mut z : Phasor = { re: rf, im: w * lf * 1.0e-6, }
    for remote in [true, false] {
      if !remote {
        z = { re: z.re + rr, im: z.im + w * lr * 1.0e-6, }
      }
      for c in caps {
        if c.remote == remote {
          z = z.parallel({
            re: esr,
            im: w * c.nh * 1.0e-6 - 1.0e9 / (w * c.uf),
          })
        }
      }
    }
    let magnitude = z.magnitude()
    guard magnitude.is_finite() else {
      raise Invalid("Check the impedance model range.")
    }
    hz.push(f)
    milliohms.push(magnitude)
    if magnitude > milliohms[peak] {
      peak = k
    }
    if target is Some(limit) && first_over is None && magnitude > limit {
      first_over = Some(k)
    }
  }
  let peaks : Array[Int32] = []
  for k in 1..<240 {
    let z = milliohms[k]
    if z > milliohms[k - 1] && z >= milliohms[k + 1] {
      peaks.push(k)
    }
  }
  { hz, milliohms, peak, peaks, target, first_over, effective_uf, resonances, }
}

///|
/// Voltage excursions relative to the pre-step mean. Full aligned windows
/// only. mV for all differences, µs for time to stay in band after release.
#derive(Eq, ToJson)
pub(all) struct Excursion {
  idle_v : Double
  dip_mv : Double
  overshoot_mv : Double
  recovery_us : Double?
}

///|
/// Compute load and release metrics on the capture's own time grid.
/// Missing pre-trigger or recovery data cannot be treated as zero droop.
pub fn Capture::excursion(
  self : Capture,
  ys : Array[Double],
  band_mv : Double,
) -> Excursion? {
  let rate = self.rate.to_double()
  let start = (self.start * rate).round().to_int()
  let stop = (self.stop * rate).round().to_int()
  if start < 2 ||
    stop <= start ||
    stop >= ys.length() - 1 ||
    ys.length() != duration * self.rate + 1 {
    return None
  }
  let mut idle = 0.0
  for i in 0..<start {
    idle += ys[i]
  }
  idle /= start.to_double()
  let mut low = idle
  let mut high = idle
  let mut last = stop - 1
  for k in start..<ys.length() {
    if k < stop {
      low = low.min(ys[k])
    } else {
      high = high.max(ys[k])
      if (ys[k] - idle).abs() * 1000 > band_mv {
        last = k
      }
    }
  }
  let recovery_us = if band_mv > 0 && last < ys.length() - 1 {
    Some((last + 1 - stop).to_double() / rate)
  } else {
    None
  }
  Some({
    idle_v: idle,
    dip_mv: (idle - low) * 1000,
    overshoot_mv: (high - idle) * 1000,
    recovery_us,
  })
}
