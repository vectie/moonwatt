///|
fn sample_interval(label : String) -> Double {
  match label {
    "1 ns" => 1.0e-9
    "10 ns" => 1.0e-8
    "100 ns" => 1.0e-7
    "1 µs" => 1.0e-6
    "10 µs" => 1.0e-5
    "100 µs" => 1.0e-4
    "10 ms" => 0.01
    _ => 0.001
  }
}

///|
fn time_label(seconds : Double) -> String {
  if seconds == 0 {
    return "0 s"
  }
  for
    (factor, unit) in [
      (1.0, "s"),
      (1.0e3, "ms"),
      (1.0e6, "µs"),
      (1.0e9, "ns"),
      (1.0e12, "ps"),
    ] {
    let n = (seconds * factor * 1000).round() / 1000
    if n >= 1 {
      return "\{n} \{unit}"
    }
  }
  "\{seconds} s"
}

///|
/// Compare a single charging capacitor with the continuous ideal response.
/// The selected physical window is independent of the integration step.
fn rc_response(
  parts : Array[@lab.ElectricalPart],
  bounds : Array[@lab.NetReading],
  settings : Map[String, String],
) -> Json {
  guard parts is [_, _] &&
    parts.filter(p => p.kind == "capacitor") is [cap] &&
    parts.filter(p => p.kind == "resistor") is [res] &&
    cap.value > 0 &&
    res.value >= 0.001 &&
    @lab.net_voltage(bounds, cap.a) == Some(0.0) &&
    @lab.net_voltage(bounds, res.a) is Some(rail) &&
    rail > 0 else {
    return @json.null
  }
  let tau = res.value * cap.value
  if !tau.is_finite() || tau <= 0 {
    return @json.null
  }
  let count = match settings.get("node-window") {
    Some("1") => 1
    Some("5") => 5
    Some("10") => 10
    _ => return { "tau": tau }
  }
  let refinement = match settings.get("node-resolution") {
    Some("1") => 1
    Some("100") => 100
    _ => 10
  }
  let dt = tau / refinement.to_double()
  let mut previous : Array[@lab.NetReading] = []
  let samples : Array[Json] = [[0, 0]]
  let mut at_tau = 0.0
  let n = count * refinement
  for i in 1..<=n {
    let next = @lab.solve_electrical(parts, bounds, previous, dt)
    guard next.issues.is_empty() &&
      @lab.net_voltage(next.nets, "probe") is Some(v) &&
      v.is_finite() else {
      return {
        "tau": tau,
        "error": "Cannot resolve the transient at this step.",
      }
    }
    previous = next.nets
    if i == refinement {
      at_tau = v
    }
    if i % (n / 100).max(1) == 0 {
      samples.push([i.to_double() / n.to_double(), v])
    }
  }
  let exact = rail * (1 - @math.exp(-1.0))
  {
    "tau": tau,
    "window": count,
    "rail": rail,
    "dt": dt,
    "steps": n,
    "samples": samples,
    "at_tau": at_tau,
    "analytic": exact,
    "error_volts": (at_tau - exact).abs(),
  }
}
