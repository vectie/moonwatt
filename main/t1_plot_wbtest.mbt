///|
test "net sheets open directly on a valid layer and preserve the shared selection" {
  let d = reviewed_t1()
  for layer in t1_copper_layers {
    let m = t1_initial("nets", layer~).change(OpenT1(Some(d)))
    assert_eq(t1_plot_url(m), "/?source=t1&view=nets&layer=" + layer)
    let pad = m.change(SetT1("pad", "U12:6"))
    assert_eq(pad.selection, "U12")
    assert_eq(pad.plot.pad, "6")
    assert_eq(pad.net, "CAN2_L")
    for view in ["layout", "board", "circuit", "copper", "nets"] {
      let next = pad.change(SetT1("view", view))
      assert_eq(next.net, pad.net)
      assert_eq(next.selection, pad.selection)
      assert_eq(next.layer, layer)
    }
    let other = pad.change(SetT1("net", "CAN2_H"))
    assert_eq(other.plot.pad, "")
    assert_eq(other.layer, layer)
    assert_eq(other.selection, "U12")
    assert_true(pad.change(SetT1("pad", "U12:73")) == pad)
    assert_true(pad.change(SetT1("pad", "bad")) == pad)
    assert_true(pad.change(SetT1("layer", "Alloy")) == pad)
  }
  assert_eq(t1_plot_layers(t1_initial("nets", layer="bad")), ["F.Cu"])
  assert_eq(t1_initial("layout").view, "layout")
  assert_eq(t1_plot_url(t1_initial("layout")), "/?source=t1&view=layout")
}

///|
test "layout switches keep one visible face and preserve the net map layer" {
  let m = t1_initial("nets", layer="In2.Cu").change(SetT1("view", "layout"))
  assert_eq(t1_plot_layers(m), ["B.Cu", "F.Cu"])
  let back = m.change(SetT1("plot", "front"))
  assert_eq(t1_plot_layers(back), ["B.Cu"])
  assert_true(back.change(SetT1("plot", "back")) == back)
  let front = m.change(SetT1("plot", "back"))
  assert_eq(t1_plot_layers(front), ["F.Cu"])
  assert_true(front.change(SetT1("plot", "front")) == front)
  let labels = front
    .change(SetT1("plot", "bodies"))
    .change(SetT1("plot", "pins"))
  assert_true(!labels.plot.bodies && labels.plot.pins)
  assert_true(!labels.change(SetT1("plot", "enhance")).plot.enhance)
  assert_eq(t1_plot_layers(labels.change(SetT1("view", "nets"))), ["In2.Cu"])
}

///|
test "plot counts copper per layer, with no double-counted through pads or NPTH copper" {
  let d = reviewed_t1()
  let evidence = @json.parse(
    @fs.read_file_to_string("public/t1/T1-B.copper.json"),
  )
  let contours : Array[T1Fill] = @json.from_json(pg(evidence, "contours"))
  for layer in t1_copper_layers {
    let rows = t1_plot_nets(d, [layer], Some(contours))
    let mut pads = 0
    let mut vias = 0
    let mut length = 0.0
    for row in rows {
      pads += row.pads
      vias += row.vias
      length += row.length
      assert_eq(
        row.plane,
        d.planes.any(z => z.layer == layer && z.net == row.name),
      )
    }
    assert_eq(pads, if layer == "F.Cu" { 859 } else { 215 })
    assert_eq(vias, 244)
    assert_eq(length == 0.0, layer.has_prefix("In"))
    if layer == "F.Cu" {
      let can = rows.iter().find_first(r => r.name == "CAN2_L").unwrap()
      assert_eq(pi_round3(can.length), "18.52")
    }
    if layer == "B.Cu" {
      let can = rows.iter().find_first(r => r.name == "CAN2_L").unwrap()
      assert_eq(pi_round3(can.length), "11.794")
      assert_eq(can.pads, 2)
    }
  }
  let both = t1_plot_nets(d, ["B.Cu", "F.Cu"], None)
  assert_eq(both.length(), 82)
  let can = both.iter().find_first(r => r.name == "CAN2_L").unwrap()
  assert_eq(can.pads, 5)
  assert_eq(pi_round3(can.length), "30.314")
  assert_true(!both.any(r => r.plane))
  let nets = both.map(r => r.name).filter(n => n != "")
  nets.sort()
  let colors = t1_net_colors(nets)
  let unique : Set[String] = Set([])
  for row in both {
    unique.insert(colors[row.name])
  }
  assert_eq(unique.length(), 82)
}

///|
test "a mounting hole or unused contact clears net isolation" {
  let d = reviewed_t1()
  let m = t1_initial("layout")
    .change(OpenT1(Some(d)))
    .change(SetT1("plot", "isolate"))
  assert_true(m.plot.isolate)
  for address in ["H1:1", "P2:1"] {
    let hole = m.change(SetT1("pad", address))
    assert_eq(hole.net, "")
    assert_true(!hole.plot.isolate)
    assert_true(!hole.change(SetT1("plot", "isolate")).plot.isolate)
  }
}

///|
test "SVG carries exact track widths and legends and only shows SMD lands on the front" {
  let d = reviewed_t1()
  let part = d.parts.iter().find_first(p => p.id == "U12").unwrap()
  let rows = t1_plot_nets(d, ["B.Cu", "F.Cu"], None)
  let names = rows.map(r => r.name).filter(n => n != "")
  names.sort()
  let colors = t1_net_colors(names)
  fn render(m : T1Desk) -> String {
    let layers = t1_plot_layers(m)
    t1_plot_drawing(
      d,
      m,
      part,
      layers,
      t1_plot_nets(d, layers, m.fills),
      colors,
    ).render_to_string()
  }
  let top = render(t1_initial("nets"))
  let back = render(t1_initial("nets", layer="B.Cu"))
  let overlay = render(t1_initial("layout"))
  for svg in [top, back, overlay] {
    assert_true(svg.contains("J3:S1"))
    assert_true(svg.contains("H1:1"))
    assert_true(svg.contains("t1-print-key"))
    assert_true(svg.contains("CAN2_L"))
    assert_true(svg.contains("stroke-width=\"160\""))
    assert_true(svg.contains("r=\"125\""))
  }
  assert_true(top.contains("U12:6") && !back.contains("U12:6"))
  assert_true(top.contains(">mm<") && back.contains(">mm<"))
  assert_true(overlay.contains(t1_front_ink) && overlay.contains(t1_back_ink))
  assert_true(overlay.contains(">U12<") && !top.contains(">U12<"))
  let pins = render(t1_initial("layout").change(SetT1("plot", "pins")))
  assert_true(pins.contains(">CAN2_L<") && !overlay.contains(">CAN2_L<"))
  assert_true(
    top.contains("t1-halo") &&
    !render(t1_initial("nets").change(SetT1("plot", "enhance"))).contains(
      "t1-halo",
    ),
  )
  assert_true(
    !render(t1_initial("layout").change(SetT1("plot", "bodies"))).contains(
      ">U12<",
    ),
  )
}
