///|
test "H comparison links copper, component, BOM and circuit to the ordered design" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-h/T2.json")),
  )
  let panel : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-h/T2.compare.json")),
  )
  let m = t1_initial(
      "compare",
      rev="U",
      t2=true,
      synthesis=true,
      robust=true,
      joint=true,
      bundle=true,
      regional=true,
      ordered=true,
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(panel)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(m.t2_letter(), "H")
  assert_eq(t1_path("T2-H"), "/t2-h/T2.")
  for view in ["compare", "power", "bom", "board", "copper", "circuit"] {
    let q = m.change(SetT1("view", view))
    assert_true(u_share_url(q).has_prefix("/?source=t2-h&view=" + view))
    let html = t1_workspace(emit, q).render_to_string()
    if ["compare", "power", "bom"].contains(view) {
      assert_true(
        html.contains("/t2-h/T2.review.zip") && !html.contains("/t2-g/T2."),
        msg=view,
      )
    }
    if view == "compare" {
      for
        text in [
          "Rev G → H", "C286", "Unequal layer sequences", "14 paths", "54 of 54 sections",
          "0 paths with equal via counts but different layer order", "HDMI SBD",
          "HDMI D2", "SSRX", "SSTX", "USB2_OTG0_D", "HOLD", "Open Rev G", "/t2-h/T2.stubs.csv",
        ] {
        assert_true(html.contains(text), msg=text)
      }
    }
  }
  for b in d.bores.unwrap() {
    let clicked = m
      .change(SetT1("view", "copper"))
      .change(SetT1("via", b.index.to_string()))
    assert_true(u_share_url(clicked).contains("source=t2-h"))
    assert_true(
      clicked.u_scene().unwrap().bores.get(b.index) ==
      Some((b.first - 1, b.last - 1)),
    )
  }
}

///|
test "comparison distinguishes foil numbers from router visit IDs" {
  assert_eq(h_layers("020131"), "L1 → L3 → L1 → L6 → L4 → L6")
  assert_eq(h_layers("01"), "L1 → L6")
}
