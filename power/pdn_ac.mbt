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
) -> Phasor raise {
  let zero : Phasor = { re: 0, im: 0, }
  let y = Array::make(25, zero)
  let mut source = zero
  for i, t in arms {
    let z : Phasor = { re: t.r, im: w * t.l - t.inv_c / w, }
    let mut g = z.inv()
    if i == src {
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
      for j in (k + 1)..<5 {
        y[5 * i + j] = y[5 * i + j].minus(m.times(y[5 * k + j]))
      }
    }
  }
  if loop_gain {
    source.times(y[24].inv())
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
    let z = pdn_port(arms, tau * f, ff, src).magnitude() * 1000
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
