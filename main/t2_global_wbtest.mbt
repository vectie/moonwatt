///|
fn global_desk() -> (T1Layout, T1Desk) raise {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-b/T2.json")),
  )
  let m = t1_initial("compare", rev="U", t2=true, synthesis=true).change(
    OpenT1(Some(d)),
  )
  (d, m)
}

///|
test "global layout route is separate from T2, carries the pad across all foils, and restores its smaller outline" {
  let (d, m) = global_desk()
  assert_eq(t1_path("T2-B"), "/t2-b/T2.")
  assert_eq(t1_plot_url(m), "/?source=t2-b&view=compare")
  assert_true(d.height() < 113000)
  let picked = m.change(PickT1("J10")).change(SetT1("pad", "J10:1"))
  assert_eq(picked.view, "board")
  assert_eq(picked.net, "CAN0_L")
  let s = picked.u_scene().unwrap()
  assert_eq(s.legend, "T2 / B")
  assert_eq(s.board_h, d.height())
  for layer in @studio.foils {
    let cu = picked.change(SetT1("view", "copper")).change(SetT1("foil", layer))
    assert_eq(cu.u_scene().unwrap().board_h, s.board_h)
    assert_eq(@studio.foils[cu.u_scene().unwrap().face], layer)
    let sheet = cu.change(SetT1("view", "circuit"))
    let url = u_share_url(sheet)
    assert_true(url.has_prefix("/?source=t2-b&view=circuit"))
    assert_true(url.contains("&ref=J10&net=CAN0_L&pad=1"))
    let back = sheet.change(SetT1("view", "board"))
    assert_eq((back.net, back.selection, back.plot.pad), ("CAN0_L", "J10", "1"))
  }
}

///|
test "T2 B rank uses the recorded area term and ignores unrouted alternatives" {
  let (d, _) = global_desk()
  let b : T2Build = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-b/T2.compile.json")),
  )
  let f = b.global.unwrap()
  assert_eq(f.height, d.height())
  assert_eq(b.best(b.spec.weights), b.winner)
  assert_true(
    b.trials.all(t => t.metrics is Some(_) || t.eligible != Some(true)),
  )
  assert_true(
    f.moves.any(entry => entry.0 == "J40") &&
    f.moves.any(entry => entry.0 == "U23"),
  )
  assert_true(f.parent.mm > b.compiled.mm)
  assert_true(b.source("CAN0_L").contains("Routed"))
  assert_true(b.source("FP10") != "No route classification")
}

///|
test "T2 B compare, power and evidence downloads always refer to its own reviewed build" {
  let (d, m) = global_desk()
  let p : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-b/T2.compare.json")),
  )
  assert_eq(p.connected, p.attempted)
  assert_eq(p.total, 422)
  let reviewed = m.change(IOReport(Some(p)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for view in ["compare", "power", "bom", "circuit", "board", "copper"] {
    let html = t1_workspace(emit, reviewed.change(SetT1("view", view))).render_to_string()
    assert_false(
      html.contains("/t2/T2.") || html.contains("/t1-u/T1-U."),
      msg=view,
    )
    if ["compare", "power", "bom"].contains(view) {
      assert_true(
        html.contains("/t2-b/T2.review.zip") && html.contains(d.size()),
        msg=view,
      )
    }
    if view == "compare" {
      assert_true(
        html.contains("Six-layer comparison") &&
        html.contains("Placement changes") &&
        html.contains("Return gaps"),
      )
      assert_true(html.contains("--global designs/t2-b.json"))
    }
  }
}

///|
test "global placement maps expose real component IDs and saved profiles round-trip the chosen weights" {
  let (d, _) = global_desk()
  let b : T2Build = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-b/T2.compile.json")),
  )
  let f = b.global.unwrap()
  let exported = floor_profile(f, {
    ..b.spec,
    ambient_c: 55,
    weights: b.weights("drill"),
  })
  assert_true(
    exported
    is {
      "ambient_c": 55,
      "weights": { "via": 20, .. },
      "layers": 6,
      "parent": "T2",
      ..
    },
  )
  assert_false(f.search is { "weights": _, .. })
  let a = t2_floor_map(d, f, false).render_to_string()
  let z = t2_floor_map(d, f, true).render_to_string()
  assert_true(a.contains("data-t1-part=\"J10\""))
  assert_false(z.contains("data-t1-part=\"J10\""))
  assert_true(z.contains("data-t1-part=\"J40\""))
  assert_true(a.contains("data-t1-part=\"U23\""))
}
