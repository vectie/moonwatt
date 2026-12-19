///|
fn power_file() -> Json raise {
  @json.parse(@fs.read_file_to_string("public/elf-power.json"))
}

///|
test "all power pairs have two reviewed paths, with capacitor polarity from pads" {
  let file = power_file()
  let power = pcb_initial().receive_power(file).desk.power
  assert_eq(power.rails.length(), 33)
  let seen : Map[String, Bool] = Map([])
  let caps : Map[String, Bool] = Map([])
  let mut pairs = 0
  for r in power.rails {
    let net = ps(r, "net")
    let parent = ps(r, "parent")
    assert_true(parent == "" || seen.contains(parent))
    assert_true(!seen.contains(net))
    seen[net] = true
    if parent != "" {
      let parts = ps(r, "input").split(":").to_array()
      let part = @lab.hardware_component(parts[0].to_owned()).unwrap()
      assert_true(
        part.pins.any(p => p.number == parts[1].to_owned() && p.net == parent),
      )
    }
    for site in pa(pg(r, "sites")) {
      let t = power.select(r, site)
      pairs += 1
      for returning in [true, false] {
        let supply = if returning { "GND" } else { net }
        let report = pg(pg(t.copper, "reports"), supply)
        assert_eq(ps(report, "status"), "connected")
        assert_eq(pn(report, "islands"), 1.0)
        let (a, b) = t.ends(returning)
        let regions = t.regions(returning)
        assert_true(regions.length() >= 2)
        assert_true(
          regions.all(p => ps(p, "net") == supply && ps(p, "d").has_prefix("M")),
        )
        assert_eq(ps(regions[0], "line"), ps(t.pad(a), "line"))
        assert_eq(
          ps(regions[regions.length() - 1], "line"),
          ps(t.pad(b), "line"),
        )
        for label in [a, b] {
          let p = t.pad(label)
          assert_eq(ps(p, "net"), supply)
          let fields = label.split(":").to_array()
          let part = @lab.hardware_component(fields[0].to_owned()).unwrap()
          assert_true(
            part.pins.filter(pin => {
              pin.number == fields[1].to_owned() && pin.net == supply
            })
            is [_],
          )
          assert_eq(
            ps(p, "side"),
            if part.side == "Top" {
              "F.Cu"
            } else {
              "B.Cu"
            },
          )
        }
      }
      let id = ps(site, "cap")
      if id != "" {
        assert_true(!caps.contains(id))
        let part = @lab.hardware_component(id).unwrap()
        assert_eq(ps(site, "value"), part.value)
        assert_eq(pg(site, "dnp"), Json::boolean(part.value.contains("DNP")))
        caps[id] = true
      }
    }
  }
  assert_eq(pairs, 180)
  assert_eq(caps.length(), 98)
  for c in @lab.elf_components() {
    if c.kind == "capacitor" &&
      c.pins.length() == 2 &&
      c.pins.any(p => p.net == "GND") &&
      c.pins.any(p => seen.contains(p.net)) {
      assert_true(caps.contains(c.id))
    }
  }
  assert_true(
    !caps.contains("C8") &&
    !caps.contains("C16") &&
    !caps.contains("C17") &&
    !caps.contains("C28"),
  )
  let rtc = power.choose("VCC_RTC")
  assert_eq(ps(rtc.rail, "alternate"), "NetD3_2")
  assert_eq(ps(rtc.choose("C35:1").site, "b"), "C35:2")
  assert_eq(
    power_cap_total(
      power.choose("VCC12V_DCIN").sites().filter(p => ps(p, "cap") != ""),
    ),
    "43.1",
  )
}

///|
test "power selection crosses views without changing UART evidence, DNP, or source scope" {
  let c = desk_copper_fixture("public/examples/elf-uart.kicad_pcb")
  let before = read_desk_selection(load_desk(c), c.workspace())
  let loading = send_desk(before, Action("elf-power"))
  assert_true(loading.busy)
  let file = power_file()
  let opened = desk_reply(loading, file)
  assert_eq(opened.desk.power.focus, "C9:2")
  let copper = send_desk(opened, Field("desk-history", "copper"))
  let selected = send_desk(copper, Field("desk-part", "C142"))
  assert_eq(ps(selected.desk.power.rail, "net"), "VCC_3V3")
  assert_eq(pg(selected.desk.power.site, "dnp"), Json::boolean(true))
  let caps = selected.desk.power.sites().filter(p => ps(p, "cap") != "")
  assert_eq(
    power_cap_total(caps),
    power_cap_total(caps.filter(p => pg(p, "dnp") == Json::boolean(false))),
  )
  let layer = send_desk(selected, Field("power", "In1.Cu"))
  let circuit = send_desk(layer, Field("desk-history", "circuit"))
  assert_eq(circuit.desk.power.layer, "In1.Cu")
  assert_eq(circuit.desk.power.focus, "C142:2")
  let cap = send_desk(circuit, Field("power", "C23:2"))
  let negative = send_desk(cap, Field("power", "C23:1"))
  let board = send_desk(negative, Field("desk-history", "board"))
  assert_eq(board.desk.power.display(board).desk_title(), "C23:1")
  let restored = send_desk(board, Action("elf-power"))
  assert_true(!restored.desk.power.active)
  assert_eq(restored.desk_title(), "P26:8")
  assert_eq(restored.net, before.net)
  assert_eq(restored.circuit.probe, before.circuit.probe)
  assert_eq(restored.study.route, before.study.route)
  let other = before.device_session("s3", "board")
  let photo = send_desk(other, Action("elf-power")).desk.power
  assert_true(photo.active && photo.copper == @json.null)
  assert_eq(ps(photo.rail, "family"), "s3")
  let bad = loading.receive_power({
    "copper": { "sha256": "wrong" },
    "rails": pg(file, "rails"),
  })
  assert_true(!bad.busy && !bad.desk.power.active && bad.error != "")
}

///|
test "hidden internal dependencies retain real pads, both RTC diode inputs and measured-data boundaries" {
  let study = pcb_initial().receive_power(power_file()).desk.power
  let hide = study.choose("verified")
  let mut count = 0
  for row in hide.rails {
    if power_internal(row) {
      count += 1
      assert_eq(hide.parent(row), "")
      assert_true(study.parent(row) != "")
      assert_true(!hide.choose(ps(row, "net")).regions(false).is_empty())
    } else {
      assert_eq(hide.parent(row), study.parent(row))
    }
  }
  assert_eq(count, 5)
  let rtc = hide.choose("VCC_RTC")
  assert_eq(rtc.parent(rtc.rail), "VCC_3V3")
  assert_eq(ps(rtc.rail, "alternate"), "NetD3_2")
  let input = hide.choose("VCC12V_DCIN").choose("C9:2")
  assert_true(ps(input.site, "spec").contains("16V"))
  assert_true(ps(input.site, "spec").contains("X5R"))
  assert_eq(ps(input.site, "b"), "C9:1")
  let load = hide.choose("DEBUG_5V")
  assert_eq(load.parent(load.rail), "NetF2_1")
  assert_eq(ps(hide.choose("VCC_5V").rail, "source"), "L1:2")
  assert_eq(ps(hide.choose("VCC_3V3").rail, "source"), "L2:2")
}
