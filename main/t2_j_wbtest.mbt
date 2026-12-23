///|
test "Placement review links I and J without losing the selected revision or via" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-j/T2.json")),
  )
  let panel : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-j/T2.compare.json")),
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
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(panel)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(m.t2_letter(), "J")
  assert_eq(t1_path("T2-J"), "/t2-j/T2.")
  assert_eq(t1_path("T2-I"), "/t2-i/T2.")
  for view in ["compare", "board", "copper", "circuit", "power", "bom"] {
    let t = m.change(SetT1("view", view))
    assert_true(u_share_url(t).has_prefix("/?source=t2-j&view=" + view))
    let html = t1_workspace(emit, t).render_to_string()
    if ["compare", "bom", "power"].contains(view) {
      assert_true(
        html.contains("/t2-j/T2.review.zip") && !html.contains("/t2-i/T2."),
        msg=view,
      )
    }
    if view == "compare" {
      for
        label in [
          "Rev I → J", "Open Rev I", "Through-hole conversion", "4 nets flagged in Rev I",
          "54 of 54 sections", "0 paths with equal via counts but different layer order",
          "HDMI_TX_D3", "ETH1_TRX3", "USB3_OTG0_SSTX1", "GMAC1_TXCTL", "relocated parts",
          "Earlier 19 nets", "USB-C TX1 · P/N delay difference", "GMAC1_TXCLK",
          "HOLD",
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
