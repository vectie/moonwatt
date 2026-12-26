///|
test "R keeps Q and historical return targets linked to their own copper" {
  let design : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-r/T2.json")),
  )
  let review : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-r/T2.compare.json")),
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
    )
    .change(OpenT1(Some(design)))
    .change(IOReport(Some(review)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(desk.t2_letter(), "R")
  assert_eq(t1_path("T2-R"), "/t2-r/T2.")
  for view in ["board", "copper", "circuit", "compare", "bom", "power"] {
    let m = desk.change(SetT1("view", view))
    assert_true(u_share_url(m).has_prefix("/?source=t2-r&view=" + view))
    let html = t1_workspace(emit, m)
      .render_to_string()
      .replace_all(old="&amp;", new="&")
    if ["compare", "bom", "power"].contains(view) {
      assert_true(
        html.contains("/t2-r/T2.review.zip") && !html.contains("/t2-q/T2."),
        msg=view,
      )
    }
    if view == "power" {
      assert_true(html.contains("15 electrothermal scenarios"))
    }
    if view == "bom" {
      assert_true(
        html.contains("0 active TBD") &&
        html.contains("380 sites on hold") &&
        !html.contains("The original BOM is unchanged"),
      )
      let plan = @compiler.assembly_review(design.parts)
      assert_eq(t2_bom_rows(design.parts, plan, "Pair", "").length(), 6)
      assert_eq(t2_bom_rows(design.parts, plan, "HOLD", "").length(), 380)
      assert_eq(t2_bom_rows(design.parts, plan, "Clock", "").length(), 6)
    }
    if view == "compare" {
      for
        label in [
          "Rev Q → R", "Open Rev R", "SSRX1 · parallel copper · Rev Q → R",
          "Loop drop · mV", "GND spread · mA", "79.608", "72.165", "Junction · °C",
          "VBUS B9", "GND A1", "GND B12", "A9 ×2", "outside model range", "B12 ×2",
          "150 mΩ switch", "20 evidence requests", "T2.evidence.csv", "T2.selection.csv",
          "U215 circuit", "GND copper", "PG0 chain", "30.689", "22.232", "source=t2-q&view=copper&net=TYPEC0_RX1_N",
          "source=t2-r&view=circuit&net=VBUS_TYPEC0&ref=U215", "source=t2-r&view=copper&ref=J33&net=GND&pad=B1",
          "source=t2-r&view=copper&ref=J33&net=VBUS_TYPEC0&pad=A4", "54 of 54 sections",
          "HOLD",
        ] {
        assert_true(html.contains(label), msg=label)
      }
      assert_false(html.contains("Rev P → Q"))
    }
  }
}
