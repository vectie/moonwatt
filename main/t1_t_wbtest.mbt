///|
fn t_panel() -> (T1Layout, RPanel, T1Desk) raise {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-t/T1-T.json")),
  )
  let r : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-t/T1-T.compare.json")),
  )
  (
    d,
    r,
    t1_initial("compare", rev="T")
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(r))),
  )
}

///|
test "T defaults to signal evidence and preserves the S review and all 19 revisions" {
  let (d, r, m) = t_panel()
  assert_eq(t1_previous("T"), "S")
  assert_eq(t1_path("T"), "/t1-t/T1-T.")
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=T")
  assert_eq(m.io_tab, "S → T")
  assert_eq(t1_initial("compare", rev="S").io_tab, "Interfaces")
  assert_eq(t1_layers("T"), t1_layers("S"))
  assert_eq(r.filtered("History", "").filter(x => x.net != "").length(), 19)
  assert_eq(r.filtered("S → T", "").length(), 55)
  assert_eq(r.filtered("Pairs", "").length(), 55)
  assert_eq(r.filtered("Reference", "").length(), 55)
  assert_eq(r.filtered("Channels", "").length(), 42)
  assert_eq(r.filtered("Stubs", "").length(), 67)
  assert_eq(r.filtered("S risks", "Clear").length(), 84)
  assert_eq(r.filtered("Returns", "Risk").length(), 0)
  assert_eq(r.filtered("Returns", "").length(), 377)
  assert_eq(r.filtered("Interfaces", "").length(), 14)
  assert_eq(r.filtered("Fit", "Risk").length(), 0)
  assert_eq(r.filtered("Copper", "Connected").length(), 424)
  assert_eq(r.nets + r.gaps + r.unwired + r.violations + r.parity + r.faults, 0)
  assert_eq(r.connected, 1680)
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for
    tab in [
      "S → T", "Channels", "S risks", "Returns", "Reference", "Stubs", "History",
      "Pairs", "Opens", "Rails", "Interfaces", "Layout", "RGMII",
    ] {
    let html = t1_r_view(emit, m.change(SetT1("io-tab", tab)), d).render_to_string()
    assert_true(
      html.contains("Do not fabricate") && !html.contains("No matches"),
      msg=tab,
    )
    if tab == "S → T" {
      assert_true(
        html.contains("3W exposure") && html.contains("Return path screening"),
      )
    }
    if tab == "History" {
      assert_true(html.contains("rev=S") && html.contains("rev=B"))
    }
  }
}

///|
test "T layout isolates two actual legs, supports swapping focus and keeps other nets single" {
  let (d, r, m) = t_panel()
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for row in r.filtered("S → T", "") {
    let pick = m.change(SetT1("inspect", row.at))
    assert_eq(pick.view, "layout")
    assert_eq(pick.net, row.name + "_P")
    assert_eq(t1_mate(pick), row.name + "_N")
    assert_eq(t1_mate({ ..pick, net: row.name + "_N", }), pick.net)
    for layer in ["In2.Cu", "In3.Cu"] {
      if d.traces.any(x => x.layer == layer && x.net == row.name + "_N") {
        assert_true(t1_plot_layers(pick).contains(layer))
      }
    }
  }
  let p = m.change(SetT1("inspect", "P1:94"))
  assert_eq(t1_mate(p), "D_P")
  let q = p.change(SetT1("inspect", "P1:92"))
  assert_eq(t1_mate(q), "D_N")
  assert_eq(t1_mate({ ..p, rev: "S", }), "")
  assert_eq(t1_mate({ ..p, net: "IO5", }), "")
  let layers = t1_plot_layers(p)
  let visible = t1_plot_nets(d, layers, None)
  let part = d.parts.iter().find_first(x => x.id == p.selection).unwrap()
  let panel = t1_plot_panel(emit, p, part, layers, visible, Map([])).render_to_string()
  assert_true(panel.contains("Mate D_P") && panel.contains("Isolate pair"))
  let isolated = p.change(SetT1("plot", "isolate"))
  let swapped = isolated.change(SetT1("inspect", "P1:92"))
  assert_true(swapped.plot.isolate && swapped.net == "D_P")
  assert_true(swapped.change(SetT1("inspect", "P1:94")).plot.isolate)
  assert_false(swapped.change(SetT1("inspect", "P1:86")).plot.isolate)
  let svg = t1_plot_drawing(d, isolated, part, layers, visible, Map([])).render_to_string()
  assert_true(svg.contains("#ffd184") && svg.contains("#72fff2"))
  assert_false(svg.contains("r-open"))
}

///|
test "T return review links surviving nets even when a former signal via is gone" {
  let (_, r, m) = t_panel()
  for row in r.filtered("S risks", "") {
    let focused = m.change(SetT1("inspect", row.at))
    assert_eq(focused.net, row.net)
    assert_true(r_net_state(focused).contains("One copper island"))
    assert_true(
      row.info.contains("worst on net") || row.info.contains("no via"),
    )
  }
  for row in r.filtered("Stubs", "") {
    let q = m.change(SetT1("inspect", row.at))
    assert_eq(q.net, row.net)
    assert_true(t1_signal_returns(q))
  }
}
