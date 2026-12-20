///|
/// CFF across RP00 (20 kΩ), RP01 = 30 kΩ. The normalized divider
/// beta(s)/beta(0) = (1 + s*Rtop*C) / (1 + s*(Rtop || Rbottom)*C).
priv struct Feedback {
  zero : Double
  pole : Double
}

///|
fn feedback(pf : Double) -> Feedback raise {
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
pub fn Pdn::band(p : Pdn, d : PdnDrive, cff_pf~ : Double = 0) -> PdnBand raise {
  let ff = feedback(cff_pf)
  let arms = p.arms(d)
  let src = p.branches.map(b => b.id).search("LP0").unwrap()
  let tau = 6.283185307179586
  let mut peak_mohm = 0.0
  let mut peak_hz = 0.0
  let mut worst_10m = 0.0
  let mut at_237_mohm = 0.0
  for i in 1..<=2000 {
    let f = i.to_double() * 5000
    let z = pdn_port(arms, tau * f, ff, src).magnitude() * 1000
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
    pdn_port(arms, tau * f, ff, src, loop_gain=true)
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
