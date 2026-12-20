///|
/// Four identical 1 mΩ links plus the 12 mΩ load line. A 10 µF
/// capacitor at the regulator port makes a simple known RC network.
fn reference_pdn() -> Pdn {
  let feed : PdnBranch = {
    id: "LP0",
    src: 0,
    dst: -1,
    mohm: 0,
    via_nh: 0,
    nh: 0.01,
    uf: 0,
    esr: 0,
    esl: 0,
  }
  let branches = [
    feed,
    { ..feed, id: "CP01", nh: 0, uf: 10, esr: 5, esl: 0.4, },
  ]
  for i in 1..<=4 {
    branches.push({
      ..feed,
      id: "In3-\{i}",
      src: i,
      dst: i - 1,
      mohm: 1,
      nh: 0.1,
    })
  }
  { branches, load_mohm: None, restoration_us: None, lp_uh: 2.2, }
}

///|
test "complex port solve agrees with closed form at every frequency" {
  let p = reference_pdn()
  let d = pdn_default()
  let z = p.sweep(d, 20)
  assert_eq(z.hz.length(), 241)
  for i, hz in z.hz {
    let w = hz * 6.283185307179586
    let src : Phasor = { re: 0.012, im: w * 9.61e-9, }
    let cap : Phasor = { re: 0.005, im: w * 0.4e-9 - 1.0e5 / w, }
    let result = src.parallel(cap).plus({ re: 0.004, im: w * 4.0e-10, })
    assert_true((z.milliohms[i] - result.magnitude() * 1000).abs() < 1.0e-6)
  }
  assert_true(z.target is Some(t) && (t - 100.0 / 3).abs() < 1.0e-8)
  assert_eq(p.sweep({ ..d, high: d.idle, }, 20).target, None)
}

///|
test "transient DC limit agrees with the exact resistive path" {
  let p = reference_pdn()
  let (a, s) = p.simulate(
    { ..pdn_default(), idle: 0.5, high: 0.5, ripple: false, },
    rate=300,
  )
  assert_true((s.idle_v - 0.992).abs() < 1.0e-7)
  assert_true(s.ripple_mv < 0.0001)
  assert_true(a.signals["Source"].all(i => (i - 0.5).abs() < 1.0e-6))
  assert_true(a.signals["U22 FP10"].all(v => (v - 0.992).abs() < 1.0e-7))
}

///|
test "zero slew time and singular or missing ports cannot yield a capture" {
  let p = reference_pdn()
  assert_true(
    (Some(p.simulate({ ..pdn_default(), rise_ns: 0, })) catch { _ => None })
    is None,
  )
  let floating = { ..p, branches: p.branches.filter(b => b.src != 3), }
  assert_true(
    (Some(floating.sweep(pdn_default(), 20)) catch { _ => None }) is None,
  )
}

///|
test "inductor limits are enforced without changing the load step" {
  let p = reference_pdn()
  let (a, s) = p.simulate({ ..pdn_default(), high: 1.2, }, rate=600)
  assert_true(
    s.rise_a_us <= 4.0 / p.lp_uh + 1.0e-8 &&
    s.fall_a_us <= 1.0 / p.lp_uh + 1.0e-8,
  )
  assert_eq(a.signals["Load"][6 * a.rate], 0.4)
  assert_true((a.signals["Load"][7 * a.rate] - 1.2).abs() < 1.0e-9)
  assert_true((a.signals["Load"][25 * a.rate] - 0.4).abs() < 1.0e-9)
  assert_eq(a.signals["Source"].length(), 36 * a.rate + 1)
}
