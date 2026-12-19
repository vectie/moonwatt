///|
fn d_review(ext : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-d/T1-D." + ext))
}

///|
test "D eight layers, fallback rules and real chip contacts survive view switches" {
  let d : T1Layout = @json.from_json(d_review("json"))
  assert_eq(d.size(), "122 × 113 mm")
  assert_eq(t1_path("D"), "/t1-d/T1-D.")
  assert_eq(t1_layers("D").length(), 8)
  assert_eq(t1_initial("nets", rev="C", layer="In6.Cu").layer, "All")
  assert_eq(t1_initial("pilot", rev="D").view, "board")
  let m = t1_initial("nets", rev="D", layer="In6.Cu").change(OpenT1(Some(d)))
  assert_eq(t1_plot_url(m), "/?source=t1&view=nets&rev=D&layer=In6.Cu")
  let chip = m.change(SetT1("pad", "U22:T7"))
  assert_eq(chip.net, "OBS_TICK")
  assert_false(chip.rear)
  let phy = m.change(SetT1("pad", "U10:3"))
  assert_eq(phy.net, "RT5")
  assert_true(phy.rear)
  for
    v in [
      "board", "copper", "layout", "nets", "compare", "power", "circuit", "bom",
    ] {
    let next = phy.change(SetT1("view", v))
    assert_eq(next.plot.pad, "3")
    assert_eq(next.net, "RT5")
    assert_true(next.rear && t1_plot_url(next).contains("&rev=D"))
  }
  assert_false(phy.change(SetT1("mode", "rear")).rear)
  assert_false(phy.change(PickT1("U23")).rear)
  assert_true(m.change(PickT1("CF00")).rear)
  assert_eq(m.change(SetT1("view", "pilot")).view, "nets")
}

///|
test "D back-side SMD lands and package outlines are suppressed on front-only plots" {
  let d : T1Layout = @json.from_json(d_review("json"))
  let c = d.parts.iter().find_first(p => p.id == "U22").unwrap()
  let m = t1_initial("layout", rev="D").change(OpenT1(Some(d)))
  for back in [false, true] {
    let one = m.change(SetT1("plot", if back { "front" } else { "back" }))
    let layers = t1_plot_layers(one)
    let rows = t1_plot_nets(d, layers, None)
    let svg = t1_plot_drawing(
      d,
      one,
      c,
      layers,
      rows,
      t1_net_colors(rows.map(r => r.name)),
    ).render_to_string()
    assert_eq(svg.contains("U10:4"), back)
    assert_eq(svg.contains("U22:T7"), !back)
    assert_eq(svg.contains("CF00:1"), back)
    assert_true(svg.contains("J10:1"))
    let assembly = t1_assembly(d, { ..m, rear: back, }, c).render_to_string()
    assert_eq(assembly.contains("FET3588-C"), !back)
    assert_eq(assembly.contains("ARTIX-7"), !back)
    assert_eq(assembly.contains("data-t1-part=\"U10\""), back)
  }
}

///|
test "D coverage is derived from the reviewed ground faces, including the rear reference" {
  let d : T1Layout = @json.from_json(d_review("json"))
  let fills : Array[T1Fill] = @json.from_json(
    pg(d_review("copper.json"), "contours"),
  )
  let met : T1Measured = @json.from_json(d_review("compare.json"))
  for z in d.planes {
    assert_true(
      t1_plot_nets(d, [z.layer], Some(fills)).any(r => {
        r.name == z.net && r.plane
      }),
    )
  }
  let top = fills.iter().find_first(z => z.layer == "In1.Cu").unwrap()
  let bottom = fills.iter().find_first(z => z.layer == "In6.Cu").unwrap()
  let audit = @opt.coverage(d.traces, top.d, bottom.d)
  assert_eq(
    comparison_number(audit.uncovered_mm),
    comparison_number(met.coverage.uncovered_mm),
  )
  assert_eq(
    comparison_number(audit.signal_mm),
    comparison_number(met.coverage.signal_mm),
  )
  assert_true(audit.by_net["CAN5_H"] > 4.0)
  assert_true(met.metrics.total > 3000 && met.metrics.vias > 600)
}

///|
test "D power controls isolate the legacy allocations and reset to the DC example" {
  let p = t1_initial("power", rev="D")
  let b = @opt.budget_d(p.loads.map(s => try! @string.parse_int(s))).unwrap()
  assert_eq(comparison_number(b.input_w), "49.52")
  assert_eq(b.rt, 1400.0)
  let bad = p.change(LoadT1(10, "0"))
  assert_true(
    @opt.budget_d(bad.loads.map(s => try! @string.parse_int(s))) is None,
  )
  assert_eq(bad.change(SetT1("mode", "reset")).loads, p.loads)
  assert_eq(t1_initial("power", rev="C").loads.length(), 8)
}
