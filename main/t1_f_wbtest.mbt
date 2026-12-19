///|
fn f_review(ext : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-f/T1-F." + ext))
}

///|
test "F opens at the MCU pair and carries ten selected networks through all review views" {
  let d : T1Layout = @json.from_json(f_review("json"))
  let m = t1_initial("compare", rev="F").change(OpenT1(Some(d)))
  assert_eq(m.selection, "U20")
  assert_true(m.rear && m.net == "AB")
  assert_eq(t1_path("F"), "/t1-f/T1-F.")
  assert_eq(t1_layers("F"), t1_layers("E"))
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=F")
  assert_eq(m.loads, d_allocations())
  assert_eq(m.change(SetT1("view", "pilot")).view, "compare")
  assert_eq(t1_initial("pilot", rev="F").view, "board")
  for i in 0..<3 {
    for net in @opt.link_groups()[i].1 {
      let picked = m.change(SetT1("net", net))
      for
        view in [
          "board", "copper", "layout", "nets", "compare", "power", "circuit", "bom",
        ] {
        let next = picked.change(SetT1("view", view))
        assert_true(t1_plot_url(next).contains("&rev=F"))
        assert_eq(next.net, net)
        assert_true(
          d.parts.any(p => {
            p.id == next.selection && p.pads.any(a => a.net == net)
          }),
        )
      }
    }
  }
  let j5 = m.change(SetT1("pad", "J5:2"))
  assert_eq(j5.net, "IMU_SCK")
  assert_false(j5.rear)
  assert_true(j5.change(PickT1("U20")).rear)
  assert_true(m.change(SetT1("pad", "U21:44")).rear)
  assert_eq(t1_initial("compare", rev="E").net, "RX0")
}

///|
test "F group panel matches actual E and F coverage and shows the IMU regression" {
  let change : T1Change = @json.from_json(f_review("compare.json"))
  let e : T1Measured = @json.from_json(e_review("compare.json"))
  let f : T1Measured = @json.from_json(f_review("compare.json"))
  let previous : T1Change = @json.from_json(e_review("compare.json"))
  assert_true(change.before == previous.after)
  let header = t1_f_heading(change).render_to_string()
  assert_true(
    header.contains("33.06%") &&
    header.contains("29 fewer vias") &&
    header.contains("110 fewer holes"),
  )
  let table = t1_link_table(change, e.coverage, f.coverage).render_to_string()
  for
    s in [
      "Host UART", "Peer UART", "IMU", "22.99%", "36.73%", "36.82%", "113.51", "79.37",
      "86.7", "7.4 → 7.59",
    ] {
    assert_true(table.contains(s))
  }
  assert_true(f.coverage.by_net["AB"] > e.coverage.by_net["AB"])
  assert_true(f.coverage.by_net["BA"] < e.coverage.by_net["BA"])
  f.coverage.by_net.remove("IMU_CS")
  assert_true(
    t1_link_table(change, e.coverage, f.coverage)
    .render_to_string()
    .contains("Unknown"),
  )
}

///|
test "F rear ground maps use F's own refilled faces and real board data" {
  let f : T1Layout = @json.from_json(f_review("json"))
  let e : T1Layout = @json.from_json(e_review("json"))
  let fills : Array[T1Fill] = @json.from_json(
    pg(f_review("copper.json"), "contours"),
  )
  let front = fills.iter().find_first(z => z.layer == "In1.Cu").unwrap()
  let rear = fills.iter().find_first(z => z.layer == "In6.Cu").unwrap()
  let report : T1Measured = @json.from_json(f_review("compare.json"))
  let c = @opt.coverage(f.traces, front.d, rear.d)
  assert_eq(comparison_number(c.uncovered_mm), "62.91")
  for i in 0..<3 {
    for net in @opt.link_groups()[i].1 {
      let value = comparison_number(c.by_net[net])
      assert_eq(value, comparison_number(report.coverage.by_net[net]))
      let svg = t1_minimap(f, "F", net, c).render_to_string()
      assert_true(
        svg.contains("Rev F") &&
        svg.contains(net) &&
        svg.contains(value + " mm without adjacent GND"),
      )
    }
  }
  assert_eq(t1_via_delta(e, f, "GND"), "310 → 296")
  assert_eq(t1_via_delta(e, f, "VIO"), "4 → 3")
  assert_eq(t1_via_delta(e, f, "TX5"), "0 → 0")
  assert_eq(t1_via_delta(e, f, "STB2"), "2 → 2")
}
