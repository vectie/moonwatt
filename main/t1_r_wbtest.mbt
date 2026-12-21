///|
fn r_load(name : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-r/T1-R." + name))
}

///|
test "R interfaces show all carrier contacts and links back through B to Q" {
  let r : RPanel = @json.from_json(r_load("compare.json"))
  assert_eq(r.filtered("History", "").length(), 17)
  assert_eq(
    r.filtered("Pins", "").filter(x => x.name.contains(":")).length(),
    400,
  )
  assert_eq(r.filtered("Pins", "conflict").length(), 0)
  assert_eq(r.filtered("Interfaces", "").length(), 14)
  assert_eq(r.filtered("Interfaces", "Missing").length(), 0)
  assert_true(r.filtered("Pairs", "").length() >= 50)
  assert_eq(r.filtered("RGMII", "").length(), 24)
  assert_eq(r.filtered("Fit", "").length(), 26)
  assert_true(
    r.filtered("Pins", "sata1").any(x => x.at == "P1:64" || x.at == "P2:76"),
  )
  assert_eq(r.filtered("Pins", "P4:38")[0].net, "GMAC1_TXD3")
  assert_eq(r.filtered("Copper", "").length(), r.total)
  assert_true(r.connected < r.attempted && r.gaps > 0 && r.unwired > 0)
  assert_eq(r.parity, 0)
}

///|
test "R selects actual front and back lands, and opens the matching route" {
  let d : T1Layout = @json.from_json(r_load("json"))
  let r : RPanel = @json.from_json(r_load("compare.json"))
  let m = t1_initial("compare", rev="R")
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(r)))
  assert_eq(t1_previous("R"), "Q")
  assert_eq(t1_path("R"), "/t1-r/T1-R.")
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=R")
  assert_eq(t1_layers("R"), t1_layers("Q"))
  for
    (at, net, back) in [
      ("J39:47", "S_PCIE_TX_N", true),
      ("J30:7", "ETH0_TRX0_P", false),
      ("P4:38", "GMAC1_TXD3", false),
      ("J37:2", "MIPI_DPHY_CSI0_RX_CLK_P", true),
      ("J35:1", "HDMI_TX2_P", true),
      ("J33:A2", "TYPEC0_TX1_P", false),
    ] {
    let selected = m.change(SetT1("inspect", at))
    assert_eq(
      (selected.net, selected.view, selected.rear),
      (net, "layout", back),
    )
  }
  assert_true(m.change(SetT1("inspect", "J39:999")) == m)
  let row = r.filtered("Opens", "")[0]
  assert_true(r_net_state(m.change(SetT1("inspect", row.at))).contains("Open"))
  assert_eq(m.change(SetT1("view", "scope")).view, "compare")
}

///|
test "R comparison tabs show review evidence, recover and reset the text filter" {
  let d : T1Layout = @json.from_json(r_load("json"))
  let r : RPanel = @json.from_json(r_load("compare.json"))
  let base = t1_initial("compare", rev="R").change(OpenT1(Some(d)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let m = base.change(IOReport(Some(r)))
  let fail_state = base.change(IOReport(None))
  assert_true(
    t1_r_view(emit, fail_state, d).render_to_string().contains("Reload"),
  )
  assert_false(fail_state.change(SetT1("retry", "")).compare_failed)
  let filter = m
    .change(SetT1("io-tab", "Pins"))
    .change(SetT1("io-find", "pcie20_1_tx_n"))
  assert_true(t1_r_view(emit, filter, d).render_to_string().contains("P2:76"))
  for
    tab in [
      "Interfaces", "Pins", "Layout", "Pairs", "RGMII", "Fit", "Copper", "Opens",
      "History",
    ] {
    let x = filter.change(SetT1("io-tab", tab))
    assert_eq(x.io_filter, "")
    let text = t1_r_view(emit, x, d).render_to_string()
    assert_true(
      text.contains("Do not fabricate") && !text.contains("No matches"),
    )
  }
  assert_true(
    t1_power_d(emit, m).render_to_string().contains("Q control loads only"),
  )
  assert_true(
    t1_assembly(d, m.change(PickT1("J30")), d.parts[0])
    .render_to_string()
    .contains("LAN0"),
  )
}

///|
test "R layout includes selected internal tracks and distinguishes open lines from copper" {
  let d : T1Layout = @json.from_json(r_load("json"))
  let r : RPanel = @json.from_json(r_load("compare.json"))
  let desk = t1_initial("compare", rev="R")
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(r)))
  let net = desk.change(SetT1("inspect", "U207:29"))
  assert_true(t1_plot_layers(net).contains("In3.Cu"))
  assert_false(
    t1_plot_layers(net.change(SetT1("plot", "In3.Cu"))).contains("In3.Cu"),
  )
  let open = desk.change(SetT1("inspect", r.filtered("Opens", "")[0].at))
  let layers = t1_plot_layers(open)
  let part = d.parts.iter().find_first(p => p.id == open.selection).unwrap()
  let drawing = t1_plot_drawing(
    d,
    open,
    part,
    layers,
    t1_plot_nets(d, layers, None),
    Map([]),
  ).render_to_string()
  assert_true(drawing.contains("r-open") && drawing.contains("#ff9651"))
  assert_false(r_net_state({ ..desk, net: "", }).contains("One copper island"))
  assert_false(
    r_net_state({ ..desk, net: "NotAMappedNet", }).contains("One copper island"),
  )
}
