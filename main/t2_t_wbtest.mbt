///|
test "T shows dual-role timing and both sweep grids and links the active artwork from every inspection view" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-t/T2.json")),
  )
  let review : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-t/T2.compare.json")),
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
      dual=true,
      switching=true,
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(review)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(desk.t2_letter(), "T")
  assert_eq(t1_path("T2-T"), "/t2-t/T2.")
  for view in ["board", "copper", "circuit", "compare", "bom", "power"] {
    let m = desk.change(SetT1("view", view))
    assert_true(u_share_url(m).has_prefix("/?source=t2-t&view=" + view))
    let html = t1_workspace(emit, m)
      .render_to_string()
      .replace_all(old="&amp;", new="&")
    if ["compare", "bom", "power"].contains(view) {
      assert_true(
        html.contains("/t2-t/T2.review.zip") && !html.contains("/t2-s/T2."),
        msg=view,
      )
    }
    if view == "power" {
      assert_true(
        html.contains("source=t2-t&view=circuit&ref=P4&net=TYPEC0_PWREN&pad=4"),
      )
    }
    if view == "bom" {
      assert_true(
        html.contains("S → T decisions") && html.contains("380 sites on hold"),
      )
    }
    if view == "compare" {
      for
        label in [
          "Rev S → T", "SSRX1 · parallel copper · Rev S → T", "Open Rev T",
          "source=t2-s&view=copper&net=TYPEC0_RX1_N", "B9 ×2", "B9 resistance sweep",
          "B9 contact resistance · mΩ", "B9 current loss", "GND A1", "A9 ×2",
          "SGM2594BXN5G/TR", "10163749-00022LF", "110 hot mΩ", "EN pull-down", "Maximum path",
          "20 evidence requests", "source=t2-t&view=copper&ref=J33&net=VBUS_TYPEC0&pad=B9",
          "source=t2-t&view=circuit&ref=U215&net=NetR102_1&pad=3", "HOLD", "2.41 µF",
          "Reset, source, sink and detach", "Rev T · 25 µm grid", "All 256", "54 of 54 sections",
        ] {
        assert_true(html.contains(label), msg=label)
      }
      let sample = m.change(SetT1("j33-example", "B9"))
      let diff = t1_workspace(emit, sample).render_to_string()
      assert_true(diff.contains("outside the proposed sample band"))
      assert_true(diff.contains("J33 B9 milliohms"))
      assert_true(sample.port_contacts[3] == "20" && m.port_contacts[3] == "10")
      let missing = sample.change(SetContact(3, ""))
      assert_true(
        t1_workspace(emit, missing)
        .render_to_string()
        .contains("B9 needs a positive resistance"),
      )
      let reset = missing.change(SetT1("j33-example", "equal"))
      assert_true(reset.port_contacts == m.port_contacts)
      assert_false(html.contains("Rev R → S"))
      assert_false(html.contains("44.1 µF"))
      assert_false(html.contains("Incomplete J33"))
      assert_true(
        html.contains("source=t2-t&view=circuit&ref=R301&net=NetR101_2&pad=2"),
      )
    }
  }
}
