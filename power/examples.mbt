///|
/// The freewheel diode supplies the series inductor after the gate falls.
fn Capture::rlc(self : Capture, p : (String) -> Double raise) -> Unit raise {
  let vin = p("vin")
  let gate = p("gate")
  let ron = p("ron") * 0.001
  let net = Network::new(3, 1.0e-6 / self.rate.to_double(), sources=[
    (1, 0, vin),
  ])
  let fet = net.fet(1, 2)
  net.diode(0, 2, p("vf"), 0.04)
  let l = net.branch(2, 3, p("dcr") * 0.001, l=p("L") * 1.0e-6)
  let c = net.branch(
    3,
    0,
    p("esr") * 0.001,
    l=p("esl") * 1.0e-9,
    c=p("C") * 1.0e-6,
  )
  let r = net.branch(3, 0, p("R"))
  self.record(
    ["Out", "L", "Gate", "SW", "Load", "Cap", "FET loss"],
    fn(_, high) raise {
      let drive = if high { gate } else { 0.0 }
      fet.gate(drive, ron)
      net.step([])
      [
        net.v[3],
        l.current,
        drive,
        net.v[2],
        r.current,
        c.current,
        fet.current * (vin - net.v[2]),
      ]
    },
    0,
  )
}

///|
/// Teaching boost. Outer PI sets a current command. The inner loop adjusts
/// duty once per 500 kHz cycle, with fractional pulse-width accumulation.
fn Capture::boost(self : Capture, p : (String) -> Double raise) -> Unit raise {
  let vin = p("vin")
  let ref_v = p("ref")
  let ratio = 1.0 + p("top") / p("bottom")
  let target = ratio * ref_v
  if target < vin + 0.5 || target > vin * 3 {
    raise Invalid("Choose a boost target between Vin + 0.5 V and 3 × Vin.")
  }
  let idle = p("base")
  let peak = p("pulse")
  let ron = p("ron") * 0.001
  let vf = p("vf")
  let net = Network::new(3, 1.0e-6 / self.rate.to_double(), sources=[
    (1, 0, vin),
  ])
  let fet = net.fet(2, 0)
  net.diode(2, 3, vf, 0.04)
  let mut bias = idle * target / vin
  let l = net.branch(1, 2, p("dcr") * 0.001, l=p("L") * 1.0e-6, current=bias)
  ignore(
    net.branch(
      3,
      0,
      p("esr") * 0.001,
      l=p("esl") * 1.0e-9,
      c=p("C") * 1.0e-6,
      voltage=target,
    ),
  )
  ignore(net.branch(3, 0, (p("top") + p("bottom")) * 1000))
  let v = net.v
  v[3] = target
  let period = 2 * self.rate
  let pulse = OneShot::new()
  let mut width = 0.0
  self.record(
    ["Out", "L", "SW", "FB", "Load", "Gate", "FET loss"],
    fn(k, high) raise {
      let load = if high { peak } else { idle }
      if k % period == 0 {
        let e = (ref_v - v[3] / ratio) * ratio
        bias = (bias + 0.1 * e).clamp(min=0, max=6)
        let duty = 1.0 - vin / (target + vf) + 0.22 * (bias + 3 * e - l.current)
        width = duty.clamp(min=0.04, max=0.87) * period.to_double()
      }
      let on = pulse.drive(k, k % period == 0, width, 1)
      let gate = if on { 5.0 } else { 0.0 }
      fet.gate(gate, ron)
      net.step([(3, 0, load)])
      if v[3] < 0 {
        raise Invalid(
          "Boost output collapsed. Reduce load or change the divider.",
        )
      }
      [v[3], l.current, v[2], v[3] / ratio, load, gate, fet.current * v[2]]
    },
    500,
  )
}
