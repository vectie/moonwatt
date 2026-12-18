///|
/// Hand-digitised centres and body extents in each original image. References
/// are assigned here. Silkscreen and visible markings stay separate from IDs.
fn inventory() -> Array[Part] {
  let rows : Array[Part] = []
  fn add(
    id : String,
    back : Bool,
    kind : String,
    label : String,
    name : String,
    note : String,
    x : Int32,
    y : Int32,
    w : Int32,
    h : Int32,
    rise : Int32,
  ) {
    rows.push({ id, back, kind, label, name, note, x, y, w, h, rise, })
  }
  add(
    "U1", false, "fpga", "ARTIX 7", "Xilinx XC7A75T", "FGG676 marking. The ball grid sits under the package. No ball assignments are visible.",
    307, 1491, 438, 439, 40,
  )
  add(
    "U2", false, "processor", "H6", "H6 V100", "Exposed central die. This marking also occurs on DJI image processors. The product and firmware are unidentified.",
    810, 1415, 257, 250, 25,
  )
  add(
    "U3", false, "memory", "SK hynix", "SK hynix H9HCNNN8KUML", "The HR series matches the readable marking. The package is almost directly over U7. Channel wiring remains unresolved.",
    811, 1651, 249, 164, 17,
  )
  add(
    "U4", false, "qfn", "STM32F401", "STM32F401 MCU", "Second line appears to read 401CCU6. A paint mark obscures part of the code.",
    532, 1106, 119, 118, 16,
  )
  add(
    "U5", false, "qfn", "LAN9500A", "SMSC LAN9500A", "USB 2.0 to 10/100 Ethernet controller. Host, magnetics and connector routing unknown.",
    848, 1093, 134, 134, 16,
  )
  add(
    "U6", true, "memory", "SAMSUNG", "Samsung KLMAG1JETD-B041", "SEC 101 and B041. This part number identifies 16 GB eMMC storage. Contents unknown.",
    448, 1044, 224, 190, 17,
  )
  add(
    "U7", true, "memory", "Micron", "Micron DRAM · likely D9WRB", "The last character is faint. D9WRB would indicate 8 Gbit LPDDR4. Confirm the code before assigning a density.",
    252, 1575, 244, 166, 17,
  )
  add(
    "J1", false, "socket", "", "Fine-pitch socket", "A 30 mark is visible at the end. Mating part and contact numbering unresolved.",
    806, 897, 272, 83, 29,
  )
  add(
    "J2", true, "header", "", "White two-row connector", "Two rows of about 15 contacts. Local A and B rows run left to right in photo 2. Signal assignments unknown.",
    231, 812, 322, 103, 63,
  )
  add(
    "J3", true, "socket", "", "Lower fine-pitch socket", "A separate connector at the edge of the lower shield. No verified contact map.",
    844, 1677, 236, 79, 29,
  )
  add(
    "J4", true, "edge", "", "Side contact group", "A dark fitting projects through the shield recess. Function and mate unknown.",
    996, 995, 74, 108, 25,
  )
  add(
    "F1", false, "lands", "", "18 exposed lands", "Single row with two large side anchors. Fine fan-out is visible above the row.",
    537, 917, 214, 98, 2,
  )
  add(
    "F2", true, "lands", "", "Two rows of exposed lands", "About 30 positions per row. The lines near the left end disappear among pads and vias.",
    696, 799, 256, 69, 2,
  )
  add(
    "F3", true, "lands", "", "Exposed thermal pad", "Square centre and four rows of contacts. No package is visible. Original population unknown.",
    182, 1061, 112, 112, 2,
  )
  add(
    "F4", true, "lands", "", "Exposed pad array", "Small array between four raised bodies. Grid count approximate. No pin functions assigned.",
    470, 1326, 40, 49, 2,
  )
  add(
    "F5", true, "empty", "", "Empty outline", "Rectangular silkscreen and four lower lands. Population unknown.",
    964, 1172, 92, 120, 2,
  )
  add(
    "F6", true, "empty", "", "Edge footprint", "Two anchors and a row of lands next to J3. Original population unknown.",
    642, 1676, 116, 83, 2,
  )
  for
    (id, b, x, y, w, h, mark) in [
      ("L1", false, 237, 1145, 67, 73, "4R7"),
      ("L2", false, 390, 1055, 50, 53, ""),
      ("L3", true, 729, 1056, 77, 79, ""),
      ("L4", true, 839, 1053, 82, 78, ""),
      ("L5", true, 454, 1485, 50, 65, ""),
      ("L6", true, 451, 1609, 51, 62, ""),
    ] {
    add(
      id,
      b,
      "coil",
      mark,
      "Inductor-like package",
      if mark == "" {
        "Shape and surrounding passives suggest a power stage. Value unknown."
      } else {
        "Visible 4R7 marking. Verify inductance and current rating separately."
      },
      x,
      y,
      w,
      h,
      28,
    )
  }
  for
    (id, b, x, y, w, h, mark) in [
      ("X1", false, 657, 1111, 46, 58, ""),
      ("X2", false, 817, 1213, 47, 34, ""),
      ("X3", false, 982, 1359, 31, 43, ""),
      ("X4", false, 978, 1445, 36, 43, ""),
      ("X5", true, 650, 1423, 44, 54, "20.000"),
    ] {
    add(
      id, b, "can", mark, "Metal can · possible clock", "Package identification by appearance. Frequency and load network require confirmation.",
      x, y, w, h, 12,
    )
  }
  for
    (id, b, x, y, w, h, mark) in [
      ("U8", true, 745, 981, 55, 51, "BAFCRC"),
      ("U9", true, 853, 979, 52, 52, "BAFCRC"),
      ("U10", true, 637, 935, 45, 30, "3407"),
      ("U11", true, 597, 1079, 47, 29, "3407"),
      ("U12", true, 715, 1539, 54, 50, "APL"),
      ("U13", true, 877, 1276, 46, 27, ""),
      ("U14", false, 159, 1231, 68, 56, ""),
      ("U15", false, 246, 1074, 34, 44, ""),
      ("U16", false, 333, 1058, 44, 30, ""),
      ("U17", false, 964, 1040, 38, 43, ""),
      ("U18", false, 965, 1115, 39, 43, ""),
      ("U19", false, 963, 1219, 39, 45, ""),
      ("U20", false, 722, 1221, 42, 43, ""),
      ("U21", false, 608, 1388, 32, 20, ""),
      ("U22", false, 606, 1467, 26, 39, ""),
      ("U23", false, 606, 1524, 26, 38, ""),
      ("U24", false, 582, 1632, 45, 26, ""),
      ("U25", false, 558, 1683, 43, 36, ""),
      ("U26", false, 395, 1741, 66, 49, ""),
      ("U27", false, 579, 1746, 45, 44, ""),
      ("U28", true, 275, 1010, 36, 39, ""),
      ("U29", true, 272, 1098, 37, 32, ""),
      ("U30", true, 648, 1094, 25, 21, ""),
      ("U31", true, 654, 1027, 23, 21, ""),
    ] {
    add(
      id,
      b,
      "chip",
      mark,
      if mark == "" {
        "Unidentified package"
      } else {
        mark + " · partial marking"
      },
      "Position and package outline from the photo. Device type and pins unresolved.",
      x,
      y,
      w,
      h,
      12,
    )
  }
  for
    (id, x, y) in [
      ("B1", 447, 1267),
      ("B2", 494, 1266),
      ("B3", 446, 1381),
      ("B4", 496, 1380),
    ] {
    add(
      id, true, "block", "", "Square metal body", "Four similar bodies surround F4. Electrical role unknown.",
      x, y, 39, 46, 19,
    )
  }
  // Repeated bodies are separate selectable objects. No resistance or
  // capacitance is inferred from colour. Each run is confined to its photo.
  fn bank(
    back : Bool,
    start : Int32,
    x : Int32,
    y : Int32,
    dx : Int32,
    dy : Int32,
    count : Int32,
    w : Int32,
    h : Int32,
    kind : String,
  ) {
    for i in 0..<count {
      add(
        "P" + (start + i).to_string(),
        back,
        kind,
        "",
        "Two-terminal body",
        "Approximate package position. Type, value and net unknown.",
        x + i * dx,
        y + i * dy,
        w,
        h,
        if w.max(h) > 24 {
          12
        } else {
          6
        },
      )
    }
  }
  for (y, base) in [(1216, 1), (1244, 21)] {
    bank(false, base, 255, y, 13, 0, 10, 10, 21, "passive")
    bank(false, base + 10, 394, y, 13, 0, 10, 10, 21, "passive")
  }
  bank(false, 41, 115, 1145, 19, 0, 3, 16, 28, "ceramic")
  bank(false, 44, 150, 1099, 27, 0, 2, 21, 31, "ceramic")
  bank(false, 46, 385, 1118, 0, 20, 3, 33, 14, "ceramic")
  bank(false, 49, 346, 1129, 0, 17, 2, 26, 12, "ceramic")
  bank(false, 51, 316, 1177, 15, 0, 2, 10, 21, "passive")
  bank(false, 53, 434, 1170, 0, 0, 1, 17, 29, "ceramic")
  bank(false, 54, 716, 1027, 0, 15, 4, 19, 9, "ceramic")
  bank(false, 58, 703, 1100, 0, 14, 4, 19, 9, "passive")
  bank(false, 62, 728, 1100, 0, 14, 4, 19, 9, "passive")
  bank(false, 66, 780, 1181, 20, 0, 6, 16, 8, "passive")
  bank(false, 72, 720, 1267, 13, 0, 7, 9, 12, "passive")
  bank(false, 79, 639, 1388, 11, 0, 4, 7, 12, "passive")
  bank(false, 83, 639, 1405, 11, 0, 4, 7, 12, "passive")
  bank(false, 87, 637, 1454, 11, 0, 4, 7, 12, "passive")
  bank(false, 91, 637, 1473, 11, 0, 4, 7, 12, "passive")
  bank(false, 95, 637, 1491, 11, 0, 4, 7, 12, "passive")
  bank(false, 99, 234, 1748, 9, 0, 12, 6, 15, "passive")
  bank(false, 111, 282, 895, 0, 23, 4, 15, 15, "passive")
  bank(false, 115, 305, 895, 0, 23, 4, 15, 15, "passive")
  bank(false, 119, 326, 919, 15, 0, 6, 10, 15, "passive")
  bank(false, 125, 326, 959, 15, 0, 6, 10, 15, "passive")
  bank(false, 131, 655, 951, 9, 0, 18, 6, 10, "passive")
  bank(false, 149, 817, 950, 10, 0, 16, 7, 11, "passive")
  bank(false, 165, 659, 966, 9, 0, 17, 6, 8, "passive")
  bank(false, 182, 314, 1019, 10, 0, 8, 6, 11, "passive")
  bank(false, 190, 315, 1036, 11, 0, 4, 7, 13, "passive")
  bank(false, 194, 634, 1718, 0, 17, 3, 18, 12, "ceramic")
  bank(false, 197, 786, 1762, 16, 0, 4, 9, 15, "passive")
  bank(true, 201, 546, 1156, 14, 0, 20, 9, 21, "passive")
  bank(true, 221, 703, 911, 30, 0, 3, 24, 30, "ceramic")
  bank(true, 224, 813, 910, 31, 0, 2, 24, 30, "ceramic")
  bank(true, 226, 705, 1110, 55, 0, 2, 36, 15, "ceramic")
  bank(true, 228, 705, 1132, 55, 0, 2, 36, 15, "ceramic")
  bank(true, 230, 811, 1109, 55, 0, 2, 36, 15, "ceramic")
  bank(true, 232, 96, 960, 0, 18, 2, 26, 14, "ceramic")
  bank(true, 234, 277, 955, 0, 21, 2, 35, 14, "ceramic")
  bank(true, 236, 276, 1137, 0, 20, 2, 35, 15, "ceramic")
  bank(true, 238, 131, 1148, 14, 0, 4, 10, 17, "ceramic")
  bank(true, 242, 444, 1218, 34, 0, 3, 16, 30, "ceramic")
  bank(true, 245, 446, 1420, 48, 0, 2, 29, 18, "ceramic")
  bank(true, 247, 518, 1486, 21, 0, 2, 15, 35, "ceramic")
  bank(true, 249, 516, 1607, 19, 0, 3, 15, 35, "ceramic")
  bank(true, 252, 160, 1264, 10, 0, 15, 7, 13, "passive")
  bank(true, 267, 160, 1283, 10, 0, 9, 7, 13, "passive")
  bank(true, 276, 155, 1330, 11, 0, 5, 8, 13, "passive")
  bank(true, 281, 157, 1349, 10, 0, 9, 7, 13, "passive")
  bank(true, 290, 187, 1367, 10, 0, 6, 7, 13, "passive")
  bank(true, 296, 189, 1386, 10, 0, 8, 7, 13, "passive")
  bank(true, 304, 190, 1404, 10, 0, 6, 7, 13, "passive")
  bank(true, 310, 172, 1380, 0, 18, 3, 18, 14, "ceramic")
  bank(true, 313, 280, 1390, 0, 15, 3, 18, 12, "ceramic")
  bank(true, 316, 210, 1245, 15, 0, 6, 10, 12, "ceramic")
  bank(true, 322, 574, 852, 10, 0, 14, 5, 12, "passive")
  bank(true, 336, 777, 852, 10, 0, 3, 6, 12, "passive")
  bank(true, 339, 946, 1315, 19, 0, 4, 9, 13, "passive")
  bank(true, 343, 593, 1232, 12, 0, 5, 8, 12, "passive")
  bank(true, 348, 155, 905, 17, 0, 9, 11, 16, "passive")
  bank(true, 357, 321, 903, 15, 0, 7, 10, 15, "passive")
  bank(true, 364, 424, 885, 19, 0, 5, 13, 9, "passive")
  bank(true, 369, 829, 1599, 10, 0, 14, 7, 11, "passive")
  bank(true, 383, 390, 1496, 0, 12, 13, 8, 8, "passive")
  bank(true, 396, 444, 1543, 0, 21, 2, 17, 12, "passive")
  // Small groups around the controllers, memory and power packages. Sizes
  // describe the envelope including the two ends, in the source photograph.
  bank(false, 398, 487, 1026, 18, 0, 2, 12, 19, "ceramic")
  bank(false, 400, 746, 1013, 0, 15, 5, 10, 10, "passive")
  bank(false, 405, 746, 1092, 0, 16, 5, 10, 11, "passive")
  bank(false, 410, 940, 1011, 0, 12, 6, 10, 7, "passive")
  bank(false, 416, 939, 1094, 0, 12, 5, 10, 7, "passive")
  bank(false, 421, 938, 1174, 0, 13, 6, 10, 8, "passive")
  bank(false, 427, 691, 1207, 0, 10, 4, 12, 6, "passive")
  bank(false, 431, 718, 1180, 13, 0, 4, 9, 10, "passive")
  bank(false, 435, 652, 1166, 11, 0, 3, 7, 13, "passive")
  bank(false, 438, 485, 1190, 16, 0, 3, 10, 15, "passive")
  bank(false, 441, 544, 1182, 13, 0, 4, 8, 10, "passive")
  bank(false, 445, 316, 1093, 0, 14, 3, 15, 9, "passive")
  bank(false, 448, 288, 1056, 0, 13, 4, 12, 8, "passive")
  bank(false, 452, 185, 1053, 0, 12, 3, 10, 9, "passive")
  bank(false, 455, 260, 1026, 13, 0, 3, 8, 13, "passive")
  bank(false, 458, 170, 1143, 13, 0, 2, 9, 17, "passive")
  bank(false, 460, 641, 1517, 11, 0, 4, 7, 12, "passive")
  bank(false, 464, 641, 1536, 11, 0, 4, 7, 12, "passive")
  bank(false, 468, 641, 1555, 11, 0, 4, 7, 12, "passive")
  bank(false, 472, 567, 1444, 0, 14, 5, 12, 9, "passive")
  bank(false, 477, 566, 1528, 0, 13, 4, 12, 9, "passive")
  bank(false, 481, 563, 1592, 15, 0, 4, 10, 19, "ceramic")
  bank(false, 485, 644, 1600, 0, 17, 5, 13, 10, "passive")
  bank(false, 490, 669, 1610, 0, 14, 6, 9, 8, "passive")
  bank(false, 496, 324, 1721, 22, 0, 2, 17, 17, "ceramic")
  bank(false, 498, 451, 1720, 14, 0, 6, 9, 14, "passive")
  bank(false, 504, 466, 1750, 14, 0, 5, 9, 13, "passive")
  bank(false, 509, 985, 1303, 0, 14, 3, 13, 9, "passive")
  bank(false, 512, 994, 1389, 0, 13, 3, 14, 8, "passive")
  bank(false, 515, 984, 1486, 0, 13, 3, 12, 8, "passive")
  bank(false, 518, 947, 1651, 0, 14, 5, 10, 8, "passive")
  bank(false, 523, 717, 1748, 12, 0, 6, 8, 13, "passive")
  bank(false, 529, 858, 1747, 12, 0, 5, 8, 13, "passive")
  bank(false, 534, 326, 939, 15, 0, 6, 10, 12, "passive")
  bank(true, 540, 62, 905, 15, 0, 6, 9, 13, "passive")
  bank(true, 546, 426, 906, 15, 0, 7, 9, 11, "passive")
  bank(true, 553, 87, 996, 0, 15, 4, 11, 10, "passive")
  bank(true, 557, 245, 1038, 0, 13, 4, 10, 8, "passive")
  bank(true, 561, 269, 1056, 15, 0, 3, 10, 15, "ceramic")
  bank(true, 564, 116, 962, 13, 0, 3, 7, 13, "passive")
  bank(true, 567, 142, 991, 14, 0, 6, 9, 12, "passive")
  bank(true, 573, 400, 1154, 15, 0, 6, 10, 19, "passive")
  bank(true, 579, 583, 971, 0, 15, 4, 13, 10, "passive")
  bank(true, 583, 611, 972, 0, 16, 4, 15, 10, "passive")
  bank(true, 587, 637, 973, 0, 13, 3, 13, 9, "passive")
  bank(true, 590, 678, 954, 0, 14, 6, 13, 8, "passive")
  bank(true, 596, 682, 1040, 0, 14, 4, 10, 8, "passive")
  bank(true, 600, 794, 957, 0, 12, 5, 13, 7, "passive")
  bank(true, 605, 899, 960, 0, 12, 5, 11, 7, "passive")
  bank(true, 610, 579, 1115, 15, 0, 4, 10, 13, "passive")
  bank(true, 614, 808, 1133, 55, 0, 2, 33, 13, "ceramic")
  bank(true, 616, 145, 1299, 11, 0, 5, 7, 10, "passive")
  bank(true, 621, 212, 1306, 12, 0, 7, 8, 13, "passive")
  bank(true, 628, 225, 1326, 13, 0, 7, 8, 14, "passive")
  bank(true, 635, 303, 1348, 0, 14, 5, 12, 9, "passive")
  bank(true, 640, 121, 1262, 0, 14, 6, 12, 9, "passive")
  bank(true, 646, 438, 1298, 0, 10, 6, 10, 6, "passive")
  bank(true, 652, 502, 1298, 0, 10, 6, 10, 6, "passive")
  bank(true, 658, 408, 1513, 0, 13, 6, 11, 8, "passive")
  bank(true, 664, 488, 1493, 0, 13, 7, 11, 8, "passive")
  bank(true, 671, 569, 1565, 0, 11, 4, 11, 7, "passive")
  bank(true, 675, 610, 1389, 12, 0, 5, 8, 12, "passive")
  bank(true, 680, 695, 1391, 11, 0, 6, 7, 11, "passive")
  bank(true, 686, 699, 1465, 15, 0, 4, 10, 12, "ceramic")
  bank(true, 690, 694, 1490, 14, 0, 4, 9, 13, "passive")
  bank(true, 694, 756, 1522, 0, 11, 4, 12, 7, "passive")
  bank(true, 698, 803, 1511, 18, 0, 3, 11, 19, "ceramic")
  bank(true, 701, 882, 1241, 13, 0, 3, 9, 11, "passive")
  bank(true, 704, 874, 1301, 0, 15, 4, 13, 8, "passive")
  bank(true, 708, 790, 1236, 19, 0, 2, 15, 23, "ceramic")
  bank(true, 710, 853, 1372, 12, 0, 4, 8, 12, "passive")
  bank(true, 714, 904, 1548, 0, 13, 3, 11, 8, "passive")
  bank(true, 717, 989, 1450, 0, 15, 6, 11, 10, "passive")
  bank(true, 723, 727, 1598, 14, 0, 5, 8, 15, "passive")
  for
    (b, pts) in [
      (
        false,
        [
          (231, 933),
          (139, 1187),
          (105, 1262),
          (218, 1260),
          (232, 1260),
          (671, 1028),
          (671, 1042),
          (727, 1064),
          (727, 1081),
          (690, 1189),
          (668, 1285),
          (666, 1305),
          (665, 1319),
          (851, 1279),
          (941, 1280),
          (954, 1245),
          (865, 1234),
        ],
      ),
      (
        true,
        [
          (61, 876),
          (76, 876),
          (514, 856),
          (535, 855),
          (557, 854),
          (713, 852),
          (735, 852),
          (757, 852),
          (812, 852),
          (833, 851),
          (855, 851),
          (878, 851),
          (946, 945),
          (946, 1009),
          (320, 1005),
          (100, 1167),
          (138, 1174),
          (189, 1198),
          (237, 1151),
          (246, 1184),
          (269, 1184),
          (294, 1184),
          (340, 1154),
          (358, 1351),
          (426, 1229),
          (535, 1235),
          (539, 1422),
          (273, 1447),
          (861, 1162),
          (825, 1227),
          (855, 1479),
          (873, 1479),
          (841, 1547),
          (864, 1534),
        ],
      ),
    ] {
    for i, pt in pts {
      let d = if b { 12 } else { 8 }
      add(
        (if b { "TB" } else { "TA" }) + (i + 1).to_string(),
        b,
        "dot",
        "",
        "Exposed circular pad",
        "Local inspection point. Plating, net and intended use unknown.",
        pt.0,
        pt.1,
        d,
        d,
        1,
      )
    }
  }
  rows
}

///|
pub let parts : Array[Part] = inventory()

///|
let index : Map[String, Part] = Map(parts.map(p => (p.id, p)))

///|
pub fn part(id : String) -> Part? {
  index.get(id)
}
