///|
test "Placement review links L and M without losing the selected revision or via" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-m/T2.json")),
  )
  let panel : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-m/T2.compare.json")),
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
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(panel)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(m.t2_letter(), "M")
  assert_eq(t1_path("T2-M"), "/t2-m/T2.")
  assert_eq(t1_path("T2-L"), "/t2-l/T2.")
  for view in ["compare", "board", "copper", "circuit", "power", "bom"] {
    let t = m.change(SetT1("view", view))
    assert_true(u_share_url(t).has_prefix("/?source=t2-m&view=" + view))
    let html = t1_workspace(emit, t).render_to_string()
    if ["compare", "bom", "power"].contains(view) {
      assert_true(
        html.contains("/t2-m/T2.review.zip") && !html.contains("/t2-l/T2."),
        msg=view,
      )
    }
    if view == "compare" {
      for
        label in [
          "Rev L → M", "Open Rev L", "Through-hole conversion", "4 nets flagged in Rev L",
          "USB-C · compare individual sections", "4 shorter · 0 longer · 0 inconclusive",
          "K · mm", "54 of 54 sections", "0 paths with equal via counts but different layer order",
          "J33 · USB-C", "DT218 · RX1", "DT220 · TX2", "DT221 · USB 2.0", "All vias span L1–L6",
          "HDMI_TX_D2_N", "TYPEC0_TX2_N", "HOLD",
        ] {
        assert_true(html.contains(label), msg=label)
      }
      assert_false(html.contains("inspect the retained blind span"))
      assert_false(html.contains("0 relocated parts"))
      assert_false(html.contains("C286 moved"))
      assert_false(html.contains("Blind drilling needs"))
      assert_true(html.contains("Six layers with through vias"))
      assert_true(html.contains("200 µm pitch"))
      assert_true(html.contains("Longer ground gaps · 4 nets"))
      assert_true(html.contains("9.937"))
    }
  }
  assert_true(d.bores.unwrap().is_empty())
}
