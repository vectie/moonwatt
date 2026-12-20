///|
fn o_load(name : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-o/T1-O." + name))
}

///|
test "O links its own reviewed model, previous N and both sides of the same layout" {
  let d : T1Layout = @json.from_json(o_load("json"))
  let report = o_load("compare.json")
  let s = t1_standard(report, rev="O").pdn.unwrap()
  let m = t1_initial("scope", rev="O").change(OpenT1(Some(d)))
  assert_eq(t1_plot_url(m), "/?source=t1&view=scope&rev=O")
  assert_eq((t1_previous("O"), t1_path("O")), ("N", "/t1-o/T1-O."))
  assert_eq(t1_layers("O"), t1_layers("N"))
  assert_true(s.prior() == t1_pdn(n_load("compare.json"), rev="N").current())
  assert_true((Some(t1_pdn(report, rev="N")) catch { _ => None }) is None)
  assert_true(
    (Some(t1_pdn(n_load("compare.json"), rev="O")) catch { _ => None }) is None,
  )
  for
    (pad, net, rear) in [
      ("RDM0:2", "DAMP0", true),
      ("U30:6", "FB0", false),
      ("U30:5", "PG0", false),
      ("RP00:1", "FP10", false),
    ] {
    let q = m.change(SetT1("inspect", pad))
    assert_eq((q.net, q.view, q.rear), (net, "layout", rear))
  }
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let html = t1_l_heading(emit, s).render_to_string()
  for
    text in [
      "Rev O", "32 PWM phases", "980–1050 mV", "paired-low", "cold-high", "Outside",
      "At 282 kHz", "Effective capacitance", "↓ Low", "↑ High", "Cold min",
    ] {
    assert_true(html.contains(text))
  }
  let power = t1_power_d(emit, m).render_to_string()
  assert_true(power.contains("TPS62A02APDDCR") && power.contains("1.033 V"))
  let loads = d_allocations().map(s => try! @string.parse_int(s))
  let old = @opt.budget_d(loads).unwrap()
  let fresh = @opt.budget_d(loads, fp10_v=s.regulator.unwrap().setpoint()).unwrap()
  assert_true(
    fresh.aux > old.aux && fresh.input_w > old.input_w && fresh.rt == old.rt,
  )
}

///|
test "O scope uses different regulators and PWM clocks on a shared load timebase" {
  let s = t1_pdn(o_load("compare.json"), rev="O")
  let t = T1Instrument::new(s)
  assert_false(t.lab.dirty)
  assert_true((t.before.minimum_v - s.before.minimum_v).abs() < 1.0e-8)
  assert_true((t.after.minimum_v - s.after.minimum_v).abs() < 1.0e-8)
  let a = t.lab.trace.unwrap()
  let b = t.lab.held.unwrap()
  assert_true(a.signals["Load"] == b.signals["Load"])
  for (trace, ohms) in [(a, 0.015), (b, 0.033)] {
    assert_true(trace.signals["RDM0 drop"].any(x => x > 0))
    for i, v in trace.signals["RDM0 drop"] {
      assert_true((v - ohms * trace.signals["CFB0 current"][i]).abs() < 1.0e-10)
    }
  }
  assert_eq(
    (
      scope_unit("Source O"),
      scope_unit("Load O"),
      scope_unit("CFB0 current O"),
      scope_unit("RDM0 drop O"),
    ),
    ("A", "A", "A", "V"),
  )
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let m = t1_initial("scope", rev="O").change(Instrument(Some(t)))
  let html = t1_scope(emit, m).render_to_string()
  for
    text in [
      "Solid O · dashed N", "Run N + O", "Minimum", "Maximum", "Paired high", "Combined stress",
      "O · VFB", "RP00 · FP10", "RDM0 15 mΩ",
    ] {
    assert_true(html.contains(text))
  }
  let z = t1_scope(emit, m.change(Probe("mode", "z"))).render_to_string()
  assert_true(
    z.contains("Dashed N") &&
    z.contains("282 kHz") &&
    z.contains("O · no interior peaks"),
  )
  assert_eq(t.lab.frequency, 182)
  assert_eq(t.update("range", "full").update("range", "low").lab.frequency, 182)
  let q = t.detail.unwrap()
  assert_true(q.base.peaks.contains(182) && q.actual.peaks.is_empty())
  assert_true((q.actual.milliohms[182] - s.at_282_o.unwrap()).abs() < 1.0e-6)
}

///|
test "O edits demonstrate absolute limits and expose slower feedback without altering N" {
  let t = T1Instrument::new(t1_pdn(o_load("compare.json"), rev="O"))
  let slow = t.update("preset", "equal")
  assert_true(
    slow.before == t.before && !slow.detail.unwrap().actual.peaks.is_empty(),
  )
  let bad = t.update("scope-edit-RP01", "1000").update("run", "")
  assert_true(bad.lab.dirty && bad.lab.error.contains("RP00"))
  let off = t.update("scope-edit-RP01", "5400").update("run", "")
  assert_true(off.after.minimum_v < 0.98 && off.after.dip_mv < 20)
  assert_true(
    t1_o_voltage(off.before, off.after)
    .render_to_string()
    .contains("below 980 mV"),
  )
  let high = t
    .update("preset", "cold-high")
    .update("scope-edit-phase", "303.75")
    .update("run", "")
  assert_true(high.after.maximum_v > 1.05)
  assert_true(
    t1_o_voltage(high.before, high.after)
    .render_to_string()
    .contains("above 1050 mV"),
  )
  for
    name in ["reduced", "stress", "lower", "upper", "paired-low", "paired-high"] {
    let x = t.update("preset", name)
    assert_true(
      !x.lab.dirty && x.after.minimum_v >= 0.98 && x.after.maximum_v <= 1.05,
    )
    if name != "reduced" {
      assert_true(
        x.before.minimum_v < 0.97 && x.lab.trace.unwrap().rate == 1200,
      )
    }
  }
  let reset = high.update("preset", "heavy")
  assert_true(reset.after == t.after && reset.lab.cursor == 24 * 600)
}
