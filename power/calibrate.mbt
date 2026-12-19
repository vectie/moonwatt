///|
/// Two steady states identify only the combined DC path and the effective
/// intercept. A single local voltage cannot separate the two resistances.
#derive(Eq, ToJson, FromJson)
pub(all) struct RailFit {
  drive : Double
  rf : Double
  rr : Double
  before : Double
  after : Double
  check_before : Double
  check_after : Double
  idle : Double
  high : Double
  v_idle : Double
  v_high : Double
  train_times : Array[Double]
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Replay {
  fit : RailFit
  baseline : Capture
  candidate : Capture
}

///|
pub fn waveform_rmse(
  model : Array[Double],
  observed : Array[Double],
  offset : Int32,
) -> Double? {
  guard !observed.is_empty() &&
    offset >= 0 &&
    offset <= model.length() - observed.length() else {
    return None
  }
  let mut sum = 0.0
  for i, y in observed {
    let d = model[i + offset] - y
    sum += d * d
  }
  Some((sum / observed.length().to_double()).sqrt())
}

///|
fn replay_rail(
  p : Map[String, Double],
  current : Array[Double],
) -> Capture raise {
  fn read(k : String) -> Double raise {
    guard p.get(k) is Some(x) && x.is_finite() && x >= 0 else {
      raise Invalid("Check " + k)
    }
    x
  }
  let start = read("start")
  let trace : Capture = {
    rate: 60,
    start,
    stop: start + read("width"),
    signals: Map([]),
  }
  trace.rail(read, p, measured=current)
  trace
}

///|
fn check_replay(w : WaveWindow) -> Unit raise SimulationError {
  guard w.offset == 0 &&
    w.voltage.length() == 10801 &&
    w.current.length() == 10801 &&
    w.largest_gap_us > 0 &&
    w.largest_gap_us <= 1.000001 else {
    raise Invalid(
      "Use simultaneous V and I across 0–180 µs with sample gaps ≤ 1 µs.",
    )
  }
  guard w.current.all(i => i.is_finite() && i.abs() <= 10) &&
    w.voltage.all(v => v.is_finite() && v.abs() <= 24) else {
    raise Invalid("Check the voltage and current scale.")
  }
}

///|
/// Drive the unmodified model from another record, without estimating
/// parameters from its voltage. The first 5 µs sets the initial current.
pub fn replay_current(p : Map[String, Double], w : WaveWindow) -> Capture raise {
  check_replay(w)
  let mut idle = 0.0
  let mut peak = 0.0
  for i, x in w.current {
    if i < 300 {
      idle += x / 300
    }
    peak = peak.max(x)
  }
  guard idle >= -0.005 && peak > 0 else {
    raise Invalid("Check the polarity of the load current.")
  }
  let values = p.copy()
  values["base"] = idle.max(0)
  values["pulse"] = peak
  replay_rail(values, w.current)
}

///|
/// Estimate effective rail parameters from the pre-step and loaded plateaus.
/// Replay both models with identical measured current. The falling edge and
/// recovery are withheld from the parameter estimates.
pub fn fit_rail(p : Map[String, Double], w : WaveWindow) -> Replay raise {
  check_replay(w)
  guard p.get("start") is Some(start) &&
    p.get("width") is Some(width) &&
    start >= 20 &&
    width >= 35 &&
    start + width <= 160 else {
    raise Invalid("Leave 20 µs before and after a pulse at least 35 µs wide.")
  }
  let stop = start + width
  let times = [
    start * 0.15,
    start * 0.7,
    start + width * 0.5,
    start + width * 0.82,
  ]
  fn mean(xs : Array[Double], a : Double, b : Double) -> Double {
    let first = (a * 60).round().to_int()
    let last = (b * 60).round().to_int()
    let mut total = 0.0
    for k in first..<last {
      total += xs[k]
    }
    total / (last - first).to_double()
  }
  fn level(xs : Array[Double], i : Int32) -> (Double, Double) {
    let mid = (times[i] + times[i + 1]) / 2
    let a = mean(xs, times[i], mid)
    let b = mean(xs, mid, times[i + 1])
    ((a + b) / 2, (a - b).abs())
  }
  let (idle, drift0) = level(w.current, 0)
  let (high, drift1) = level(w.current, 2)
  let (v0, drift2) = level(w.voltage, 0)
  let (v1, drift3) = level(w.voltage, 2)
  let di = high - idle
  let dv = v0 - v1
  guard idle >= -0.005 && di >= 0.01 && drift0.max(drift1) < di * 0.15 else {
    raise Invalid(
      "Need a stable positive load step ≥ 10 mA. Check trigger, polarity and gain.",
    )
  }
  // A mean alone can conceal repeated pulses. Check current stability and
  // that a release actually occurred, without looking at holdout voltage.
  fn steady(a : Double, b : Double, level : Double) -> Bool {
    let first = (a * 60).round().to_int()
    let last = (b * 60).round().to_int()
    let mut sum = 0.0
    for k in first..<last {
      let delta = w.current[k] - level
      sum += delta * delta
    }
    sum / (last - first).to_double() < di * di * 0.0225
  }
  guard steady(times[0], times[1], idle) &&
    steady(times[2], times[3], high) &&
    steady((stop + 180) / 2, 180, idle) else {
    raise Invalid(
      "Check step timing. Capture one pulse with stable current before, during and after release.",
    )
  }
  guard v1 > 0 && dv > 0.0001 && drift2.max(drift3) < dv * 0.25 else {
    raise Invalid(
      "No settled positive droop. Check DC coupling, noise and step timing.",
    )
  }
  guard p.get("rf") is Some(rf) &&
    p.get("rr") is Some(rr) &&
    rf > 0 &&
    rr > 0 &&
    p.get("drive") is Some(v) &&
    (v - v0).abs() < v * 0.25 else {
    raise Invalid("Check the selected rail and its nominal voltage.")
  }
  let loop_mohm = dv * 1000 / di
  let drive = v0 + idle * loop_mohm / 1000
  let feed = loop_mohm * rf / (rf + rr)
  let back = loop_mohm - feed
  guard drive >= 0.01 &&
    drive <= 24 &&
    feed.min(back) >= 0.01 &&
    feed.max(back) <= 10000 else {
    raise Invalid("Fit is outside the rail model range. Check units.")
  }
  let original = p.copy()
  original["base"] = idle.max(0)
  original["pulse"] = high
  let trial = original.copy()
  trial["rf"] = feed
  trial["rr"] = back
  trial["drive"] = drive
  let baseline = replay_rail(original, w.current)
  let candidate = replay_rail(trial, w.current)
  fn error(run : Capture, from : Int32, to : Int32) -> Double {
    let ys = run.signals["Rail"]
    let mut sum = 0.0
    for k in from..<to {
      let diff = ys[k] - w.voltage[k]
      sum += diff * diff
    }
    (sum / (to - from).to_double()).sqrt()
  }
  let split = (stop * 60).round().to_int()
  let fit : RailFit = {
    drive,
    rf: feed,
    rr: back,
    before: error(baseline, 0, split),
    after: error(candidate, 0, split),
    check_before: error(baseline, split, 10801),
    check_after: error(candidate, split, 10801),
    idle,
    high,
    v_idle: v0,
    v_high: v1,
    train_times: times,
  }
  { fit, baseline, candidate, }
}
