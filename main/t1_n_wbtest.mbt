///|
fn n_load(name : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-n/T1-N." + name))
}

///|
test "N links the scope, the archived M network and both sides of the board" {
  let d : T1Layout = @json.from_json(n_load("json"))
  let report = n_load("compare.json")
  let s = t1_standard(report, rev="N").pdn.unwrap()
  let m = t1_initial("scope", rev="N").change(OpenT1(Some(d)))
  assert_eq(t1_plot_url(m), "/?source=t1&view=scope&rev=N")
  assert_eq((t1_previous("N"), t1_path("N")), ("M", "/t1-n/T1-N."))
  assert_eq(t1_layers("N"), t1_layers("M"))
  assert_true(s.prior() == t1_pdn(m_load("compare.json"), rev="M").current())
  assert_true((Some(t1_pdn(report, rev="M")) catch { _ => None }) is None)
  assert_true(
    (Some(t1_pdn(m_load("compare.json"), rev="N")) catch { _ => None }) is None,
  )
  for
    (pad, net, rear) in [
      ("RDM0:2", "DAMP0", true),
      ("RDM0:1", "GND", true),
      ("CFB0:2", "DAMP0", true),
      ("CFF0:2", "FB0", false),
    ] {
    let q = m.change(SetT1("inspect", pad))
    assert_eq((q.net, q.view, q.rear), (net, "layout", rear))
  }
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let html = t1_l_heading(emit, s).render_to_string()
  for
    text in [
      "32 PWM phases", "19.08", "19.866", "18.766", "Minimum 974.196", "Rev N",
    ] {
    assert_true(html.contains(text))
  }
}

///|
test "N uses the right CFF0 on both boards, separate probes and the same load" {
  let s = t1_pdn(n_load("compare.json"), rev="N")
  let t = T1Instrument::new(s)
  let a = t.lab.trace.unwrap()
  let b = t.lab.held.unwrap()
  assert_true(!t.lab.dirty && a.signals.length() == 10)
  assert_true((t.before.dip_mv - s.before.dip_mv).abs() < 1.0e-6)
  assert_true((t.after.dip_mv - s.after.dip_mv).abs() < 1.0e-6)
  assert_eq(a.signals["Load"], b.signals["Load"])
  assert_true(b.signals["RDM0 drop"].all(x => x == 0))
  for i, v in a.signals["RDM0 drop"] {
    assert_true((v - 0.033 * a.signals["CFB0 current"][i]).abs() < 1.0e-9)
  }
  assert_eq(
    (
      scope_unit("RDM0 drop N"),
      scope_unit("CFB0 current N"),
      scope_unit("Source N"),
      scope_unit("Load N"),
    ),
    ("V", "A", "A", "A"),
  )
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let m = t1_initial("scope", rev="N").change(Instrument(Some(t)))
  let html = t1_scope(emit, m.change(Probe("scope-second", "CFB0 current"))).render_to_string()
  for
    text in [
      "Solid N · dashed M", "Run M + N", "CFB0 current", "Reduced C", "RDM0 short",
      "RDM0 · DAMP0", "1.4 A step", "1.4 A release", "25.804 mV below 1 V",
    ] {
    assert_true(html.contains(text))
  }
}

///|
test "N scope cursor selects the exact low-band peak, not a nearby log sample" {
  let s = t1_pdn(n_load("compare.json"), rev="N")
  let t = T1Instrument::new(s)
  let q = t.detail.unwrap()
  assert_true(
    t.zoom &&
    q.actual.hz.length() == 401 &&
    q.actual.hz[t.lab.frequency] == 270000,
  )
  assert_true(
    q.actual.hz[q.actual.peak] == 282000 && q.base.hz[q.base.peak] == 279000,
  )
  assert_true(q.actual.first_over is None && q.base.first_over is Some(_))
  assert_true((q.m.peak_mohm - s.low_m.unwrap().peak_mohm).abs() < 1.0e-7)
  assert_true((q.n.peak_mohm - s.low_n.unwrap().peak_mohm).abs() < 1.0e-7)
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let m = t1_initial("scope", rev="N")
    .change(Instrument(Some(t)))
    .change(Probe("mode", "z"))
  let html = t1_scope(emit, m.change(Probe("scope-frequency", "182"))).render_to_string()
  for
    text in [
      "Dashed M",
      "At 270 kHz",
      "Full spectrum",
      "18.766 mΩ",
      pi_frequency(282000),
      "500 kHz",
    ] {
    assert_true(html.contains(text))
  }
  let right = t.update("scope-frequency", "900")
  assert_eq(right.lab.frequency, 400)
  let full = right.update("range", "all")
  assert_true(
    !full.zoom &&
    full.lab.frequency == 117 &&
    full.sweep.unwrap().0.hz.length() == 241,
  )
  assert_eq(full.update("scope-frequency", "900").lab.frequency, 240)
  assert_eq(full.update("range", "low").lab.frequency, 170)
  let over = t1_scope(emit, m.change(Probe("preset", "small-ac"))).render_to_string()
  assert_true(over.contains("Max · 100–500 kHz · over"))
}

///|
test "N preset and manual changes replay ablations, open circuit and stress" {
  let t = T1Instrument::new(t1_pdn(n_load("compare.json"), rev="N"))
  let short = t.update("preset", "bypass")
  assert_true(short.before == t.before && short.after.dip_mv > 19.3)
  assert_true(short.lab.trace.unwrap().signals["RDM0 drop"].all(v => v == 0))
  let open = t.update("scope-edit-CFB0", "0").update("run", "")
  assert_true(
    !open.lab.dirty &&
    open.lab.trace.unwrap().signals["CFB0 current"].all(i => i == 0),
  )
  let limits = t.update("scope-edit-RDM0", "151").update("run", "")
  assert_true(limits.lab.dirty && limits.lab.error.contains("RDM0"))
  let small = limits.update("preset", "small-ac")
  assert_true(
    !small.lab.dirty &&
    small.after.dip_mv < 20 &&
    small.detail.unwrap().n.peak_mohm > 20,
  )
  let worst = small.update("scope-edit-phase", "135").update("run", "")
  assert_true((worst.after.dip_mv - 19.8655).abs() < 0.001)
  let stress = t.update("preset", "stress")
  assert_true(
    stress.after.dip_mv > 28 &&
    stress.after.overshoot_mv > 9 &&
    stress.lab.cursor == 6 * 1200,
  )
  let release = stress.update("preset", "heavy")
  assert_true(release.after == t.after && release.lab.cursor == 24 * 600)
  assert_eq(release.update("preset", "step").lab.cursor, 6 * 600)
}
