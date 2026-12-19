///|
test "unbypassed AC port is the two series path impedances over all five decades" {
  let p = example_rail()
  let z = @power.rail_impedance(p, 30, 0.5)
  assert_eq(z.hz.length(), 241)
  assert_eq(z.hz[0], 1000.0)
  assert_eq(z.hz[240], 1.0e8)
  assert_eq(z.target, Some(60.0))
  assert_eq(z.first_over, Some(0))
  assert_eq(z.peak, 240)
  assert_true(z.peaks.is_empty())
  for k, hz in z.hz {
    let x = 6.283185307179586 * hz * 18.0e-6
    assert_true((z.milliohms[k] - (3600.0 + x * x).sqrt()).abs() < 1.0e-8)
  }
  assert_eq(@power.rail_impedance(p, 30, 0).target, None)
  assert_eq(@power.rail_impedance(p, 0, 0.1).target, None)
}

///|
test "capacitor at series resonance bypasses only the path between its real endpoints" {
  let p = example_rail()
  p["lf"] = 0
  p["lr"] = 0
  p["esr"] = 20
  p["esl"] = 1000 / (4.0 * 3.141592653589793 * 3.141592653589793)
  p["shunt/A"] = 1
  let across = @power.rail_impedance(p, 0, 0.5)
  assert_true((across.resonances["A"] - 1.0e6).abs() < 1.0e-7)
  assert_true((across.milliohms[144] - 15).abs() < 1.0e-9)
  p.remove("shunt/A")
  p["remote/B"] = 1
  let remote = @power.rail_impedance(p, 0, 0.5)
  assert_true((remote.milliohms[144] - (20 + 40.0 / 3)).abs() < 1.0e-9)
}

///|
test "retention and geometric ESL apply to board parts and agree with explicit branch substitutions" {
  let p = example_rail()
  p["shunt/C1"] = 22
  p["span/C1"] = 8
  p["retain"] = 50
  p["spread"] = 0.1
  let q = example_rail()
  q["shunt/C1"] = 11
  q["esl"] = 1.4
  let a = @power.rail_impedance(p, 40, 0.4)
  let b = @power.rail_impedance(q, 40, 0.4)
  assert_eq(a.milliohms, b.milliohms)
  assert_eq(a.resonances, b.resonances)
  for rate in [60, 120] {
    assert_eq(
      @power.simulate("rail", p, rate~).signals["Rail"],
      @power.simulate("rail", q, rate~).signals["Rail"],
    )
  }
  p["shunt/extra"] = 10
  assert_eq(@power.rail_impedance(p, 10, 0.2).effective_uf, 21.0)
  p["retain"] = 0
  let off = @power.rail_impedance(p, 10, 0.2)
  assert_eq(off.effective_uf, 10.0)
  assert_true(!off.resonances.contains("C1"))
  p["retain"] = 101
  assert_true(
    (Ok(@power.simulate("rail", p)) catch { e => Err(e) })
    is Err(@power.Invalid(_)),
  )
  assert_true(
    (Ok(@power.rail_impedance(p, 10, 1)) catch { e => Err(e) })
    is Err(@power.Invalid(_)),
  )
}

///|
test "a 100 kHz current injected into the transient solver agrees with its independent complex sweep" {
  let p = example_rail()
  p["shunt/C1"] = 22
  p["shunt/C2"] = 0.1
  p["span/C1"] = 5
  p["retain"] = 70
  p["spread"] = 0.2
  let z = @power.rail_impedance(p, 10, 0.2)
  let w = calibrated_input()
  let tau = 6.283185307179586
  let current = Array::makei(10801, i => {
    0.2 + 0.08 * @math.sin(tau * i.to_double() / 600)
  })
  let ys = @power.replay_current(p, { ..w, current, }).signals["Rail"]
  // Ignore initial settling. Extract the fundamental over eight full cycles.
  let mut real = 0.0
  let mut imag = 0.0
  for i in 6000..<10800 {
    let phase = tau * i.to_double() / 600
    real += ys[i] * @math.cos(phase)
    imag += ys[i] * @math.sin(phase)
  }
  let measured = 2.0 * (real * real + imag * imag).sqrt() * 1000 / 4800 / 0.08
  assert_true((measured / z.milliohms[96] - 1).abs() < 0.01)
}

///|
test "transient recovery uses the last band exit, refuses incomplete samples and keeps units" {
  let trace = @power.simulate("rail", example_rail())
  let ys = Array::make(10801, 5.0)
  ys[2400] = 4.97
  ys[7200] = 5.05
  ys[7319] = 4.98
  let e = trace.excursion(ys, 10).unwrap()
  assert_true((e.dip_mv - 30).abs() < 1.0e-8)
  assert_true((e.overshoot_mv - 50).abs() < 1.0e-8)
  assert_eq(e.recovery_us, Some(2.0))
  ys[10800] = 4.9
  assert_eq(trace.excursion(ys, 10).unwrap().recovery_us, None)
  assert_true(trace.excursion([], 10) is None)
  assert_eq(trace.excursion(ys, 0).unwrap().recovery_us, None)
}

///|
test "mixed capacitor bank has an interior impedance maximum and a positive finite grid" {
  let p = example_rail()
  p["shunt/A"] = 10
  p["shunt/B"] = 0.1
  p["esr"] = 0.5
  let z = @power.rail_impedance(p, 100, 0.2)
  assert_true(!z.peaks.is_empty())
  for k in z.peaks {
    assert_true(
      z.milliohms[k] > z.milliohms[k - 1] &&
      z.milliohms[k] >= z.milliohms[k + 1],
    )
  }
  assert_true(z.milliohms.all(x => x.is_finite() && x > 0))
}
