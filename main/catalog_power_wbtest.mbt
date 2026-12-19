///|
test "all PRX feeds and measurement pairs match schematic pin numbers and return domains" {
  let s = catalog_power("prx100", Map([]))
  let seen : Map[String, Bool] = Map([])
  let caps : Map[String, Bool] = Map([])
  let pads : Map[String, String] = Map([])
  for c in @lab.connected_components("prx100") {
    for p in c.pins {
      pads[c.id + ":" + p.number] = p.net
    }
  }
  let mut count = 0
  let mut stars = 0
  for r in s.rails {
    let net = ps(r, "net")
    assert_true(!seen.contains(net), msg=net)
    seen[net] = true
    assert_eq(pads[ps(r, "source")], net)
    assert_eq(pads[ps(r, "ground")], ps(r, "ground_net"))
    if ps(r, "input") != "" {
      assert_eq(pads[ps(r, "input")], ps(r, "parent"))
    }
    let study = s.choose(net)
    assert_true(!study.sites().is_empty())
    let unique : Map[String, Bool] = Map([])
    for site in study.sites() {
      assert_true(!unique.contains(power_site_id(site)))
      unique[power_site_id(site)] = true
      count += 1
      let a = ps(site, "a")
      let b = ps(site, "b")
      assert_eq(pads[a], net)
      assert_eq(pads[b], ps(site, "return"))
      let ret = pads[b]
      if ret != "PRX100.GND" {
        let bridge = prx_return_link(ret)
        assert_eq(pads[bridge_prefix(bridge, "1")], ret)
        assert_eq(pads[bridge_prefix(bridge, "2")], "PRX100.GND")
      }
      if ps(site, "cap") != "" {
        let id = ps(site, "cap")
        assert_true(!caps.contains(id))
        caps[id] = true
        assert_true(a.has_prefix(id + ":") && b.has_prefix(id + ":"))
        assert_true(ps(site, "page").has_prefix("p."))
        assert_true(pg(site, "dnp") == @json.null)
        if pg(site, "starred") == Json::boolean(true) {
          stars += 1
          assert_true(["PRX100.C19", "PRX100.C22"].contains(id))
        } else {
          assert_true(
            @lab.electrical_value(ps(site, "value"), "capacitor") is Some(_),
            msg=id,
          )
        }
      }
    }
    assert_true(
      study.regions(true).is_empty() && study.regions(false).is_empty(),
    )
  }
  assert_eq(seen.length(), 63)
  assert_eq(caps.length(), 250)
  assert_eq(stars, 2)
  assert_eq(count, 577)
  for key in ["C5", "C235", "C239", "C249", "C250", "C260", "C261", "C314"] {
    assert_true(!caps.contains("PRX100." + key))
  }
  assert_true(caps.contains("PRX100.C259"))
  assert_eq(@lab.hardware_pad_net("PRX100.U19:3"), "PRX100.NetC259_1")
}

///|
test "power trees are complete forests with inferred edges shown or hidden" {
  for
    s in [
      catalog_power("prx100", {}),
      catalog_power("s3", {}),
      catalog_power("prx100", {
        "J23": "3",
        "J9": "3",
        "J10": "1",
        "J25": "3",
        "J18": "1",
        "J19": "3",
      }),
      pcb_initial().receive_power(power_file()).desk.power,
    ] {
    for study in [s, s.choose("verified")] {
      let parents : Map[String, String] = Map([])
      for r in study.rails {
        parents[ps(r, "net")] = study.parent(r)
        if study.verified_only && power_internal(r) {
          assert_eq(study.parent(r), "")
        }
      }
      for net, _ in parents {
        let mut here = net
        let path : Array[String] = []
        while here != "" {
          assert_true(parents.contains(here) && !path.contains(here), msg=here)
          path.push(here)
          here = parents[here]
        }
      }
    }
  }
}

///|
test "independent jumper assumptions never overwrite actual nets, USB and bank names follow pins" {
  let s = catalog_power("prx100", {})
  assert_eq(@lab.hardware_pad_net("PRX100.L1:2"), "PRX100.PC_USB5V")
  assert_eq(@lab.hardware_pad_net("PRX100.L22:2"), "PRX100.PC_USB5V")
  assert_eq(@lab.hardware_pad_net("PRX100.J23:3"), "PRX100.PC_USB5V")
  for
    (jumper, name, left, right) in [
      ("J9", "VCC_BANK35", 1.8, 3.3),
      ("J10", "VCC_BANK34", 1.8, 3.3),
      ("J25", "VCC_BANK15", 1.8, 3.3),
      ("J23", "NetJ23_2", 5.0, 5.0),
      ("J18", "VCC_PMOD12", 5.0, 3.3),
      ("J19", "VCC_PMOD34", 5.0, 3.3),
    ] {
    let rail = s.choose("PRX100." + name)
    assert_eq(ps(rail.rail, "selector"), jumper)
    assert_eq(rail_drive(rail.rail), 0.0)
    for (pin, v) in [("1", left), ("3", right)] {
      let next = rail.set_selector(pin)
      assert_eq(
        next.parent(next.rail),
        @lab.hardware_pad_net("PRX100." + jumper + ":" + pin),
      )
      assert_eq(next.choose("verified").parent(next.rail), "")
      assert_eq(rail_drive(next.rail), v)
      let cleared = next.set_selector("")
      assert_eq(cleared.parent(cleared.rail), "")
    }
  }
  let bank = s.choose("PRX100.BANK15_VCC3V3").set_selector("1")
  assert_eq(rail_drive(bank.rail), 1.8)
  assert_eq(rail_drive(bank.choose("PRX100.BANK34_FB_VCC").rail), 0.0)
  assert_eq(
    power_cap_total(bank.sites().filter(x => ps(x, "cap") != "")),
    "111.28",
  )
  assert_true(s.choices.is_empty())
}

///|
test "XADC reference input stays open, C97 and C98 use different reference nodes" {
  let s = catalog_power("prx100", {})
  assert_eq(s.parent(s.choose("PRX100.NetC33_2").rail), "")
  let a = s.locate("PRX100.C97").unwrap()
  assert_eq(ps(a.rail, "net"), "PRX100.XADC1V8")
  let lab = ScopeDesk::new("rail", a)
  let vals = lab.values()
  assert_eq(lab.first, "Pad")
  assert_eq(vals["remote/PRX100.C97"], 0.47)
  assert_eq(vals["shunt/PRX100.C98"], 0.01)
  assert_eq(vals["shunt/PRX100.C99"], 0.1)
  assert_eq(
    ScopeDesk::new("rail", a.locate("PRX100.C98").unwrap()).first,
    "Rail",
  )
  assert_eq(@lab.hardware_pad_net("PRX100.J8:3"), "PRX100.XADCGND")
  assert_eq(@lab.hardware_pad_net("PRX100.J8:4"), "PRX100.XADCVREF")
}

///|
test "RT8068A and TPS54327 dividers agree with the drawing and change the ideal target only" {
  let s = catalog_power("prx100", {})
  for
    (key, v) in [
      ("VCC3V3", 3.32),
      ("VCC1V8", 1.8),
      ("VCC1V", 1.009091),
      ("VCC1V5_ALL", 1.5),
      ("NetC250_2", 0.765 * (1.0 + 15.0 / 2.67)),
    ] {
    let desk = ScopeDesk::new("rail", s.choose("PRX100." + key))
    assert_true((desk.values()["drive"] - v).abs() < 1.0e-6, msg=key)
  }
  let lab = ScopeDesk::new("rail", s.choose("PRX100.VCC3V3"))
  let edited = { ..lab, edits: { "PRX100.R434": "60" }, }
  assert_eq(edited.values()["drive"], 3.0)
  assert_true(!edited.values().contains("shunt/PRX100.C19"))
  let too_high = { ..edited, edits: { "PRX100.R434": "500" }, }
  assert_true(
    (Ok(too_high.values()) catch { e => Err(e) }) is Err(@power.Invalid(_)),
  )
}

///|
test "S3 probe alternatives keep the return and never materialize a hidden pad" {
  let s = catalog_power("s3", {})
  assert_eq(s.rails.length(), 8)
  for row in s.rails {
    let study = s.choose(ps(row, "net"))
    for site in study.sites() {
      let chosen = study.choose(power_site_id(site))
      assert_eq(chosen.site, site)
      assert_eq(@lab.hardware_pad_net(ps(site, "b")), "S3.GND")
      assert_eq(ps(site, "cap"), "")
      if ps(site, "a").contains(":") {
        assert_true(ps(site, "a").has_prefix("S3.J1:"))
      } else {
        assert_true(
          @lab.hardware_component(ps(site, "a")).unwrap().pins.is_empty(),
        )
      }
      assert_true(pa(pg(chosen.overlay(), "caps")).is_empty())
    }
    assert_eq(ps(study.choose("verified").overlay(), "source"), "")
    assert_eq(study.choose("verified").parent(row), "")
  }
  assert_eq(ScopeDesk::new("rail", s).values()["shunt/extra"], 10.0)
  assert_eq(s.choose("S3.J1:1|S3.J1:22").ends(true).0, "S3.J1:22")
}

///|
test "each of the 104 rail studies runs with its own marks or demands an explicit voltage" {
  let mut total = 0
  for
    s in [
      catalog_power("prx100", {}),
      catalog_power("s3", {}),
      pcb_initial().receive_power(power_file()).desk.power,
    ] {
    for row in s.rails {
      let net = ps(row, "net")
      let model = ScopeDesk::new("rail", s.choose(net))
      if rail_drive(row) == 0 {
        assert_true(
          (Ok(model.values()) catch { e => Err(e) }) is Err(@power.Invalid(_)),
          msg=net,
        )
      }
      let lab = if rail_drive(row) == 0 {
        { ..model, edits: { "drive": "1.25" }, }
      } else {
        model
      }
      let v = lab.values()
      let trace = @power.simulate("rail", v)
      assert_eq(trace.signals["Rail"].length(), 10801)
      assert_true(
        (trace.signals["Rail"][0] - (v["drive"] - v["base"] * 0.06)).abs() <
        1.0e-7,
        msg=net,
      )
      for site in pa(pg(row, "sites")) {
        let cap = ps(site, "cap")
        if cap != "" {
          assert_eq(
            lab.parts.any(d => d.id == cap),
            !power_excluded(site),
            msg=cap,
          )
        }
      }
      total += 1
    }
  }
  assert_eq(total, 104)
}

///|
test "navigate PRX from 3D through Copper, change C97 in scope, return and switch to the photo board" {
  let start = pcb_initial().device_session("prx100", "board")
  let board = send_desk(start, Action("elf-power"))
  assert_true(board.desk.power.active && !board.loaded)
  let pick = send_desk(board, Field("desk-part", "PRX100.C97"))
  let copper = send_desk(pick, Field("desk-history", "copper"))
  let launch = send_desk(copper, Field("scope-open", ""))
  assert_eq(launch.desk.page, "circuit")
  let lab = launch.desk.power.scope.unwrap()
  assert_eq(lab.part, "PRX100.C97")
  let trace = @power.simulate("rail", lab.values())
  assert_true(scope_csv(trace).contains("Ground rise (V)"))
  let ready = desk_reply(launch, {
    "command": "power-scope",
    "capture": @json.to_json(trace),
  })
  let edited = send_desk(
    send_desk(ready, Field("scope-hold", "")),
    Field("scope-edit-PRX100.C97", "0"),
  )
  let changed = edited.desk.power.scope.unwrap()
  assert_eq(changed.values()["remote/PRX100.C97"], 0.0)
  assert_true(changed.held is Some(_) && changed.dirty)
  let located = send_desk(edited, Field("scope-locate", ""))
  assert_eq(ps(located.desk.power.site, "cap"), "PRX100.C97")
  let fresh = send_desk(
    send_desk(located, Field("power", "PRX100.VCC3V3")),
    Field("scope-open", ""),
  )
  assert_true(fresh.desk.power.scope.unwrap().held is None)
  let photo = send_desk(
    located.device_session("s3", "copper"),
    Action("elf-power"),
  )
  assert_true(photo.desk.power.scope is None)
  let unknown = send_desk(
    send_desk(photo, Field("power", "S3.LEDS")),
    Field("scope-open", ""),
  )
  assert_true(
    !unknown.busy && unknown.desk.power.scope.unwrap().error.contains("unknown"),
  )
  let assumed = send_desk(
    send_desk(unknown, Field("scope-edit-drive", "3")),
    Field("scope-run", ""),
  )
  assert_true(assumed.busy)
}

///|
test "S3 label map opens each actual header contact and leaves internal contacts empty" {
  let m = send_desk(
    pcb_initial().device_session("s3", "copper"),
    Action("elf-power"),
  )
  for
    key in [
      "S3.J1:1", "S3.J1:2", "S3.J1:3", "S3.J1:21", "S3.J1:22", "S3.J3:1", "S3.J3:21",
      "S3.J3:22",
    ] {
    let picked = send_desk(m, Field("power-header", key))
    assert_eq(picked.desk.power.focus, key)
    let board = send_desk(picked, Field("power-board", key))
    assert_eq(board.desk.page, "board")
    assert_eq(board.desk.camera, "component")
    assert_eq(board.desk.power.display(board).desk_title(), key)
    if @lab.hardware_pad_net(key) != "S3.GND" {
      assert_eq(ps(board.desk.power.rail, "net"), @lab.hardware_pad_net(key))
    }
  }
  let package_view = send_desk(m, Field("power-board", "S3.REGULATOR"))
  let view = package_view.desk.power.display(package_view)
  assert_eq(view.reference, "S3.REGULATOR")
  assert_eq(view.desk.pin, "")
}

///|
test "ELF main and equivalent modes share pad identity without sharing simulated edits" {
  let pcb = desk_copper_fixture("public/examples/elf-uart.kicad_pcb")
  let board = read_desk_selection(load_desk(pcb), pcb.workspace())
  let power = desk_reply(send_desk(board, Action("elf-power")), power_file())
  let boot = send_desk(power, Field("scope-open", ""))
  let chain = desk_reply(boot, {
    "command": "power-scope",
    "capture": @json.to_json(trial("elf")),
  })
  let isolated = send_desk(chain, Field("scope-mode", "rail"))
  let desk = isolated.desk.power.scope.unwrap()
  assert_eq(desk.mode, "rail")
  assert_eq(desk.values()["shunt/C9"], 22.0)
  assert_eq(desk.rail, "VCC12V_DCIN")
  let complete = desk_reply(isolated, {
    "command": "power-scope",
    "capture": @json.to_json(@power.simulate("rail", desk.values())),
  })
  let edit = send_desk(complete, Field("scope-edit-C9", "0"))
  let again = send_desk(edit, Field("scope-mode", "elf"))
  assert_eq(again.desk.power.scope.unwrap().values()["VCC12V_DCIN/C9"], 22.0)
}
