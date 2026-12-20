///|
test "transfer ripple is independent of external series load resistance and PWM trigger phase" {
  let feed : @power.PdnBranch = {
    id: "LP0",
    src: 0,
    dst: -1,
    mohm: 1,
    via_nh: 0,
    nh: 0,
    esr: 0,
    esl: 0,
    uf: 0,
  }
  let r : @power.PdnRegulator = {
    upper_ohm: 3600,
    lower_ohm: 4990,
    ref_v: 0.6,
    leak_na: 0,
    pwm_mhz: 2.4,
  }
  let d = @power.pdn_default()
  fn chain(mohm : Double) -> @power.Pdn {
    let branches = [feed]
    for i in 1..<=4 {
      branches.push({ ..feed, id: "link", src: i, dst: i - 1, mohm, })
    }
    { branches, load_mohm: None, restoration_us: None, lp_uh: 1, }
  }
  let a = chain(1).pwm_ripple_mv(d, r, 820)
  let b = chain(100).pwm_ripple_mv({ ..d, phase: 0.8, }, r, 820)
  assert_true(a > 0 && (a - b).abs() < 1.0e-7)
}
