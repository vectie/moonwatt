///|
test "T2 Rev D uses D assets for every view and links to the cross-board review" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-d/T2.json")),
  )
  let p : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-d/T2.compare.json")),
  )
  let m = t1_initial("compare", rev="U", t2=true, synthesis=true, robust=true)
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(p)))
  assert_eq(t1_path("T2-D"), "/t2-d/T2.")
  assert_eq(p.connected, 1678)
  assert_eq(m.t2_letter(), "D")
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for view in ["compare", "board", "power", "bom", "copper", "circuit"] {
    let now = m.change(SetT1("view", view))
    assert_true(u_share_url(now).has_prefix("/?source=t2-d&view=" + view))
    let html = t1_workspace(emit, now).render_to_string()
    assert_false(html.contains("/t2-c/T2.") || html.contains("/t2-b/T2."))
    if ["compare", "power", "bom"].contains(view) {
      assert_true(html.contains("/t2-d/T2.review.zip"))
    }
    if view == "power" {
      assert_true(html.contains("t2-d.json") && !html.contains("t2-c.json"))
      assert_true(html.contains("floor_mv") && html.contains("widths_um"))
      assert_true(html.contains("from T1 U to T2-D"))
    }
    if view == "compare" {
      assert_true(
        html.contains("/review.html#bank") && html.contains("47+dense"),
      )
      assert_true(
        html.contains("distinct routed centreline") &&
        html.contains("21 duplicate segments"),
      )
      assert_false(html.contains("ELF routing experiment"))
      assert_true(html.contains("/t2-d/T2.som.csv"))
      assert_true(
        html.contains("T2-C") &&
        html.contains("Segments") &&
        html.contains("Control return gaps"),
      )
      assert_true(
        html.contains("P3:88") &&
        html.contains("PWRON_L") &&
        html.contains("/review.html#pins"),
      )
    }
  }
  assert_eq(p.filtered("Pins", "Documented").length(), 99)
  assert_eq(p.filtered("Pins", "Unknown").length(), 0)
  assert_eq(p.filtered("Pins", "HDMI_RX_CLKN")[0].at, "P1:4")
  assert_eq(p.filtered("Pins", "PWRON_L")[0].at, "P3:88")
  let nc = m.change(SetT1("pin-t2", "P3:88"))
  assert_true(u_share_url(nc).contains("ref=P3&net=&pad=88"))
  for view in ["board", "copper", "circuit"] {
    let selected = nc.change(SetT1("view", view))
    assert_eq(selected.net, "")
    assert_eq(selected.plot.pad, "88")
    let html = t1_workspace(emit, selected).render_to_string()
    assert_true(
      html.contains("Power key input") && html.contains("Carrier unconnected"),
    )
  }
  for id in ["C211", "C222"] {
    let cu = m
      .change(PickT1(id))
      .change(SetT1("view", "copper"))
      .change(SetT1("foil", "B.Cu"))
    assert_eq(@studio.foils[cu.u_scene().unwrap().face], "B.Cu")
    assert_true(u_share_url(cu).contains("&ref=" + id))
  }
}

///|
test "D assembly search and special checks preserve the original selection and navigate to the board" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-d/T2.json")),
  )
  let panel : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-d/T2.compare.json")),
  )
  let m = t1_initial("bom", rev="U", t2=true, synthesis=true, robust=true)
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(panel)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let review = @compiler.assembly_review(d.parts)
  for
    (group, n) in [
      ("Candidates", 352),
      ("Active TBD", 82),
      ("Pair", 6),
      ("Clock", 6),
      ("Fit checks", 3),
    ] {
    assert_eq(t2_bom_rows(d.parts, review, group, "").length(), n)
  }
  assert_eq(
    t2_bom_rows(d.parts, review, "RF", "rf_in").map(x => x.id).contains("LM1"),
    true,
  )
  let q = m
    .change(SetT1("bom-group", "Fit checks"))
    .change(SetT1("bom-find", "  grm21br61e226me44L "))
  let html = t1_workspace(emit, q).render_to_string()
  for
    label in [
      "T2.candidates.csv", "T2.sourcing.csv", "review.html#assembly", "1 of 607 sites",
      "C209", "Over height", "GRM21BR61E226ME44L", "ELF C9", "Locate LM1",
    ] {
    assert_true(html.contains(label))
  }
  assert_false(html.contains("R356"))
  let clear = q.change(SetT1("bom-clear", ""))
  assert_eq(clear.bom_group, "All")
  assert_eq(clear.bom_filter, "")
  let empty = m.change(SetT1("bom-find", "does_not_exist"))
  assert_true(
    t1_workspace(emit, empty).render_to_string().contains("No matching sites."),
  )
  let chosen = q.change(PickT1("C209"))
  assert_eq(chosen.view, "board")
  assert_eq(chosen.selection, "C209")
  let focus = m.change(SetT1("pin-t2", "LM1:1"))
  assert_eq(focus.view, "board")
  assert_eq(focus.selection, "LM1")
  assert_eq(focus.net, "RF_IN")
  assert_eq(focus.plot.pad, "1")
}
