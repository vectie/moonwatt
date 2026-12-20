///|
fn p_load(s : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-p/T1-P." + s))
}

///|
test "P is a separate revision and only opens a matching study" {
  let d : T1Layout = @json.from_json(p_load("json"))
  let report = p_load("compare.json")
  let s = t1_standard(report, rev="P").pdn.unwrap()
  let m = t1_initial("scope", rev="P").change(OpenT1(Some(d)))
  assert_eq(t1_plot_url(m), "/?source=t1&view=scope&rev=P")
  assert_eq((t1_previous("P"), t1_path("P")), ("O", "/t1-p/T1-P."))
  assert_eq(t1_layers("P"), t1_layers("O"))
  assert_true(s.prior() == t1_pdn(o_load("compare.json"), rev="O").current())
  assert_true((Some(t1_pdn(report, rev="O")) catch { _ => None }) is None)
  assert_true(
    (Some(t1_pdn(o_load("compare.json"), rev="P")) catch { _ => None }) is None,
  )
  for
    (pad, net, back) in [
      ("RDM0:2", "DAMP0", true),
      ("U30:6", "FB0", false),
      ("RP00:1", "FP10", false),
    ] {
    let next = m.change(SetT1("inspect", pad))
    assert_eq((next.net, next.rear, next.view), (net, back, "layout"))
  }
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let overview = t1_l_heading(emit, s).render_to_string()
  for
    label in [
      "Rev P", "800 ns", "32 PWM phases", "Cold limits", "HOLD", "114 µF", "47 µF",
      "1–5 MHz", "O-cold", "P-cold", "2000 ns", "Outside",
    ] {
    assert_true(overview.contains(label))
  }
  let power = t1_power_d(emit, m).render_to_string()
  assert_true(power.contains("1.033 V") && power.contains("TPS62A02APDDCR"))
}

///|
test "P compares both sources at 800 ns with the correct resistor drop and matched PWM clock" {
  let s = t1_pdn(p_load("compare.json"), rev="P")
  let t = T1Instrument::new(s)
  assert_false(t.lab.dirty)
  assert_true(
    (t.before.minimum_v - s.before.minimum_v).abs() < 1.0e-9 &&
    (t.after.maximum_v - s.after.maximum_v).abs() < 1.0e-9,
  )
  let q = t.detail.unwrap()
  assert_true((q.base.milliohms[182] - s.at_282_o.unwrap()).abs() < 1.0e-8)
  assert_true((q.actual.milliohms[182] - s.at_282_p.unwrap()).abs() < 1.0e-8)
  assert_true(q.actual.peaks.is_empty() && !q.base.peaks.is_empty())
  let a = t.lab.held.unwrap()
  let b = t.lab.trace.unwrap()
  assert_true(a.signals["Load"] == b.signals["Load"])
  for (trace, ohms) in [(a, 0.015), (b, 0.033)] {
    for i, v in trace.signals["RDM0 drop"] {
      assert_true((v - ohms * trace.signals["CFB0 current"][i]).abs() < 1.0e-10)
    }
  }
  for signal in ["Source P", "CFB0 current P", "Load P"] {
    assert_eq(scope_unit(signal), "A")
  }
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let m = t1_initial("scope", rev="P").change(Instrument(Some(t)))
  let page = t1_scope(emit, m).render_to_string()
  for
    label in [
      "Solid P · dashed O", "Run O + P", "50% C", "Cold low", "Cold high", "Both · VFB",
      "RDM0 33 mΩ", "20 MHz steady", "Source response",
    ] {
    assert_true(page.contains(label))
  }
  let z = t1_scope(emit, m.change(Probe("mode", "z"))).render_to_string()
  assert_true(
    z.contains("Dashed O") &&
    z.contains("282 kHz") &&
    z.contains("P · no interior peaks"),
  )
  assert_eq(t.update("range", "full").update("range", "low").lab.frequency, 182)
}

///|
test "P scope reproduces O failures, paired and unpaired P recovery and the out-of-range control" {
  let t = T1Instrument::new(t1_pdn(p_load("compare.json"), rev="P"))
  for
    preset in [
      "step", "fast", "reduced", "stress", "cold-low", "cold-high", "paired-low",
      "paired-high", "lower", "upper",
    ] {
    let x = t.update("preset", preset)
    assert_true(
      !x.lab.dirty && x.after.minimum_v >= 0.98 && x.after.maximum_v <= 1.05,
    )
    let (o, p) = x.ripple20.unwrap()
    assert_true(o > 0 && p > 0)
    if preset == "cold-low" || preset == "cold-high" {
      assert_true(x.before.minimum_v < 0.98 || x.before.maximum_v > 1.05)
      assert_true(
        x.after.effective_uf == 37 &&
        x.before.effective_uf < 18 &&
        x.lab.trace.unwrap().rate == 1200,
      )
    }
  }
  let bad = t.update("preset", "beyond")
  let mixed = t.update("preset", "mixed")
  let screened = t.update("preset", "screened")
  assert_true(mixed.after.maximum_v > 1.05 && screened.after.maximum_v <= 1.05)
  assert_true(
    mixed.after.effective_uf == 37 && screened.after.effective_uf == 37,
  )
  assert_true(bad.after.maximum_v > 1.05)
  let hot = bad.update("scope-edit-pole", "1600").update("run", "")
  assert_true(hot.after.maximum_v <= 1.05)
  let release = hot.update("preset", "heavy")
  assert_true(release.after == t.after && release.lab.cursor == 24 * 600)
  let edit = t.update("scope-edit-CFF0", "330").update("run", "")
  assert_true(edit.before == t.before && edit.after != t.after)
  let clock = t.update("scope-edit-pwm", "2").update("run", "")
  assert_true(clock.before != t.before && clock.after != t.after)
}
