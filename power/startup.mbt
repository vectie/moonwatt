///|
/// First-order startup budget for TPS628503 in forced PWM, AUX5 already
/// valid. Times in µs. PG is an estimated release event, not a rail monitor.
#derive(Eq, ToJson, FromJson)
pub(all) struct BuckStart {
  total_uf : Double
  local_uf : Double
  delay_us : Double
  ramp_us : Double
  pg_us : Double
  finish_us : Double
  pg_v : Double
  charge_a : Double
  peak_a : Double
  local_min_uf : Double
  cap_ok : Bool
  limited : Bool
}

///|
/// tRamp is specified to PG, not to full voltage. Use the independent
/// rising threshold to extrapolate the end of a linear ramp. For the
/// current check also bound a full-scale ramp in that same interval.
pub fn buck_start(
  total_uf : Double,
  local_uf : Double,
  load_a : Double,
  lp_uh : Double,
  source : PdnRegulator,
  delay_us~ : Double = 200,
  ramp_us~ : Double = 1300,
  pg~ : Double = 0.95,
  vin~ : Double = 5,
) -> BuckStart raise {
  let v = source.setpoint()
  guard total_uf >= local_uf &&
    local_uf > 0 &&
    total_uf.is_finite() &&
    load_a >= 0 &&
    load_a <= 3 &&
    lp_uh > 0 &&
    lp_uh.is_finite() &&
    vin >= 3 &&
    vin <= 6 &&
    ramp_us >= 800 &&
    ramp_us <= 1800 &&
    delay_us >= 135 &&
    delay_us <= 520 &&
    pg >= 0.92 &&
    pg <= 0.98 else {
    fail("Invalid soft start")
  }
  let local_min_uf = 10.0 + 12.5 * (1.0 - v).max(0)
  let charge_a = total_uf * v / ramp_us
  let peak_a = load_a +
    charge_a +
    v * (1 - v / vin) / (2 * source.pwm_mhz * lp_uh)
  {
    total_uf,
    local_uf,
    delay_us,
    ramp_us,
    pg_us: delay_us + ramp_us,
    finish_us: delay_us + ramp_us / pg,
    pg_v: pg * v,
    charge_a,
    peak_a,
    local_min_uf,
    cap_ok: local_uf >= local_min_uf && total_uf <= 200,
    limited: peak_a >= 3.45 || load_a + charge_a > 3,
  }
}

///|
/// A constrained run has no trusted PG time. Refuse to draw a fictitious
/// successful ramp when current limit or the C range invalidates the model.
pub fn BuckStart::sample(
  s : BuckStart,
  time_us : Double,
) -> (Double, Double, Bool) raise {
  guard !s.limited && s.cap_ok && time_us.is_finite() else {
    fail("Startup outside model")
  }
  let ramp = s.finish_us - s.delay_us
  let v = s.pg_v * ramp / s.ramp_us
  let u = ((time_us - s.delay_us) / ramp).clamp(min=0, max=1)
  (
    v * u,
    if time_us >= s.delay_us && time_us < s.finish_us {
      s.total_uf * v / ramp
    } else {
      0
    },
    time_us >= s.pg_us,
  )
}
