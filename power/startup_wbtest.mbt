///|
fn q_reg() -> PdnRegulator {
  { upper_ohm: 3300, lower_ohm: 4700, ref_v: 0.6, leak_na: 0, pwm_mhz: 2.25, }
}

///|
test "soft start distinguishes delay, PG, regulation and charge conservation" {
  let r = q_reg()
  let s = buck_start(114, 47, 1.4, 1, r)
  assert_true(s.cap_ok && !s.limited && s.pg_v < 0.98)
  assert_eq(s.sample(199), (0.0, 0.0, false))
  let (v, i, pg) = s.sample(1500)
  assert_true(pg && (v - s.pg_v).abs() < 1.0e-10 && s.pg_us == 1500)
  assert_true(
    (i * (s.finish_us - s.delay_us) - 114.0 * r.setpoint()).abs() < 1.0e-8,
  )
  assert_true(i < s.charge_a && s.charge_a < 0.1)
  let (end_v, end_i, good) = s.sample(2600)
  assert_true((end_v - r.setpoint()).abs() < 1.0e-10 && end_i == 0 && good)
  for t in 1..<=2600 {
    let (now, _, _) = s.sample(t.to_double())
    let (last, _, _) = s.sample(t.to_double() - 1)
    assert_true(now >= last && now <= 1.05)
  }
}

///|
test "the distributed bank cannot substitute for local C or override current limits" {
  let r = q_reg()
  let high = buck_start(200, 10, 2.99, 0.8, r, ramp_us=800)
  assert_true(high.limited && high.cap_ok)
  assert_false(buck_start(114, 8, 1.4, 1, r).cap_ok)
  assert_false(buck_start(201, 16, 1.4, 1, r).cap_ok)
  assert_true((Some(high.sample(2600)) catch { _ => None }) is None)
  assert_true((Some(buck_start(8, 10, 1, 1, r)) catch { _ => None }) is None)
  assert_true(
    (Some(buck_start(114, 10, 1, 1, r, pg=0.99)) catch { _ => None }) is None,
  )
  let low = buck_start(114, 10, 1, 1, { ..r, upper_ohm: 2350, })
  assert_true(low.local_min_uf > 10 && !low.cap_ok)
}

///|
test "DC restoration agrees with the independent impedance expression" {
  let p = { ..reference_pdn(), load_mohm: Some(0.51), restoration_us: Some(4), }
  let z = p.sweep(pdn_default(), 20)
  for i, hz in z.hz {
    let w = hz * 6.283185307179586
    let x = w * 4.0e-6
    let src : Phasor = {
      re: 0.012 - 0.01149 / (1 + x * x),
      im: w * 9.61e-9 + 0.01149 * x / (1 + x * x),
    }
    let cap : Phasor = { re: 0.005, im: w * 0.4e-9 - 1.0e5 / w, }
    let result = src.parallel(cap).plus({ re: 0.004, im: w * 4.0e-10, })
    assert_true((z.milliohms[i] - result.magnitude() * 1000).abs() < 1.0e-6)
  }
}

///|
test "recovery follows constrained current history and converges to the DC slope" {
  let p = { ..reference_pdn(), load_mohm: Some(0.51), restoration_us: Some(4), }
  let d = { ..pdn_default(), idle: 0.5, high: 0.5, ripple: false, }
  let (a, s) = p.simulate(d, rate=300)
  assert_true((s.idle_v - (1.0 - 0.00451 * 0.5)).abs() < 0.00001)
  assert_true((a.signals["U22 FP10"][10800] - 0.997745).abs() < 1.0e-7)
  for wrong in [{ ..p, load_mohm: Some(-1), }, { ..p, restoration_us: None, }] {
    assert_true((Some(wrong.simulate(d)) catch { _ => None }) is None)
  }
}
