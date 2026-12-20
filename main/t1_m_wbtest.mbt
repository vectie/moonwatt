///|
fn m_load(name : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-m/T1-M." + name))
}

///|
test "M routes feedback to front copper and preserves the L comparison" {
  let d : T1Layout = @json.from_json(m_load("json"))
  let s = t1_standard(m_load("compare.json"), rev="M")
  let m = t1_initial("scope", rev="M").change(OpenT1(Some(d)))
  assert_eq(t1_plot_url(m), "/?source=t1&view=scope&rev=M")
  assert_eq(t1_previous("M"), "L")
  assert_eq(t1_layers("M"), t1_layers("L"))
  assert_eq(t1_path("M"), "/t1-m/T1-M.")
  assert_eq(s.after.openings.unwrap().hits.length(), 9)
  assert_true(
    s.pdn.unwrap().prior() == t1_pdn(l_load("compare.json")).current(),
  )
  let pin = m.change(SetT1("inspect", "CFF0:2"))
  assert_eq(
    (pin.net, pin.view, pin.selection, pin.rear),
    ("FB0", "layout", "CFF0", false),
  )
  let cap = m.change(SetT1("inspect", "CF04:1"))
  assert_eq((cap.net, cap.selection, cap.rear), ("FP10", "CF04", true))
  assert_true(
    (Some(t1_pdn(m_load("compare.json"), rev="L")) catch { _ => None }) is None,
  )
  assert_true(
    (Some(t1_pdn(l_load("compare.json"), rev="M")) catch { _ => None }) is None,
  )
}

///|
test "scope replays L and M on one clock with correct units and model labels" {
  let s = t1_pdn(m_load("compare.json"), rev="M")
  let t = T1Instrument::new(s)
  assert_true(!t.lab.dirty && t.lab.trace.unwrap().signals.length() == 8)
  assert_true((t.after.overshoot_mv - s.after.overshoot_mv).abs() < 0.0001)
  assert_true((t.before.dip_mv - s.before.dip_mv).abs() < 0.0001)
  let (prior, current) = t.bands.unwrap()
  assert_true(
    (prior.at_237_mohm - s.band_l.unwrap().at_237_mohm).abs() < 0.0001,
  )
  assert_true((current.peak_mohm - s.band_m.unwrap().peak_mohm).abs() < 0.0001)
  let tr = t.lab.trace.unwrap()
  assert_true(tr.signals["Load"] == t.lab.held.unwrap().signals["Load"])
  assert_eq(
    (scope_unit("Load M"), scope_unit("Source M"), scope_unit("FB0 M")),
    ("A", "A", "V"),
  )
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let state = t1_initial("scope", rev="M").change(Instrument(Some(t)))
  let html = t1_scope(emit, state.change(Probe("scope-second", "FB0"))).render_to_string()
  for
    phrase in [
      "Solid M · dashed L", "Run L + M", "FB0", "LP0 out", "1.4 A release", "CFF0",
      "Combined stress",
    ] {
    assert_true(html.contains(phrase))
  }
  let ac = t1_scope(emit, state.change(Probe("mode", "z"))).render_to_string()
  for
    phrase in [
      "Dashed L", "2.370 MHz", "2.371 MHz", "M peaks", "Model phase margin",
    ] {
    assert_true(ac.contains(phrase))
  }
  let heading = t1_l_heading(emit, s).render_to_string()
  assert_true(heading.contains("Rev M") && heading.contains("20.11 → 4.59"))
}

///|
test "M scope edits leave L unchanged and reproduce exported sensitivity" {
  let s = t1_pdn(m_load("compare.json"), rev="M")
  let t = T1Instrument::new(s)
  let off = t.update("scope-edit-CFF0", "0").update("run", "")
  assert_true(
    !off.lab.dirty && off.before == t.before && off.after.overshoot_mv > 7,
  )
  let lp = t.update("scope-edit-LP0", "2.2").update("run", "")
  assert_true(lp.after.overshoot_mv > 20 && lp.before == t.before)
  let bad = t.update("scope-edit-CFF0", "221").update("run", "")
  assert_true(bad.lab.dirty && bad.lab.error.contains("CFF0"))
  let stress = bad.update("preset", "stress")
  assert_true(
    !stress.lab.dirty &&
    stress.after.dip_mv > 32 &&
    stress.lab.trace.unwrap().rate == 1200,
  )
  assert_eq(stress.lab.cursor, 24 * 1200)
  let restored = stress.update("preset", "heavy")
  assert_true(restored.after == t.after && restored.before == t.before)
  assert_eq(restored.lab.cursor, 24 * 600)
  assert_true(t.update("preset", "open").after == off.after)
  assert_true(t.update("preset", "nominal").after.overshoot_mv < 3)
}

///|
test "M flags wide band and transient misses despite the lower peak" {
  let s = t1_pdn(m_load("compare.json"), rev="M")
  let t = T1Instrument::new(s)
  let (a, b) = t.bands.unwrap()
  let html = t1_band_summary(a, b, Some(20)).render_to_string()
  assert_true(html.contains("5 kHz–10 MHz · over"))
  assert_false(html.contains("1–5 MHz · over"))
  assert_false(
    t1_band_summary(a, b, None).render_to_string().contains("· over"),
  )
  let dip = t1_pdn_summary(s.before, s.after, rev="M").render_to_string()
  assert_true(dip.contains("over 20 mV"))
  assert_true(t1_m_preset("heavy") == Some(t.lab.edits))
  assert_true(
    t1_m_preset("stress") == Some(t.update("preset", "stress").lab.edits),
  )
}
