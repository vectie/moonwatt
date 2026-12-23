///|
test "Rev F comparison and all studio views retain the active revision" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-f/T2.json")),
  )
  let r : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-f/T2.compare.json")),
  )
  let m = t1_initial(
      "compare",
      rev="U",
      t2=true,
      synthesis=true,
      robust=true,
      joint=true,
      bundle=true,
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(r)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(t1_path("T2-F"), "/t2-f/T2.")
  assert_eq(m.t2_letter(), "F")
  for view in ["compare", "power", "bom", "board", "copper", "circuit"] {
    let q = m.change(SetT1("view", view))
    assert_true(u_share_url(q).has_prefix("/?source=t2-f&view=" + view))
    let html = t1_workspace(emit, q).render_to_string()
    if ["compare", "power", "bom"].contains(view) {
      assert_true(
        html.contains("/t2-f/T2.review.zip") && !html.contains("/t2-e/T2."),
      )
    }
    if view == "compare" {
      for
        word in [
          "42 endpoint paths", "53 expert checks", "HDMI_TX_SBD", "/review.html#wl-53",
          "T2-E", "U204 to L202", "Open Rev E", "C209", "groups rerouted", "Stubs E → F",
          "Group routing and signal integrity", "59 via stubs", "P3 return paths",
          "MIPI CSI0", "E sampled mm", "F sampled mm", "/t2-f/T2.stubs.csv", "E P/N",
          "F P/N", "Retained",
        ] {
        assert_true(html.contains(word), msg=word)
      }
    }
    if view == "compare" {
      assert_true(
        html.contains("/?source=t2-f&amp;view=copper&amp;net=HOST0_P"),
      )
      assert_false(html.contains("Rev D → E"))
    }
    if view == "power" {
      assert_true(
        html.contains("t2-f.json") && html.contains("max_switch_area_mm2"),
      )
    }
    if view == "bom" {
      assert_true(
        html.contains("RF parts fitted") &&
        html.contains("/t2-f/T2.sourcing.csv"),
      )
    }
  }
  for id in ["X202", "C209", "LM1", "L202"] {
    let q = m.change(PickT1(id))
    for view in ["board", "copper", "circuit"] {
      let url = u_share_url(q.change(SetT1("view", view)))
      assert_true(url.contains("source=t2-f") && url.contains("&ref=" + id))
    }
  }
}

///|
test "every Rev F stub URL resolves to its final track and via section" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-f/T2.json")),
  )
  guard @json.parse(@fs.read_file_to_string("public/t2-f/T2.compare.json"))
    is { "review": data, .. } else {
    fail("No F readback")
  }
  let review : T2Review = @json.from_json(data)
  guard review.barrels is Some(entries) else { fail("No barrel index") }
  assert_eq(entries.length(), review.stubs)
  let start = t1_initial(
    "copper",
    rev="U",
    t2=true,
    synthesis=true,
    robust=true,
    joint=true,
    bundle=true,
  ).change(OpenT1(Some(d)))
  for b in entries {
    let t = d.traces[b.index]
    assert_eq(t.layer, "via")
    assert_true(
      b.first < b.last && b.top_um + b.bottom_um > 0 && b.ground_mm <= 1.5,
    )
    let m = start
      .change(SetT1("net", t.net))
      .change(SetT1("via", b.index.to_string()))
    assert_eq(m.studio.via, b.index)
    let url = u_share_url(m)
    assert_true(
      url.contains("source=t2-f") &&
      url.contains("&via=" + b.index.to_string()) &&
      url.contains("&net=" + pcb_encode(t.net)),
    )
  }
}
