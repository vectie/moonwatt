///|
test "P keeps O and historical return targets linked to their own copper" {
  let design : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-p/T2.json")),
  )
  let review : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-p/T2.compare.json")),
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
      socket=true,
    )
    .change(OpenT1(Some(design)))
    .change(IOReport(Some(review)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(desk.t2_letter(), "P")
  assert_eq(t1_path("T2-P"), "/t2-p/T2.")
  for view in ["board", "copper", "circuit", "compare", "bom", "power"] {
    let m = desk.change(SetT1("view", view))
    assert_true(u_share_url(m).has_prefix("/?source=t2-p&view=" + view))
    let html = t1_workspace(emit, m)
      .render_to_string()
      .replace_all(old="&amp;", new="&")
    if ["compare", "bom", "power"].contains(view) {
      assert_true(
        html.contains("/t2-p/T2.review.zip") && !html.contains("/t2-o/T2."),
        msg=view,
      )
    }
    if view == "compare" {
      for
        label in [
          "Rev O → P", "Open Rev P", "Locate J33", "Other VBUS vias", "Nearest ground · mm",
          "source=t2-p&view=circuit&net=VBUS_TYPEC0&ref=J33", "source=t2-n&view=copper&net=TYPEC0_RX1_N",
          "1.919", "1.242", "0.804", "1.864", "1.862", "Open Rev O", "HOLD", "SSRX1 · parallel copper · Rev O → P",
          "source=t2-p&view=copper&net=GND", "source=t2-o&view=copper&net=TYPEC0_RX1_N",
          "source=t2-k&view=copper&net=HDMI_TX_D2_N", "source=t2-l&view=copper&net=TYPEC0_OTG_P",
          "8 of 8 at or below baseline", "TYPEC0_RX1_N", "32.846", "32.845", "0.006",
          "13.608", "SSRX1 and adjacent VBUS", "source=t2-p&view=copper&net=TYPEC0_RX1_N&via=",
          "source=t2-p&view=copper&net=VBUS_TYPEC0&via=", "1.901", "54 of 54 sections",
        ] {
        assert_true(html.contains(label), msg=label)
      }
      assert_false(html.contains("Rev N → O"))
    }
  }
}
