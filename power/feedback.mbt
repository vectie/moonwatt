///|
/// CFF across RP00. The normalized divider
/// beta(s)/beta(0) = (1 + s*Rtop*C) / (1 + s*(Rtop || Rbottom)*C).
priv struct Feedback {
  zero : Double
  pole : Double
}

///|
fn feedback(pf : Double, regulator : PdnRegulator?) -> Feedback raise {
  if regulator is Some(r) {
    let _ = r.setpoint()
    guard pf >= 0 && pf <= 1000 else { fail("CFF out of range") }
    let zero = pf * r.upper_ohm * 1.0e-12
    return { zero, pole: zero * r.lower_ohm / (r.upper_ohm + r.lower_ohm), }
  }
  guard pf >= 0 && pf <= 220 else { fail("CFF out of range") }
  { zero: pf * 20.0e-9, pole: pf * 12.0e-9, }
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct PdnBand {
  at_237_mohm : Double
  peak_mohm : Double
  peak_hz : Double
  worst_10m : Double
  cross_hz : Double
  margin_deg : Double
  crossings : Int32
}

///|
/// Scan at 5 kHz resolution, including 2.370 MHz itself. Return ratio
/// is the averaged source admittance times the passive driving-point
/// impedance at LP0, not a measurement of internal controller gain.
pub fn Pdn::band(
  p : Pdn,
  d : PdnDrive,
  cff_pf~ : Double = 0,
  regulator~ : PdnRegulator? = None,
) -> PdnBand raise {
  let ff = feedback(cff_pf, regulator)
  let arms = p.arms(d)
  let src = p.branches.map(b => b.id).search("LP0").unwrap()
  let tau = 6.283185307179586
  let mut peak_mohm = 0.0
  let mut peak_hz = 0.0
  let mut worst_10m = 0.0
  let mut at_237_mohm = 0.0
  for i in 1..<=2000 {
    let f = i.to_double() * 5000
    let z = pdn_port(arms, tau * f, ff, src, recovery=p.recovery()).magnitude() *
      1000
    if f >= 1.0e6 && f <= 5.0e6 && z > peak_mohm {
      peak_mohm = z
      peak_hz = f
    }
    if f == 2.37e6 {
      at_237_mohm = z
    }
    worst_10m = worst_10m.max(z)
  }
  fn ratio(f : Double) -> Phasor raise {
    pdn_port(arms, tau * f, ff, src, recovery=p.recovery(), loop_gain=true)
  }
  let mut cross_hz = 0.0
  let mut margin_deg = 0.0
  let mut crossings = 0
  let mut prev = 1000.0
  let mut above = ratio(prev).magnitude() >= 1
  for i in 1..<=384 {
    let f = 1000.0 * @math.pow(10.0, i.to_double() / 96)
    let pass = ratio(f).magnitude() >= 1
    if pass != above {
      crossings += 1
      let mut a = prev
      let mut b = f
      for _ in 0..<22 {
        let mid = (a + b) / 2
        if (ratio(mid).magnitude() >= 1) == above {
          a = mid
        } else {
          b = mid
        }
      }
      let t = ratio(b)
      let angle = @math.atan2(t.im, t.re) * 360 / tau
      let pm = if angle > 0 { angle - 180 } else { angle + 180 }
      if crossings == 1 || pm < margin_deg {
        margin_deg = pm
        cross_hz = b
      }
    }
    prev = f
    above = pass
  }
  {
    at_237_mohm,
    peak_hz,
    peak_mohm,
    worst_10m,
    cross_hz,
    margin_deg,
    crossings,
  }
}

///|
/// Independent of the coarse logarithmic display. The maximum includes
/// both band edges, so a displaced peak still counts.
#derive(Eq, ToJson, FromJson)
pub(all) struct PdnLowBand {
  at_270_mohm : Double
  peak_mohm : Double
  peak_hz : Double
  excess_mohm : Double
}

///|
pub fn Pdn::low_band(
  p : Pdn,
  d : PdnDrive,
  cff_pf~ : Double = 0,
  regulator~ : PdnRegulator? = None,
) -> PdnLowBand raise {
  p.low_sweep(d, 0, cff_pf~, regulator~).0
}

///|
/// 401 points from 100 through 500 kHz, including the 270 kHz cursor.
pub fn Pdn::low_sweep(
  p : Pdn,
  d : PdnDrive,
  budget_mv : Double,
  cff_pf~ : Double = 0,
  regulator~ : PdnRegulator? = None,
) -> (PdnLowBand, ImpedanceSweep) raise {
  let sweep = p.port_sweep(d, budget_mv, cff_pf, true, regulator)
  let z = sweep.milliohms
  let peak_mohm = z[sweep.peak]
  let summary : PdnLowBand = {
    at_270_mohm: z[170],
    peak_mohm,
    peak_hz: sweep.hz[sweep.peak],
    excess_mohm: peak_mohm - z[0].max(z[400]),
  }
  (summary, sweep)
}

///|
/// Adjust a discrete series resistor without scaling it as MLCC ESR.
/// A removed remote capacitor opens its series branch.
pub fn Pdn::bulk_resistor(
  p : Pdn,
  installed_mohm : Double,
  trial_mohm : Double,
) -> Pdn raise {
  guard installed_mohm >= 0 && trial_mohm >= 0 && trial_mohm.is_finite() else {
    fail("Invalid damping resistance")
  }
  let branches = p.branches.copy()
  for i, b in branches {
    if b.id == "CFB0" {
      guard b.mohm >= installed_mohm else {
        fail("RDM0 is absent from the branch")
      }
      branches[i] = { ..b, mohm: b.mohm - installed_mohm + trial_mohm, }
    }
  }
  { ..p, branches, }
}
