///|
test "T2 Rev D uses D assets for every view and links to the cross-board review" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-d/T2.json")),
  )
  let p : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-d/T2.compare.json")),
  )
  let m = t1_initial("compare", rev="U", t2=true, synthesis=true, robust=true)
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(p)))
  assert_eq(t1_path("T2-D"), "/t2-d/T2.")
  assert_eq(p.connected, 1678)
  assert_eq(m.t2_letter(), "D")
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for view in ["compare", "board", "power", "bom", "copper", "circuit"] {
    let now = m.change(SetT1("view", view))
    assert_true(u_share_url(now).has_prefix("/?source=t2-d&view=" + view))
    let html = t1_workspace(emit, now).render_to_string()
    assert_false(html.contains("/t2-c/T2.") || html.contains("/t2-b/T2."))
    if ["compare", "power", "bom"].contains(view) {
      assert_true(html.contains("/t2-d/T2.review.zip"))
    }
    if view == "compare" {
      assert_true(
        html.contains("/review.html#bank") && html.contains("47+dense"),
      )
      assert_false(html.contains("ELF routing experiment"))
    }
  }
  for id in ["C211", "C222"] {
    let cu = m
      .change(PickT1(id))
      .change(SetT1("view", "copper"))
      .change(SetT1("foil", "B.Cu"))
    assert_eq(@studio.foils[cu.u_scene().unwrap().face], "B.Cu")
    assert_true(u_share_url(cu).contains("&ref=" + id))
  }
}
