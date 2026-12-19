///|
fn near(a : Double, b : Double, tol~ : Double = 1.0e-9) -> Unit raise {
  assert_true((a - b).abs() <= tol, msg="Expected \{b}, obtained \{a}")
}

///|
test "MNA source sign, divider, bridge and current load" {
  let m = Network::new(2, 1.0e-6, sources=[(1, 0, 12.0)])
  let upper = m.branch(1, 2, 4)
  let lower = m.branch(2, 0, 8)
  m.step([])
  near(m.v[2], 8)
  near(m.v[3], -1)
  m.step([(2, 0, 0.75)])
  near(m.v[2], 6)
  near(upper.current, lower.current + 0.75)
  near(12.0 * -m.v[3], 6.0 * (upper.current + lower.current + 0.75))
}

///|
test "floating network, inconsistent sources and a required pivot" {
  let m = Network::new(2, 1.0e-6)
  ignore(m.branch(1, 2, 3))
  assert_true((Ok(m.step([])) catch { e => Err(e) }) is Err(Invalid(_)))
  let short = Network::new(1, 1.0e-6, sources=[(1, 0, 5.0), (1, 0, 3.0)])
  assert_true((Ok(short.step([])) catch { e => Err(e) }) is Err(Invalid(_)))
  let v = Network::new(1, 1.0e-6, sources=[(1, 0, 5.0)])
  v.step([(1, 0, 1.2)])
  near(v.v[1], 5)
  near(v.v[2], -1.2)
}

///|
test "RC and RL match the independent backward Euler recurrence for every tick" {
  let m = Network::new(2, 1.0e-6, sources=[(1, 0, 5.0)])
  ignore(m.branch(1, 2, 10))
  let cap = m.branch(2, 0, 0, c=10.0e-6)
  let coil = m.branch(1, 0, 10, l=1.0e-3)
  let mut residual = 1.0
  for _ in 0..<500 {
    m.step([])
    residual /= 1.01
    near(cap.charge_v, 5 * (1.0 - residual))
    near(coil.current, 0.5 * (1.0 - residual))
    near(cap.current, 0.5 * residual)
  }
}

///|
test "lossless LC cannot create energy under implicit integration" {
  let m = Network::new(1, 1.0e-8)
  let c = m.branch(1, 0, 0, c=1.0e-6, voltage=5)
  let l = m.branch(1, 0, 0, l=10.0e-6)
  let mut energy = 12.5e-6
  for _ in 0..<1000 {
    m.step([])
    let next = 0.5e-6 * c.charge_v * c.charge_v + 5.0e-6 * l.current * l.current
    assert_true(next <= energy)
    energy = next
    near(c.current, -l.current)
  }
  assert_true(energy > 12.3e-6)
}

///|
test "ESR and ESL give distinct steps before steady discharge" {
  let m = Network::new(1, 1.0e-7)
  let c = m.branch(1, 0, 0.05, l=1.0e-8, c=1.0e-5, voltage=5)
  m.step([(1, 0, 2.0)])
  near(m.v[1], 5.0 - 0.1 - 0.2 - 0.02)
  near(c.charge_v, 4.98)
  m.step([(1, 0, 2.0)])
  near(m.v[1], 4.86)
  m.step([])
  near(m.v[1], 5.16)
}

///|
test "diode active set conducts forward, blocks reverse, and commits history once" {
  let net = Network::new(2, 1.0e-6, sources=[(1, 0, 5.0)])
  net.diode(1, 2, 0.4, 0.1)
  let c = net.branch(2, 0, 0, c=1.0e-6)
  net.step([])
  near(c.charge_v, 4.6 / 1.1)
  near(c.charge_v, c.current)
  net.step([(0, 2, 2.0)])
  near(c.charge_v, 4.6 / 1.1 + 2)
  near(c.current, 2)
}

///|
test "MOSFET threshold, on loss and off-state body diode direction" {
  let net = Network::new(1, 1.0e-7)
  let fet = net.fet(1, 0)
  ignore(net.branch(1, 0, 10))
  fet.gate(1.9, 0.1)
  net.step([(0, 1, 1)])
  near(net.v[1], 10, tol=1.0e-6)
  net.step([(1, 0, 1)])
  near(net.v[1], -(0.65 + 0.035) / (1 + 0.035 / 10))
  fet.gate(5, 0.1)
  net.step([(0, 1, 1)])
  near(net.v[1], 1 / 10.1)
  near(net.v[1] * fet.current, 0.1 * fet.current * fet.current)
}

///|
test "LDO pass dropout, reverse blocking and current ceiling" {
  let u : Pass = { bias: 0.3, amps: 0.3, }
  near(u.regulate(1.85, 1.8, 1.0e-7, 0.5), 0.1)
  near(u.regulate(1.7, 1.8, 1.0e-7, 0.5), 0)
  for _ in 0..<100 {
    ignore(u.regulate(3.3, 1.6, 1.0e-7, 0.5))
  }
  near(u.amps, 0.5)
}
