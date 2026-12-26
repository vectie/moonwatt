///|
test "S reads both sweep grids and links the active artwork from every inspection view" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-s/T2.json")),
  )
  let review : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-s/T2.compare.json")),
  )
  let desk = t1_initial(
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
      usb=true,
      corridor=true,
      auto=true,
      balance=true,
      share=true,
      socket=true,
      switching=true,
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(review)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(desk.t2_letter(), "S")
  assert_eq(t1_path("T2-S"), "/t2-s/T2.")
  for view in ["board", "copper", "circuit", "compare", "bom", "power"] {
    let m = desk.change(SetT1("view", view))
    assert_true(u_share_url(m).has_prefix("/?source=t2-s&view=" + view))
    let html = t1_workspace(emit, m)
      .render_to_string()
      .replace_all(old="&amp;", new="&")
    if ["compare", "bom", "power"].contains(view) {
      assert_true(
        html.contains("/t2-s/T2.review.zip") && !html.contains("/t2-r/T2."),
        msg=view,
      )
    }
    if view == "power" {
      assert_true(
        html.contains("source=t2-s&view=circuit&ref=P4&net=TYPEC0_PWREN&pad=4"),
      )
    }
    if view == "bom" {
      assert_true(
        html.contains("R → S decisions") && html.contains("380 sites on hold"),
      )
    }
    if view == "compare" {
      for
        label in [
          "Rev R → S", "SSRX1 · parallel copper · Rev R → S", "Open Rev S",
          "source=t2-r&view=copper&net=TYPEC0_RX1_N", "B9 ×2", "B9 resistance sweep",
          "B9 contact resistance · mΩ", "B9 current loss", "GND A1", "A9 ×2",
          "TPS2069EDBVR", "TPS2069C-2", "105 hot mΩ", "R outside model range", "20 evidence requests",
          "source=t2-s&view=copper&ref=J33&net=VBUS_TYPEC0&pad=B9", "source=t2-s&view=circuit&ref=U215&net=NetR102_1&pad=3",
          "HOLD", "44.1 µF", "54 of 54 sections",
        ] {
        assert_true(html.contains(label), msg=label)
      }
      assert_false(html.contains("Rev Q → R"))
    }
  }
}
