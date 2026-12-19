///|
fn trial(
  mode : String,
  edits~ : Map[String, String] = {},
  target~ : Int32 = 1,
  rate~ : Int32 = 60,
) -> @power.Capture raise {
  let values = scope_values(
    scope_parts(mode) + scope_loads(mode, target),
    edits,
    target,
  )
  @power.simulate(mode, values, rate~)
}

///|
fn mean_between(
  t : @power.Capture,
  name : String,
  a : Int32,
  b : Int32,
) -> Double {
  scope_stats(t.signals[name], a * t.rate, b * t.rate).mean
}

///|
fn peak_to_peak(t : @power.Capture, name : String) -> Double {
  let y = t.signals[name]
  let stats = scope_stats(y, 0, y.length() - 1)
  stats.high - stats.low
}

///|
test "ELF switch, feedback and pass nodes agree with the carrier pad export" {
  let csv = @fs.read_file_to_string("public/elf-carrier-netlist.csv")
  for
    (net, pins) in [
      ("VCC12V_DCIN", ["U3:1", "C9:2", "P3:91"]),
      ("NetC8_1", ["U3:9", "L1:1", "R21:1"]),
      ("NetC16_1", ["U3:12", "R21:2", "R22:1", "R24:1", "C16:1"]),
      ("VCC_5V", ["L1:2", "C16:2", "R22:2", "U3:7", "U4:8"]),
      ("NetL2_1", ["U4:1", "U4:9", "L2:1"]),
      ("NetR29_2", ["U4:3", "R29:2", "R32:1"]),
      ("VCC_3V3", ["L2:2", "U4:2", "R29:1", "U1:1"]),
      ("VCC_1V8", ["U1:5"]),
      ("GND", ["U3:2", "U4:10", "U1:2", "R24:2", "R32:2"]),
    ] {
    for pin in pins {
      let parts = pin.split(":").to_array()
      assert_true(
        csv.contains("\"\{parts[0]}\",\"\{parts[1]}\",\"\{net}\","),
        msg=pin,
      )
      assert_eq(@lab.hardware_pad_net(pin), net)
    }
  }
  let p = scope_values(elf_dials(), {}, 1)
  for
    (id, n) in [
      ("L1", 2.2),
      ("L2", 0.68),
      ("C16", 100.0),
      ("R21", 3650.0),
      ("R22", 150.0),
      ("R24", 20.0),
      ("R29", 200.0),
      ("R32", 44.2),
    ] {
    assert_eq(p[id], n)
  }
}

///|
test "all fitted shunts on the four rails match the independent full copper study" {
  let power = pcb_initial().receive_power(power_file()).desk.power
  let parts = elf_dials()
  for i, rail in scope_rails {
    let group = parts.filter(d => d.bank == rail)
    let sites = power
      .choose(rail)
      .sites()
      .filter(p => ps(p, "cap") != "" && pg(p, "dnp") == Json::boolean(false))
    assert_eq(group.length(), sites.length())
    let mut total = 0.0
    for part in group {
      assert_true(sites.any(s => ps(s, "cap") == part.id))
      total += part.value
    }
    assert_eq(scope_round(total), [43.1, 167.4, 143.7, 1.2][i])
    assert_eq(power_cap_total(sites), scope_round(total).to_string())
  }
  assert_true(!parts.any(d => ["C142", "C143", "C8", "C19"].contains(d.id)))
}

///|
test "steady rail means, divider, U3 ramp injection and closed-loop frequency" {
  let t = trial("elf")
  let v5 = mean_between(t, "VCC_5V", 0, 180)
  let v33 = mean_between(t, "VCC_3V3", 0, 180)
  assert_true((v5 - 5).abs() < 0.05)
  assert_true((v33 - 0.6 * (1 + 200 / 44.2)).abs() < 0.002)
  assert_true((mean_between(t, "VCC_1V8", 0, 180) - 1.8).abs() < 0.001)
  let fb = mean_between(t, "U3 FB", 0, 180)
  let sw = mean_between(t, "U3 SW", 0, 180)
  // Average KCL about the FB node. C16 contributes only the net change in charge.
  assert_true(
    ((v5 - fb) / 150000 + (sw - fb) / 3650000 - fb / 20000).abs() < 2.0e-8,
  )
  for (name, cycles) in [("U3 SW", 90), ("U4 SW", 216)] {
    let x = t.signals[name]
    let mut rises = 0
    for i = 1; i < x.length(); i = i + 1 {
      if x[i - 1] < 2 && x[i] >= 2 {
        rises += 1
      }
    }
    assert_true((rises - cycles).abs() < 6, msg="\{name} \{rises}")
  }
}

///|
test "step transfers extra power upstream and the source delivers the modeled losses" {
  let t = trial("elf")
  let load = t.signals["Load"]
  assert_eq(load[2399], 1.0)
  assert_eq(load[2400], 2.5)
  assert_eq(load[7199], 2.5)
  assert_eq(load[7200], 1.0)
  let delta = mean_between(t, "P5", 85, 119) - mean_between(t, "P5", 10, 39)
  assert_true(delta > 0.57 && delta < 0.75)
  let mut loss = 0.0
  for i, i5 in load {
    let x = t.signals
    loss += 12 * x["P5"][i] -
      0.5 * x["VCC12V_DCIN"][i] -
      i5 * x["VCC_5V"][i] -
      0.8 * x["VCC_3V3"][i] -
      0.08 * x["VCC_1V8"][i]
  }
  let watts = loss / load.length().to_double()
  assert_true(watts > 0.2 && watts < 1.5, msg=watts.to_string())
}

///|
test "half-step refinement bounds rail means and identifies finite edge sensitivity" {
  let coarse = trial("elf")
  let fine = trial("elf", rate=120)
  for name in scope_rails {
    assert_true(
      (mean_between(coarse, name, 0, 180) - mean_between(fine, name, 0, 180)).abs() <
      0.002,
    )
    assert_true(
      (peak_to_peak(coarse, name) - peak_to_peak(fine, name)).abs() < 0.01,
    )
  }
}

///|
test "C9 removal, increased inductance, C16 removal and each divider affect distinct waveforms" {
  let stock = trial("elf")
  let cut = trial("elf", edits={ "C9": "0" })
  assert_true(
    peak_to_peak(cut, "VCC12V_DCIN") > peak_to_peak(stock, "VCC12V_DCIN") * 1.2,
  )
  assert_true(cut.signals["C9"].all(y => y == 0))
  assert_true(peak_to_peak(stock, "C9") > 1.0)
  let l = trial("elf", edits={ "L1": "4.7" })
  assert_true(peak_to_peak(l, "L1") < peak_to_peak(stock, "L1") * 0.8)
  let unstable = trial("elf", edits={ "C16": "0" })
  assert_true(
    peak_to_peak(unstable, "U3 FB") > peak_to_peak(stock, "U3 FB") * 2,
  )
  let lower = trial("elf", edits={ "R22": "142", "R29": "180" })
  assert_true(mean_between(lower, "VCC_5V", 0, 180) < 4.9)
  assert_true(
    (mean_between(lower, "VCC_3V3", 0, 180) - 0.6 * (1 + 180 / 44.2)).abs() <
    0.003,
  )
}

///|
test "load the core boundary and second buck independently" {
  let core = trial("elf", target=0)
  assert_true(
    (mean_between(core, "P5", 85, 119) - mean_between(core, "P5", 10, 39) - 1.3).abs() <
    0.05,
  )
  let second = trial("elf", target=2)
  assert_true((mean_between(second, "L2", 85, 119) - 2.08).abs() < 0.04)
  assert_true(mean_between(second, "L1", 85, 119) > 2.2)
  assert_true(mean_between(second, "P5", 85, 119) > 1.4)
}

///|
test "U1 load, pass loss, C6 removal, settling and recovery" {
  let t = trial("elf", target=3)
  let cut = trial("elf", target=3, edits={ "C6": "0" })
  assert_true((mean_between(t, "U1", 80, 110) - 0.25).abs() < 0.002)
  assert_true(
    (mean_between(t, "U1 loss", 80, 110) - 0.25 * (3.315 - 1.8)).abs() < 0.002,
  )
  assert_true(t.signals["VCC_1V8"][2410] < 1.8)
  assert_true(peak_to_peak(cut, "VCC_1V8") > peak_to_peak(t, "VCC_1V8") * 1.5)
  assert_true((mean_between(t, "VCC_1V8", 150, 180) - 1.8).abs() < 0.001)
}

///|
test "boost feedback tracks two setpoints and the pulse causes sag and recovery" {
  let nine = trial("boost")
  let eight = trial("boost", edits={ "top": "70", "pulse": "0.35" })
  assert_true((mean_between(nine, "Out", 5, 35) - 9).abs() < 0.02)
  assert_true((mean_between(eight, "Out", 5, 35) - 8).abs() < 0.02)
  assert_true(mean_between(nine, "Out", 60, 90) < 8.95)
  assert_true(mean_between(nine, "Out", 150, 175) > 9)
  assert_true(peak_to_peak(nine, "Out") > peak_to_peak(eight, "Out"))
  assert_true(nine.signals["FET loss"].all(y => y >= 0))
}

///|
test "gate threshold, switch off freewheel and RLC damping" {
  let normal = trial("rlc")
  let off = trial("rlc", edits={ "gate": "1.5" })
  let damped = trial("rlc", edits={ "R": "0.6" })
  assert_true(peak_to_peak(off, "Out") < 0.00001)
  assert_true(peak_to_peak(normal, "Out") > 7)
  assert_true(peak_to_peak(damped, "Out") < 5)
  assert_true(normal.signals["SW"][7200] < 0)
  assert_true(normal.signals["L"][7200] > 0)
  assert_true(normal.signals["Cap"].any(y => y < 0))
}

///|
test "visible extrema survive plot reduction, while CSV keeps every sample" {
  let ys = Array::make(10801, 0.0)
  ys[1302] = 2
  ys[1303] = -4
  let visible = scope_vertices(ys, 0, 10800)
  assert_true(visible.length() < 2000)
  assert_true(visible.contains(1302) && visible.contains(1303))
  let t = trial("rlc")
  let csv = scope_csv(t).split("\n").to_array()
  assert_eq(csv.length(), 10802)
  assert_true(csv[0].contains("FET loss (W)") && csv[0].contains("L (A)"))
  assert_true(csv[2401].has_prefix("40,"))
  assert_true(csv[10801].has_prefix("180,"))
}

///|
test "invalid parts, load windows and impossible dividers produce actionable errors" {
  for
    edits in [
      { "L1": "zero" },
      { "C9": "-1" },
      { "pulse": "9" },
      { "pulse": "NaN" },
      { "start": "120", "width": "80" },
      { "R29": "500" },
      { "C150": "0", "C152": "0", "C6": "0" },
    ] {
    let result = Ok(trial("elf", edits~)) catch { e => Err(e) }
    assert_true(result is Err(@power.Invalid(_)))
  }
}

///|
/// Called by the optional full-file review after the source digest check.
fn check_scope_footprints(board : @investigation.Board) -> Unit raise {
  let ids = elf_dials().map(d => d.id) + ["U3", "U4", "U1"]
  for id in ids {
    let item = @lab.hardware_component(id).unwrap()
    let raw = pg(board.component(id), "result")
    assert_eq(ps(raw, "value"), item.value, msg=id)
    let pads = pa(pg(raw, "pads"))
    for pin in item.pins {
      if pin.net != "" {
        assert_true(
          pads.any(p => ps(p, "number") == pin.number && ps(p, "net") == pin.net),
          msg=id + ":" + pin.number,
        )
      }
    }
    for pad in pads {
      if ps(pad, "net") != "" {
        assert_true(
          item.pins.any(pin => {
            pin.number == ps(pad, "number") && pin.net == ps(pad, "net")
          }),
          msg=id,
        )
      }
    }
  }
}

///|
test "scope navigation, hold, edit, recovery and locating the original pads" {
  let pcb = desk_copper_fixture("public/examples/elf-uart.kicad_pcb")
  let before = read_desk_selection(load_desk(pcb), pcb.workspace())
  let opened = desk_reply(send_desk(before, Action("elf-power")), power_file())
  let copper = send_desk(opened, Field("desk-history", "copper"))
  let starting = send_desk(copper, Field("scope-open", ""))
  assert_true(starting.busy)
  assert_eq(starting.desk.page, "circuit")
  assert_eq(starting.desk.power.scope.unwrap().part, "C9")
  let packet : Json = {
    "command": "power-scope",
    "capture": @json.to_json(trial("elf")),
  }
  let ready = desk_reply(starting, packet)
  let held = send_desk(ready, Field("scope-hold", ""))
  let bad = send_desk(held, Field("scope-edit-C9", "-100"))
  let rejected = send_desk(bad, Field("scope-run", ""))
  assert_true(!rejected.busy)
  assert_eq(
    rejected.desk.power.scope.unwrap().error,
    "C9 · VCC12V_DCIN needs 0–470 µF.",
  )
  let clean = send_desk(rejected, Field("scope-edit-C9", "0"))
  let changed = send_desk(clean, Field("scope-run", ""))
  assert_true(changed.busy)
  let error = desk_reply(changed, {
    "command": "power-scope",
    "error": "Model failed",
  })
  assert_true(!error.busy && error.desk.power.scope.unwrap().held is Some(_))
  let rerun = desk_reply(send_desk(error, Field("scope-run", "")), {
    "command": "power-scope",
    "capture": @json.to_json(trial("elf", edits={ "C9": "0" })),
  })
  let lab = rerun.desk.power.scope.unwrap()
  assert_true(!lab.dirty && lab.trace != lab.held)
  assert_true(lab.trace.unwrap().signals["C9"].all(x => x == 0))
  let pick = send_desk(rerun, Field("scope-part", "C6"))
  let located = send_desk(pick, Field("scope-locate", ""))
  assert_eq(ps(located.desk.power.rail, "net"), "VCC_1V8")
  assert_eq(ps(located.desk.power.site, "cap"), "C6")
  assert_true(!located.desk.power.scope.unwrap().open)
  assert_eq(located.reference, before.reference)
  assert_eq(@lab.hardware_component("C9").unwrap().value, "22uF")
  let again = send_desk(located, Field("scope-open", ""))
  assert_eq(again.desk.power.scope.unwrap().first, "VCC_1V8")
  let step = send_desk(again, Field("scope-target", "3"))
  assert_eq(step.desk.power.scope.unwrap().values()["pulse"], 0.25)
  assert_true(step.busy && step.desk.power.scope.unwrap().trace is None)
  let new_rail = desk_reply(step, {
    "command": "power-scope",
    "capture": @json.to_json(trial("elf", target=3)),
  })
  assert_eq(
    new_rail.desk.power.scope.unwrap().trace.unwrap().signals["Load"][2400],
    0.25,
  )
  let reset = send_desk(new_rail, Field("scope-reset", ""))
  assert_true(reset.desk.power.scope.unwrap().edits.is_empty())
}
