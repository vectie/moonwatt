///|
test "dense low band includes exact 270 kHz and finds the independent RC peak and endpoints" {
  let p = reference_pdn()
  let band = p.low_band(pdn_default())
  fn exact(hz : Double) -> Double raise {
    let w = hz * 6.283185307179586
    let source : Phasor = { re: 0.012, im: w * 9.61e-9, }
    let cap : Phasor = { re: 0.005, im: w * 0.4e-9 - 1.0e5 / w, }
    source.parallel(cap).plus({ re: 0.004, im: w * 4.0e-10, }).magnitude() *
    1000
  }
  let mut peak = 0.0
  let mut freq = 0
  for k in 100..<=500 {
    let z = exact(k.to_double() * 1000)
    if z > peak {
      peak = z
      freq = k
    }
  }
  assert_true((band.at_270_mohm - exact(270000)).abs() < 1.0e-7)
  assert_true((band.peak_mohm - peak).abs() < 1.0e-7)
  assert_eq(band.peak_hz, freq.to_double() * 1000)
  assert_true(
    (band.excess_mohm - peak + exact(100000).max(exact(500000))).abs() < 1.0e-7,
  )
}

///|
test "series damping is independent of the dielectric and plane loss multipliers" {
  let p = reference_pdn()
  let b = { ..p.branches[1], id: "CFB0", mohm: 36, src: 2, }
  p.branches.push(b)
  let d = { ..pdn_default(), esr: 2, plane: 1.5, }
  let direct = p.bulk_resistor(33, 0)
  assert_true((p.arms(d)[6].r - 0.046).abs() < 1.0e-9)
  assert_true((direct.arms(d)[6].r - 0.013).abs() < 1.0e-9)
  assert_true(direct.bulk_resistor(0, 33) == p)
  assert_true((Some(p.bulk_resistor(33, -1)) catch { _ => None }) is None)
  assert_true((Some(direct.bulk_resistor(33, 0)) catch { _ => None }) is None)
  assert_true(p.low_band(d) != direct.low_band(d))
}

///|
test "current probe leaves port voltage unchanged and opens with the remote capacitor" {
  let p = reference_pdn()
  let d = pdn_default()
  let (open, _) = p.simulate(d, probe_bulk=true)
  assert_true(open.signals["CFB0 current"].all(i => i == 0))
  p.branches.push({ ..p.branches[1], id: "CFB0", mohm: 33, src: 2, })
  let (off, plain) = p.simulate(d)
  let (on, probed) = p.simulate(d, probe_bulk=true)
  assert_true(plain == probed && !off.signals.contains("CFB0 current"))
  let amps = on.signals["CFB0 current"]
  assert_eq(amps.length(), on.signals["Load"].length())
  assert_true(amps.any(x => x > 0.01) && amps.any(x => x < -0.01))
}
