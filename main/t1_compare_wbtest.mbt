///|
fn rev_c(file : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-c/T1-C." + file))
}

///|
test "Rev C loads the correct URLs and carries the same selected net across the workspace" {
  let c : T1Layout = @json.from_json(rev_c("json"))
  assert_eq(c.size(), "164 × 113 mm")
  let b = reviewed_t1()
  let longer = t1_longer(b, c)
  assert_eq(longer[0].0, "SARADC_VIN1_RECOVERY")
  assert_eq(comparison_number(longer[0].1), "17.76")
  assert_true(longer.any(k => k.0 == "RT5"))
  assert_false(longer.any(k => k.0 == "RX0"))
  assert_eq(t1_longer(b, b).length(), 0)
  assert_eq(b.size(), "172 × 126 mm")
  let m = t1_initial("compare", rev="C").change(OpenT1(Some(c)))
  assert_eq(m.net, "RX0")
  assert_eq(m.selection, "U10")
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=C")
  assert_eq(t1_path(m.rev), "/t1-c/T1-C.")
  assert_eq(t1_path(t1_initial("layout", rev="unknown").rev), "/t1/T1-B.")
  let pin = m.change(SetT1("pad", "U6:4"))
  for
    view in [
      "compare", "power", "layout", "board", "copper", "nets", "circuit", "bom",
      "pilot",
    ] {
    let changed = pin.change(SetT1("view", view))
    assert_eq(changed.net, "SLEW")
    assert_eq(changed.rev, "C")
    assert_true(t1_plot_url(changed).contains("&rev=C"))
  }
  assert_true(pin.budget() == t1_initial("power").budget())
}

///|
test "alternate objectives use actual routed runs and do not mutate the published winner" {
  let pair = t1_comparison(
    reviewed_t1(),
    rev_c("compare.json"),
    rev_c("search.json"),
  )
  assert_eq(pair.legal, 1152)
  let main = t1_best(pair.runs, "balanced")
  let can = t1_best(pair.runs, "can")
  assert_true(main.metrics == pair.data.c.metrics)
  assert_true(can.metrics.can_io < main.metrics.can_io)
  assert_true(can.metrics.total > main.metrics.total)
  let b = pair.data.b
  let c = pair.data.c
  assert_true(
    c.metrics.vias < b.metrics.vias && c.metrics.area < b.metrics.area,
  )
  assert_true(
    c.metrics.power < b.metrics.power && c.metrics.can_io < b.metrics.can_io,
  )
  assert_true(c.metrics.decoupling < b.metrics.decoupling)
  assert_true(c.metrics.slew < 3.0 && b.metrics.slew > 14.0)
  assert_eq((b.metrics.remote, c.metrics.remote), (26, 0))
  assert_true(c.coverage.uncovered_mm < b.coverage.uncovered_mm)
  assert_true(
    c.coverage.uncovered_mm / c.coverage.signal_mm >
    b.coverage.uncovered_mm / b.coverage.signal_mm,
  )
  assert_true(c.coverage.by_net["RX0"] < b.coverage.by_net["RX0"])
  let m = t1_initial("compare", rev="C")
    .change(Compared(Some(pair)))
    .change(SetT1("rank", "can"))
  assert_eq(m.criterion, "can")
  assert_true(m.comparison.unwrap().data.c.metrics == main.metrics)
}

///|
test "comparison error allows retry and an empty search is never presented as optimized" {
  let m = t1_initial("compare").change(Compared(None))
  assert_true(m.compare_failed && !m.comparing)
  assert_false(m.change(SetT1("retry", "")).compare_failed)
  let rejected = try {
    ignore(
      t1_comparison(reviewed_t1(), rev_c("compare.json"), {
        "runs": [],
        "legal": 1,
        "tried": 1,
      }),
    )
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
test "Rev C exported drawing has the smaller board, layer identity and physical pads" {
  let d : T1Layout = @json.from_json(rev_c("json"))
  let part = d.parts.iter().find_first(p => p.id == "U10").unwrap()
  let m = t1_initial("layout", rev="C")
  let layers = t1_plot_layers(m)
  let rows = t1_plot_nets(d, layers, None)
  let svg = t1_plot_drawing(
    d,
    m,
    part,
    layers,
    rows,
    t1_net_colors(rows.map(r => r.name)),
  ).render_to_string()
  assert_true(svg.contains("Rev C") && svg.contains("T1-C-layout"))
  assert_true(
    svg.contains("width=\"164000\"") && svg.contains("height=\"113000\""),
  )
  assert_true(svg.contains("U10:4") && svg.contains("U12:6"))
  let fills : Array[T1Fill] = @json.from_json(
    pg(rev_c("copper.json"), "contours"),
  )
  for l in ["In1.Cu", "In4.Cu"] {
    assert_true(t1_plot_nets(d, [l], Some(fills)).any(n => n.name == "GND"))
  }
}
