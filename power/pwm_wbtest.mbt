///|
test "steady PWM fundamental matches the time domain Fourier amplitude independently of load path" {
  let p = reference_pdn()
  let r = { ..o_reg(), ref_v: 0.6, leak_na: 0, pwm_mhz: 2.0, }
  let d = { ..pdn_default(), idle: 0.5, high: 0.5, phase: 0.24, }
  let (t, _) = p.simulate(d, regulator=Some(r), rate=1200, cff_pf=330)
  let ys = t.signals["U22 FP10"]
  let mut x = 0.0
  let mut y = 0.0
  for i in (30 * t.rate)..<(36 * t.rate) {
    let angle = 6.283185307179586 *
      i.to_double() *
      r.pwm_mhz /
      t.rate.to_double()
    x += ys[i] * @math.cos(angle)
    y += ys[i] * @math.sin(angle)
  }
  let pkpk = 4000.0 * (x * x + y * y).sqrt() / (6 * t.rate).to_double()
  let ac = p.pwm_ripple_mv(d, r, 330, band_mhz=2)
  assert_true(ac > 0 && (ac - pkpk).abs() < ac * 0.001)
  assert_eq(p.pwm_ripple_mv(d, r, 330, band_mhz=1.999), 0.0)
  assert_eq(p.pwm_ripple_mv({ ..d, ripple: false, }, r, 330), 0.0)
  assert_true(
    (Some(p.pwm_ripple_mv(d, r, 330, band_mhz=0)) catch { _ => None }) is None,
  )
}
