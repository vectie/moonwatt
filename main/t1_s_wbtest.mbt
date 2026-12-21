///|
fn s_panel() -> (T1Layout, RPanel, T1Desk) raise {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-s/T1-S.json")),
  )
  let r : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-s/T1-S.compare.json")),
  )
  (
    d,
    r,
    t1_initial("compare", rev="S")
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(r))),
  )
}

///|
test "S comparison accounts for each R branch, all connector risks and prior boards" {
  let (_, r, m) = s_panel()
  assert_eq(t1_previous("S"), "R")
  assert_eq(t1_path("S"), "/t1-s/T1-S.")
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=S")
  assert_eq(t1_layers("S"), t1_layers("R"))
  assert_eq(r.filtered("History", "").filter(x => x.net != "").length(), 18)
  assert_eq(r.filtered("R → S", "Connected").length(), 109)
  assert_eq(r.filtered("R → S", "Clear").length(), 11)
  assert_eq(r.filtered("Fit", "").length(), 26)
  assert_eq(r.filtered("Fit", "Risk").length(), 0)
  assert_eq(r.filtered("Copper", "Connected").length(), 424)
  assert_eq(r.filtered("Opens", "").length(), 0)
  assert_eq(r.filtered("Pins", "").length(), 408)
  assert_eq(r.filtered("Pairs", "").length(), 55)
  assert_eq(r.filtered("RGMII", "").length(), 24)
  assert_eq(r.filtered("Interfaces", "").length(), 14)
  assert_true(r.filtered("Rails", "IO5").any(x => x.info.contains("In3.Cu")))
  assert_true(r.filtered("Rails", "IO33").any(x => x.info.contains("In2.Cu")))
  assert_eq(r.nets + r.gaps + r.unwired + r.violations + r.faults + r.parity, 0)
  assert_eq(r.connected, r.attempted)
  for x in r.filtered("R → S", "") {
    let picked = m.change(SetT1("inspect", x.at))
    assert_eq(picked.net, x.net)
    assert_eq(picked.view, "layout")
    assert_true(r_net_state(picked).contains("One copper island"))
  }
}

///|
test "S report links to actual back copper with no R ratsnest or fabrication claim" {
  let (d, _, m) = s_panel()
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for
    tab in [
      "Interfaces", "R → S", "Rails", "Returns", "Fit", "Layout", "Pairs", "RGMII",
      "Pins", "Copper", "Opens", "History",
    ] {
    let page = m.change(SetT1("io-tab", tab))
    assert_eq(page.io_tab, tab)
    let html = t1_r_view(emit, page, d).render_to_string()
    assert_true(
      html.contains("424 connected nets") &&
      html.contains("Do not fabricate") &&
      !html.contains("No matches"),
      msg=tab,
    )
    if tab == "Opens" {
      assert_true(html.contains("No open connections"))
    }
    if tab == "History" {
      assert_true(html.contains("rev=R") && html.contains("rev=B"))
    }
  }
  let selected = m.change(SetT1("inspect", "J40:1"))
  assert_true(selected.rear)
  assert_eq(selected.net, "LMIC_P")
  let layers = t1_plot_layers(selected)
  let part = d.parts.iter().find_first(p => p.id == selected.selection).unwrap()
  let drawing = t1_plot_drawing(
    d,
    selected,
    part,
    layers,
    t1_plot_nets(d, layers, None),
    Map([]),
  ).render_to_string()
  assert_false(drawing.contains("r-open"))
  assert_true(
    t1_circuit(emit, d, selected)
    .render_to_string()
    .contains("no hardware measurement"),
  )
  assert_true(
    t1_power_d(emit, m).render_to_string().contains("Q control loads only"),
  )
}

///|
test "S return distances link to the same ordered ground markers in layout" {
  let (d, r, m) = s_panel()
  let watched = r.filtered("Returns", "")
  let row = watched.iter().find_first(x => x.state == "Risk").unwrap()
  let picked = m.change(SetT1("inspect", row.at))
  let sites = t1_return_sites(picked, d)
  assert_eq(picked.net, row.net)
  assert_eq(sites.length(), watched.filter(x => x.net == row.net).length())
  assert_true(sites.any(t => t.mm > 1.5))
  assert_false(t1_signal_returns({ ..picked, rev: "R", }))
  let layers = t1_plot_layers(picked)
  let part = d.parts.iter().find_first(p => p.id == picked.selection).unwrap()
  let svg = t1_plot_drawing(
    d,
    picked,
    part,
    layers,
    t1_plot_nets(d, layers, None),
    Map([]),
  ).render_to_string()
  assert_true(svg.contains("t1-return-0"))
}
