///|
fn h_review(ext : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-h/T1-H." + ext))
}

///|
test "H switches only the current board to six layers and keeps onboard features" {
  let d : T1Layout = @json.from_json(h_review("json"))
  let m = t1_initial("compare", rev="H").change(OpenT1(Some(d)))
  assert_eq((m.selection, m.net, m.loads), ("U22", "FP33", d_allocations()))
  assert_eq(t1_path(m.rev), "/t1-h/T1-H.")
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=H")
  assert_eq(t1_layers("H"), [
    "F.Cu", "In1.Cu", "In2.Cu", "In3.Cu", "In4.Cu", "B.Cu",
  ])
  assert_eq(t1_previous(m.rev), "G")
  assert_eq(t1_initial("nets", rev="H", layer="In6.Cu").layer, "All")
  assert_eq(m.change(SetT1("view", "pilot")).view, "compare")
  for tag in ["D", "E", "F", "G"] {
    assert_eq(t1_layers(tag).length(), 8)
    assert_eq(t1_initial("nets", rev=tag, layer="In6.Cu").layer, "In6.Cu")
  }
  for layer in t1_layers("H") {
    assert_eq(t1_plot_layers(t1_initial("nets", rev="H", layer~)), [layer])
  }
  for n in @opt.local_returns() {
    let guide = m.change(SetT1("net", n)).change(SetT1("view", "layout"))
    assert_eq(
      t1_return_sites(guide, d).length(),
      if n.has_prefix("IMU") {
        1
      } else {
        2
      },
    )
  }
}

///|
test "H plane shortcuts load only the relevant refills and select a poured rail" {
  let d : T1Layout = @json.from_json(h_review("json"))
  let m = t1_initial("compare", rev="H").change(OpenT1(Some(d)))
  guard h_review("copper.json") is { "contours": c, .. } else {
    fail("Missing H refills")
  }
  let fills : Array[T1Fill] = @json.from_json(c)
  for (key, net, n) in [("In2.Cu", "FP33", 6), ("In3.Cu", "FP18", 3)] {
    let state = m.change(SetT1("plane", key)).change(T1Fills(Some(fills)))
    assert_eq((state.view, state.layer, state.net), ("nets", key, net))
    assert_eq(t1_plot_url(state), "/?source=t1&view=nets&rev=H&layer=" + key)
    let visible = t1_plot_nets(d, t1_plot_layers(state), state.fills)
    assert_eq(visible.filter(v => v.plane).length(), n)
    for z in d.planes.filter(z => z.layer == key) {
      assert_true(visible.any(v => v.plane && v.name == z.net))
    }
  }
  assert_eq(m.change(SetT1("plane", "In6.Cu")).view, "compare")
  assert_eq(
    m.change(SetT1("net", "FP10")).change(SetT1("plane", "In3.Cu")).net,
    "FP10",
  )
}

///|
test "H ball table opens each real front pad with rear obstacles visible" {
  let d : T1Layout = @json.from_json(h_review("json"))
  let fab = t1_fabrication(h_review("compare.json"))
  assert_eq(fab.escapes.length(), 19)
  let m = t1_initial("compare", rev="H")
    .change(OpenT1(Some(d)))
    .change(SetT1("plot", "front"))
  for e in fab.escapes {
    let n = m.change(SetT1("escape", e.ball))
    assert_eq(
      (n.selection, n.plot.pad, n.net, n.view),
      ("U22", e.ball, e.net, "layout"),
    )
    assert_true(n.plot.front && n.plot.back && !n.plot.isolate)
    assert_true(d.traces.contains(e.lead))
  }
  assert_eq(m.change(SetT1("escape", "T99")).view, "compare")
}

///|
test "H shows real fan-out changes and rejects an incomplete return comparison" {
  let packet = h_review("compare.json")
  let fab = t1_fabrication(packet)
  let delta : T1Change = @json.from_json(packet)
  let header = t1_h_heading(fab, delta).render_to_string()
  assert_true(
    header.contains("171") &&
    header.contains("123") &&
    header.contains("19 BGA"),
  )
  let g : T1Layout = @json.from_json(g_review("json"))
  let h : T1Layout = @json.from_json(h_review("json"))
  assert_true(t1_fanout_map(g, "G").render_to_string().contains("50 in pad"))
  assert_true(t1_fanout_map(h, "H").render_to_string().contains("31 in pad"))
  guard packet is Object(data) else { fail("H review") }
  data["returns_h"] = []
  assert_true((Some(t1_fabrication(packet)) catch { _ => None }) is None)
}
