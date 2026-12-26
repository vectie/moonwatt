///|
test "Placement review links K and L without losing the selected revision or via" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-l/T2.json")),
  )
  let panel : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-l/T2.compare.json")),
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
      fanout=true,
      co_place=true,
      respace=true,
      islands=true,
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(panel)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(m.t2_letter(), "L")
  assert_eq(t1_path("T2-L"), "/t2-l/T2.")
  assert_eq(t1_path("T2-K"), "/t2-k/T2.")
  for view in ["compare", "board", "copper", "circuit", "power", "bom"] {
    let t = m.change(SetT1("view", view))
    assert_true(u_share_url(t).has_prefix("/?source=t2-l&view=" + view))
    let html = t1_workspace(emit, t).render_to_string()
    if ["compare", "bom", "power"].contains(view) {
      assert_true(
        html.contains("/t2-l/T2.review.zip") && !html.contains("/t2-k/T2."),
        msg=view,
      )
    }
    if view == "compare" {
      for
        label in [
          "Rev K → L", "Open Rev K", "Through-hole conversion", "4 nets flagged in Rev K",
          "54 of 54 sections", "0 paths with equal via counts but different layer order",
          "HDMI_TX0", "C267", "USB3_OTG0_SSTX1", "Longer ground gaps · 4 nets",
          "relocated parts", "Earlier 8 nets", "0 shorter · 0 longer · 4 inconclusive",
          "USB3_OTG0_SSRX2_P", "TYPEC0_TX2_N", "HOLD",
        ] {
        assert_true(html.contains(label), msg=label)
      }
      assert_false(html.contains("C286 moved"))
    }
  }
  for v in d.bores.unwrap() {
    let t = m
      .change(SetT1("view", "copper"))
      .change(SetT1("via", v.index.to_string()))
    assert_eq(
      t.u_scene().unwrap().bores.get(v.index),
      Some((v.first - 1, v.last - 1)),
    )
  }
}
