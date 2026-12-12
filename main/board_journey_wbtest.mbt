///|
/// Feed real source reports to the desk through its JSON reply boundary.
/// Each test chooses when to deliver a result so navigation can interleave.
fn send_desk(m : PcbInspector, msg : PcbMsg) -> PcbInspector {
  desk_update(m, msg, pcb_test_emit()).0
}

///|
fn desk_reply(m : PcbInspector, reply : Json) -> PcbInspector {
  send_desk(m, Reply(reply.stringify()))
}

///|
fn desk_copper_fixture(file : String) -> @investigation.Copper raise {
  @investigation.Copper::new(
    @investigation.Board::parse(@fs.read_file_to_string(file), path=file),
  )
}

///|
fn load_desk(
  copper : @investigation.Copper,
  rc~ : Bool = false,
) -> PcbInspector raise {
  desk_reply({ ..pcb_initial(), desk: BoardDesk::new("library"), }, {
    "command": "loaded",
    "catalog": copper.catalog(),
    "rc": rc,
  })
}

///|
fn read_desk_part(
  m : PcbInspector,
  w : @investigation.NetWorkspace,
) -> PcbInspector raise {
  assert_true(m.busy)
  let req = m.circuit_request()
  let probe = if ps(req, "probe") == "" {
    -1
  } else {
    @string.parse_int(ps(req, "probe"))
  }
  let report = w.circuit([ps(req, "left")], expanded=m.circuit.expanded, probe~)
  desk_reply(m, { "command": "neighborhood", "request": req, "report": report })
}

///|
fn read_desk_net(
  m : PcbInspector,
  w : @investigation.NetWorkspace,
) -> PcbInspector raise {
  assert_true(m.busy && !m.desk.pending)
  let req = m.net_request()
  let result = w.select(
    ps(req, "net"),
    ps(req, "layer"),
    start=pn(req, "start").to_int(),
    finish=pn(req, "finish").to_int(),
    retain_report=req is { "retain_report": true, .. },
    retain_drawing=req is { "retain_drawing": true, .. },
    defer_board=true,
    defer_route=true,
  )
  guard result is Object(fields) else { fail("Expected a network report") }
  fields["request"] = req
  fields["command"] = Json::string("net")
  desk_reply(m, result)
}

///|
fn read_desk_selection(
  m : PcbInspector,
  w : @investigation.NetWorkspace,
) -> PcbInspector raise {
  let selected = read_desk_part(read_desk_part(m, w), w)
  assert_eq(selected.circuit.probe, selected.desk.offset)
  read_desk_net(selected, w)
}

///|
test "ELF RX can be traced back from the far pad after navigating mid-selection" {
  let (m, w) = desk_fixture()
  let tx = read_desk_selection(m, w)
  let pending = send_desk(tx, Field("desk-part", "P26:10"))
  let bound = read_desk_part(pending, w)
  let circuit = send_desk(bound, Field("desk-page", "circuit"))
  let rx = read_desk_net(read_desk_part(circuit, w), w)
  assert_eq(rx.desk.page, "circuit")
  assert_eq(rx.desk_net(), "UART6--UART9--RX")
  assert_eq(rx.desk_steps(), 20)
  assert_eq(desk_id(rx.desk_terminal(rx.study.finish)), "P4:23")
  let isolated = send_desk(rx, Action("desk-isolate"))
  let copper = send_desk(isolated, Field("desk-page", "copper"))
  assert_eq(copper.desk.page, "copper")
  let clicked = desk_reply(copper, {
    "command": "select-pad",
    "offset": @string.parse_int(rx.study.finish),
  })
  let back = read_desk_selection(clicked, w)
  assert_eq(back.desk_title(), "P4:23")
  assert_eq(back.study.start, rx.study.finish)
  assert_eq(back.study.finish, rx.study.start)
  let forward = pa(pg(rx.study.route, "steps")).map(s => pg(s, "region"))
  let reverse = pa(pg(back.study.route, "steps")).map(s => pg(s, "region"))
  assert_eq(reverse, forward.rev())
  let board = send_desk(back, Field("desk-page", "board"))
  assert_eq(board.desk_title(), "P4:23")
  assert_eq(board.circuit.probe, rx.study.finish)
}

///|
test "switching ELF copper layers redraws the context while retaining the whole TX walk" {
  let c = desk_copper_fixture("public/examples/elf-uart.kicad_pcb")
  let w = c.workspace()
  let board = read_desk_selection(load_desk(c), w)
  let steps = pa(pg(board.study.route, "steps"))
  assert_eq(layer_runs(steps).map(run => run.length()), [16, 3])
  let isolated = send_desk(board, Action("desk-isolate"))
  let mut m = send_desk(isolated, Field("desk-page", "copper"))
  assert_false(m.busy)
  for layer in ["B.Cu", "In1.Cu", "In2.Cu", "F.Cu", "All"] {
    let filtered = read_desk_net(send_desk(m, Field("desk-layer", layer)), w)
    assert_false(filtered.busy)
    assert_eq(filtered.copper_svg, c.view_svg(board.net, layer))
    let pending = send_desk(filtered, Action("desk-isolate"))
    assert_true(pending.busy)
    let bg = c.backdrop(layer)
    let drawn = desk_reply(pending, {
      "command": "backdrop",
      "request": pending.background_request(),
      "svg": bg,
    })
    assert_eq(drawn.desk.drawn_layer, layer)
    assert_eq(drawn.desk.backdrop, bg)
    assert_eq(drawn.copper_svg, filtered.copper_svg)
    assert_eq(pa(pg(drawn.study.route, "steps")), steps)
    assert_eq(drawn.desk_steps(), 19)
    m = send_desk(drawn, Action("desk-isolate"))
  }
  assert_eq(m.copper_svg, board.copper_svg)
}

///|
test "a three-land branch changes endpoint without changing the probe or drawing" {
  let c = desk_copper_fixture("docs/examples/three-land-branch.kicad_pcb")
  let w = c.workspace()
  let m = read_desk_selection(load_desk(c), w)
  assert_eq(m.desk_title(), "J1:1")
  let ends = m.desk_nodes().filter(n => ps(n, "offset") != m.study.start)
  assert_eq(ends.map(desk_id), ["J1:2", "J1:3"])
  let mut current = m
  for index in [1, 0] {
    let id = ps(ends[index], "offset")
    let pending = send_desk(current, Field("desk-end", id))
    assert_true(
      pending.net_request()
      is { "retain_drawing": true, "retain_report": true, .. },
    )
    let next = read_desk_net(pending, w)
    assert_eq(next.study.start, m.study.start)
    assert_eq(next.circuit.probe, m.study.start)
    assert_eq(next.study.finish, id)
    assert_eq(next.desk_steps(), if index == 1 { 4 } else { 3 })
    assert_eq(next.copper_svg, m.copper_svg)
    current = next
  }
}

///|
test "RC case keeps both edited and disconnected readings and reopens at the live pin" {
  let c = desk_copper_fixture("public/examples/rc-step.kicad_pcb")
  let w = c.workspace()
  let m = read_desk_selection(load_desk(c, rc=true), w)
  assert_eq(m.desk.page, "circuit")
  assert_eq(m.desk_title(), "R1:2")
  let key = m.desk.offset
  let changed = send_desk(m, Field("node-value-" + key, "2K"))
  let first = send_desk(changed, Action("keep-node"))
  let removed = send_desk(first, Action("toggle-node:" + key))
  assert_eq(ps(solved(removed.circuit), "state"), "floating")
  let both = send_desk(removed, Action("keep-node"))
  let restored = send_desk(both, Action("toggle-node:" + key))
  assert_eq(desk_tau(solved(restored.circuit)), "200 ns")
  assert_eq(restored.journal.history.length(), 2)
  let active = send_desk(restored, Field("node-value-" + key, "3K"))
  let record = pj(active.make_record().stringify())
  let reopened = c.workspace()
  let fresh = read_desk_selection(load_desk(c, rc=true), reopened)
  let cases = send_desk(fresh, Field("desk-page", "investigations")).open_record(
    record,
  )
  let trials = cases.journal.trials
  assert_eq(trials.length(), 3)
  assert_eq(desk_tau(pg(trials[0], "after")), "200 ns")
  assert_eq(ps(pg(trials[1], "after"), "state"), "floating")
  assert_eq(desk_tau(pg(trials[2], "after")), "300 ns")
  for i, item in cases.journal.trials {
    let running = send_desk(cases, Action("rerun:\{i}"))
    assert_true(running.busy)
    let check = desk_reply(running, {
      "command": "replay",
      "trial": pg(item, "trial"),
      "case": i,
      "report": fresh.circuit.report,
    })
    assert_true(check.journal.rerun is { "same": true, .. })
    assert_eq(desk_tau(pg(item, "before")), "100 ns")
  }
  let pending = send_desk(cases, Action("reopen-circuit"))
  let opened = read_desk_part(pending, reopened)
  assert_eq(opened.desk.page, "circuit")
  assert_eq(opened.circuit.probe, key)
  assert_eq(desk_tau(solved(opened.circuit)), "300 ns")
}

///|
test "S3 headers and Artix balls retain the selected catalog net across all three views" {
  let mut m = { ..pcb_initial(), desk: BoardDesk::new("library"), }
  for
    (family, reference, count) in [
      ("s3", "S3.J1", 22),
      ("s3", "S3.J3", 22),
      ("prx100", "PRX100.U7", 676),
    ] {
    m = send_desk(m, Field("desk-board", family))
    let part = @lab.hardware_component(reference).unwrap()
    assert_eq(part.pins.length(), count)
    for pin in part.pins {
      let title = reference + ":" + pin.number
      let selected = send_desk(m, Field("desk-part", title))
      let copper = send_desk(selected, Field("desk-page", "copper"))
      assert_eq(copper.desk.page, "copper")
      assert_eq(copper.desk_title(), title)
      assert_eq(copper.desk_steps(), 0)
      let circuit = send_desk(copper, Field("desk-page", "circuit"))
      assert_eq(circuit.desk.page, "circuit")
      assert_eq(circuit.desk_net(), pin.net)
      m = send_desk(circuit, Field("desk-history", "board"))
      assert_eq(m.desk.page, "board")
      assert_eq(m.desk_title(), title)
      assert_true(m.catalog_only() && !m.busy)
    }
    m = send_desk(m, Field("desk-page", "library"))
  }
}

///|
test "inspecting the cut TAP revision leaves the baseline circuit intact until importing it" {
  let base = desk_copper_fixture("docs/examples/tap.kicad_pcb")
  let cut = desk_copper_fixture("docs/examples/tap-cut.kicad_pcb")
  fn probe(c : @investigation.Copper) -> PcbInspector raise {
    let w = c.workspace()
    let first = read_desk_selection(load_desk(c), w)
    read_desk_selection(send_desk(first, Field("desk-part", "R501:2")), w)
  }
  let baseline = probe(base)
  assert_eq(ps(solved(baseline.circuit), "reading"), "2.2 V")
  let review = send_desk(baseline, Field("desk-review", "compare"))
  let compared = desk_reply(review, {
    "command": "comparison",
    "report": base.compare_copper(cut),
  })
  let impact = pg(pg(compared.comparison, "result"), "impact")
  assert_true(
    impact
    is {
      "nets": [
        {
          "net": "TAP",
          "status": "path lost",
          "before": { "islands": 1, .. },
          "after": { "islands": 2, .. },
          ..
        },
      ],
      ..
    },
  )
  let pending = send_desk(compared, Action("region"))
  let req = pending.region_request()
  assert_eq(ps(req, "side"), "before")
  let drawing = base.revision_region(cut, @string.parse_int(ps(req, "offset")))
  let detail = desk_reply(pending, {
    "command": "region",
    "request": req,
    "drawings": drawing,
  })
  assert_true(
    ps(detail.region, "focus") != "" && ps(detail.region, "context") != "",
  )
  let same = desk_reply(detail, {
    "command": "comparison",
    "report": base.compare_copper(base),
  })
  assert_eq(same.region, @json.null)
  assert_true(
    same.comparison is { "result": { "impact": { "nets": [], .. }, .. }, .. },
  )
  let returned = send_desk(same, Field("desk-page", "circuit"))
  assert_eq(returned.desk_title(), "R501:2")
  assert_eq(returned.circuit.probe, baseline.circuit.probe)
  assert_eq(ps(solved(returned.circuit), "reading"), "2.2 V")
  assert_eq(ps(solved(probe(cut).circuit), "reading"), "3.3 V")
}
