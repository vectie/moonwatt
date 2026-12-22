///|
fn t2_loaded() -> (T1Layout, RPanel, T1Desk) raise {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2/T2.json")),
  )
  let panel : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2/T2.compare.json")),
  )
  let m = t1_initial("compare", rev="U", t2=true)
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(panel)))
  (d, panel, m)
}

///|
test "T2 ranks measured candidates without rewriting the displayed board" {
  let (d, r, m) = t2_loaded()
  let b = r.build.unwrap()
  assert_eq(t1_path("T2"), "/t2/T2.")
  assert_eq(t1_plot_url(m), "/?source=t2&view=compare")
  assert_eq(b.winner, b.best(b.spec.weights))
  assert_eq(b.best(b.weights("short")), "bus")
  assert_eq(b.best(b.weights("drill")), "fixed")
  assert_true(b.trials.any(t => t.metrics is None))
  assert_true(
    b.compiled ==
    @compiler.measure(@compiler.index(d.parts, d.traces, d.planes), b.spec),
  )
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for view in ["compare", "power", "bom", "circuit", "copper", "board"] {
    let html = t1_workspace(emit, m.change(SetT1("view", view))).render_to_string()
    assert_true(
      html.contains("T2 Compute") && !html.contains("t1-u/T1-U."),
      msg=view,
    )
    if view == "compare" {
      assert_true(
        html.contains("CAN control") && html.contains("T2.review.zip"),
      )
    }
    if view == "power" {
      assert_true(html.contains("FP10") && html.contains("simulation"))
    }
  }
}

///|
test "T2 routes, missing contacts and assembly references open in the correct linked view" {
  let (_, r, m) = t2_loaded()
  let b = r.build.unwrap()
  assert_eq(r.total, 422)
  assert_eq(r.connected, 1678)
  assert_eq(r.channels.unwrap().length(), 42)
  assert_eq(r.filtered("Interfaces", "").length(), 14)
  assert_eq(r.filtered("Pins", "Unknown").length(), 0)
  assert_eq(r.filtered("Pins", "Documented").length(), 99)
  assert_true(r.review.unwrap().worst_gap < 1.5)
  assert_true(b.source("TX0").contains("Routed"))
  assert_true(b.source("FP10").contains("Retained"))
  assert_true(b.source("USB3_OTG0_SSRX2_P").contains("Direct"))
  for n in b.rerouted {
    let c = m.change(SetT1("trace-t2", n))
    assert_eq(c.view, "copper")
    assert_eq(c.net, n)
    assert_eq(c.u_scene().unwrap().legend, "T2")
    assert_true(u_share_url(c).has_prefix("/?source=t2&view=copper"))
    let next = c.change(SetT1("view", "circuit")).change(SetT1("view", "board"))
    assert_eq(next.net, n)
    assert_true(next.u_scene().unwrap().assembly)
  }
  let unknown = m.change(SetT1("pin-t2", "P1:4"))
  assert_eq(unknown.selection, "P1")
  assert_eq(unknown.plot.pad, "4")
  assert_eq(unknown.net, "")
  let p = m.change(SetT1("view", "bom")).change(PickT1("LP1"))
  assert_eq(p.view, "board")
  assert_eq(p.selection, "LP1")
  let direct = m
    .change(SetT1("pad", "J33:A11"))
    .change(SetT1("view", "circuit"))
  assert_eq(direct.net, "USB3_OTG0_SSRX2_P")
  for foil in @studio.foils {
    let c = direct.change(SetT1("view", "copper")).change(SetT1("foil", foil))
    assert_eq(@studio.foils[c.u_face()], foil)
    assert_eq(c.plot.pad, "A11")
    assert_true(
      u_share_url(c).contains("ref=J33&net=USB3_OTG0_SSRX2_P&pad=A11"),
    )
  }
}

///|
test "T2 compiler report distinguishes pending and failed downloads" {
  let (d, _, _) = t2_loaded()
  let m = t1_initial("compare", rev="U", t2=true).change(OpenT1(Some(d)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_true(
    t2_report(emit, m, d).render_to_string().contains("Reading compiler"),
  )
  let failed = m.change(IOReport(None))
  assert_true(t2_report(emit, failed, d).render_to_string().contains("Retry"))
  assert_false(failed.change(SetT1("retry", "")).compare_failed)
}

///|
test "T2 power preview recomputes loads in MoonBit, flags the 70 °C case and recovers" {
  let (d, p, m) = t2_loaded()
  let b = p.build.unwrap()
  let spec = b.spec
  let ok = t2_power_preview({ ..spec, ambient_c: 55, }, d).unwrap()
  for i, r in ok {
    assert_eq(r.ma, b.rails[i].ma)
    assert_true((r.estimate_c - b.rails[i].estimate_c - 15).abs() < 0.0001)
  }
  assert_true(t2_power_preview({ ..spec, ambient_c: 70, }, d) is None)
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let hot = m.change(SetT1("view", "power")).change(SetT1("ambient", "70"))
  let html = t2_report(emit, hot, d).render_to_string()
  assert_true(
    html.contains("Thermal limit exceeded") &&
    html.contains("101.25") &&
    !html.contains("Save profile"),
  )
  let recovered = t2_report(emit, hot.change(SetT1("ambient", "25")), d).render_to_string()
  assert_true(recovered.contains("Save profile") && recovered.contains("56.25"))
}

///|
test "T2 file names stay separate on the copper map and overlay" {
  let (d, _, m) = t2_loaded()
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for view in ["layout", "nets"] {
    let next = m.change(SetT1("view", view))
    let html = t1_workspace(emit, next).render_to_string()
    assert_true(html.contains("T2-" + view) && !html.contains("T1-U-" + view))
    assert_true(t1_plot_url(next).has_prefix("/?source=t2&view=" + view))
  }
  assert_eq(d.parts.length(), 607)
}
