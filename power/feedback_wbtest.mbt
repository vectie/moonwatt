///|
test "CFF scales the source, not the series escapes or the capacitor" {
  let p = reference_pdn()
  let d = pdn_default()
  let z = p.sweep(d, 20, cff_pf=47)
  for i, hz in z.hz {
    let w = 6.283185307179586 * hz
    let launch : Phasor = { re: 0.012, im: w * 9.61e-9, }
    // Compute beta independently from physical R // C, followed by Rbottom.
    let y : Phasor = { re: 1.0 / 20000, im: w * 47.0e-12, }
    let inverse_beta = y
      .inv()
      .plus({ re: 30000, im: 0, })
      .times({ re: 1.0 / 50000, im: 0, })
    let cap : Phasor = { re: 0.005, im: w * 0.4e-9 - 1.0e5 / w, }
    let total = launch
      .times(inverse_beta)
      .parallel(cap)
      .plus({ re: 0.004, im: w * 4.0e-10, })
    assert_true((total.magnitude() * 1000 - z.milliohms[i]).abs() < 1.0e-6)
  }
  let b = p.band(d, cff_pf=47)
  assert_true(b.crossings >= 1)
  assert_true(
    b.peak_hz >= 1.0e6 &&
    b.peak_hz <= 5.0e6 &&
    b.peak_mohm >= b.at_237_mohm &&
    b.worst_10m >= b.peak_mohm,
  )
}

///|
test "open CFF preserves archived captures and the physical divider ratio" {
  let p = reference_pdn()
  let d = pdn_default()
  let (raw, a) = p.simulate(d)
  let (t, b) = p.simulate(d, probe_fb=true, cff_pf=0)
  assert_true(a == b && t.signals.length() == 8)
  for id, v in raw.signals {
    assert_true(v == t.signals[id])
  }
  for i, v in t.signals["LP0 out"] {
    assert_true((v * 0.6 - t.signals["FB0"][i]).abs() < 1.0e-12)
  }
}

///|
test "time domain FB0 satisfies KCL through fast edges and slew clipping" {
  let p = reference_pdn()
  let (t, _) = p.simulate(
    { ..pdn_default(), high: 1.4, rise_ns: 20, },
    cff_pf=47,
    probe_fb=true,
  )
  let vin = t.signals["LP0 out"]
  let fb = t.signals["FB0"]
  let mut peak = 0.0
  for i in 2..<vin.length() {
    let dv = 3.0 * (vin[i] - fb[i]) -
      4.0 * (vin[i - 1] - fb[i - 1]) +
      vin[i - 2] -
      fb[i - 2]
    let ic = 47.0e-12 * dv * t.rate.to_double() * 0.5e6
    peak = peak.max(ic.abs())
    assert_true(((vin[i] - fb[i]) / 20000 + ic - fb[i] / 30000).abs() < 1.0e-12)
  }
  assert_true(peak > 1.0e-9)
}

///|
test "feedback leaves DC load line alone and rejects invalid values in both solvers" {
  let p = reference_pdn()
  let d = { ..pdn_default(), idle: 0.5, high: 0.5, ripple: false, }
  let (t, s) = p.simulate(d, cff_pf=47, probe_fb=true)
  assert_true((s.idle_v - 0.992).abs() < 1.0e-7)
  assert_true((t.signals["FB0"][2000] - 0.5964).abs() < 1.0e-7)
  for pf in [-1.0, 221.0] {
    assert_true((Some(p.sweep(d, 20, cff_pf=pf)) catch { _ => None }) is None)
    assert_true((Some(p.simulate(d, cff_pf=pf)) catch { _ => None }) is None)
    assert_true((Some(p.band(d, cff_pf=pf)) catch { _ => None }) is None)
  }
}
