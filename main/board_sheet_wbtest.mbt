///|
fn sheet_fixture(family : String) -> PcbInspector raise {
  let row = match family {
    "elf" => "elf-placements"
    "s3" => "s3-board"
    _ => "prx100-board"
  }
  let catalog = @json.parse(@fs.read_file_to_string("web/" + row + ".json"))
  let (desk, drawing, power) = if family == "elf" {
    let file = "public/examples/elf-uart.kicad_pcb"
    let source = @investigation.Board::parse(
      @fs.read_file_to_string(file),
      path=file,
    )
    let copper = @investigation.Copper::new(source)
    let desk = {
      ..pcb_initial(),
      loaded: true,
      catalog: copper.catalog(),
      reference: "P26",
      desk: { ..BoardDesk::new("nets"), family, pin: "8", },
    }
    (
      desk,
      copper.inspection_sheet(),
      pg(
        @json.parse(@fs.read_file_to_string("public/elf-power.json")),
        "copper",
      ),
    )
  } else {
    (pcb_initial().device_session(family, "nets"), @json.null, @json.null)
  }
  let m = {
    ..desk,
    desk: { ..desk.desk, sheet: { ..desk.desk.sheet, loading: true, }, },
  }
  let packet : Json = {
    "id": m.sheet_id(),
    "catalog": catalog,
    "power": power,
    "source": drawing,
  }
  let sheet = m.read_sheet(packet)
  assert_true(!sheet.failed && sheet.board is Some(_))
  { ..m, desk: { ..m.desk, sheet, }, }
}

///|
test "ELF pad registration agrees with every reviewed power anchor" {
  let m = sheet_fixture("elf")
  let b = m.desk.sheet.board.unwrap()
  assert_eq(b.parts.length(), 468)
  assert_true(b.excerpt && b.outline.has_prefix("M"))
  let power = pg(
    @json.parse(@fs.read_file_to_string("public/elf-power.json")),
    "copper",
  )
  guard pg(power, "pads") is Object(pads) else { fail("Missing reviewed pads") }
  assert_eq(pads.length(), 353)
  for key, pt in pads {
    let matches = b.nets[ps(pt, "net")].filter(p => p.key() == key)
    assert_true(
      matches.any(a => {
        (a.x - power_um(pt, "x")).abs() <= 1 &&
        (a.y - power_um(pt, "y")).abs() <= 1
      }),
      msg=key,
    )
  }
  let hole = b.parts.iter().find_first(p => p.id == "M1").unwrap()
  assert_eq((hole.x, hole.y), (182601, 139004))
  let p4 = b.nets["UART6--UART9--TX"]
    .iter()
    .find_first(p => p.owner == "P4")
    .unwrap()
  assert_eq((p4.x, p4.y, p4.w, p4.h), (166951, 119704, 700, 200))
}

///|
test "ELF separates UART segment lengths, reference tracks and missing coverage" {
  let m = sheet_fixture("elf")
  let b = m.desk.sheet.board.unwrap()
  let top = b.scope(m)
  assert_eq(top.net, "UART6--UART9--TX")
  assert_eq(pi_round3(top.lengths[top.net]), "2.064")
  assert_true(top.guides().is_empty())
  let top_svg = top.drawing().render_to_string()
  assert_true(top_svg.contains("sheet-drill") && top_svg.contains("net_colors"))
  let (layout, _) = m.move_view("layout", false, pcb_test_emit())
  let overlay = b.scope(layout)
  assert_eq(pi_round3(overlay.lengths[overlay.net]), "98.128")
  let svg = overlay.drawing().render_to_string()
  assert_true(
    svg.contains("t1-track") &&
    svg.contains("P26:8") &&
    svg.contains("Partial copper"),
  )
  let segs : Set[(String, Int32)] = Set([])
  for r in b.regions {
    if pn(r, "width") > 0 {
      let k = (ps(r, "net"), pn(r, "line").to_int())
      assert_true(!segs.contains(k))
      segs.insert(k)
    }
  }
  let blank = { ..m, desk: { ..m.desk, pin: "3", }, }
  let unknown = b.scope(blank)
  assert_true(!unknown.counts.contains(unknown.net))
  assert_true(unknown.status().contains("unknown"))
  assert_true(!unknown.lengths.contains(unknown.net))
  for layer in ["F.Cu", "B.Cu", "In1.Cu", "In2.Cu"] {
    let (changed, _) = desk_step(m, Field("sheet", layer), pcb_test_emit())
    let single = b.scope(changed)
    assert_eq(single.layers, [layer])
    let rendered = single.drawing().render_to_string()
    if layer.has_prefix("In") {
      assert_true(!rendered.contains("data-t1-pad=\"C9:1\""))
      assert_true(!rendered.contains("sheet-guide"))
    }
    assert_true(rendered.contains("t1-print-key"))
  }
}

///|
test "PRX100 indexes all logical balls once, without physical copper or a ruler" {
  let m = sheet_fixture("prx100")
  let b = m.desk.sheet.board.unwrap()
  let scope = b.scope(m)
  assert_eq(b.parts.length(), 936)
  assert_eq(b.names.length(), 971)
  assert_eq(scope.net, "PRX100.TTL_TX")
  assert_eq(scope.part.pins.length(), 676)
  let locations : Set[(Int32, Int32)] = Set([])
  for a in scope.part.pins {
    locations.insert((a.x, a.y))
    assert_true(a.known && a.drill == 0)
  }
  assert_eq(locations.length(), 676)
  let colors : Set[String] = Set([])
  for n in b.names {
    colors.insert(b.colors[n])
  }
  assert_eq(colors.length(), 971)
  assert_true(b.regions.is_empty() && scope.lengths.is_empty())
  assert_eq(scope.guides().length(), 2)
  let svg = scope.drawing().render_to_string()
  assert_true(svg.contains("sheet-guide") && svg.contains("PRX100.U7:L17"))
  assert_true(!svg.contains("t1-track") && !svg.contains(">mm<"))
  let (off, _) = desk_step(m, Field("sheet", "inferred"), pcb_test_emit())
  assert_true(
    !b.scope(off).drawing().render_to_string().contains("sheet-guide"),
  )
  let (ground, _) = desk_step(
    m,
    Field("sheet-net", "PRX100.GND"),
    pcb_test_emit(),
  )
  assert_eq(b.scope(ground).peers().length(), 710)
  assert_true(b.scope(ground).guides().is_empty())
}

///|
test "S3 separates legible headers from inferred assignments and unassigned bodies" {
  let m = sheet_fixture("s3")
  let b = m.desk.sheet.board.unwrap()
  let scope = b.scope(m)
  assert_eq(b.parts.length(), 35)
  assert_eq(b.parts.filter(p => p.pins.is_empty()).length(), 32)
  let mut labels = 0
  let mut mirrors = 0
  let mut inferred = 0
  for p in b.parts {
    for a in p.pins {
      if a.known {
        labels += 1
      } else if a.owner == "S3.MODULE" {
        mirrors += 1
      } else {
        inferred += 1
      }
    }
  }
  assert_eq((labels, inferred, mirrors), (21, 23, 39))
  assert_eq(scope.net, "S3.VCC_3V3")
  assert_true(
    scope.status().contains("Inferred header") && scope.lengths.is_empty(),
  )
  let (logical, _) = desk_step(
    m,
    Field("desk-part", "S3.MODULE:GPIO4"),
    pcb_test_emit(),
  )
  assert_true(b.scope(logical).status().contains("Inferred module port"))
  let (raw, _) = desk_step(m, Field("sheet", "inferred"), pcb_test_emit())
  let svg = b.scope(raw).drawing().render_to_string()
  assert_true(!svg.contains("sheet-guide") && !svg.contains("S3.MODULE:GPIO4"))
  assert_true(
    svg.contains("S3.J1:21") &&
    !svg.contains("S3.J1:4") &&
    svg.contains("copper unknown"),
  )
  let (unknown, _) = desk_step(
    m,
    Field("desk-part", "S3.REGULATOR"),
    pcb_test_emit(),
  )
  assert_true(b.scope(unknown).status().has_prefix("Unknown"))
  assert_true(b.scope(unknown).guides().is_empty())
}

///|
test "switching boards or receiving a stale geometry packet cannot transfer evidence" {
  let s3 = sheet_fixture("s3")
  let artix = s3.device_session("prx100", "layout")
  assert_true(artix.desk.sheet.board is None && artix.desk.sheet.verified)
  let d = { ..artix.desk, sheet: { ..artix.desk.sheet, loading: true, }, }
  let pending = { ..artix, desk: d, }
  assert_true(pending.read_sheet({ "id": "s3", "failed": true }) == d.sheet)
  let bad = pending.read_sheet({ "id": "prx100", "catalog": { "id": "s3" } })
  assert_true(bad.failed && !bad.loading && bad.board is None)
  assert_true(!bad.change("retry").failed)
  let (same, _) = desk_step(
    s3,
    Field("sheet-net", "PRX100.GND"),
    pcb_test_emit(),
  )
  assert_true(same == s3)
  let elf = sheet_fixture("elf")
  let pending = {
    ..elf,
    desk: { ..elf.desk, sheet: { ..SheetState::new(), loading: true, }, },
  }
  assert_true(
    pending.read_sheet({ "id": elf.sheet_id(), "source": { "sha256": "wrong" } }).failed,
  )
}

///|
test "board navigation keeps the exact selected endpoint and display choices" {
  for family in ["s3", "prx100", "elf"] {
    let m = sheet_fixture(family)
    let b = m.desk.sheet.board.unwrap()
    let (off, _) = desk_step(m, Field("sheet", "verified"), pcb_test_emit())
    let hidden = b.scope(off).drawing().render_to_string()
    assert_true(!hidden.contains("t1-track"))
    let (hidden_all, _) = desk_step(
      off,
      Field("sheet", "unknown"),
      pcb_test_emit(),
    )
    assert_true(!hidden_all.desk.sheet.unknown)
    for page in ["layout", "circuit", "board", "copper", "nets"] {
      let (next, _) = off.move_view(page, false, pcb_test_emit())
      assert_eq(next.desk.page, page)
      assert_true(!next.desk.sheet.verified)
      assert_eq(next.desk_title(), m.desk_title())
    }
  }
}

///|
test "local full ELF opens all four layers without mixing in the power excerpt" {
  guard @env.get_env_var("MOONWATT_ELF_REVIEW") is Some(path) else { return }
  let copper = @investigation.Copper::new(
    @investigation.Board::parse(@fs.read_file_to_string(path), path~),
  )
  let m = {
    ..pcb_initial(),
    loaded: true,
    catalog: copper.catalog(),
    reference: "P26",
    desk: {
      ..BoardDesk::new("layout"),
      family: "local",
      sheet: { ..SheetState::new(), loading: true, },
    },
  }
  let source = copper.inspection_sheet()
  let sheet = m.read_sheet({
    "id": m.sheet_id(),
    "source": source,
    "catalog": @json.parse(@fs.read_file_to_string("web/elf-placements.json")),
    "power": { "geometry": { "extra": { "net": "OTHER_BOARD" } } },
  })
  let b = sheet.board.unwrap()
  assert_true(!b.excerpt && b.family == "elf")
  assert_eq(b.regions.length(), pa(pg(source, "regions")).length())
  let tracks = b.regions.filter(r => ps(r, "kind") == "segment")
  assert_eq(tracks.length(), 7028)
  for name in ["F.Cu", "B.Cu", "In1.Cu", "In2.Cu"] {
    assert_true(b.regions.any(r => ps(r, "layer") == name))
  }
  let pin = b.regions
    .iter()
    .find_first(r => ps(r, "ref") == "P26" && ps(r, "pin") == "8")
    .unwrap()
  let offset = ps(pin, "offset")
  let ready = { ..m, desk: { ..m.desk, sheet, }, }
  let (next, _) = desk_step(
    ready,
    Field("sheet-land", offset + ":P26:8"),
    pcb_test_emit(),
  )
  assert_eq(next.desk.offset, offset)
  let (ignored, _) = desk_step(
    ready,
    Field("sheet-land", offset + ":P26:10"),
    pcb_test_emit(),
  )
  assert_eq(ignored.desk.offset, "")
  let overlay = b.scope(ready)
  assert_true(overlay.guides().is_empty())
  assert_true(
    overlay.drawing().render_to_string().contains("data-sheet-offset="),
  )
}
