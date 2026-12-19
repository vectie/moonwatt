///|
#derive(Debug)
pub(all) suberror SimulationError {
  Invalid(String)
}

///|
/// Synchronous samples, including t=0 and the right endpoint. Unless differential, each voltage
/// is ground referenced. The time axis and pulse markers are in microseconds.
#derive(Eq, ToJson, FromJson)
pub(all) struct Capture {
  rate : Int32
  start : Double
  stop : Double
  signals : Map[String, Array[Double]]
}

///|
let duration = 180

///|
fn Capture::record(
  self : Capture,
  names : Array[String],
  tick : (Int32, Bool) -> Array[Double] raise,
  warm : Int32,
) -> Unit raise {
  let series = names.map(name => {
    let ys = Array(capacity=duration * self.rate + 1)
    self.signals[name] = ys
    ys
  })
  let first = (self.start * self.rate.to_double()).round().to_int()
  let end = (self.stop * self.rate.to_double()).round().to_int()
  for k = -warm * self.rate; k <= duration * self.rate; k = k + 1 {
    let row = tick(k, k >= first && k < end)
    if k >= 0 {
      for j, x in row {
        series[j].push(x)
      }
    }
  }
}

///|
/// Run an energized ELF chain, a rail equivalent, a boost stage or a switched RLC bench.
/// Values are in the editor's engineering units. See docs/ELF_SIMULATION.md.
///
/// ```mbt check
/// test {
///   let trace = @power.simulate("rlc", {
///     "start": 40,
///     "width": 80,
///     "vin": 5,
///     "R": 5,
///     "L": 10,
///     "C": 10,
///     "ron": 30,
///     "dcr": 40,
///     "esr": 5,
///     "esl": 1,
///     "gate": 5,
///     "vf": 0.4,
///   })
///   assert_eq(trace.signals["Gate"][0], 0.0)
/// }
/// ```
pub fn simulate(
  mode : String,
  values : Map[String, Double],
  rate~ : Int32 = 60,
) -> Capture raise {
  fn read(k : String) -> Double raise {
    guard values.get(k) is Some(x) && x.is_finite() && x >= 0 else {
      raise Invalid("Check the value of " + k)
    }
    x
  }
  let start = read("start")
  let stop = start + read("width")
  if start >= stop || stop > duration.to_double() || (rate != 60 && rate != 120) {
    raise Invalid("Keep the pulse within 0–180 µs.")
  }
  let scope : Capture = { rate, start, stop, signals: {}, }
  match mode {
    "rail" => scope.rail(read, values)
    "elf" => scope.elf(read, values)
    "boost" => scope.boost(read)
    "rlc" => scope.rlc(read)
    _ => raise Invalid("Unknown circuit")
  }
  scope
}
