///|
/// Parameters for an adjustable buck in the 5 V FP10 study.
/// Positive leakage flows into FB. Programmed voltage is before load-line loss.
#derive(Eq, ToJson, FromJson)
pub(all) struct PdnRegulator {
  upper_ohm : Double
  lower_ohm : Double
  ref_v : Double
  leak_na : Double
  pwm_mhz : Double
}

///|
/// Unloaded divider setpoint including feedback bias current.
///
/// ```mbt check
/// test {
///   let r : @power.PdnRegulator = {
///     upper_ohm: 20000,
///     lower_ohm: 30000,
///     ref_v: 0.6,
///     leak_na: 0,
///     pwm_mhz: 1.5,
///   }
///   assert_true((r.setpoint() - 1).abs() < 1.0e-9)
/// }
/// ```
pub fn PdnRegulator::setpoint(r : PdnRegulator) -> Double raise {
  guard r.upper_ohm > 0 &&
    r.lower_ohm > 0 &&
    r.upper_ohm <= 100000 &&
    r.lower_ohm <= 100000 &&
    r.ref_v > 0 &&
    r.ref_v < 1 &&
    r.pwm_mhz >= 1 &&
    r.pwm_mhz <= 4 else {
    fail("Invalid FP10 regulator")
  }
  let v = r.ref_v * (1 + r.upper_ohm / r.lower_ohm) +
    r.leak_na * 1.0e-9 * r.upper_ohm
  guard v >= 0.85 && v <= 1.15 else { fail("Invalid FP10 setpoint") }
  v
}
