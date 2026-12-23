///|
test "Rev E comparison and all studio views retain the active revision" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-e/T2.json")),
  )
  let r : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-e/T2.compare.json")),
  )
  let m = t1_initial(
      "compare",
      rev="U",
      t2=true,
      synthesis=true,
      robust=true,
      joint=true,
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(r)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(t1_path("T2-E"), "/t2-e/T2.")
  assert_eq(m.t2_letter(), "E")
  for view in ["compare", "power", "bom", "board", "copper", "circuit"] {
    let q = m.change(SetT1("view", view))
    assert_true(u_share_url(q).has_prefix("/?source=t2-e&view=" + view))
    let html = t1_workspace(emit, q).render_to_string()
    if ["compare", "power", "bom"].contains(view) {
      assert_true(
        html.contains("/t2-e/T2.review.zip") && !html.contains("/t2-d/T2."),
      )
    }
    if view == "compare" {
      for
        word in [
          "42 endpoint paths", "53 expert checks", "HDMI_TX_SBD", "/review.html#wl-53",
          "T2-D", "U204 to L202", "Open Rev D", "C209",
        ] {
        assert_true(html.contains(word), msg=word)
      }
    }
    if view == "power" {
      assert_true(
        html.contains("t2-e.json") && html.contains("max_switch_area_mm2"),
      )
    }
    if view == "bom" {
      assert_true(
        html.contains("RF parts fitted") &&
        html.contains("/t2-e/T2.sourcing.csv"),
      )
    }
  }
  for id in ["X202", "C209", "LM1", "L202"] {
    let q = m.change(PickT1(id))
    for view in ["board", "copper", "circuit"] {
      let url = u_share_url(q.change(SetT1("view", view)))
      assert_true(url.contains("source=t2-e") && url.contains("&ref=" + id))
    }
  }
}

///|
test "Rev E BOM searches the intended population, including the clock NC option" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-e/T2.json")),
  )
  let r = @compiler.assembly_review(d.parts)
  assert_eq(r.rf, "Populated")
  for
    (part, id) in [
      ("SiT8008BI-21-18N", "X202"),
      ("GRM21BR61E226ME44L", "C209"),
      ("RC0402JR-070RL", "LM1"),
    ] {
    assert_true(t2_bom_rows(d.parts, r, "All", part).any(p => p.id == id))
  }
}
