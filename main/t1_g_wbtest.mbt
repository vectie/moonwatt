///|
fn g_review(ext : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-g/T1-G." + ext))
}

///|
test "G rail and link selections survive every board view and all eight layers" {
  let d : T1Layout = @json.from_json(g_review("json"))
  let m = t1_initial("compare", rev="G").change(OpenT1(Some(d)))
  assert_eq(t1_path("G"), "/t1-g/T1-G.")
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=G")
  assert_eq(d.size(), "122 × 113 mm")
  assert_eq((m.selection, m.net, m.rear), ("U3", "VIO", false))
  assert_eq(m.loads, d_allocations())
  assert_eq(t1_layers("G"), t1_layers("F"))
  assert_eq(t1_initial("pilot", rev="G").view, "board")
  assert_eq(m.change(SetT1("view", "pilot")).view, "compare")
  for
    n in @opt.local_returns() +
    ["VIO", "HOST33", "LOGIC33", "RT5", "RX0", "A_TX"] {
    let picked = m.change(SetT1("net", n))
    for
      name in [
        "board", "layout", "nets", "power", "bom", "circuit", "copper", "compare",
      ] {
      let next = picked.change(SetT1("view", name))
      assert_eq(next.net, n)
      assert_true(t1_plot_url(next).contains("&rev=G"))
      assert_true(
        d.parts.any(p => p.id == next.selection && p.pads.any(a => a.net == n)),
      )
    }
  }
  for layer in t1_layers("G") {
    assert_eq(t1_plot_layers(t1_initial("nets", rev="G", layer~)), [layer])
  }
}

///|
test "G compare uses F baseline and distinguishes local gaps from return-via distances" {
  let packet = g_review("compare.json")
  let detail = t1_return_report(packet)
  let delta : T1Change = @json.from_json(packet)
  let f : T1Measured = @json.from_json(f_review("compare.json"))
  let g : T1Measured = @json.from_json(packet)
  let heading = t1_g_heading(delta, f.metrics, g.metrics).render_to_string()
  for value in ["Rev G", "11.09%", "9 fewer vias", "42 fewer holes"] {
    assert_true(heading.contains(value))
  }
  let title = t1_return_summary(detail).render_to_string()
  for value in ["1.52 → 0.64 mm", "1.72 → 0.8 mm"] {
    assert_true(title.contains(value))
  }
  let table = t1_link_table(delta, f.coverage, g.coverage, rev="G").render_to_string()
  for
    value in [
      "F mm", "G mm", "7.59 → 6.84", "2.68 → 2.33", "86.7", "112.33", "77.72",
    ] {
    assert_true(table.contains(value))
  }
  assert_false(table.contains("E mm"))
  guard packet is Object(raw) else { fail("Expected object") }
  raw["returns_g"] = []
  assert_true((Some(t1_return_report(packet)) catch { _ => None }) is None)
}

///|
test "F and G return guides track real vias without leaking into the copper by net export" {
  for (rev, data) in [("F", f_review("json")), ("G", g_review("json"))] {
    let d : T1Layout = @json.from_json(data)
    let m = t1_initial("layout", rev~).change(OpenT1(Some(d)))
    let layers = t1_plot_layers(m)
    let visible = t1_plot_nets(d, layers, None)
    let colors = t1_net_colors(visible.map(r => r.name))
    let part = d.parts.iter().find_first(p => p.id == "U20").unwrap()
    assert_true(t1_return_sites(m.change(SetT1("net", "VIO")), d).is_empty())
    for n in @opt.local_returns() {
      let picked = m.change(SetT1("net", n))
      let sites = t1_return_sites(picked, d)
      assert_eq(sites.length(), if n.has_prefix("IMU") { 1 } else { 2 })
      assert_true(
        t1_return_sites(picked.change(SetT1("view", "nets")), d).is_empty(),
      )
      if n == "AB" || n == "IMU_SCK" {
        let drawing = t1_plot_drawing(d, picked, part, layers, visible, colors).render_to_string()
        assert_true(drawing.contains("Nearest GND · guide"))
        guard drawing.find("U20:19") is Some(land) &&
          drawing.find("Via · IMU_SCK") is Some(barrel) &&
          drawing.find("t1-return-0") is Some(guide) else {
          fail("Missing via overlay")
        }
        assert_true(land < barrel && guide < barrel)
        for i, site in sites {
          assert_true(drawing.contains("t1-return-\{i}"))
          assert_true(
            drawing.contains("M\{site.x} \{site.y}L\{site.gx} \{site.gy}"),
          )
        }
      }
    }
  }
}
