///|
test "freshly routed PCB, schema, placement and BOM agree with the committed revision" {
  let ps = @t1.carrier()
  let traces = route(ps)
  let base = "public/t1/T1-A."
  assert_true(board(ps, traces) == @fs.read_file_to_string(base + "kicad_pcb"))
  assert_true(schematic(ps) == @fs.read_file_to_string(base + "kicad_sch"))
  assert_true(bom(ps) == @fs.read_file_to_string(base + "bom.csv"))
  assert_true(pinmap(ps) == @fs.read_file_to_string(base + "pins.csv"))
  assert_true(positions(ps) == @fs.read_file_to_string(base + "placement.csv"))
  assert_eq(traces.filter(t => t.layer == "via").length(), 242)
  assert_true(
    traces.all(t => {
      t.x > 0 &&
      t.y > 0 &&
      t.u < @t1.WIDTH &&
      t.v < @t1.HEIGHT &&
      t.width >= 150
    }),
  )
  let pads = net_ids(ps)
  for t in traces {
    assert_true(pads.contains(t.net))
  }
  let design : Json = @json.parse(@fs.read_file_to_string(base + "json"))
  guard design is { "traces": Array(paths), .. } else {
    fail("Missing preview routes")
  }
  assert_true(@json.to_json(traces) == Json::array(paths))
}

///|
test "router cannot cross planes by inventing an input or output contact" {
  let ps = @t1.carrier()
  let names = net_ids(ps)
  assert_eq(names.length(), 78)
  for p in ps {
    for a in p.pads {
      if a.net == "" {
        assert_false(names.contains(pcb_net(p, a)))
      }
    }
  }
  assert_false(names.contains("BAT"))
  assert_false(names.contains("ESTOP"))
  assert_true(schematic(ps).contains("(no_connect"))
  assert_false(schematic(ps).contains("unconnected-"))
}
