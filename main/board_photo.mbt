///|
/// Bind the front-face overlay to original bytes. No image or absolute path
/// is included in the application, storage, exported SVG or URL.
fn board_photo_hash(family : String) -> String {
  match family {
    "s3" => "5f88c162bafa662c4ac4eb13b4465219ef99eaa3b155cc8149a0032d91f9cc40"
    "prx100" =>
      "bc30f7a57ad667f37f3936aa235e5b9faf33b35d3211265a72aaca5591def203"
    _ => ""
  }
}

///|
/// Pixel observations have no electrical net, layer, width or length.
/// Each line stops where the visible feature disappears. Closely spaced
/// PRX bus markings are corridor axes, never a count of individual tracks.
struct FaceFragment {
  region : String
  points : Array[(Int32, Int32)]
}

///|
fn face_fragments(family : String) -> Array[FaceFragment] {
  let fragments : Array[FaceFragment] = []
  fn add(region : String, points : Array[(Int32, Int32)]) -> Unit {
    fragments.push({ region, points, })
  }
  if family == "s3" {
    add("TX / RX area", [(620, 652), (633, 652), (645, 665), (645, 678)])
    add("Upper right fan-out", [(618, 722), (636, 722), (646, 733), (646, 747)])
    add("Upper right fan-out", [
      (618, 736),
      (632, 736),
      (640, 744),
      (640, 758),
      (650, 769),
    ])
    add("Upper right fan-out", [(618, 751), (628, 751), (628, 786), (649, 807)])
    add("Upper right fan-out", [
      (618, 765),
      (624, 765),
      (624, 790),
      (644, 810),
      (644, 821),
    ])
    add("Upper right fan-out", [(619, 795), (630, 805), (630, 822), (643, 835)])
    add("Upper right fan-out", [(619, 823), (630, 835), (630, 852), (646, 868)])
    add("RST / BOOT corridor", [(618, 844), (618, 872), (626, 880), (626, 998)])
    add("RST / BOOT corridor", [(603, 865), (621, 883), (621, 979)])
    add("RST / BOOT corridor", [(587, 873), (596, 873), (614, 891), (614, 906)])
    add("RST / BOOT corridor", [(542, 872), (551, 882), (610, 882), (615, 887)])
    add("RST / BOOT corridor", [
      (531, 873),
      (544, 886),
      (604, 886),
      (610, 892),
      (610, 901),
    ])
    add("Supply area", [(397, 1008), (419, 1031), (420, 1042)])
    add("Supply area", [(418, 1050), (405, 1063), (405, 1084)])
    add("Supply area", [(516, 915), (509, 922), (509, 969), (517, 978)])
    add("RGB area", [
      (438, 1068),
      (458, 1068),
      (464, 1062),
      (485, 1062),
      (493, 1054),
    ])
    add("RGB area", [
      (460, 1071),
      (468, 1066),
      (486, 1066),
      (494, 1059),
      (502, 1067),
      (525, 1067),
    ])
    add("Left USB-C area", [(382, 1214), (421, 1214)])
    add("Left USB-C area", [(383, 1220), (405, 1220)])
  } else if family == "prx100" {
    // JPEG rotated 90° counter-clockwise, x' = y, y' = 1278 − x.
    add("J7 upper bus", [(227, 282), (298, 353), (298, 391)])
    add("J7 upper bus", [(229, 302), (287, 360), (287, 391)])
    add("J7 upper bus", [(230, 337), (278, 385), (278, 436)])
    add("J7 / HDMI corridor", [(307, 448), (343, 412), (463, 412)])
    add("J7 / HDMI corridor", [(325, 442), (349, 418), (423, 418)])
    add("J7 lower bus", [(230, 539), (308, 617), (718, 617)])
    add("J7 lower bus", [(230, 574), (294, 638), (717, 638)])
    add("J7 lower bus", [(231, 612), (276, 657), (719, 657)])
    add("U8 breakout", [
      (291, 532),
      (353, 594),
      (609, 594),
      (626, 577),
      (699, 577),
    ])
    add("U8 breakout", [(327, 539), (367, 579), (605, 579)])
    add("U8 breakout", [(550, 547), (680, 547), (693, 560), (746, 560)])
    add("Slot breakout", [(235, 738), (285, 688), (357, 688)])
    add("Slot breakout", [
      (260, 840),
      (304, 796),
      (557, 796),
      (584, 769),
      (584, 712),
    ])
    add("Slot breakout", [
      (260, 857),
      (286, 831),
      (568, 831),
      (615, 784),
      (615, 734),
      (668, 734),
    ])
    add("Slot breakout", [(395, 1016), (620, 1016), (632, 1004)])
    add("U7 north-east", [(949, 572), (1006, 515), (1006, 466), (985, 445)])
    add("U7 north-east", [(943, 562), (994, 511), (994, 471), (978, 455)])
    add("U7 east bus", [(938, 632), (1086, 632), (1124, 670)])
    add("U7 east bus", [(938, 652), (1080, 652), (1103, 675)])
    add("U7 east bus", [(938, 687), (1090, 687), (1104, 673)])
    add("U7 east bus", [(936, 703), (1114, 703), (1133, 684), (1187, 684)])
    add("U7 south-east", [
      (1016, 711),
      (1016, 801),
      (1024, 809),
      (1061, 809),
      (1069, 817),
      (1069, 828),
      (967, 828),
      (967, 792),
    ])
    add("U7 south-east", [
      (946, 842),
      (946, 852),
      (962, 868),
      (1102, 868),
      (1102, 798),
    ])
    add("Ethernet pair area", [
      (1362, 345),
      (1386, 345),
      (1416, 315),
      (1469, 315),
      (1491, 337),
    ])
    add("Ethernet pair area", [
      (1362, 369),
      (1382, 369),
      (1410, 341),
      (1460, 341),
    ])
    add("Power selector", [(426, 225), (426, 398)])
    add("Power selector", [(434, 224), (434, 397)])
  }
  fragments
}

///|
/// Anchors describe visible packages and connector bodies only. Keep
/// algorithmically packed passives and unobserved backside parts off this face.
struct FaceMark {
  id : String
  x : Int32
  y : Int32
  w : Int32
  h : Int32
}

///|
fn face_marks(family : String) -> Array[FaceMark] {
  let marks : Array[FaceMark] = []
  fn add(name : String, x : Int32, y : Int32, w : Int32, h : Int32) -> Unit {
    let id = (if family == "s3" { "S3." } else { "PRX100." }) + name
    marks.push({ id, x, y, w, h, })
  }
  if family == "s3" {
    add("MODULE", 501, 722, 210, 307)
    add("RF", 574, 653, 35, 36)
    add("J1", 352, 985, 17, 674)
    add("J3", 658, 977, 18, 682)
    add("REGULATOR", 448, 978, 42, 76)
    add("RESET", 567, 916, 51, 32)
    add("BOOT", 567, 976, 51, 32)
    add("PWR_LED", 544, 1078, 20, 26)
    add("RGB", 441, 1101, 59, 59)
    add("UART_BRIDGE", 598, 1153, 37, 40)
    add("USB_UART", 438, 1285, 112, 105)
    add("USB_NATIVE", 586, 1281, 112, 105)
  } else if family == "prx100" {
    add("U7", 829, 709, 207, 209)
    add("U3", 1207, 762, 75, 112)
    add("U8", 457, 504, 362, 56)
    add("J7", 199, 475, 42, 382)
    add("J15", 719, 164, 111, 110)
    add("J16", 951, 163, 104, 130)
    add("J3", 1101, 162, 100, 134)
    add("U2", 1142, 351, 42, 43)
    add("U14", 951, 371, 84, 85)
    add("U12", 714, 341, 111, 113)
    add("U10", 1330, 345, 54, 55)
    add("U11", 1356, 956, 64, 64)
    add("U13", 322, 944, 38, 39)
    add("LS1", 1191, 918, 63, 61)
    add("P6", 162, 893, 96, 301)
    add("J17", 85, 302, 124, 90)
    add("PB8", 270, 177, 65, 71)
    add("CON1", 1614, 319, 130, 140)
    add("SEG1", 1397, 166, 390, 142)
    add("K1", 1651, 1062, 56, 54)
    add("P1", 545, 1150, 128, 105)
    add("P2", 380, 1150, 128, 105)
    add("P3", 82, 606, 119, 111)
    add("P4", 82, 441, 119, 111)
    for i in 0..<4 {
      add("J\{11+i}", 1628, 501 + i * 142, 130, 110)
    }
    for i in 0..<6 {
      add("PB\{i+1}", 733 + 113 * (i % 3), 989 + 101 * (i / 3), 42, 45)
    }
    add("PB7", 846, 1193, 45, 44)
    for i in 0..<8 {
      add("LED\{i}", 1503 - i * 66, 1070, 21, 13)
      add("SW\{i}", 1515 - i * 67, 1163, 48, 115)
    }
  }
  marks
}

///|
/// Interpolation uses the photographed header endpoints, not the model pitch.
fn photo_contact(id : String, pin : String) -> (Int32, Int32)? {
  let n = @string.parse_int(pin) catch { _ => return None }
  let i = n - 1
  if i < 0 {
    return None
  }
  match id {
    "S3.J1" if i < 22 => Some((350 + 5 * i / 21, 663 + (642 * i + 10) / 21))
    "S3.J3" if i < 22 =>
      Some((651 + 14 * i / 21, 650 + (4 * i * i + 3020 * i + 50) / 100))
    "PRX100.J7" if i < 40 =>
      Some((if i % 2 == 0 { 206 } else { 187 }, 298 + i / 2 * 19))
    "PRX100.U8" if i < 34 =>
      Some((296 + i / 2 * 195 / 10, if i % 2 == 0 { 509 } else { 488 }))
    _ => None
  }
}

///|
/// Visible castellations in portrait pixels, numbered only under the
/// comparison footprint hypothesis. EP 41 cannot be seen.
fn s3_castellation(n : Int32) -> (Int32, Int32)? {
  if n >= 1 && n <= 14 {
    Some((396 + 3 * (n - 1) / 13, 655 + (n - 1) * 194 / 13))
  } else if n >= 15 && n <= 26 {
    Some((418 + (n - 15) * 170 / 11, 875 - (n - 15) * 4 / 11))
  } else if n >= 27 && n <= 40 {
    Some((613 + (40 - n) * 5 / 13, 649 + (40 - n) * 194 / 13))
  } else {
    None
  }
}
