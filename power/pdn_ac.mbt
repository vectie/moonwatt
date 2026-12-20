///|
fn Phasor::plus(a : Phasor, b : Phasor) -> Phasor {
  { re: a.re + b.re, im: a.im + b.im, }
}

///|
fn Phasor::minus(a : Phasor, b : Phasor) -> Phasor {
  { re: a.re - b.re, im: a.im - b.im, }
}

///|
fn Phasor::times(a : Phasor, b : Phasor) -> Phasor {
  { re: a.re * b.re - a.im * b.im, im: a.re * b.im + a.im * b.re, }
}

///|
fn Phasor::inv(a : Phasor) -> Phasor raise {
  let q = a.re * a.re + a.im * a.im
  guard q > 0 && q.is_finite() else { fail("Singular FP10 port") }
  { re: a.re / q, im: -a.im / q, }
}

///|
/// Eliminate four internal nodes, leaving the driving-point admittance
/// at the ball group. Independent of time integration and PWM phase.
fn pdn_port(
  arms : Array[Arm],
  w : Double,
  ff : Feedback,
  src : Int32,
  loop_gain~ : Bool = false,
  inject_pwm~ : Bool = false,
  recovery~ : (Double, Double) = (0, 0),
) -> Phasor raise {
  let zero : Phasor = { re: 0, im: 0, }
  let y = Array::make(25, zero)
  let rhs : Array[Phasor] = if inject_pwm {
    [{ re: 1, im: 0, }, zero, zero, zero, zero]
  } else {
    []
  }
  let mut source = zero
  for i, t in arms {
    let z : Phasor = { re: t.r, im: w * t.l - t.inv_c / w, }
    let mut g = z.inv()
    if i == src {
      if recovery.0 != 0 {
        let lag : Phasor = { re: 1, im: w * recovery.1, }
        let drop : Phasor = { re: recovery.0, im: 0, }
        g = z.minus(drop.times(lag.inv())).inv()
      }
      if ff.zero > 0 {
        let top : Phasor = { re: 1, im: w * ff.zero, }
        let bottom : Phasor = { re: 1, im: w * ff.pole, }
        g = g.times(top).times(bottom.inv())
      }
      source = g
      if loop_gain {
        continue
      }
    }
    y[t.a * 6] = y[t.a * 6].plus(g)
    if t.b >= 0 {
      y[t.b * 6] = y[t.b * 6].plus(g)
      y[5 * t.a + t.b] = y[5 * t.a + t.b].minus(g)
      y[5 * t.b + t.a] = y[5 * t.b + t.a].minus(g)
    }
  }
  // Swap the launch into the final row for the passive input impedance.
  if loop_gain {
    for i in 0..<5 {
      y.swap(i, i + 20)
    }
    for i in 0..<5 {
      y.swap(i * 5, i * 5 + 4)
    }
  }
  for k in 0..<4 {
    let inv = y[6 * k].inv()
    for i in (k + 1)..<5 {
      let m = y[5 * i + k].times(inv)
      if inject_pwm {
        rhs[i] = rhs[i].minus(m.times(rhs[k]))
      }
      for j in (k + 1)..<5 {
        y[5 * i + j] = y[5 * i + j].minus(m.times(y[5 * k + j]))
      }
    }
  }
  if loop_gain {
    source.times(y[24].inv())
  } else if inject_pwm {
    rhs[4].times(y[24].inv())
  } else {
    y[24].inv()
  }
}

///|
pub fn Pdn::sweep(
  p : Pdn,
  d : PdnDrive,
  budget_mv : Double,
  cff_pf~ : Double = 0,
  regulator~ : PdnRegulator? = None,
) -> ImpedanceSweep raise {
  p.port_sweep(d, budget_mv, cff_pf, false, regulator)
}

///|
fn Pdn::port_sweep(
  p : Pdn,
  d : PdnDrive,
  budget_mv : Double,
  cff_pf : Double,
  dense : Bool,
  regulator : PdnRegulator?,
) -> ImpedanceSweep raise {
  let arms = p.arms(d)
  let ff = feedback(cff_pf, regulator)
  let src = p.branches.map(b => b.id).search("LP0").unwrap()
  let tau = 6.283185307179586
  let target = if d.high > d.idle && budget_mv > 0 {
    Some(budget_mv / (d.high - d.idle))
  } else {
    None
  }
  let hz = []
  let milliohms = []
  let mut peak = 0
  let mut first_over = None
  let peaks = []
  let last = if dense { 400 } else { 240 }
  for i in 0..<=last {
    let f = if dense {
      (100 + i).to_double() * 1000
    } else {
      1000.0 * @math.pow(10.0, i.to_double() / 48)
    }
    let z = pdn_port(arms, tau * f, ff, src, recovery=p.recovery()).magnitude() *
      1000
    hz.push(f)
    milliohms.push(z)
    if z > milliohms[peak] {
      peak = i
    }
    if first_over is None && target is Some(limit) && z > limit {
      first_over = Some(i)
    }
    if i > 1 && z < milliohms[i - 1] && milliohms[i - 1] >= milliohms[i - 2] {
      peaks.push(i - 1)
    }
  }
  let resonances : Map[String, Double] = Map([])
  let mut effective_uf = 0.0
  for i, t in arms {
    if p.branches[i].id.has_prefix("C") && t.inv_c > 0 {
      effective_uf += 1.0e6 / t.inv_c
      resonances[p.branches[i].id] = (t.inv_c / t.l).sqrt() / tau
    }
  }
  { hz, milliohms, peak, peaks, target, first_over, effective_uf, resonances, }
}

///|
/// Peak-to-peak steady-state ripple at U22 in mV. Sum the harmonics of
/// the ideal triangular inductor ripple up to the chosen brick-wall
/// bandwidth, using transfer impedance from LP0 to U22. Excludes slew
/// limiting and transient settling. Absolute voltage limits use raw samples.
pub fn Pdn::pwm_ripple_mv(
  p : Pdn,
  d : PdnDrive,
  r : PdnRegulator,
  cff_pf : Double,
  band_mhz~ : Double = 20,
) -> Double raise {
  guard band_mhz > 0 && band_mhz <= 100 else {
    fail("Invalid ripple bandwidth")
  }
  let ff = feedback(cff_pf, Some(r))
  let arms = p.arms(d)
  if !d.ripple || r.pwm_mhz > band_mhz {
    return 0
  }
  let duty = r.setpoint() / 5
  let swing = r.setpoint() * (1 - duty) / (r.pwm_mhz * p.lp_uh)
  let tau = 6.283185307179586
  let src = p.branches.map(b => b.id).search("LP0").unwrap()
  let samples = Array::make(2048, 0.0)
  for n in 1..<=(band_mhz / r.pwm_mhz).floor().to_int() {
    let angle = tau * n.to_double()
    // The triangle's second derivative consists of two opposite
    // impulses. Pair the positive and negative frequency coefficients.
    let gain = -2.0 * swing / (duty * (1 - duty) * angle * angle)
    let i : Phasor = {
      re: gain * (1 - @math.cos(angle * duty)),
      im: gain * @math.sin(angle * duty),
    }
    let v = i.times(
      pdn_port(
        arms,
        angle * r.pwm_mhz * 1.0e6,
        ff,
        src,
        recovery=p.recovery(),
        inject_pwm=true,
      ),
    )
    for j in 0..<samples.length() {
      let t = angle * j.to_double() / samples.length().to_double()
      samples[j] += v.re * @math.cos(t) - v.im * @math.sin(t)
    }
  }
  (
    samples.fold(init=0.0, fn(a, b) { a.max(b) }) -
    samples.fold(init=0.0, fn(a, b) { a.min(b) })
  ) *
  1000
}

///|
fn Pdn::recovery(p : Pdn) -> (Double, Double) {
  (
    (12.0 - p.load_mohm.unwrap_or(12.0)) * 0.001,
    p.restoration_us.unwrap_or(0.0) * 1.0e-6,
  )
}
