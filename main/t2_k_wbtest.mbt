///|
test "Placement review links J and K without losing the selected revision or via" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-k/T2.json")),
  )
  let panel : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-k/T2.compare.json")),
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
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(panel)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(m.t2_letter(), "K")
  assert_eq(t1_path("T2-K"), "/t2-k/T2.")
  assert_eq(t1_path("T2-J"), "/t2-j/T2.")
  for view in ["compare", "board", "copper", "circuit", "power", "bom"] {
    let t = m.change(SetT1("view", view))
    assert_true(u_share_url(t).has_prefix("/?source=t2-k&view=" + view))
    let html = t1_workspace(emit, t).render_to_string()
    if ["compare", "bom", "power"].contains(view) {
      assert_true(
        html.contains("/t2-k/T2.review.zip") && !html.contains("/t2-j/T2."),
        msg=view,
      )
    }
    if view == "compare" {
      for
        label in [
          "Rev J → K", "Open Rev J", "Through-hole conversion", "8 nets flagged in Rev J",
          "54 of 54 sections", "0 paths with equal via counts but different layer order",
          "HDMI_TX3", "ETH1_TRX1", "USB3_OTG0_SSTX1", "GMAC1_TXCTL", "relocated parts",
          "Earlier 4 nets", "USB-C TX1 · P/N delay difference", "PCIE20_1_RX_P",
          "DP_TX_AUX_P", "5 shorter · 0 longer · 3 inconclusive", "HOLD",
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
