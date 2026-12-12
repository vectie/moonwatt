///|
fn desk_fixture() -> (PcbInspector, @investigation.NetWorkspace) raise {
  let file = "public/examples/elf-uart.kicad_pcb"
  let board = @investigation.Board::parse(
    @fs.read_file_to_string(file),
    path=file,
  )
  let copper = @investigation.Copper::new(board)
  let (desk, _) = desk_after_load(
    { ..pcb_initial(), desk: BoardDesk::new("board"), },
    { "command": "loaded", "catalog": copper.catalog() },
    pcb_test_emit(),
  )
  (desk, copper.workspace())
}

///|
test "one verified ELF land and the current model draft follow view navigation" {
  let emit = pcb_test_emit()
  let (desk, w) = desk_fixture()
  assert_eq(desk.reference, "P26")
  assert_true(desk.is_elf())
  let columns = w.circuit(["P26"])
  let (bound, _) = desk_read(
    desk,
    { "request": desk.circuit_request(), "report": columns },
    emit,
  )
  assert_eq(bound.desk_title(), "P26:8")
  assert_eq(bound.pin_list().length(), 40)
  assert_eq(bound.desk_pin_rows().length(), 2)
  assert_true(
    { ..bound, desk: { ..bound.desk, pin: "9", offset: "", }, }.desk_target()
    is None,
  )
  let probe = @string.parse_int(bound.circuit.probe)
  let (selected, _) = desk_read(
    bound,
    {
      "request": bound.circuit_request(),
      "report": w.circuit(["P26"], expanded=[probe], probe~),
    },
    emit,
  )
  assert_eq(selected.net, "UART6--UART9--TX")
  assert_eq(selected.study.start, selected.circuit.probe)
  let result = w.select(selected.net, "All", start=probe, defer_route=true)
  let (ready, _) = pcb_study_reply(selected, {
    "command": "net",
    "request": selected.net_request(),
    "route": pg(result, "route"),
    "report": pg(result, "report"),
    "svg": pg(result, "svg"),
    "schematic": pg(result, "schematic"),
  })
  assert_eq(ready.desk_steps(), 19)
  assert_eq(desk_id(ready.desk_terminal(ready.study.finish)), "P4:21")
  let reversed : Json = {
    "command": "select-pad",
    "offset": @string.parse_int(ready.study.finish),
  }
  let (to_pad, _) = desk_update(ready, Reply(reversed.stringify()), emit)
  assert_eq(to_pad.desk_title(), "P4:21")
  assert_eq(to_pad.desk.offset, ready.study.finish)
  assert_eq(to_pad.desk_steps(), 0)
  let saved = { ..ready, circuit: ready.circuit.set("node-drive", "1.8"), }
  let mut page = saved
  for mode in ["copper", "circuit", "board"] {
    let (next, _) = desk_update(page, Field("desk-history", mode), emit)
    assert_eq(next.desk.page, mode)
    let next = if next.busy {
      let req = next.background_request()
      let bg : Json = {
        "command": "backdrop",
        "request": req,
        "svg": "quiet board",
      }
      desk_update(next, Reply(bg.stringify()), emit).0
    } else {
      next
    }
    assert_eq(next.desk.backdrop, "quiet board")
    assert_true(next.circuit == saved.circuit)
    assert_eq(next.desk_steps(), 19)
    assert_eq(next.desk_title(), "P26:8")
    assert_eq(next.copper_svg, saved.copper_svg)
    page = next
  }
  let (new_pin, _) = desk_update(page, Field("desk-pin", "10"), emit)
  assert_eq(new_pin.desk_steps(), 0)
  assert_eq(new_pin.copper_svg, "")
  assert_true(new_pin.circuit.drafts.contains(saved.circuit.probe))
}

///|
test "stale evidence and ambiguous pin names cannot become copper probes" {
  let (desk, w) = desk_fixture()
  let (stale, _) = desk_read(
    desk,
    {
      "request": desk.circuit_request(),
      "report": { "source": { "sha256": "other" } },
    },
    pcb_test_emit(),
  )
  assert_eq(stale.circuit.probe, "")
  assert_eq(stale.desk_steps(), 0)
  let report = w.circuit(["P26"])
  let (rejected, _) = desk_read(
    desk,
    { "request": { "left": "P4" }, "report": report },
    pcb_test_emit(),
  )
  assert_eq(rejected.circuit.probe, "")
  let pads : Json = {
    "result": {
      "columns": [
        {
          "reference": "P18",
          "pins": [
            { "pin": "E1", "net": "GND", "offset": 35 },
            { "pin": "E1", "net": "GND", "offset": 51 },
          ],
        },
      ],
    },
  }
  let m = {
    ..desk,
    reference: "P18",
    desk: { ..desk.desk, pin: "E1", },
    circuit: { ..desk.circuit, report: pads, },
  }
  assert_true(m.desk_target() is None)
  let land = { ..m, desk: { ..m.desk, offset: "51", }, }.desk_target().unwrap()
  assert_eq(ps(land, "offset"), "51")
  assert_eq(desk_page("unknown"), "board")
}

///|
test "library has no implicit source and device switches never borrow evidence" {
  let (library, _) = { ..pcb_initial(), desk: BoardDesk::new("library"), }.desk_open(
    "",
    pcb_test_emit(),
  )
  assert_false(library.busy)
  assert_false(library.has_board())
  let s3 = library.device_session("s3", "board")
  assert_true(s3.has_catalog())
  assert_false(s3.loaded)
  assert_eq(s3.desk_title(), "S3.J1:1")
  let prx = s3.device_session("prx100", "circuit")
  assert_eq(prx.desk_net(), "PRX100.TTL_TX")
  let (invalid, _) = prx.desk_select("S3.J1", "2", "", pcb_test_emit())
  assert_eq(invalid.desk_title(), "PRX100.U7:L17")
  assert_eq(invalid.desk_steps(), 0)
  let (reopen, _) = { ..pcb_initial(), desk: BoardDesk::new("board"), }.desk_open(
    "local",
    pcb_test_emit(),
  )
  assert_eq(reopen.desk.page, "library")
  assert_false(reopen.has_board())
}

///|
test "P26 layout follows actual numbering regardless of catalog order and flips by row" {
  let (desk, _) = desk_fixture()
  let pins = desk.pin_list()
  pins.rev_in_place()
  let top = header_layout(pins, false)
  let bottom = header_layout(pins, true)
  assert_eq(ps(top[0], "pin"), "39")
  assert_eq(ps(top[38], "pin"), "1")
  assert_eq(ps(bottom[39], "pin"), "1")
  assert_eq(ps(top[33], "pin"), "8")
  assert_eq(top[33], bottom[32])
  let (back, _) = desk_update(desk, Action("desk-flip"), pcb_test_emit())
  assert_eq(back.desk.camera, "bottom")
  assert_eq(back.desk.side, "back")
}

///|
test "layer transitions preserve each contact in physical order" {
  let steps : Array[Json] = ["F.Cu", "F.Cu", "In1.Cu", "B.Cu", "F.Cu"].map(layer => {
    let step : Json = { "region": { "layer": layer } }
    step
  })
  let runs = layer_runs(steps)
  assert_eq(runs.map(r => r.length()), [2, 1, 1, 1])
  assert_eq(runs.flatten(), steps)
}

///|
test "one selected branch edits the source model and leaves its baseline and observations independent" {
  let c = physical_study("public/examples/rc-step.kicad_pcb", "R1", "C1", 1)
  let result = solved(c)
  assert_eq(desk_tau(result), "100 ns")
  let branches = pa(pg(result, "rows"))
  let r = branches.filter(row => ps(pg(row, "land"), "reference") == "R1")[0]
  let cap = branches.filter(row => ps(pg(row, "land"), "reference") == "C1")[0]
  assert_eq(branch_value(r), "1 kΩ")
  assert_eq(branch_value(cap), "100 pF")
  assert_false(branch_symbol(r) == branch_symbol(cap))
  assert_false(branch_terminal(r) == branch_terminal(cap))
  let key = ps(pg(r, "land"), "offset")
  let desk = {
    ..pcb_initial(),
    loaded: true,
    catalog: c.report,
    circuit: c,
    desk: BoardDesk::new("circuit"),
  }
  let (active, _) = desk_update(
    desk,
    Field("desk-branch", key),
    pcb_test_emit(),
  )
  assert_eq(active.desk.branch, key)
  let (edited, _) = desk_update(
    active,
    Field("node-value-" + key, "2K"),
    pcb_test_emit(),
  )
  let record = edited.circuit.node_record().unwrap()
  assert_eq(desk_tau(pg(record, "before")), "100 ns")
  assert_eq(desk_tau(pg(record, "after")), "200 ns")
  let (reset, _) = desk_update(edited, Action("reset-node"), pcb_test_emit())
  assert_eq(desk_tau(solved(reset.circuit)), "100 ns")
  assert_eq(predicted_dc(@json.null), "Unknown voltage")
}

///|
test "reopening a model on the right-hand component follows the verified land only" {
  let file = "public/examples/rc-step.kicad_pcb"
  let w = fixture_workspace(file)
  let columns = w.circuit(["R1", "C1"])
  let right = pa(pg(pg(columns, "result"), "columns"))[1]
  let land = pa(pg(right, "pins"))[0]
  let offset = pn(land, "offset").to_int()
  let probe = offset.to_string()
  let c = { ..CircuitStudy::new(), left: "R1", right: "C1", report: columns, }.switch_probe(
    probe,
  )
  let start = {
    ..pcb_initial(),
    loaded: true,
    reference: "R1",
    catalog: columns,
    desk: BoardDesk::new("investigations"),
    tab: "circuit",
    circuit: c,
  }
  let reply : Json = {
    "command": "neighborhood",
    "request": start.circuit_request(),
    "report": w.circuit(["R1", "C1"], probe=offset),
  }
  let (restored, _) = desk_update(
    start,
    Reply(reply.stringify()),
    pcb_test_emit(),
  )
  assert_eq(restored.desk.page, "circuit")
  assert_eq(restored.desk_title(), "C1:1")
  assert_eq(restored.desk_pin_rows().length(), 2)
  assert_eq(restored.study.start, probe)
  assert_eq(restored.net, "TAP")
  let (different, _) = desk_update(
    restored,
    Field("desk-previous", "s3"),
    pcb_test_emit(),
  )
  assert_eq(different.desk.page, "library")
  assert_eq(different.circuit.probe, probe)
}

///|
test "part focus faces the mounted side and follows the next selected part" {
  let (board, _) = desk_fixture()
  let shadow = { ..board, busy: false, reference: "R37", }
  let (focused, _) = desk_update(
    shadow,
    Field("desk-camera", "component"),
    pcb_test_emit(),
  )
  assert_eq(focused.desk.side, "back")
  let (front, _) = desk_update(
    focused,
    Field("desk-part", "P26"),
    pcb_test_emit(),
  )
  assert_eq(front.desk.side, "front")
}
