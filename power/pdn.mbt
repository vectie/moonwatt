///|
/// Port indices 0..3 are inductor output, output capacitor, remote bulk
/// and the group of core vias. Port 4 is the board side of the BGA balls.
/// A negative destination is the differential return reference.
#derive(Eq, ToJson, FromJson)
pub(all) struct PdnBranch {
  id : String
  src : Int32
  dst : Int32
  mohm : Double
  via_nh : Double
  nh : Double
  esr : Double
  esl : Double
  uf : Double
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Pdn {
  lp_uh : Double
  load_mohm : Double?
  restoration_us : Double?
  branches : Array[PdnBranch]
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct PdnDrive {
  idle : Double
  high : Double
  rise_ns : Double
  retain : Double
  esr : Double
  esl : Double
  via : Double
  plane : Double
  response_ns : Double
  phase : Double
  ripple : Bool
}

///|
pub fn pdn_default() -> PdnDrive {
  {
    idle: 0.4,
    high: 1.0,
    rise_ns: 50,
    retain: 1,
    esr: 1,
    esl: 1,
    via: 1,
    plane: 1,
    response_ns: 800,
    phase: 0,
    ripple: true,
  }
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct PdnStats {
  dip_mv : Double
  overshoot_mv : Double
  ripple_mv : Double
  minimum_v : Double
  maximum_v : Double
  idle_v : Double
  effective_uf : Double
  peak_a : Double
  rise_a_us : Double
  fall_a_us : Double
}

///|
priv struct Arm {
  a : Int32
  b : Int32
  r : Double
  l : Double
  inv_c : Double
}

///|
/// SI units. Effective closed-loop source impedance and PWM current
/// are distinct. Do not put LP0 in series with the closed-loop Z again.
fn Pdn::arms(p : Pdn, d : PdnDrive) -> Array[Arm] raise {
  guard d.idle >= 0 &&
    d.high >= d.idle &&
    d.high <= 2 &&
    d.rise_ns >= 10 &&
    d.rise_ns <= 2000 &&
    d.phase >= 0 &&
    d.phase <= 1 &&
    d.response_ns >= 100 &&
    d.response_ns <= 3000 &&
    [d.retain, d.esr, d.esl, d.via, d.plane].all(x => x >= 0.1 && x <= 4) &&
    p.lp_uh >= 0.5 &&
    p.lp_uh <= 4 else {
    fail("Invalid FP10 load or parasitic scale")
  }
  let slope = p.load_mohm.unwrap_or(12.0) * 1.0e-3
  let tau = p.restoration_us.unwrap_or(0.0) * 1.0e-6
  guard slope > 0 &&
    slope <= 0.012 &&
    tau >= 0 &&
    tau <= 50.0e-6 &&
    (slope == 0.012 || tau > 0) else {
    fail("Invalid load line")
  }
  let arms = []
  let nodes : Set[Int32] = Set([])
  for b in p.branches {
    guard b.src >= 0 &&
      b.src < 5 &&
      b.dst >= -1 &&
      b.dst < 5 &&
      b.src != b.dst &&
      [b.mohm, b.nh, b.via_nh, b.esr, b.esl, b.uf].all(x => {
        x.is_finite() && x >= 0
      }) else {
      fail("Invalid FP10 branch")
    }
    nodes.insert(b.src)
    let scale = if b.id.has_prefix("In3") { d.plane } else { 1.0 }
    let c = if b.id.has_prefix("Plate") { b.uf } else { b.uf * d.retain }
    let r = (b.mohm * scale + b.esr * d.esr) * 1.0e-3
    let l = (b.nh * scale + b.esl * d.esl + b.via_nh * d.via) * 1.0e-9
    guard r + l + c > 0 else { fail("Shorted branch") }
    let feed = b.id == "LP0"
    arms.push({
      a: b.src,
      b: b.dst,
      r: r + (if feed { 0.012 } else { 0 }),
      l: l + (if feed { 0.012 * d.response_ns * 1.0e-9 } else { 0 }),
      inv_c: if c > 0 {
        1.0e6 / c
      } else {
        0
      },
    })
  }
  guard nodes.length() == 5 else { fail("Missing FP10 ports") }
  // Legacy studies use a 12 mΩ load line with a variable current-response pole.
  guard p.branches.filter(b => b.id == "LP0").length() == 1 else {
    fail("Missing FP10 source")
  }
  arms
}

///|
/// Lower-triangular Cholesky factor of the constant nodal admittance.
fn pdn_factor(arms : Array[Arm], g : Array[Double]) -> Array[Double] raise {
  let m = Array::make(25, 0.0)
  for i, t in arms {
    m[t.a * 6] += g[i]
    if t.b >= 0 {
      m[t.b * 6] += g[i]
      m[5 * t.a + t.b] -= g[i]
      m[5 * t.b + t.a] -= g[i]
    }
  }
  for a in 0..<5 {
    for b in 0..<=a {
      let mut v = m[5 * a + b]
      for k in 0..<b {
        v -= m[5 * a + k] * m[5 * b + k]
      }
      if a == b {
        guard v > 0 else { fail("Floating FP10 port") }
        m[6 * a] = v.sqrt()
      } else {
        m[5 * a + b] = v / m[6 * b]
      }
    }
  }
  m
}

///|
fn pdn_solve(m : Array[Double], v : Array[Double]) -> Unit {
  for a in 0..<5 {
    for b in 0..<a {
      v[a] -= m[a * 5 + b] * v[b]
    }
    v[a] /= m[a * 6]
  }
  for j in 0..<5 {
    let a = 4 - j
    for b in (a + 1)..<5 {
      v[a] -= m[b * 5 + a] * v[b]
    }
    v[a] /= m[a * 6]
  }
}

///|
/// BDF2 companion forms for each series RLC arm. Voltages are small
/// deviations about the divider setpoint. Store two histories for charge and flux.
/// Four whole microseconds of loaded ripple are separate from the edges.
pub fn Pdn::simulate(
  p : Pdn,
  d : PdnDrive,
  rate~ : Int32 = 600,
  cff_pf~ : Double = 0,
  probe_fb~ : Bool = false,
  probe_bulk~ : Bool = false,
  regulator~ : PdnRegulator? = None,
) -> (Capture, PdnStats) raise {
  guard [300, 600, 1200, 2400].contains(rate) else {
    fail("Use a PWM-aligned rate")
  }
  let arms = p.arms(d)
  let dt = 1.0e-6 / rate.to_double()
  let h = dt * 2 / 3
  let ff = feedback(cff_pf, regulator)
  let setpoint = if regulator is Some(r) { r.setpoint() } else { 1.0 }
  let freq = if regulator is Some(r) { r.pwm_mhz } else { 1.5 }
  let duty = setpoint / 5
  let beta = if regulator is Some(r) {
    r.lower_ohm / (r.upper_ohm + r.lower_ohm)
  } else {
    0.6
  }
  let gain = (h + ff.zero) / (h + ff.pole)
  let mut last_v = 0.0
  let mut prior_v = 0.0
  let mut last_fb = 0.0
  let mut prior_fb = 0.0
  let sense = []
  let launch = []
  let bulk_amps = []
  let bulk_index = p.branches.map(b => b.id).search("CFB0")
  let g = arms.map(t => 1.0 / (t.r + t.l / h + h * t.inv_c))
  let n = arms.length()
  let src = p.branches.map(b => b.id).search("LP0").unwrap()
  // Zs = Rdyn + sL - (Rdyn - Rdc)/(1+s*tau). Track the low-pass
  // current with the same BDF2 rule as flux, including during slew limits.
  let tau = p.restoration_us.unwrap_or(0.0) * 1.0e-6
  let delta = (12.0 - p.load_mohm.unwrap_or(12.0)) * 0.001
  let weight = h / (h + tau)
  let mut last_i = 0.0
  let mut prior_i = 0.0
  if delta != 0 {
    g[src] = 1.0 / (1.0 / g[src] - delta * weight)
  }
  let plain = g[src]
  g[src] *= gain
  let m = pdn_factor(arms, g)
  let fixed = g.copy()
  fixed[src] = 0
  let open_loop = pdn_factor(arms, fixed)
  let v = Array::make(5, 0.0)
  let history = Array::make(n, 0.0)
  let charge = history.copy()
  let prev = history.copy()
  let amps = history.copy()
  let old = history.copy()
  let load = []
  let source = []
  let core = []
  let plane = []
  let cp = []
  let bulk = []
  let mut low = 2.0
  let mut high = 0.0
  let mut dip = 2.0
  let mut release = 0.0
  let mut idle = 0.0
  let mut peak = 0.0
  let mut up = 0.0
  let mut down = 0.0
  let mut previous = 0.0
  let swing = if d.ripple {
    setpoint * (1 - duty) / (freq * p.lp_uh)
  } else {
    0.0
  }
  let period = rate * 2 / 3
  let start = 6 * rate
  let stop = 24 * rate
  for k in (-30 * rate)..<=(36 * rate) {
    let t = (k - (if k < stop { start } else { stop })).to_double() *
      1.0e3 /
      rate.to_double()
    let u = (t / d.rise_ns).clamp(min=0, max=1)
    let s = u * u * (3 - 2 * u)
    let draw = d.idle + (d.high - d.idle) * (if k < stop { s } else { 1 - s })
    // Anchor the phase at the load edge for non-integer cycles per µs.
    let phase = if regulator is None {
      (k + 30 * rate).mod(period).to_double() / period.to_double() + d.phase
    } else {
      (k - start).to_double() * freq / rate.to_double() + d.phase
    }
    let f = phase - phase.floor()
    let pwm = swing *
      (
        (if f < duty { f * (1 / duty) } else { (1 - f) * (1 / (1 - duty)) }) -
        0.5
      )
    v[0] = pwm
    v[1] = 0
    v[2] = 0
    v[3] = 0
    v[4] = -draw
    // Normalize the physical divider to its DC gain. Only the source
    // admittance sees this factor. Flux history stays in physical amps.
    let offset = (
        ff.pole * (4 * last_fb - prior_fb) - ff.zero * (4 * last_v - prior_v)
      ) /
      (3 * (h + ff.pole))
    let memory = (1.0 - weight) * (4.0 * last_i - prior_i) / 3
    for i, b in arms {
      let e = (b.l / h * (4 * amps[i] - old[i]) - (4.0 * charge[i] - prev[i])) /
        3 *
        (if i == src { plain } else { g[i] }) +
        (if i == src { plain * (offset + delta * memory) } else { 0.0 })
      history[i] = e
      v[b.a] -= e
      if b.b >= 0 {
        v[b.b] += e
      }
    }
    // Solve the linear prediction first. If the averaged source reaches
    // an ideal LP0 slew bound, impose its current and solve KCL again.
    let rhs0 = v[0]
    let rhs1 = v[1]
    let rhs2 = v[2]
    let rhs3 = v[3]
    let rhs4 = v[4]
    pdn_solve(m, v)
    let demand = -history[src] - g[src] * v[0]
    let dc = demand.clamp(
      min=previous - setpoint / p.lp_uh / rate.to_double(),
      max=previous + (5 - setpoint) / p.lp_uh / rate.to_double(),
    )
    if dc != demand {
      v[0] = rhs0 + history[src] + dc
      v[1] = rhs1
      v[2] = rhs2
      v[3] = rhs3
      v[4] = rhs4
      pdn_solve(open_loop, v)
    }
    for i, b in arms {
      old[i] = amps[i]
      amps[i] = if i == src {
        -dc
      } else {
        history[i] + g[i] * (v[b.a] - (if b.b >= 0 { v[b.b] } else { 0.0 }))
      }
      let c = (4.0 * charge[i] - prev[i]) / 3 + h * b.inv_c * amps[i]
      prev[i] = charge[i]
      charge[i] = c
    }
    prior_i = last_i
    last_i = memory - weight * dc
    prior_v = last_v
    last_v = v[0]
    prior_fb = last_fb
    last_fb = gain * v[0] + offset
    if k >= 0 {
      if probe_bulk {
        bulk_amps.push(if bulk_index is Some(i) { amps[i] } else { 0 })
      }
      if probe_fb {
        sense.push(
          if regulator is Some(r) {
            r.ref_v + beta * last_fb
          } else {
            0.6 * (1 + last_fb)
          },
        )
        launch.push(setpoint + last_v)
      }
      let out = setpoint + v[4]
      core.push(out)
      plane.push(setpoint + v[3])
      cp.push(setpoint + v[1])
      bulk.push(setpoint + v[2])
      load.push(draw)
      source.push(dc + pwm)
      peak = peak.max(dc + pwm)
      up = up.max((dc - previous) * rate.to_double())
      down = down.max((previous - dc) * rate.to_double())
      if k >= 2 * rate && k < start {
        idle += out
      }
      if k >= start && k < stop {
        dip = dip.min(out)
      }
      if k >= stop {
        release = release.max(out)
      }
      if k >= 20 * rate && k < stop {
        low = low.min(out)
        high = high.max(out)
      }
    }
    previous = dc
  }
  idle /= 4.0 * rate.to_double()
  guard idle.is_finite() && peak.is_finite() else {
    fail("Unstable FP10 model")
  }
  let trace : Capture = {
    rate,
    start: 6,
    stop: 24,
    signals: {
      "U22 FP10": core,
      "In3": plane,
      "CP01": cp,
      "CFB0": bulk,
      "Load": load,
      "Source": source,
    },
  }
  if probe_fb {
    trace.signals["FB0"] = sense
    trace.signals["LP0 out"] = launch
  }
  if probe_bulk {
    trace.signals["CFB0 current"] = bulk_amps
  }
  let effective_uf = p.branches.fold(init=0.0, fn(t, b) {
    if b.id.has_prefix("C") {
      t + b.uf * d.retain
    } else {
      t
    }
  })
  (
    trace,
    {
      dip_mv: (idle - dip) * 1000,
      overshoot_mv: (release - idle) * 1000,
      ripple_mv: (high - low) * 1000,
      minimum_v: core.fold(init=core[0], fn(x, y) { x.min(y) }),
      maximum_v: core.fold(init=core[0], fn(x, y) { x.max(y) }),
      idle_v: idle,
      effective_uf,
      peak_a: peak,
      rise_a_us: up,
      fall_a_us: down,
    },
  )
}
