///|
test "ELF controls and excluded copper stay visible in the comparison" {
  let e : ElfExperiment = @json.from_json(
    @json.parse(@fs.read_file_to_string("designs/elf-experiment.json")),
  )
  assert_eq(e.parts - e.fixed, 423)
  assert_eq(e.pads, 2121)
  assert_eq(e.nets, 412)
  assert_eq(e.common, 182)
  assert_eq(e.control.hpwl, e.reference.hpwl)
  assert_eq(e.reroute.hpwl, e.control.hpwl)
  assert_eq(e.refined.hpwl, e.negotiated.hpwl)
  for
    r in [e.control, e.reroute, e.initial, e.refined, e.negotiated, e.optimized] {
    assert_eq(r.attempted, 1317)
    assert_true(
      r.open >= r.failed_nets && r.failed_nets > 0 && r.open >= r.gnd_open,
    )
  }
  assert_true(
    e.initial.open > e.refined.open && e.refined.open > e.negotiated.open,
  )
  assert_true(e.reroute.open < e.control.open)
  assert_true(
    e.optimized.open < e.negotiated.open && e.optimized.hpwl > e.negotiated.hpwl,
  )
  assert_true(e.optimized.gnd_open > e.negotiated.gnd_open)
  assert_true(e.optimized.common_mm > e.reference.common_mm)
}

///|
test "Rev C compare, circuit, assembly, all six layers and downloads use the same physical revision" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-c/T2.json")),
  )
  let p : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-c/T2.compare.json")),
  )
  let b = p.build.unwrap()
  let m = t1_initial("compare", rev="U", t2=true, synthesis=true, tree=true)
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(p)))
  assert_eq(t1_path("T2-C"), "/t2-c/T2.")
  assert_eq(t1_plot_url(m), "/?source=t2-c&view=compare")
  assert_eq(d.height(), 111500)
  assert_eq(p.total, 422)
  assert_eq(p.connected, 1678)
  assert_eq(p.channels.unwrap().length(), 42)
  assert_eq(p.filtered("Interfaces", "").length(), 14)
  assert_eq(p.filtered("Pins", "Unknown").length(), 0)
  assert_eq(p.filtered("Pins", "Documented").length(), 99)
  assert_eq(b.tree.unwrap().parent.vias, 1818)
  assert_true(b.source("FP10").contains("Rev B"))
  for net in b.rerouted {
    let c = m.change(SetT1("trace-t2", net))
    assert_eq(c.view, "copper")
    assert_eq(c.net, net)
    assert_eq(c.u_scene().unwrap().legend, "T2 / C")
    assert_true(u_share_url(c).has_prefix("/?source=t2-c&view=copper"))
    assert_eq(
      c.change(SetT1("view", "circuit")).change(SetT1("view", "board")).net,
      net,
    )
  }
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for view in ["compare", "bom", "power", "board", "circuit", "copper"] {
    let html = t1_workspace(emit, m.change(SetT1("view", view))).render_to_string()
    assert_false(
      html.contains("/t2-b/T2.") ||
      html.contains("/t2/T2.") ||
      html.contains("/t1-u/T1-U."),
      msg=view,
    )
    if ["compare", "power", "bom"].contains(view) {
      assert_true(html.contains("/t2-c/T2.review.zip"))
    }
    if view == "compare" {
      assert_true(
        html.contains("ELF routing experiment") &&
        html.contains("Blind · negotiated"),
      )
      assert_true(
        html.contains("--rev-c designs/t2-c.json") &&
        html.contains("Incomplete routes"),
      )
      for stage in ["control", "initial", "reroute", "optimized"] {
        let path = "/elf-trial/elf-" + stage + ".svg"
        assert_true(
          html.contains(path) &&
          @fs.read_file_to_string("public" + path).contains("open branches"),
        )
      }
    }
  }
  let pad = m.change(PickT1("J10")).change(SetT1("pad", "J10:1"))
  for layer in @studio.foils {
    let cu = pad.change(SetT1("view", "copper")).change(SetT1("foil", layer))
    assert_eq(@studio.foils[cu.u_scene().unwrap().face], layer)
    assert_true(u_share_url(cu).contains("&ref=J10&net=CAN0_L&pad=1"))
  }
}
