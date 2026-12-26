///|
test "Placement review links M and N without losing the selected revision or via" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-n/T2.json")),
  )
  let panel : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-n/T2.compare.json")),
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
      usb=true,
      corridor=true,
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(panel)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(m.t2_letter(), "N")
  assert_eq(t1_path("T2-N"), "/t2-n/T2.")
  assert_eq(t1_path("T2-M"), "/t2-m/T2.")
  for view in ["compare", "board", "copper", "circuit", "power", "bom"] {
    let t = m.change(SetT1("view", view))
    assert_true(u_share_url(t).has_prefix("/?source=t2-n&view=" + view))
    let html = t1_workspace(emit, t)
      .render_to_string()
      .replace_all(old="&amp;", new="&")
    if ["compare", "bom", "power"].contains(view) {
      assert_true(
        html.contains("/t2-n/T2.review.zip") && !html.contains("/t2-m/T2."),
        msg=view,
      )
    }
    if view == "compare" {
      for
        label in [
          "Rev M → N", "Open Rev M", "SSRX1 · parallel copper", "3.999", "1.358",
          "Peak ΔΩ", "source=t2-m&view=copper&net=USB3_OTG0_SSRX1_N", "source=t2-n&view=copper&net=TYPEC0_RX1_N",
          "source=t2-k&view=copper&net=HDMI_TX0_N", "source=t2-l&view=copper&net=HOST0_N",
          "8 of 8 shorter than M", "at both sample pitches", "4 nets flagged in Rev M",
          "R309", "C288", "All vias span L1–L6", "54 of 54 sections", "HOLD", "RX1 · end-to-end P",
          "34.931", "34.933", "RX1 · P/N delay difference", "0.014",
        ] {
        assert_true(html.contains(label), msg=label)
      }
      assert_false(html.contains("Rev L → M"))
      assert_false(
        html.contains(
          "Connector and protection footprints stay at their Rev L positions",
        ),
      )
    }
  }
  assert_true(d.bores.unwrap().is_empty())
}
