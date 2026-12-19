///|
test "local ELF review checks P26 scope, storage, R37 chain and lab identity" {
  guard @env.get_env_var("MOONWATT_ELF_REVIEW") is Some(file) else { return }
  let board = @investigation.Board::parse(
    @fs.read_file_to_string(file),
    path=file,
  )
  let copper = @investigation.Copper::new(board)
  let catalog = copper.catalog()
  assert_eq(
    pcb_digest(catalog),
    "88d1d355e00f98e0229e377a48d6b95bfea8fbecf3a297ea4e008cce1b5ca65d",
  )
  check_scope_footprints(board)
  let w = copper.workspace()
  let counts : Map[String, Int32] = Map([])
  let report = w.circuit(["P26"])
  let pins = pa(pg(pa(pg(pg(report, "result"), "columns"))[0], "pins"))
  let ids = pins.map(p => pn(p, "offset").to_int())
  for p in pins {
    let id = pn(p, "offset").to_int()
    let r = w.circuit(["P26"], expanded=[id], probe=id)
    let c = {
      ..CircuitStudy::new(),
      left: "P26",
      expanded: [id],
      report: r,
      probe: id.to_string(),
      settings: Map([("node-mode", "copper")]),
    }
    let ans = solved(c)
    let fixed = solved(c.set("node-drive", "0"))
    assert_eq(ps(fixed, "reading"), "0 V")
    let reading = ps(ans, "reading")
    counts[reading] = counts.get(reading).unwrap_or(0) + 1
    if ps(p, "pin") == "6" {
      let trial = c.node_record().unwrap()
      let (experiments, baselines) = pack_trials([trial])
      let packed : Json = {
        "schema": "moonwatt.case.v2",
        "baselines": baselines,
        "experiments": experiments,
      }
      let raw = @utf8.encode(trial.stringify()).length()
      let compact = @utf8.encode(packed.stringify()).length()
      assert_true(compact < raw)
      assert_eq(unpack_trials(pj(packed.stringify(indent=2))), Some([trial]))
      println(
        "P26:6 · \{raw} bytes before packing · \{compact} bytes with baseline table",
      )
    }
  }
  assert_eq(ids.length(), 40)
  assert_eq(
    counts,
    Map([("3.3 V", 8), ("Floating", 12), ("No supported passive branches", 20)]),
  )
  let grounds = pins
    .filter(p => ps(p, "net") == "GND")
    .map(p => pn(p, "offset").to_int())
  for arr in [[], [grounds[0]], grounds] {
    println(
      "grounds \{arr.length()} · \{@utf8.encode(w.circuit(["P26"],expanded=arr).stringify()).length()}",
    )
  }
  let r = w.circuit(["R37", "R36"])
  let pin = pa(pg(pa(pg(pg(r, "result"), "columns"))[0], "pins"))[0]
  let id = pn(pin, "offset").to_int()
  let c = {
    ..CircuitStudy::new(),
    left: "R37",
    right: "R36",
    report: w.circuit(["R37", "R36"], probe=id),
    probe: id.to_string(),
    settings: Map([("node-mode", "copper")]),
  }
  let d = pn(pa(pg(solved(c), "rows"))[0], "to").to_int()
  let c = { ..c, report: w.circuit(["R37", "R36"], probe=id, traverse=[d]), }.set(
    "node-expand-" + d.to_string(),
    "yes",
  )
  assert_eq(ps(solved(c), "reading"), "3.3 V")
  for row in pa(pg(solved(c), "rows")) {
    assert_eq(
      ps(
        solved(c.set("node-remove-" + ps(pg(row, "land"), "offset"), "yes")),
        "state",
      ),
      "floating",
    )
  }
  let sink = solved(c.set("node-drive", "0"))
  assert_true(
    (pn(pa(pg(sink, "nodes"))[1], "volts") - 0.157142857).abs() < 1.0e-8,
  )
  assert_true(
    (pn(pa(pg(sink, "currents"))[0], "amps").abs() - 3.3 / 21000).abs() <
    1.0e-12,
  )
  let edit : Json = { "id": "R37", "value": "2K", "enabled": true }
  let m = {
    ..pcb_initial(),
    loaded: true,
    catalog,
    circuit: c,
    lab_context: { "edits": [edit] },
  }
  let changed = m.apply_lab_edit(0)
  assert_true(changed.circuit.settings != c.settings)
  assert_true(
    { ..m, catalog: @json.null, }.apply_lab_edit(0).circuit.settings ==
    c.settings,
  )
  assert_eq(ps(solved(c), "reading"), "3.3 V")
  println("P26 and R37/R36 checks passed including explicit lab edit.")
  check_elf_ground_selection(catalog, w)
}

///|
/// Reuse the complete carrier parse above. Offsets are for its pinned digest.
fn check_elf_ground_selection(
  catalog : Json,
  w : @investigation.NetWorkspace,
) -> Unit raise {
  let m = {
    ..pcb_initial(),
    loaded: true,
    catalog,
    desk: { ..BoardDesk::new("board"), family: "local", },
  }
  let ground = read_desk_selection(send_desk(m, Field("desk-part", "P26:6")), w)
  assert_eq(ground.study.start, "563451")
  assert_eq(ground.net, "GND")
  let e1 = ground.desk_nodes().filter(n => desk_id(n) == "P18:E1")
  assert_eq(e1.length(), 2)
  let mut desk = send_desk(ground, Action("desk-isolate"))
  for (offset, count) in [("733418", 3), ("733659", 4)] {
    let copper = send_desk(desk, Field("desk-page", "copper"))
    let selected = read_desk_net(
      send_desk(copper, Field("desk-end", offset)),
      w,
    )
    assert_eq(desk_id(selected.desk_terminal(selected.study.finish)), "P18:E1")
    let circuit = send_desk(selected, Field("desk-page", "circuit"))
    desk = send_desk(circuit, Field("desk-page", "board"))
    assert_eq(desk.circuit.probe, ground.study.start)
    assert_eq(desk.study.finish, offset)
    assert_eq(desk.desk_steps(), count)
    let last = pa(pg(desk.study.route, "steps"))[count - 1]
    assert_eq(ps(pg(pg(last, "region"), "evidence"), "start_utf16"), offset)
  }
}
