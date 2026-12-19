///|
/// Retrigger only when the minimum off interval has elapsed. Keep fractional
/// ticks across pulses to avoid biasing the on interval by a full sample.
priv struct OneShot {
  mut until : Int32
  mut fraction : Double
}

///|
fn OneShot::new() -> OneShot {
  { until: -1000000, fraction: 0.0, }
}

///|
fn OneShot::drive(
  self : OneShot,
  k : Int32,
  below : Bool,
  ton : Double,
  off : Int32,
) -> Bool {
  if below && k >= self.until + off {
    let ticks = ton + self.fraction
    let whole = ticks.to_int().max(1)
    self.fraction = ticks - whole.to_double()
    self.until = k + whole
  }
  k < self.until
}

///|
/// Behavioral closed-loop pass device. Finite error amplifier response,
/// integral tracking, series headroom and an illustrative current ceiling.
priv struct Pass {
  mut bias : Double
  mut amps : Double
}

///|
fn Pass::regulate(
  self : Pass,
  vin : Double,
  out : Double,
  dt : Double,
  r : Double,
) -> Double {
  let error = 1.8 - out
  let ceiling = ((vin - out) / r).clamp(min=0, max=0.5)
  self.bias = (self.bias + dt * 0.9e6 * error).clamp(min=0, max=ceiling)
  let demand = (self.bias + 3.0 * error).clamp(min=0, max=ceiling)
  self.amps = (self.amps + (demand - self.amps) * dt / (0.25e-6 + dt)).min(
    ceiling,
  )
  self.amps
}

///|
/// Node numbers 1–9 are P5 ideal supply, DCIN, U3 SW, 5 V, U3 FB,
/// U4 SW, 3V3, U4 FB, 1V8. The pass current is drawn from 3V3.
fn Capture::elf(
  self : Capture,
  p : (String) -> Double raise,
  values : Map[String, Double],
) -> Unit raise {
  let rate = self.rate.to_double()
  let dt = 1.0e-6 / rate
  let vin = p("vin")
  let net = Network::new(9, dt, sources=[(1, 0, vin)])
  let supply = net.branch(1, 2, p("source") * 0.001)
  let esr = p("esr") * 0.001
  let esl = p("esl") * 1.0e-9
  let r21 = p("R21") * 1000
  let r22 = p("R22") * 1000
  let r24 = p("R24") * 1000
  let r29 = p("R29") * 1000
  let r32 = p("R32") * 1000
  let v5 = 0.604 * (1 + r22 * r21 / (r21 + r22) / r24)
  let v33 = 0.6 * (1 + r29 / r32)
  if v5 < 3.0 || v5 > 5.5 || v33 < 1.9 || v33 > v5 - 0.25 {
    raise Invalid(
      "Divider target outside the cascade model. Check R21, R22, R24, R29 and R32.",
    )
  }
  let idle = [p("base12"), p("base5"), p("base33"), p("base18")]
  let level = p("pulse")
  let target = p("target").to_int()
  if target > 3 {
    raise Invalid("Choose a load rail.")
  }
  let i2 = idle[2] + idle[3]
  let i1 = idle[1] + i2 * v33 / v5
  let v = net.v
  let shunts : Map[String, Branch] = Map([])
  for
    (n, value, rail) in [
      (2, vin, "VCC12V_DCIN"),
      (4, v5, "VCC_5V"),
      (7, v33, "VCC_3V3"),
      (9, 1.8, "VCC_1V8"),
    ] {
    v[n] = value
    let count = shunts.length()
    for key, uf in values {
      if key.strip_prefix(rail + "/") is Some(id) && uf > 0 {
        shunts[id.to_owned()] = net.branch(
          n,
          0,
          esr,
          c=uf * 1.0e-6,
          l=esl,
          voltage=value,
        )
      }
    }
    if shunts.length() == count {
      raise Invalid("Restore at least one capacitor on " + rail + ".")
    }
  }
  let c9 = shunts.get("C9")
  let c6 = shunts.get("C6")
  v[5] = 0.604
  v[8] = 0.6
  let h3 = net.fet(2, 3)
  let l3 = net.fet(3, 0)
  let h4 = net.fet(4, 6)
  let l4 = net.fet(6, 0)
  let hs3 = p("hs3") * 0.001
  let ls3 = p("ls3") * 0.001
  let hs4 = p("hs4") * 0.001
  let ls4 = p("ls4") * 0.001
  let l1 = net.branch(3, 4, p("dcr1") * 0.001, l=p("L1") * 1.0e-6, current=i1)
  let l2 = net.branch(6, 7, p("dcr2") * 0.001, l=p("L2") * 1.0e-6, current=i2)
  ignore(net.branch(3, 5, r21))
  ignore(net.branch(4, 5, r22))
  ignore(net.branch(5, 0, r24))
  let c16 = p("C16") * 1.0e-12
  if c16 > 0 {
    ignore(net.branch(4, 5, 0, c=c16, voltage=v5 - 0.604))
  }
  ignore(net.branch(7, 8, r29))
  ignore(net.branch(8, 0, r32))
  let u3 = OneShot::new()
  let u4 = OneShot::new()
  let u1 : Pass = { bias: idle[3], amps: idle[3], }
  let pass_r = p("pass") * 0.001
  let mut avg = i2
  let mut correction = 0.0
  let loads = idle.copy()
  self.record(
    [
      "VCC12V_DCIN", "VCC_5V", "VCC_3V3", "VCC_1V8", "L1", "L2", "U3 SW", "U3 FB",
      "U4 SW", "U4 FB", "U1", "P5", "Load", "C9", "C6", "U1 loss",
    ],
    fn(k, high) raise {
      loads[target] = if high { level } else { idle[target] }
      let on3 = u3.drive(
        k,
        v[5] < 0.604,
        2.0 * rate * v5 / v[2],
        self.rate * 3 / 10,
      )
      // Approximate the internal compensation ramp by a high-pass current term.
      avg += (l2.current - avg) * dt / (dt + 4.0e-6)
      correction = (correction + (0.6 - v[8]) * dt / 20.0e-6).clamp(
        min=-0.025,
        max=0.025,
      )
      let on4 = u4.drive(
        k,
        v[8] + 0.008 * (l2.current - avg) < 0.6 + correction,
        rate * v33 / (1.2 * v[4]),
        self.rate / 15,
      )
      h3.gate(if on3 { 5 } else { 0 }, hs3)
      l3.gate(if on3 { 0 } else { 5 }, ls3)
      h4.gate(if on4 { 5 } else { 0 }, hs4)
      l4.gate(if on4 { 0 } else { 5 }, ls4)
      let pass = u1.regulate(v[7], v[9], dt, pass_r)
      net.step([
        (2, 0, loads[0]),
        (4, 0, loads[1]),
        (7, 0, loads[2]),
        (9, 0, loads[3]),
        (7, 9, pass),
      ])
      if v[2] < 2 || v[4] < 1 || v[7] < 1 || v[9] < 0 {
        raise Invalid(
          "Rail collapsed in the constant-current model. Reduce load or restore the banks.",
        )
      }
      [
        v[2],
        v[4],
        v[7],
        v[9],
        l1.current,
        l2.current,
        v[3],
        v[5],
        v[6],
        v[8],
        pass,
        supply.current,
        loads[target],
        c9.map(c => c.current).unwrap_or(0),
        c6.map(c => c.current).unwrap_or(0),
        pass * (v[7] - v[9]),
      ]
    },
    150,
  )
}
