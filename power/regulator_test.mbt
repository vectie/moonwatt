///|
test "programmed rail uses both divider arms and signed FB current" {
  let r : @power.PdnRegulator = {
    upper_ohm: 3600,
    lower_ohm: 4990,
    ref_v: 0.6,
    leak_na: 0,
    pwm_mhz: 2.4,
  }
  assert_true((r.setpoint() - 1.03286573146).abs() < 1.0e-9)
  let hi = { ..r, leak_na: 100, }
  let lo = { ..r, leak_na: -100, }
  assert_true((hi.setpoint() - lo.setpoint() - 0.00072).abs() < 1.0e-10)
  for
    bad in [
      { ..r, lower_ohm: 0, },
      { ..r, pwm_mhz: 0, },
      { ..r, upper_ohm: 10000, },
    ] {
    assert_true((Some(bad.setpoint()) catch { _ => None }) is None)
  }
}
