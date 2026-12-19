///|
fn i_review_file(ext : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-i/T1-I." + ext))
}

///|
test "I loads the six-layer carrier on FP10 and retains B through H" {
  let d : T1Layout = @json.from_json(i_review_file("json"))
  let m = t1_initial("compare", rev="I").change(OpenT1(Some(d)))
  assert_eq((m.selection, m.net, d.size()), ("U22", "FP10", "122 × 113 mm"))
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=I")
  assert_eq(t1_previous(m.rev), "H")
  assert_eq(t1_path(m.rev), "/t1-i/T1-I.")
  for rev in ["B", "C", "D", "E", "F", "G", "H", "I"] {
    assert_true(@fs.path_exists("public" + t1_path(rev) + "json"))
    assert_eq(
      t1_layers(rev).length(),
      if ["D", "E", "F", "G"].contains(rev) {
        8
      } else {
        6
      },
    )
  }
  assert_eq(m.change(SetT1("view", "pilot")).view, "compare")
  for
    key in [
      "board", "copper", "nets", "layout", "circuit", "bom", "power", "compare",
    ] {
    assert_eq(m.change(SetT1("view", key)).net, "FP10")
  }
  let plane = m.change(SetT1("plane", "In3.Cu"))
  assert_eq((plane.view, plane.net, plane.layer), ("nets", "FP10", "In3.Cu"))
  assert_eq(m.change(SetT1("plane", "In5.Cu")).view, "compare")
}

///|
test "I links the nine core balls to reviewed via pairs and the final zoom target" {
  let d : T1Layout = @json.from_json(i_review_file("json"))
  let m = t1_initial("compare", rev="I").change(OpenT1(Some(d)))
  let data = t1_standard(i_review_file("compare.json"))
  assert_true(@opt.core_returns(d.parts, d.traces) == data.after.core)
  assert_true(
    @opt.core_max(data.before.core) > 1.28 &&
    @opt.core_max(data.after.core) < 0.895,
  )
  assert_eq((data.before.fp10_um, data.after.fp10_um), (17780, 20860))
  assert_eq((data.before.fp18_um, data.after.fp18_um), (390, 490))
  assert_eq((data.before.bga, data.after.bga), (31, 27))
  assert_true(data.after.distinct_mm < data.before.distinct_mm - 18.0)
  for row in data.after.core {
    let picked = m.change(SetT1("escape", row.ball))
    assert_false(picked.plot.bodies)
    assert_true(picked.change(SetT1("plot", "bodies")).plot.bodies)
    assert_eq(
      (picked.selection, picked.net, picked.plot.pad, picked.view),
      ("U22", "FP10", row.ball, "layout"),
    )
    assert_true(t1_return_sites(picked, d).contains(row.ground))
    assert_true(
      t1_return_sites(picked.change(SetT1("view", "nets")), d).is_empty(),
    )
  }
  let layout = m.change(SetT1("escape", "L8"))
  let layers = t1_plot_layers(layout)
  let visible = t1_plot_nets(d, layers, None)
  let part = d.parts.iter().find_first(p => p.id == "U22").unwrap()
  let drawing = t1_plot_drawing(
    d,
    layout,
    part,
    layers,
    visible,
    t1_net_colors(visible.map(r => r.name)),
  ).render_to_string()
  for j in 0..<9 {
    assert_true(drawing.contains("t1-return-\{j}"))
  }
  assert_true(drawing.contains("Via · FP10 · Ø 0.2 mm"))
}

///|
test "I flags an incomplete clearance report and keeps the 0.45 trial distinct from H" {
  let packet = i_review_file("compare.json")
  let data = t1_standard(packet)
  let delta : T1Change = @json.from_json(packet)
  let title = t1_i_heading(data, delta).render_to_string()
  assert_true(title.contains("42 → 0") && title.contains("123 → 103"))
  guard packet is { "standard": { "after": Object(obj), .. }, .. } else {
    fail("Missing data")
  }
  obj["conflicts"] = @json.to_json(data.before.conflicts)
  assert_true((Some(t1_standard(packet)) catch { _ => None }) is None)
}
