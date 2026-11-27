///|
test "legacy saved lessons are migrated without losing their wiring" {
  let saved = @json.to_json(update(WireAll, initial()))
  let old = match saved {
    Object(m) => m
    _ => abort("object")
  }
  ignore(old.remove("hardware_id"))
  ignore(old.remove("hardware_edits"))
  ignore(old.remove("elf_boundary_query"))
  ignore(old.remove("elf_hypothesis"))
  ignore(old.remove("robot_board_target"))
  let restored = restore_saved_model(Json::object(old).stringify())
  assert_eq(restored.wires.length(), 11)
  assert_eq(restored.hardware_id, "P26")
  assert_eq(restored.hardware_edits, [])
  assert_eq(restored.elf_boundary_query, "")
  assert_true(!restored.elf_hypothesis)
  assert_eq(restored.robot_board_target, "e1")
}

///|
test "component removal stops the lesson and blocks a missing processor" {
  let model = update(Run, update(WireAll, initial()))
  let selected = update(Hardware("select", "CORE.RK3588"), model)
  let removed = update(Hardware("presence", ""), selected)
  assert_true(!removed.running)
  assert_true(!update(Run, removed).running)
  let restored = update(Hardware("presence", ""), removed)
  assert_true(update(Run, restored).running)
}

///|
test "cross-component jumpers persist selection and extend net tracing" {
  let model = update(Hardware("pad", "R81:2"), initial())
  let selected = update(Hardware("select", "C20"), model)
  assert_eq(selected.hardware_pad, "R81:2")
  let joined = update(Hardware("pad", "C20:2"), selected)
  assert_eq(joined.hardware_jumpers.length(), 1)
  let trace = update(Hardware("net", "GPIO4_C2--GPIO4_B7--HDMI_SCL"), joined)
  assert_true(traced_components(trace).contains("C20"))
  assert_eq(traced_nets(trace).length(), 2)
}

///|
test "wiring changes invalidate computed electrical readings" {
  let analyzed = update(Hardware("dc", ""), initial())
  assert_true(!analyzed.hardware_report.nets.is_empty())
  let changed = update(WireAll, analyzed)
  assert_true(changed.hardware_report.nets.is_empty())
  assert_true(!changed.hardware_running)
}

///|
test "pausing and resuming a transient retains capacitor state" {
  let started = update(Hardware("transient", ""), initial())
  let stopped = update(Hardware("transient", ""), started)
  let resumed = update(Hardware("transient", ""), stopped)
  assert_eq(resumed.hardware_time, stopped.hardware_time)
  assert_eq(resumed.hardware_report, stopped.hardware_report)
  assert_true(resumed.hardware_running)
}

///|
test "invalid supplies fail explicitly without advancing transient time" {
  for invalid in ["", "oops", "25", "-1"] {
    let model = update(Hardware("supply", invalid), initial())
    let result = update(Hardware("step", ""), model)
    assert_true(!result.hardware_report.issues.is_empty())
    assert_eq(result.hardware_time, 0)
    assert_true(!result.hardware_running)
  }
}

///|
test "value and presence edits invalidate analysis and affect actual source models" {
  let selected = update(Hardware("select", "R81"), initial())
  let analyzed = update(Hardware("dc", ""), selected)
  let changed = update(
    Hardware("apply", ""),
    update(Hardware("draft", "4K7"), analyzed),
  )
  assert_true(changed.hardware_report.nets.is_empty())
  assert_true(
    electrical_parts(changed).any(p => p.id == "R81" && p.value == 4700),
  )
  let removed = update(Hardware("presence", ""), changed)
  assert_true(!electrical_parts(removed).any(p => p.id == "R81"))
  let restored = update(Hardware("presence", ""), removed)
  assert_true(
    electrical_parts(restored).any(p => p.id == "R81" && p.value == 4700),
  )
}

///|
test "kit net tracing crosses fitted connectors and disconnects immediately" {
  let kit = update(Page("kit"), initial())
  assert_eq(kit.hardware_supply_net, "ECB.base.VCC4V0_SYS")
  let probed = update(Hardware("net", "ECB.core.MIPI_DPHY0_RX_D1P"), kit)
  assert_true(!traced_components(probed).contains("ECB.camera.FPC1"))
  let connected = update(
    Hardware("kit_link", "camera"),
    update(Hardware("kit_link", "btb2"), probed),
  )
  assert_true(traced_components(connected).contains("ECB.camera.FPC1"))
  assert_true(traced_components(connected).contains("ECB.base.J1"))
  let removed = update(Hardware("kit_link", "camera"), connected)
  assert_true(!traced_components(removed).contains("ECB.camera.FPC1"))
  let elf = update(Page("explore"), removed)
  assert_eq(elf.hardware_id, "P26")
  assert_eq(elf.hardware_supply_net, "VCC_3V3")
}

///|
test "ELF and ECB edits survive independently without leaking jumpers" {
  let selected = update(Hardware("select", "R81"), initial())
  let changed = update(
    Hardware("apply", ""),
    update(Hardware("draft", "4K7"), selected),
  )
  let wired = update(
    Hardware("pad", "C20:2"),
    update(Hardware("pad", "R81:2"), changed),
  )
  let kit = update(Page("kit"), wired)
  assert_eq(active_jumpers(kit).length(), 0)
  assert_true(!electrical_parts(kit).any(p => p.id.has_prefix("JUMPER.")))
  let reset = update(Hardware("reset", ""), kit)
  let elf = update(Page("explore"), reset)
  assert_eq(active_jumpers(elf).length(), 1)
  assert_eq(
    @lab.hardware_value(
      @lab.hardware_component("R81").unwrap(),
      elf.hardware_edits,
    ),
    "4K7",
  )
}

///|
test "functional hypotheses and robot profiles cannot alter the electrical circuit" {
  let base = update(Hardware("dc", ""), initial())
  let hypothesis = update(Hardware("elf_hypothesis", ""), base)
  let t1 = update(Hardware("robot_board_target", "t1"), hypothesis)
  assert_true(hypothesis.elf_hypothesis)
  assert_eq(t1.robot_board_target, "t1")
  assert_eq(electrical_parts(t1), electrical_parts(base))
  assert_eq(t1.hardware_report, base.hardware_report)
  let trace = update(Hardware("net", "UART6--UART9--TX"), t1)
  assert_true(traced_components(trace).contains("P26"))
  assert_true(traced_components(trace).contains("CORE.J4"))
  assert_true(!traced_components(trace).contains("CORE.RK3588"))
}

///|
test "connected boards retain independent edits and never mix electrical graph families" {
  let fpga = select_device(initial(), "prx100")
  let wired = update(Hardware("pad", "PRX100.U7:L17"), fpga)
  let wired = update(Hardware("pad", "PRX100.U7:L18"), wired)
  assert_eq(active_jumpers(wired).length(), 1)
  let s3 = update(Hardware("device_board", "s3"), wired)
  assert_eq(active_jumpers(s3).length(), 0)
  assert_true(electrical_parts(s3).is_empty())
  assert_eq(hardware_ground(s3), "S3.GND")
  let elf = update(Page("explore"), s3)
  assert_eq(elf.hardware_id, "P26")
  assert_eq(hardware_ground(elf), "GND")
  assert_eq(active_jumpers(elf).length(), 0)
  let restored = select_device(elf, "prx100")
  assert_eq(active_jumpers(restored).length(), 1)
}

///|
test "virtual board lessons count, wrap, pause, gate removed controllers and stop on navigation" {
  let board = select_device(initial(), "prx100")
  let switches = update(Hardware("device_switch", "7"), board)
  assert_eq(device_output(switches), 128)
  let running = update(Hardware("device_run", ""), switches)
  let tick = update(Tick("0.1"), running)
  assert_eq(device_output(tick), 1)
  assert_eq(
    device_output(update(Tick("0.1"), { ..tick, device_ticks: 255, })),
    0,
  )
  let paused = update(Hardware("device_run", ""), tick)
  assert_eq(update(Tick("0.1"), paused).device_ticks, 1)
  let removed = update(Hardware("presence", ""), running)
  assert_true(!removed.device_running)
  assert_true(!update(Hardware("device_run", ""), removed).device_running)
  assert_true(!update(Page("explore"), running).device_running)
}
