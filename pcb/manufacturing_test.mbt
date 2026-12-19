///|
fn fixture_cfb(records : Array[String]) -> Bytes {
  let payload : Array[Byte] = []
  fn word(n : Int32) -> Array[Byte] {
    Array::makei(4, i => ((n >> (i * 8)) & 255).to_byte())
  }
  for record in records {
    let b = @utf8.encode(record + "\u0000")
    payload.append(word(b.length()))
    payload.append(b.to_array())
  }
  let bytes : Array[Byte] = Array::make(2560, 255)
  fn set(p : Int32, n : Int32) -> Unit {
    for i, b in word(n) {
      bytes[p + i] = b
    }
  }
  fn name(p : Int32, s : String) -> Unit {
    for i in 0..<64 {
      bytes[p + i] = 0
    }
    for i in 0..<s.length() {
      bytes[p + i * 2] = s[i].to_int().to_byte()
    }
    bytes[p + 64] = ((s.length() + 1) * 2).to_byte()
    bytes[p + 65] = 0
  }
  for i, b in (b"\xd0\xcf\x11\xe0\xa1\xb1\x1a\xe1" : Bytes).to_array() {
    bytes[i] = b
  }
  set(24, 0x0003003e)
  set(28, 0x0009fffe)
  set(32, 6)
  set(40, 0)
  set(44, 1)
  set(48, 1)
  set(56, 4096)
  set(60, 3)
  set(64, 1)
  set(68, -2)
  set(72, 0)
  set(76, 0)
  set(512, -3)
  set(516, -2)
  set(520, -2)
  set(524, -2)
  name(1024, "Root Entry")
  bytes[1090] = 5
  set(1100, 1)
  set(1140, 2)
  set(1144, 512)
  set(1148, 0)
  name(1152, "FileHeader")
  bytes[1218] = 2
  set(1220, -1)
  set(1224, -1)
  set(1228, -1)
  set(1268, 0)
  set(1272, payload.length())
  set(1276, 0)
  for i, b in payload {
    bytes[1536 + i] = b
  }
  let sectors = (payload.length() + 63) / 64
  for i in 0..<sectors {
    set(2048 + i * 4, if i + 1 == sectors { -2 } else { i + 1 })
  }
  Bytes::from_array(bytes)
}

///|
test "Altium mini-stream ownership excludes header and honors per-field UTF8 overrides" {
  let source = @pcb.Altium::parse(
    fixture_cfb([
      "|HEADER=Protel for Windows - Schematic Capture Binary File Version 5.0", "|RECORD=1|LibReference=MP8765|UniqueID=PART1",
      "|RECORD=34|OwnerIndex=0|Name=Designator|Text=U3", "|RECORD=41|OwnerIndex=0|Name=Value|Text=MP8765GQ",
      "|RECORD=41|OwnerIndex=0|Name=legacy|%UTF8%Name=规格型号|Text=MP8765GQ,QFN16",
    ]),
  )
  assert_eq(source.names(), ["FileHeader"])
  guard source.schematic_bom(path="synthetic.SchDoc") is Object(report) &&
    report.get("components") is Some(Array([Object(component)])) &&
    component.get("fields") is Some(Object(fields)) else {
    fail("missing component")
  }
  assert_eq(fields.get("Designator"), Some(Json::string("U3")))
  assert_eq(fields.get("规格型号"), Some(Json::string("MP8765GQ,QFN16")))
}

///|
test "CFB rejects a cyclic mini allocation chain instead of returning partial data" {
  let good = fixture_cfb(["|HEADER=example"])
  let cyclic = Bytes::makei(good.length(), i => {
    if i >= 2048 && i < 2052 {
      0
    } else {
      good[i]
    }
  })
  try @pcb.Altium::parse(cyclic).stream("FileHeader") catch {
    @pcb.Invalid(_) => ()
  } noraise {
    _ => fail("cycle accepted")
  }
  try @pcb.Altium::parse(good[:200].to_owned()) catch {
    @pcb.Invalid(_) => ()
  } noraise {
    _ => fail("truncated header accepted")
  }
}

///|
test "assembly preserves explicit DNP and internal stock codes are not MPNs" {
  let board = @pcb.Board::parse(
    "(kicad_pcb (version 20260206) (footprint \"lib:R\" (layer \"F.Cu\") (at 1 2) (property \"Reference\" \"R1\") (property \"Value\" \"10K_DNP\") (pad \"1\" smd rect (at 0 0) (size 1 1) (layers \"F.Cu\"))) (footprint \"lib:R\" (layer \"B.Cu\") (at 3 4 90) (property \"Reference\" \"R2\") (property \"Value\" \"10K\") (pad \"1\" smd rect (at 0 0) (size 1 1) (layers \"B.Cu\"))))",
    path="fixture",
  )
  let sheets : Array[Json] = [
    {
      "components": [
        {
          "fields": {
            "Designator": "R2",
            "规格型号": "0402,10K,1%",
            "存货编码": "1110100123",
          },
        },
      ],
    },
  ]
  guard board.assembly(sheets) is Object(e) &&
    e.get("result") is Some(Object(r)) else {
    fail("assembly")
  }
  assert_eq(r.get("assemble"), Some(Json::number(1)))
  assert_eq(r.get("dnp"), Some(Json::number(1)))
  assert_eq(r.get("missing_verified_mpn"), Some(Json::number(1)))
  guard r.get("cpl_csv") is Some(String(csv)) else { fail("CPL") }
  assert_false(csv.contains("R1"))
  assert_true(csv.contains("\"3\",\"-4\",\"bottom\",\"90\""))
}

///|
fn cam_fixture(drill : String) -> Array[(String, String)] {
  let functions = [
    "Copper,L1,Top", "Copper,L2,Inr", "Copper,L3,Inr", "Copper,L4,Bot", "Soldermask,Top",
    "Soldermask,Bot", "Legend,Top", "Legend,Bot", "Paste,Top", "Paste,Bot", "Profile,NP",
  ]
  functions.mapi((i, f) => {
    ("layer\{i}.gbr", "%TF.FileFunction,\{f}*%\n%FSLAX46Y46*%\n%MOMM*%\nM02*")
  }) +
  [
    (
      "PTH.drl",
      "M48\n; decimal\n; #@! TF.FileFunction,Plated,1,4,PTH\nMETRIC\nT1C\{drill}\n%\nT1\nX1.000Y-2.000\nM30\n",
    ),
  ]
}

///|
test "CAM check detects changed drills and absent layers despite complete file headers" {
  let board = @pcb.Board::parse(
    "(kicad_pcb (version 20260206) (via (at 1 2) (size 1) (drill 0.5) (layers \"F.Cu\" \"B.Cu\")))",
    path="fixture",
  )
  guard board.check_cam(cam_fixture("0.500")) is Object(e) &&
    e.get("result") is Some(Object(r)) else {
    fail("CAM")
  }
  assert_eq(r.get("structural_check_passed"), Some(Json::boolean(true)))
  guard board.check_cam(cam_fixture("0.600")) is Object(b) &&
    b.get("result") is Some(Object(bad)) else {
    fail("CAM")
  }
  assert_eq(bad.get("structural_check_passed"), Some(Json::boolean(false)))
  let missing = cam_fixture("0.500")
  ignore(missing.remove(0))
  guard board.check_cam(missing) is Object(c) &&
    c.get("result") is Some(Object(incomplete)) else {
    fail("CAM")
  }
  assert_eq(
    incomplete.get("structural_check_passed"),
    Some(Json::boolean(false)),
  )
}

///|
test "placement check preserves Unicode and rejects omitted or mirrored bottom rows" {
  let board = @pcb.Board::parse(
    "(kicad_pcb (version 20260206) (footprint \"lib:器件🛰\" (layer \"B.Cu\") (at 3 4 270) (property \"Reference\" \"U1\") (property \"Value\" \"IC\")))",
    path="fixture",
  )
  let header = "Ref,Val,Package,PosX,PosY,Rot,Side\n"
  guard board.check_placements(header + "U1,IC,器件🛰,3,-4,-90,bottom\n")
    is Object(e) &&
    e.get("result") is Some(Object(r)) else {
    fail("placement")
  }
  assert_eq(r.get("source_transform_check_passed"), Some(Json::boolean(true)))
  for csv in [header, header + "U1,IC,器件🛰,-3,-4,-90,bottom\n"] {
    guard board.check_placements(csv) is Object(e) &&
      e.get("result") is Some(Object(r)) else {
      fail("placement")
    }
    assert_eq(
      r.get("source_transform_check_passed"),
      Some(Json::boolean(false)),
    )
  }
}

///|
test "mounting holes with numbered pads do not remove purchasing rows for soldered standoffs" {
  let source = "(kicad_pcb (version 20260206) (footprint \"lib:HOLE3.2-5.6\" (layer \"F.Cu\") (at 1 2) (property \"Reference\" \"M7\") (property \"Value\" \"HOLE_DNP\") (pad \"1\" thru_hole circle (at 0 0) (size 5.6 5.6) (drill 3.2) (layers \"*.Cu\"))) (footprint \"lib:HOLE3.6-5.6\" (layer \"F.Cu\") (at 4 5) (property \"Reference\" \"P12\") (property \"Value\" \"M2\") (pad \"1\" smd circle (at 0 0) (size 5.6 5.6) (layers \"F.Cu\"))))"
  let source = source[:source.length() - 1].to_owned() +
    " (footprint \"lib:Mark Point_circle\" (layer \"F.Cu\") (at 6 7) (property \"Reference\" \"M13\") (property \"Value\" \"MARK_DNP\") (pad \"1\" smd circle (at 0 0) (size 1 1) (layers \"F.Cu\"))))"
  guard @pcb.Board::parse(source, path="fixture").assembly([]) is Object(e) &&
    e.get("result") is Some(Object(r)) else {
    fail("assembly")
  }
  assert_eq(r.get("assemble"), Some(Json::number(1)))
  assert_eq(r.get("mechanical"), Some(Json::number(2)))
  assert_eq(r.get("dnp"), Some(Json::number(0)))
}

///|
test "six layer single sided assembly cannot pass using four layer artwork or missing back mask" {
  let b = @pcb.Board::parse(
    "(kicad_pcb (version 20260206) (via (at 1 2) (size 1) (drill 0.5) (layers \"F.Cu\" \"B.Cu\")))",
    path="fixture",
  )
  let files = cam_fixture("0.500")
  fn passed() -> Bool raise {
    b.check_cam(files, six_layer_top=true)
    is { "result": { "structural_check_passed": true, .. }, .. }
  }
  assert_false(passed())
  for
    (i, f) in [(3, "Copper,L4,Inr"), (7, "Copper,L5,Inr"), (9, "Copper,L6,Bot")] {
    files[i] = (
      "layer\{i}.gbr",
      "%TF.FileFunction,\{f}*%\n%FSLAX46Y46*%\n%MOMM*%\nM02*",
    )
  }
  files[11] = (files[11].0, files[11].1.replace_all(old=",1,4,", new=",1,6,"))
  assert_true(passed())
  ignore(files.remove(5))
  assert_false(passed())
}
