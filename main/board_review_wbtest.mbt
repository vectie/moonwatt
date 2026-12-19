///|
test "PRX DDR, XDC, GPIO, LEDs and LCD paths agree with every checked PDF endpoint" {
  let m = sheet_fixture("prx100")
  let b = m.desk.sheet.board.unwrap()
  let mut ddr = 0
  let mut lcd = 0
  let mut gpio = 0
  for net, row in prx_review {
    let pins = row.pins
    let ends = pins.map(key => @lab.hardware_pad_net(key))
    assert_true(ends.all(n => n != "") && ends.contains(net), msg=net)
    if ends.length() == 4 {
      assert_eq(ends[0], ends[1], msg=net)
      assert_eq(ends[2], ends[3], msg=net)
      assert_true(ends[1] != ends[2])
      assert_true(
        pins[1].split(":").to_array()[0] == pins[2].split(":").to_array()[0],
      )
      assert_true(!b.nets[ends[0]].any(a => a.key() == pins[3]))
      if ends[0] == net && pins[3].has_prefix("PRX100.U8:") {
        lcd += 1
      }
    } else {
      assert_true(ends.all(n => n == net), msg=net)
    }
    if net.has_prefix("PRX100.PL_DDR_") {
      ddr += 1
      assert_true(
        pins[0].has_prefix("PRX100.U7:") && pins[1].has_prefix("PRX100.U3:"),
      )
    }
    if pins.any(k => k.has_prefix("PRX100.J7:")) {
      gpio += 1
    }
  }
  assert_eq((ddr, lcd, gpio, prx_review.length()), (47, 26, 36, 179))
  for net in b.names {
    if net.has_prefix("PRX100.PL_DDR_") &&
      b.nets[net].any(a => a.owner == "PRX100.U7") {
      assert_true(prx_review.contains(net), msg=net)
    }
  }
}

///|
test "PRX documents disagree at the supply and analog pins, ODT preserves four endpoints" {
  let m = sheet_fixture("prx100")
  let b = m.desk.sheet.board.unwrap()
  for
    (key, name) in [
      ("Q19:2", "VCC3V3"),
      ("Q19:3", "NetQ19_3"),
      ("R15:1", "NetQ19_3"),
      ("C33:2", "NetC33_2"),
      ("U9:1", "NetC33_2"),
      ("R20:2", "PL_DDR_ODT0"),
      ("R149:2", "PL_DDR_ODT0"),
      ("U3:K1", "PL_DDR_ODT0"),
      ("U7:T20", "PL_DDR_ODT0"),
    ] {
    let address = "PRX100." + key
    let net = "PRX100." + name
    assert_eq(@lab.hardware_pad_net(address), net)
    assert_true(prx_revision(address, net).contains("2020"))
  }
  assert_eq(b.nets["PRX100.PL_DDR_ODT0"].length(), 4)
  assert_true(!b.nets.contains("PRX100.PL_DDR_DOT0"))
  assert_true(!b.nets.contains("PRX100.NetQ19_2"))
  assert_eq(prx_revision("PRX100.U7:Y25", "PRX100.PL_DDR_DQ0"), "")
}

///|
test "PRX memory, LCD, GPIO and FPGA logical grids have distinct addresses" {
  let b = sheet_fixture("prx100").desk.sheet.board.unwrap()
  for (id, count) in [("U3", 96), ("U7", 676), ("U8", 36), ("J7", 40)] {
    let p = b.parts.iter().find_first(c => c.id == "PRX100." + id).unwrap()
    let xy : Set[(Int32, Int32)] = Set([])
    for a in p.pins {
      xy.insert((a.x, a.y))
    }
    assert_eq(xy.length(), count, msg=id)
  }
  assert_true(photo_contact("PRX100.U8", "35") is None)
  assert_true(photo_contact("PRX100.U3", "E3") is None)
  assert_true(photo_contact("PRX100.U7", "L17") is None)
  assert_true(photo_contact("PRX100.J7", "41") is None)
}

///|
test "S3 conditional map keeps ambiguous roles, reserved PSRAM contacts and carrier 5V separate" {
  let m = sheet_fixture("s3")
  let b = m.desk.sheet.board.unwrap()
  let rail = b.nets["S3.VCC_5V"]
  assert_eq(rail.length(), 1)
  assert_eq(rail[0].key(), "S3.J1:21")
  assert_eq(s3_pad("VCC_5V"), None)
  assert_eq(s3_pad("GPIO43"), Some(37))
  assert_eq(s3_pad("GPIO44"), Some(36))
  assert_eq(s3_pad("GPIO19"), Some(13))
  assert_eq(s3_pad("GPIO20"), Some(14))
  assert_eq(s3_pad("GPIO0"), Some(27))
  for io in [35, 36, 37] {
    assert_true(s3_review("S3.GPIO\{io}", "").contains("Octal PSRAM"))
  }
  for io in [38, 48] {
    assert_true(s3_review("S3.GPIO\{io}", "").contains("Neither"))
  }
  let positions : Set[(Int32, Int32)] = Set([])
  for row in b.parts {
    if row.id == "S3.MODULE" {
      for a in row.pins {
        assert_true(!a.known && s3_pad(a.pin) is Some(_))
        positions.insert((a.x, a.y))
      }
    }
  }
  assert_eq(positions.length(), 39)
  let (five, _) = desk_step(m, Field("desk-part", "S3.J1:21"), pcb_test_emit())
  assert_true(b.scope(five).guides().is_empty())
  assert_true(b.scope(five).status().contains("Verified photo label"))
}

///|
test "photographs only carry landmarks on their own board, no recovered copper" {
  for family in ["s3", "prx100"] {
    let b = sheet_fixture(family).desk.sheet.board.unwrap()
    let (width, height) = if family == "s3" {
      (1279, 1706)
    } else {
      (1706, 1279)
    }
    let marked : Set[String] = Set([])
    for mark in face_marks(family) {
      assert_true(b.parts.any(p => p.id == mark.id), msg=mark.id)
      assert_true(!marked.contains(mark.id))
      marked.insert(mark.id)
      assert_true(
        mark.x >= 0 && mark.x < width && mark.y >= 0 && mark.y < height,
      )
    }
    for line in face_fragments(family) {
      assert_true(line.points.length() >= 2 && line.region != "")
      for (x, y) in line.points {
        assert_true(x >= 0 && x < width && y >= 0 && y < height)
      }
    }
    for (x, y) in face_via_candidates(family) {
      assert_true(x >= 0 && x < width && y >= 0 && y < height)
    }
    assert_eq(board_photo_hash(family).length(), 64)
    assert_true(b.regions.is_empty())
  }
  assert_eq(face_marks("elf").length(), 0)
  assert_eq(face_fragments("elf").length(), 0)
  assert_eq(board_photo_hash("elf"), "")
}

///|
test "binding a JPEG checks board, byte identity and local object URL and resets on board change" {
  let m = sheet_fixture("s3")
  fn attach(family : String, hash : String, url : String) -> PcbInspector {
    let message : Json = {
      "command": "sheet-photo",
      "family": family,
      "source": hash,
      "url": url,
    }
    desk_step(m, Reply(message.stringify()), pcb_test_emit()).0
  }
  let url = "blob:http://localhost/photo"
  let hash = board_photo_hash("s3")
  assert_true(m == attach("prx100", board_photo_hash("prx100"), url))
  assert_true(m == attach("s3", board_photo_hash("prx100"), url))
  assert_true(m == attach("s3", hash, "https://invalid.example/photo"))
  let with_photo = attach("s3", hash, url)
  let s = with_photo.desk.sheet
  assert_true(s.photograph == url && s.trace_view)
  let rendered = s.board.unwrap().scope(with_photo).drawing().render_to_string()
  assert_true(rendered.contains("sheet-local-photo") && rendered.contains(hash))
  assert_true(
    with_photo.device_session("prx100", "layout").desk.sheet.photograph == "",
  )
}

///|
test "photo filtering and isolation never assign a net to a pixel line" {
  for family in ["s3", "prx100"] {
    let m = sheet_fixture(family)
    let b = m.desk.sheet.board.unwrap()
    let (photo, _) = desk_step(m, Field("sheet", "traces"), pcb_test_emit())
    let s = b.scope(photo)
    let svg = s.drawing().render_to_string()
    assert_true(
      svg.contains("mw-photo-fragment") && svg.contains("Possible via"),
    )
    assert_true(
      !svg.contains("t1-track") &&
      !svg.contains("sheet-guide") &&
      !svg.contains(">mm<"),
    )
    assert_true(s.counts.is_empty() && s.lengths.is_empty())
    assert_true(svg.contains("photo-evidence") && svg.contains("t1-focus"))
    let (raw, _) = desk_step(photo, Field("sheet", "inferred"), pcb_test_emit())
    let no_guess = b.scope(raw).drawing().render_to_string()
    assert_true(
      !no_guess.contains("mw-photo-fragment") &&
      no_guess.contains("Possible via"),
    )
    let (clean, _) = desk_step(raw, Field("sheet", "unknown"), pcb_test_emit())
    assert_true(
      !b.scope(clean).drawing().render_to_string().contains("Possible via"),
    )
    let (single, _) = desk_step(
      photo,
      Field("sheet", "isolate"),
      pcb_test_emit(),
    )
    assert_true(
      !b
      .scope(single)
      .drawing()
      .render_to_string()
      .contains("mw-photo-fragment"),
    )
    let (layout, _) = photo.move_view("layout", false, pcb_test_emit())
    assert_true(
      layout.desk.sheet.trace_view && layout.desk_title() == m.desk_title(),
    )
    let (back, _) = desk_step(layout, Field("sheet", "traces"), pcb_test_emit())
    assert_true(
      !b.scope(back).drawing().render_to_string().contains("photo-evidence"),
    )
  }
}

///|
test "S3 CSV, overlay and supply studies classify the same header positions" {
  let catalog = @json.parse(@fs.read_file_to_string("web/s3-board.json"))
  let labels = pa(pg(catalog, "photo_labels"))
  let csv = @fs.read_file_to_string("public/s3-netlist.csv")
  assert_eq(labels.length(), 21)
  for owner in ["S3.J1", "S3.J3"] {
    for i in 1..<=22 {
      let pin = i.to_string()
      let address = owner + ":" + pin
      let known = s3_legible(owner, pin)
      assert_eq(labels.contains(Json::string(address)), known)
      let prefix = if known {
        "Verified photo label"
      } else {
        "Inferred header"
      }
      assert_true(
        csv.contains(
          "\"\{owner}\",\"\{pin}\",\"\{@lab.hardware_pad_net(address)}\",\"\{prefix}",
        ),
        msg=address,
      )
    }
  }
  let power = catalog_power("s3", Map([]))
  for row in power.rails {
    for site in power.choose(ps(row, "net")).sites() {
      if ps(site, "a").split(":").to_array() is [owner, pin] {
        assert_eq(
          ps(site, "basis") == "Header labels",
          s3_legible(owner.to_owned(), pin.to_owned()),
        )
      }
    }
  }
}

///|
test "S3 front photo shows 40 conditional edge pads without a fabricated EP or a 5V pad" {
  let coords : Set[(Int32, Int32)] = Set([])
  for i in 1..<=40 {
    coords.insert(s3_castellation(i).unwrap())
  }
  assert_eq(coords.length(), 40)
  assert_eq(s3_castellation(0), None)
  assert_eq(s3_castellation(41), None)
  let m = sheet_fixture("s3")
  let (on, _) = desk_step(m, Field("sheet", "traces"), pcb_test_emit())
  let (off, _) = desk_step(on, Field("sheet", "inferred"), pcb_test_emit())
  let b = m.desk.sheet.board.unwrap()
  let overlay = b.scope(on).drawing().render_to_string()
  assert_true(overlay.contains("WROOM-1 candidate 14 · GPIO20"))
  assert_true(!overlay.contains("S3.MODULE:VCC_5V"))
  assert_true(
    !b.scope(off).drawing().render_to_string().contains("WROOM-1 candidate"),
  )
}

///|
test "photo package selection keeps the chosen DDR lane and active switch contacts" {
  let (photo, _) = desk_step(
    sheet_fixture("prx100"),
    Field("sheet", "traces"),
    pcb_test_emit(),
  )
  let (selected, _) = desk_step(
    photo,
    Field("desk-part", "PRX100.U7:Y25"),
    pcb_test_emit(),
  )
  let scope = selected.desk.sheet.board.unwrap().scope(selected)
  let svg = scope.drawing().render_to_string()
  for key in ["U7:Y25", "U3:E3", "SW0:3", "LED0:2", "PB1:3"] {
    assert_true(svg.contains("data-t1-pad=\"PRX100.\{key}\""), msg=key)
  }
}

///|
test "optional original YD mechanical file has no named netlist to substitute for this S3" {
  guard @env.get_env_var("MOONWATT_YD_SIZE") is Some(path) else { return }
  let data = @fs.read_file(path)
  assert_eq(
    @crypto.bytes_to_hex_string(@crypto.sha256(data)),
    "6321af6036af76eb165f7acfc644aaf71ab4db7ee75831715062d98ad3066c35",
  )
  let pcb = @investigation.Altium::parse(data)
  assert_eq(pcb.records("Nets6/Data").length(), 0)
  let bodies = pcb.records("Components6/Data")
  assert_eq(bodies.length(), 5)
  assert_eq(bodies.filter(b => b.get("PATTERN") == Some("HDR1X22")).length(), 2)
  assert_eq(pcb.stream("Vias6/Data").length(), 0)
}
