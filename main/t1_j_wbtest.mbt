///|
fn j_review_file(ext : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-j/T1-J." + ext))
}

///|
test "J compare preserves B to I, with all nine FP10 return targets" {
  let d : T1Layout = @json.from_json(j_review_file("json"))
  let m = t1_initial("compare", rev="J").change(OpenT1(Some(d)))
  assert_eq((m.selection, m.net, d.size()), ("U22", "FP10", "122 × 113 mm"))
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=J")
  assert_eq(t1_previous(m.rev), "I")
  for rev in ["B", "C", "D", "E", "F", "G", "H", "I", "J"] {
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
  let packet = j_review_file("compare.json")
  let s = t1_standard(packet, rev="J")
  let change : T1Change = @json.from_json(packet)
  let heading = t1_j_heading(s, change).render_to_string()
  assert_true(heading.contains("103 → 9") && heading.contains("27 → 0"))
  for pair in s.after.core {
    let picked = m.change(SetT1("escape", pair.ball))
    assert_eq(
      (picked.view, picked.net, picked.plot.pad),
      ("layout", "FP10", pair.ball),
    )
    assert_true(t1_return_sites(picked, d).contains(pair.ground))
  }
  assert_eq(m.change(SetT1("plane", "In3.Cu")).layer, "In3.Cu")
  assert_eq(m.change(SetT1("plane", "In5.Cu")).view, "compare")
  assert_eq(m.change(SetT1("view", "pilot")).view, "compare")
}

///|
test "J opens all historical sites and the back-side probes without confusing copper and stencil" {
  let d : T1Layout = @json.from_json(j_review_file("json"))
  let m = t1_initial("compare", rev="J").change(OpenT1(Some(d)))
  let s = t1_standard(j_review_file("compare.json"), rev="J")
  let old = s.before.openings.unwrap()
  let now = s.after.openings.unwrap()
  assert_eq(
    (old.exposed, now.exposed, old.hits.length(), now.hits.length()),
    (111, 0, 103, 9),
  )
  for v in old.hits {
    let picked = m.change(SetT1("inspect", v.pins[0]))
    assert_eq(picked.net, v.net)
    assert_eq(picked.view, "layout")
    assert_eq(picked.selection + ":" + picked.plot.pad, v.pins[0])
  }
  for pin in ["TP_TDO:1", "TP_PG2:1"] {
    let probe = m.change(SetT1("inspect", pin))
    assert_true(probe.rear && probe.plot.back)
  }
  assert_eq(m.change(SetT1("inspect", "U23:58")).view, "compare")
  let ep = m.change(SetT1("inspect", "U23:57"))
  assert_eq((ep.net, ep.rear, ep.plot.bodies), ("GND", false, false))
  for paste in [false, true] {
    let drawing = t1_j_grid(d, paste).render_to_string()
    assert_eq(drawing.split("<path").count(), 17)
    assert_eq(drawing.split("<circle").count(), 19)
  }
  let layers = t1_plot_layers(ep)
  let visible = t1_plot_nets(d, layers, None)
  let p = d.parts.iter().find_first(p => p.id == "U23").unwrap()
  let svg = t1_plot_drawing(
    d,
    ep,
    p,
    layers,
    visible,
    t1_net_colors(visible.map(r => r.name)),
  ).render_to_string()
  assert_eq(svg.split("#e3c477").count(), 17)
  assert_true(svg.contains("t1-focus"))
}

///|
test "J rejects the old report in place of a missing mask audit" {
  assert_true(
    (Some(t1_standard(i_review_file("compare.json"), rev="J")) catch {
      _ => None
    })
    is None,
  )
  let packet = j_review_file("compare.json")
  guard packet is { "standard": { "after": Object(row), .. }, .. } else {
    fail("Incomplete J")
  }
  row.remove("openings")
  assert_true((Some(t1_standard(packet, rev="J")) catch { _ => None }) is None)
}
