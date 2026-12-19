///|
fn elf_bench(mode~ : String = "rail") -> PcbInspector raise {
  let pcb = desk_copper_fixture("public/examples/elf-uart.kicad_pcb")
  let before = read_desk_selection(load_desk(pcb), pcb.workspace())
  let rails = desk_reply(send_desk(before, Action("elf-power")), power_file())
  let selected = send_desk(rails, Field("power", "VCC_5V"))
  let lab = ScopeDesk::new(mode, selected.desk.power)
  let trace = @power.simulate(mode, lab.values())
  selected.scope_state({ ..lab, trace: Some(trace), dirty: false, })
}

///|
fn bench_fixture(mode~ : String = "rail") -> PcbInspector raise {
  let ready = elf_bench(mode~)
  let csv = @power.read_wave(
    @fs.read_file_to_string("public/examples/elf-5v-synthetic.csv"),
  )
  let opened = desk_reply(send_desk(ready, Field("scope-bench-example", "")), {
    "command": "wave-open",
    "name": "elf-5v-synthetic.csv",
    "columns": csv.columns,
    "count": csv.data[0].length(),
    "sha256": "sample",
    "generated": csv.generated,
  })
  let lab = opened.desk.power.scope.unwrap()
  let record = csv.align(lab.bench.mapping(), lab.trace.unwrap().start)
  desk_reply(send_desk(opened, Field("scope-bench-align", "")), {
    "command": "wave-align",
    "sha256": "sample",
    "window": @json.to_json(record),
  })
}

///|
test "ELF header signals, channel units and provenance survive browser serialization" {
  let ready = bench_fixture()
  let lab = ready.desk.power.scope.unwrap()
  let b = lab.bench
  assert_true(b.enabled && b.open && !ready.busy)
  assert_eq(b.pair, "P26:2|P26:6")
  assert_eq(b.get("gain"), "0.5")
  assert_eq(b.get("origin"), "synthetic")
  assert_eq(b.file.unwrap().count, 1001)
  assert_eq(lab.observed("Pad"), None)
  assert_true((lab.observed("Rail").unwrap().1[0] - 5.0226).abs() < 1.0e-6)
  assert_true((lab.observed("Load").unwrap().1[4800] - 0.1).abs() < 1.0e-6)
  assert_eq(ps(lab.comparison_report().unwrap(), "probe"), "P26:2|P26:6")
  let fake = send_desk(ready, Field("scope-bench-origin", "bench"))
  assert_eq(fake.desk.power.scope.unwrap().bench.get("origin"), "synthetic")
  let clear = send_desk(fake, Field("scope-bench-clear", ""))
  assert_true(clear.desk.power.scope.unwrap().bench.file is None)
  assert_true(clear.desk.power.scope.unwrap().comparison_report() is None)
}

///|
test "apply, export and undo leave the header, circuit values and board evidence unchanged" {
  let ready = bench_fixture()
  let lab = ready.desk.power.scope.unwrap()
  let run = @power.fit_rail(lab.values(), lab.bench.window.unwrap())
  let preview = desk_reply(send_desk(ready, Field("scope-bench-fit", "")), {
    "command": "wave-fit",
    "sha256": "sample",
    "replay": @json.to_json(run),
  })
  assert_eq(preview.desk.power.scope.unwrap().values(), lab.values())
  let applied = send_desk(preview, Field("scope-bench-apply", ""))
  let fitted = applied.desk.power.scope.unwrap()
  let values = fitted.values()
  assert_true((values["drive"] - 5.025).abs() < 1.0e-6)
  assert_true(
    (values["rf"] - 80).abs() < 1.0e-6 && (values["rr"] - 40).abs() < 1.0e-6,
  )
  assert_true(fitted.held is Some(_) && fitted.bench.undo is Some(_))
  assert_eq(
    fitted.trace.unwrap().signals["Load"],
    lab.bench.window.unwrap().current,
  )
  let report = fitted.comparison_report().unwrap()
  assert_eq(ps(report, "carrier_sha256"), elf_power_hash)
  assert_eq(ps(pg(report, "file"), "sha256"), "sample")
  assert_eq(ps(report, "model_current_source"), "csv")
  assert_eq(ps(pg(report, "mapping_and_conditions"), "origin"), "synthetic")
  assert_eq(pg(report, "applied"), Json::boolean(true))
  assert_eq(applied.desk.power.site, ready.desk.power.site)
  assert_eq(applied.reference, ready.reference)
  let edit = send_desk(applied, Field("scope-edit-rf", "25"))
  assert_true(edit.desk.power.scope.unwrap().comparison_report() is None)
  let undo = send_desk(edit, Field("scope-bench-undo", ""))
  assert_true(undo.busy)
  let restored = desk_reply(undo, {
    "command": "power-scope",
    "capture": @json.to_json(lab.trace.unwrap()),
  })
  let old = restored.desk.power.scope.unwrap()
  assert_eq(old.values(), lab.values())
  assert_true(
    old.held is None && old.bench.replay is None && old.bench.undo is None,
  )
  assert_true(old.observed("Rail") is Some(_))
}

///|
test "scope associates data with both pads even between probes on the same rail" {
  for ready in [elf_bench(), bench_fixture()] {
    let closed = send_desk(ready, Field("scope-close", ""))
    let other = send_desk(closed, Field("power", "C14:2"))
    let reopened = send_desk(other, Field("scope-open", ""))
    let b = reopened.desk.power.scope.unwrap().bench
    assert_eq(b.pair, "C14:2|C14:1")
    assert_true(b.file is None && b.window is None)
  }
}

///|
test "ELF chain compares voltage only and the switch to a rail retains the import" {
  let ready = bench_fixture(mode="elf")
  let lab = ready.desk.power.scope.unwrap()
  assert_true(lab.observed("VCC_5V") is Some(_))
  assert_true(lab.observed("Load") is None && lab.observed("VCC_3V3") is None)
  assert_true(lab.comparison_report() is Some(_))
  let single = send_desk(ready, Field("scope-bench-rail", ""))
  let setup = single.desk.power.scope.unwrap()
  assert_eq(setup.mode, "rail")
  assert_true(
    setup.bench.open &&
    setup.bench.file is Some(_) &&
    setup.bench.window is None,
  )
}

///|
test "remapping, errors, a stale worker result and a new trigger invalidate previous results" {
  let ready = bench_fixture()
  let remap = send_desk(ready, Field("scope-bench-remap", ""))
  let stale = desk_reply(remap, { "command": "wave-align", "sha256": "other" })
  assert_true(stale.desk.power.scope.unwrap().bench.window is None)
  let bad = send_desk(stale, Field("scope-bench-gain", "0"))
  let rejected = send_desk(bad, Field("scope-bench-align", ""))
  assert_true(
    !rejected.busy && rejected.desk.power.scope.unwrap().bench.error != "",
  )
  let wrong = desk_reply(ready, {
    "command": "wave-error",
    "error": "Invalid time column",
  })
  assert_eq(wrong.desk.power.scope.unwrap().bench.error, "Invalid time column")
  let later = send_desk(ready, Field("scope-edit-start", "50"))
  assert_true(later.desk.power.scope.unwrap().bench.window is None)
}

///|
test "unknown CSV origin and voltage-only input stay distinct from measured current" {
  let ready = elf_bench()
  let opened = desk_reply(ready, {
    "command": "wave-open",
    "columns": ["Time (us)", "CH1 (mV)", "CH2 (V)"],
    "generated": false,
    "sha256": "other",
    "name": "capture.csv",
    "count": 100,
  })
  let b = opened.desk.power.scope.unwrap().bench
  assert_eq(b.get("origin"), "unverified")
  let m = b.mapping()
  assert_eq(m.us_per_unit, 1.0)
  assert_eq(m.volts_per_unit, 0.001)
  assert_eq(m.current, -1)
  let saved = send_desk(
    opened,
    Field("scope-bench-conditions", "DHO804 · 20 MHz"),
  )
  assert_eq(
    saved.desk.power.scope.unwrap().bench.get("conditions"),
    "DHO804 · 20 MHz",
  )
}

///|
test "second CSV validates a retained calibration and records its source" {
  let ready = bench_fixture()
  let lab = ready.desk.power.scope.unwrap()
  let fit = @power.fit_rail(lab.values(), lab.bench.window.unwrap())
  let preview = desk_reply(ready, {
    "command": "wave-fit",
    "sha256": "sample",
    "replay": @json.to_json(fit),
  })
  let applied = send_desk(preview, Field("scope-bench-apply", ""))
  let params = applied.desk.power.scope.unwrap().values()
  let pulse = @power.simulate("rail", params)
  let reset = desk_reply(send_desk(applied, Field("scope-run", "")), {
    "command": "power-scope",
    "capture": @json.to_json(pulse),
  })
  let next = desk_reply(reset, {
    "command": "wave-open",
    "sha256": "new",
    "name": "second.csv",
    "generated": false,
    "columns": ["Time(us)", "Voltage", "Current(A)"],
    "count": 10801,
  })
  let w = lab.bench.window.unwrap()
  let other = { ..w, current: w.current.map(x => x * 0.8), }
  let aligned = desk_reply(next, {
    "command": "wave-align",
    "sha256": "new",
    "window": @json.to_json(other),
  })
  let replay = desk_reply(send_desk(aligned, Field("scope-bench-drive", "")), {
    "command": "wave-drive",
    "sha256": "new",
    "capture": @json.to_json(@power.replay_current(params, other)),
  })
  let second = replay.desk.power.scope.unwrap()
  assert_true(second.bench.driven && second.bench.undo is None)
  assert_eq(second.values(), params)
  let report = second.comparison_report().unwrap()
  assert_eq(ps(pg(report, "file"), "sha256"), "new")
  assert_eq(
    ps(pg(pg(report, "previous_calibration"), "file"), "sha256"),
    "sample",
  )
  assert_eq(ps(report, "model_current_source"), "csv")
  assert_eq(pg(report, "applied"), Json::boolean(false))
}
