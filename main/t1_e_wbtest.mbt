///|
fn e_review(ext : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-e/T1-E." + ext))
}

///|
test "E controller follows its net to the rear across plots and stays on the front in D" {
  for (rev, data) in [("E", e_review("json")), ("D", d_review("json"))] {
    let design : T1Layout = @json.from_json(data)
    let m = t1_initial("nets", rev~, layer="In6.Cu").change(
      OpenT1(Some(design)),
    )
    assert_eq(
      t1_plot_url(m),
      "/?source=t1&view=nets&rev=" + rev + "&layer=In6.Cu",
    )
    assert_eq(t1_layers(rev).length(), 8)
    assert_eq(design.size(), "122 × 113 mm")
    let chip = m.change(SetT1("pad", "U20:46"))
    assert_eq(chip.net, "TX0")
    assert_eq(chip.rear, rev == "E")
    for
      v in [
        "board", "copper", "layout", "nets", "compare", "power", "circuit", "bom",
      ] {
      let pane = chip.change(SetT1("view", v))
      assert_eq(pane.selection, "U20")
      assert_eq(pane.plot.pad, "46")
      assert_eq(pane.rear, rev == "E")
      assert_eq(pane.net, "TX0")
      assert_true(t1_plot_url(pane).contains("&rev=" + rev))
    }
    assert_eq(chip.change(SetT1("view", "pilot")).view, "nets")
    assert_eq(m.loads, d_allocations())
    assert_eq(
      m.change(LoadT1(0, "0")).change(SetT1("mode", "reset")).loads,
      m.loads,
    )
  }
  assert_eq(t1_path("E"), "/t1-e/T1-E.")
  assert_eq(t1_initial("pilot", rev="E").view, "board")
}

///|
test "E compare highlights each selected logic connection, via and uncovered span from the reviewed geometry" {
  let design : T1Layout = @json.from_json(e_review("json"))
  let change : T1Change = @json.from_json(e_review("compare.json"))
  let report : T1Measured = @json.from_json(e_review("compare.json"))
  let title = t1_e_heading(change).render_to_string()
  assert_true(
    title.contains("52.67% shorter CAN controls") &&
    title.contains("65 fewer vias"),
  )
  let m = t1_initial("compare", rev="E").change(OpenT1(Some(design)))
  assert_true(m.rear && m.net == "RX0")
  for i, row in change.after.logic {
    assert_eq(change.before.logic[i].net, row.net)
    let next = m.change(SetT1("net", row.net))
    assert_eq(next.net, row.net)
    assert_true(next.rear)
    let svg = t1_minimap(design, "E", next.net, report.coverage).render_to_string()
    assert_true(
      svg.contains(
        comparison_number(row.mm) + " mm · " + row.vias.to_string() + " vias",
      ),
    )
    assert_true(
      svg.contains(comparison_number(row.gap_mm) + " mm without adjacent GND"),
    )
    assert_eq(svg.contains("Nearest GND"), row.vias > 0)
  }
  assert_eq(change.after.secondary_mm.length(), @opt.link_groups().length())
  assert_true(change.after.secondary_mm[2] > change.before.secondary_mm[2])
}

///|
test "E rear copper and assembly expose both controllers without ghost lands on front" {
  let d : T1Layout = @json.from_json(e_review("json"))
  let c = d.parts.iter().find_first(p => p.id == "U20").unwrap()
  let m = t1_initial("layout", rev="E").change(OpenT1(Some(d)))
  for rear in [true, false] {
    let one = m.change(SetT1("plot", if rear { "front" } else { "back" }))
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
    assert_true(svg.contains("J10:1"))
    assert_eq(svg.contains("U22:T7"), !rear)
    let assembly = t1_assembly(d, { ..m, rear, }, c).render_to_string()
    for id in ["U20", "U21", "U10", "U15"] {
      assert_eq(assembly.contains("data-t1-part=\"" + id + "\""), rear)
      assert_eq(svg.contains(id + ":1"), rear)
    }
  }
}

///|
test "E keeps CAN bus centrelines, via counts and reference gaps independent of control savings" {
  let e : T1Layout = @json.from_json(e_review("json"))
  let d : T1Layout = @json.from_json(d_review("json"))
  let a : T1Measured = @json.from_json(d_review("compare.json"))
  let b : T1Measured = @json.from_json(e_review("compare.json"))
  for i in 0..<6 {
    for suffix in ["_L", "_H"] {
      let net = "CAN" + i.to_string() + suffix
      assert_eq(a.coverage.by_net[net], b.coverage.by_net[net])
      assert_eq(
        t1_via_delta(d, e, net),
        if net == "CAN5_H" {
          "1 → 1"
        } else {
          "0 → 0"
        },
      )
      let old = d.traces.filter(t => t.net == net && t.layer != "via")
      assert_true(old == e.traces.filter(t => t.net == net && t.layer != "via"))
    }
  }
  assert_eq(t1_via_delta(d, e, "GND"), "324 → 310")
  assert_eq(t1_via_delta(d, e, "RT5"), "20 → 14")
  assert_eq(t1_via_delta(d, e, "LOGIC33"), "79 → 59")
}
