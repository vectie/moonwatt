///|
fn l_load(name : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-l/T1-L." + name))
}

///|
test "L shares the six layer carrier and opens every core probe on the correct board side" {
  let d : T1Layout = @json.from_json(l_load("json"))
  let m = t1_initial("scope", rev="L").change(OpenT1(Some(d)))
  assert_eq(t1_plot_url(m), "/?source=t1&view=scope&rev=L")
  assert_eq(t1_layers("L"), t1_layers("K"))
  assert_eq(t1_previous("L"), "K")
  assert_eq(t1_initial("scope", rev="K").view, "compare")
  for rev in ["B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L"] {
    assert_true(@fs.path_exists("public" + t1_path(rev) + "json"))
    assert_eq(t1_initial("compare", rev~).rev, rev)
  }
  let s = t1_standard(l_load("compare.json"), rev="L")
  let study = s.pdn.unwrap()
  assert_eq(s.after.fp10_um, 22370)
  assert_eq(s.after.openings.unwrap().hits.length(), 9)
  for b in study.current().branches {
    if b.id.has_prefix("C") {
      let hit = m.change(SetT1("inspect", b.id + ":1"))
      assert_eq(
        (hit.net, hit.view, hit.selection, hit.rear),
        ("FP10", "layout", b.id, b.id != "CP01"),
      )
    }
  }
  let hit = m.change(SetT1("escape", "F7"))
  assert_eq(t1_return_sites(hit, d).length(), 9)
  assert_true(
    (Some(t1_standard(k_load("compare.json"), rev="L")) catch { _ => None })
    is None,
  )
}

///|
test "FP10 scope reproduces the native review and handles axis limits" {
  let study = t1_pdn(l_load("compare.json"))
  let t = T1Instrument::new(study)
  assert_true(!t.lab.dirty && t.lab.error == "")
  assert_true((t.before.dip_mv - study.before.dip_mv).abs() < 0.0001)
  assert_true((t.after.ripple_mv - study.after.ripple_mv).abs() < 0.0001)
  let trace = t.lab.trace.unwrap()
  assert_eq(trace.signals.length(), 6)
  let k = t.lab.held.unwrap()
  assert_true(k.signals["Load"] == trace.signals["Load"])
  assert_eq(scope_unit("Source K"), "A")
  assert_eq(scope_unit("U22 FP10 L"), "V")
  let next = t
    .update("scope-span", "1")
    .update("scope-cursor", "99000")
    .update("scope-first", "CFB0")
  assert_eq(next.lab.cursor, 21600)
  assert_eq(next.lab.first, "CFB0")
  assert_eq(next.update("scope-span", "180").lab.span, 1)
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let view = t1_initial("scope", rev="L").change(Instrument(Some(next)))
  let html = t1_scope(emit, view).render_to_string()
  assert_true(html.contains("Solid L") && html.contains("CFB0"))
  let ac = t1_scope(emit, view.change(Probe("mode", "z"))).render_to_string()
  assert_true(ac.contains("2.371 MHz") && ac.contains("L peaks"))
  assert_true(t1_l_heading(emit, study).render_to_string().contains("66.01"))
}

///|
test "component experiments preserve the K reference and reset when requested" {
  let t = T1Instrument::new(t1_pdn(l_load("compare.json")))
  let trial = t.update("scope-edit-CFB0", "0")
  assert_true(trial.lab.dirty)
  let run = trial.update("run", "")
  assert_false(run.lab.dirty)
  assert_true(run.before == t.before)
  assert_true(
    (t.after.effective_uf - run.after.effective_uf - 15.4).abs() < 0.0001,
  )
  assert_true(run.after != t.after)
  let edited = run.update("scope-edit-rise", "20").update("run", "")
  assert_eq(edited.lab.cursor, 7200)
  assert_eq(edited.lab.trace.unwrap().rate, 1200)
  assert_true(edited.update("reset", "").after == t.after)
}

///|
test "a larger load exposes the LP0 release trade-off at 1.4 A" {
  let t = T1Instrument::new(t1_pdn(l_load("compare.json")))
    .update("scope-edit-high", "1.4")
    .update("run", "")
  assert_true(
    t.after.dip_mv < t.before.dip_mv &&
    t.after.overshoot_mv > 20 &&
    t.before.overshoot_mv < 17,
  )
  let html = t1_pdn_summary(t.before, t.after).render_to_string()
  assert_true(html.contains("Release rise · higher in L"))
  assert_false(
    html.contains("Load dip · higher") ||
    html.contains("Effective C · higher"),
  )
}

///|
test "invalid or stale scope inputs cannot be displayed as fresh captures" {
  let t = T1Instrument::new(t1_pdn(l_load("compare.json")))
  for
    (id, v) in [
      ("high", "0.3"),
      ("CP01", "0"),
      ("esr", "-1"),
      ("rise", "10ns"),
      ("phase", "361"),
      ("via", "NaN"),
    ] {
    let bad = t.update("scope-edit-" + id, v).update("run", "")
    assert_true(bad.lab.dirty && bad.lab.error != "")
  }
  let failed = t1_initial("scope", rev="L").change(Instrument(None))
  assert_true(
    failed.scope_failed && !failed.change(Probe("retry", "")).scope_failed,
  )
}

///|
test "independent AC parameters affect their own model terms" {
  let s = t1_pdn(l_load("compare.json"))
  let d = s.drive
  let z = s.current().sweep(d, 20)
  assert_eq(z.first_over, Some(157))
  assert_true(z.peaks.contains(162))
  assert_true(z.milliohms[162] > z.target.unwrap())
  for
    other in [
      { ..d, via: 1.5, },
      { ..d, plane: 1.4, },
      { ..d, esl: 1.5, },
      { ..d, esr: 2.0, },
      { ..d, retain: 0.8, },
    ] {
    let w = s.current().sweep(other, 20)
    assert_true((z.milliohms[162] - w.milliohms[162]).abs() > 0.001)
  }
}
