///|
fn o_reg() -> PdnRegulator {
  {
    upper_ohm: 3600,
    lower_ohm: 4990,
    ref_v: 0.606,
    leak_na: 100,
    pwm_mhz: 2.4,
  }
}

///|
test "O idle DC drop is independent of divider uplift and CFF zero" {
  let p = reference_pdn()
  let r = o_reg()
  let d = { ..pdn_default(), idle: 0.5, high: 0.5, ripple: false, }
  for pf in [0.0, 330.0] {
    let (t, s) = p.simulate(d, cff_pf=pf, regulator=Some(r), probe_fb=true)
    assert_true(
      (s.minimum_v - r.setpoint() + 0.008).abs() < 1.0e-7 &&
      s.ripple_mv < 0.0001,
    )
    assert_true((t.signals["LP0 out"][0] - r.setpoint() + 0.006).abs() < 1.0e-7)
    assert_true(
      (t.signals["FB0"][0] - r.ref_v + 0.006 * 4990 / 8590).abs() < 1.0e-7,
    )
  }
}

///|
test "O divider KCL includes FB leakage during the PWM step and recovery" {
  let p = reference_pdn()
  let r = o_reg()
  let (t, s) = p.simulate(
    { ..pdn_default(), high: 1.4, },
    cff_pf=330,
    regulator=Some(r),
    probe_fb=true,
  )
  let v = t.signals["LP0 out"]
  let fb = t.signals["FB0"]
  let mut residual = 0.0
  for i in 2..<v.length() {
    let e = 3.0 * (v[i] - fb[i]) -
      4.0 * (v[i - 1] - fb[i - 1]) +
      v[i - 2] -
      fb[i - 2]
    let kcl = (v[i] - fb[i]) / r.upper_ohm +
      330.0e-12 * t.rate.to_double() * 0.5e6 * e -
      fb[i] / r.lower_ohm -
      r.leak_na * 1.0e-9
    residual = residual.max(kcl.abs())
  }
  assert_true(residual < 1.0e-12)
  assert_true(
    s.rise_a_us <= (5.0 - r.setpoint()) / p.lp_uh + 1.0e-8 &&
    s.fall_a_us <= r.setpoint() / p.lp_uh + 1.0e-8,
  )
}

///|
test "O PWM period changes in time only while AC follows the physical divider" {
  let p = reference_pdn()
  let d = pdn_default()
  let r = o_reg()
  let slow = { ..r, pwm_mhz: 1.5, }
  let z = p.low_sweep(d, 20, regulator=Some(r), cff_pf=330)
  assert_true(z == p.low_sweep(d, 20, regulator=Some(slow), cff_pf=330))
  assert_true(
    z.0 != p.low_band(d, regulator=Some({ ..r, lower_ohm: 5400, }), cff_pf=330),
  )
  let (a, fast) = p.simulate(d, cff_pf=330, regulator=Some(r))
  let (b, old) = p.simulate(d, cff_pf=330, regulator=Some(slow))
  assert_true(
    a.signals["Load"] == b.signals["Load"] && fast.ripple_mv < old.ripple_mv,
  )
  let source = a.signals["Source"]
  assert_true(
    (source[0] - source[250]).abs() < 0.00001 &&
    (source[0] - source[60]).abs() > 0.01,
  )
}
