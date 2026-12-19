///|
test "freshly routed PCB, schema, placement and BOM agree with the committed revision" {
  let ps = @t1.carrier()
  let traces = route(ps)
  let base = "public/t1/T1-B."
  assert_true(board(ps, traces) == @fs.read_file_to_string(base + "kicad_pcb"))
  assert_true(schematic(ps) == @fs.read_file_to_string(base + "kicad_sch"))
  assert_true(bom(ps) == @fs.read_file_to_string(base + "bom.csv"))
  assert_true(pinmap(ps) == @fs.read_file_to_string(base + "pins.csv"))
  assert_true(positions(ps) == @fs.read_file_to_string(base + "placement.csv"))
  assert_eq(traces.filter(t => t.layer == "via").length(), 244)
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
  assert_eq(names.length(), 81)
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

///|
test "SMT service excludes all through holes, bare, held and DNP parts" {
  let ps = @t1.carrier()
  let (parts, place) = assembly(ps)
  let base = "public/t1/T1-B."
  assert_true(@fs.read_file_to_string(base + "JLC-BOM.csv") == parts)
  assert_true(@fs.read_file_to_string(base + "JLC-CPL.csv") == place)
  assert_true(@fs.read_file_to_string(base + "fit.svg") == template(ps))
  let ids : Set[String] = Set([])
  for line in parts.trim().split("\n").collect()[1:] {
    let fields = line.split("\",\"").collect()
    for id in fields[1].split(",") {
      assert_false(ids.contains(id.to_owned()))
      ids.insert(id.to_owned())
    }
  }
  assert_eq(ids.length(), 78)
  let mut seen = 0
  for p in ps {
    let included = p.fit == "FIT" && p.pads[0].drill == 0
    assert_eq(ids.contains(p.id), included)
    let prefix = "\"\{p.id}\",\"\{mm(p.x)}\",\"\{mm(-p.y)}\",\"Top\","
    assert_eq(place.contains(prefix), included)
    if included {
      seen += 1
    }
    if p.fit == "DNP" {
      assert_false(footprint(p, 0, Map([]), true).contains("F.Paste"))
    }
  }
  assert_eq(seen, 78)
  assert_eq(place.trim().split("\n").count(), 79)
  assert_true(place.contains("\"U10\",\"45\",\"-101\",\"Top\",\"270\""))
  assert_true(place.contains("\"D10\",\"45\",\"-111.7\",\"Top\",\"90\""))
}

///|
test "copper and Gerber manifest use one refilled board and both drill types" {
  let cam = @json.parse(@fs.read_file_to_string("public/t1/cam.json"))
  let copper = @json.parse(
    @fs.read_file_to_string("public/t1/T1-B.copper.json"),
  )
  guard cam
    is {
      "source": { "sha256": String(a), .. },
      "result": {
        "files": Array(files),
        "actual_drills": 467,
        "matched_drills": 467,
        "structural_check_passed": true,
        ..
      },
      ..
    } &&
    copper is { "refilled_sha256": String(b), "connections": 376, .. } else {
    fail("missing review evidence")
  }
  assert_eq(a, b)
  assert_eq(files.length(), 13)
  assert_true(files.any(f => f is { "name": "T1-B-NPTH.drl", "hits": 8, .. }))
  assert_true(files.any(f => f is { "name": "T1-B-PTH.drl", "hits": 459, .. }))
  assert_true(files.any(f => f is { "function": "Soldermask,Bot", .. }))
}
