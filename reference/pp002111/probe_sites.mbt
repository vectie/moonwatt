///|
/// Centre of visible metal in an original screenshot. No pad is created
/// from a package estimate, a projection, or a covered trace.
#derive(Eq, Debug, ToJson)
pub(all) struct ProbeSite {
  id : String
  back : Bool
  x : Int32
  y : Int32
  landmark : String
}

///|
fn build_sites() -> Array[ProbeSite] {
  let out : Array[ProbeSite] = []
  fn site(id : String, back : Bool, x : Int32, y : Int32, landmark : String) {
    out.push({ id, back, x, y, landmark, })
  }
  // Local names use screen directions. E and W count down, N and S
  // count to the right. The number on a package can change with rotation.
  for
    (id, x, y, label) in [
      ("H.W", 659, 1441, "Gold spot below the third passive row left of H6"),
      ("H.W2", 670, 1437, "Smaller spot immediately right of H.W"),
      ("H.E", 959, 1385, "Upper gold spot between the two cans right of H6"),
      ("H.E2", 959, 1395, "Lower spot in the same pair"),
      ("H.N1", 669, 1284, "Top round pad by the white corner of H6"),
      ("H.N2", 669, 1294, "Second pad down beside the corner"),
      ("H.N3", 665, 1307, "Third pad down beside the diagonal escape"),
      ("H.N4", 665, 1318, "Lowest dot in the four-pad column"),
      ("H.N5", 784, 1279, "Left dot of the pair below the five small passives"),
      ("H.N6", 802, 1277, "Right dot of the pair below the five small passives"),
      ("H.N7", 832, 1280, "Left gold pad below the two tan passives"),
      ("H.N8", 843, 1279, "Right gold pad below the two tan passives"),
      (
        "H.S1", 702, 1560, "Left tiny spot in the H6 to U3 gap near the white corner",
      ),
      ("H.S2", 712, 1561, "Right tiny spot in the H6 to U3 gap"),
      ("LAN.1", 762, 1124, "First gold pad down the column left of U5"),
      ("LAN.2", 762, 1134, "Second gold pad left of U5"),
      ("LAN.3", 763, 1145, "Third gold pad left of U5"),
      ("LAN.4", 762, 1155, "Fourth gold pad left of U5"),
      ("TA8", 728, 1063, "Upper gold spot by the two vertical parts left of U5"),
      ("TA9", 728, 1080, "Lower gold spot left of U5"),
      (
        "MCU.1", 459, 1100, "Gold spot left of the MCU above the small horizontal part",
      ),
      (
        "MCU.2", 457, 1122, "Upper dot below the small horizontal part left of the MCU",
      ),
      (
        "MCU.3", 457, 1132, "Lower dot below the small horizontal part left of the MCU",
      ),
      (
        "MCU.4", 481, 1180, "Upper dot immediately below the leftmost south pin of U4",
      ),
      ("MCU.5", 482, 1189, "Lower dot beneath the southwest corner of U4"),
      ("MCU.6", 569, 1189, "Gold dot under the right end of the south pin row"),
    ] {
    site(id, false, x, y, label)
  }
  for
    (id, x, y, label) in [
      (
        "R.W", 397, 1360, "Single round pad left of the lowest passives beside F4",
      ),
      (
        "R.E", 101, 1303, "Large pad against the left shield, below the six small dots",
      ),
      ("R.E2", 113, 1319, "Larger lower pad down and right of R.E"),
      ("R.E3", 127, 1308, "Bottom right dot in the six-dot group"),
      (
        "R.S1", 162, 1460, "First of three light spots above the left corner of U7",
      ),
      ("R.S2", 169, 1459, "Middle spot above U7"),
      (
        "R.S3", 175, 1459, "Rightmost spot in the short horizontal group above U7",
      ),
      ("R.S4", 195, 1459, "First spot in the diagonal group to the right"),
      ("R.S5", 201, 1463, "Middle spot of the diagonal group"),
      ("R.S6", 205, 1468, "Last spot of the diagonal group"),
      ("EM.1", 423, 1149, "Round spot under U6 at the short diagonal escape"),
      ("EM.2", 455, 1149, "Round spot under the short vertical escape from U6"),
      ("EM.3", 466, 1165, "Left dot below the two small U6 passives"),
      ("EM.4", 477, 1165, "Right dot below the same passives"),
      ("EM.5", 319, 1114, "Left tiny ring beside the lower left of U6"),
      ("EM.6", 329, 1114, "Right tiny ring beside the lower left of U6"),
      ("TB3", 514, 856, "First large disc left of F2, above the plus mark"),
      ("TB4", 535, 855, "Middle large disc left of F2"),
      ("TB5", 557, 854, "Third large disc left of F2"),
      ("TB13", 946, 944, "Pad above the small part in the J4 recess"),
      ("TB14", 946, 1009, "Gold disc level with lead six in the J4 recess"),
      ("TB16", 100, 1166, "Large disc below the leftmost F3 capacitor"),
      ("TB17", 138, 1175, "Second large disc below the F3 row"),
      ("TB18", 189, 1198, "Disc below the first long south escape from F3"),
      (
        "TB19", 238, 1151, "Disc to the left of the stacked capacitors below U29",
      ),
      ("TB20", 243, 1184, "Left disc in the row of three below U29"),
      ("TB21", 269, 1184, "Middle disc in the row of three below U29"),
      ("TB22", 294, 1184, "Right disc in the row of three below U29"),
      ("TB23", 341, 1154, "Large disc below U6 next to its white triangle"),
      (
        "TB24", 358, 1352, "Large round pad beside the dense rear bank opposite H6",
      ),
      ("TB28", 272, 1448, "Round pad on the bend above U7"),
      ("PM.1", 127, 1115, "Upper small disc near the southwest corner of F3"),
      ("PM.5", 139, 1120, "Small round spot directly below F3 S1"),
      (
        "PM.6", 112, 1113, "Upper fillet of the tiny vertical part just west of the two dots by F3",
      ),
      ("PM.2", 127, 1126, "Lower small disc next to PM.1"),
      ("PM.3", 244, 1039, "Small disc just east of F3 E3"),
      ("PM.4", 236, 1126, "Small disc southeast of F3 beside a horizontal part"),
    ] {
    site(id, true, x, y, label)
  }
  // Peak centres sampled from exposed solder. Keep them independent of
  // the approximate body-based projections used for hidden terminals.
  for
    i, y in [
      1040, 1049, 1057, 1065, 1073, 1082, 1090, 1099, 1107, 1115, 1123, 1132, 1140,
      1148,
    ] {
    site(
      "U5.W" + (i + 1).to_string(),
      false,
      775,
      y,
      "U5 left fillet " + (i + 1).to_string() + " from top",
    )
  }
  for
    (k, x, y) in [
      ("S1", 788, 1163),
      ("S3", 804, 1163),
      ("E10", 913, 1114),
      ("S7", 838, 1163),
      ("N7", 839, 1026),
      ("N6", 831, 1026),
      ("N5", 822, 1026),
      ("N8", 848, 1026),
      ("N9", 856, 1026),
      ("S11", 872, 1163),
    ] {
    site(
      "U5." + k,
      false,
      x,
      y,
      if k == "E10" {
        "U5 right fillet 10 from top. Check for exposed metal under magnification."
      } else {
        "U5 " + k + " fillet, count from left"
      },
    )
  }
  for
    (k, x, y) in [
      ("W6", 471, 1104),
      ("W7", 471, 1112),
      ("W8", 471, 1120),
      ("W9", 471, 1129),
      ("W10", 471, 1137),
      ("S1", 485, 1168),
      ("E1", 593, 1062),
      ("N12", 575, 1046),
      ("N1", 485, 1047),
      ("N2", 493, 1047),
      ("W11", 471, 1145),
      ("W12", 471, 1153),
      ("S11", 567, 1168),
      ("S12", 576, 1168),
    ] {
    site("U4." + k, false, x, y, "U4 " + k + " fillet, count from top or left")
  }
  for
    (id, xs, y) in [
      (
        "J1",
        [
          705, 711, 718, 725, 732, 738, 745, 752, 759, 765, 772, 779, 786, 792, 799,
          806, 813, 819, 826, 833, 840, 847, 853, 860, 867, 874, 880, 887, 894, 901,
        ],
        916,
      ),
      (
        "J3",
        [
          758, 765, 772, 778, 785, 792, 798, 805, 811, 818, 825, 831, 838, 845, 851,
          859, 865, 871, 878, 884, 891, 898, 905, 911, 918,
        ],
        1662,
      ),
    ] {
    for i, x in xs {
      site(
        id + ":C" + (i + 1).to_string(),
        id == "J3",
        x,
        y,
        id +
        " visible tooth " +
        (i + 1).to_string() +
        " from left. Use a breakout if recessed.",
      )
    }
  }
  for i, y in [965, 974, 982, 991, 1000, 1008, 1017, 1025] {
    site(
      "J4:C" + (i + 1).to_string(),
      true,
      968,
      y,
      "J4 exposed solder toe " + (i + 1).to_string() + " from top",
    )
  }
  for
    i, x in [
      123, 140, 157, 174, 191, 207, 224, 241, 258, 275, 292, 308, 325, 342, 358,
    ] {
    site(
      "J2.T" + (i + 1).to_string(),
      true,
      x,
      886 - i / 3,
      "Solder tail " + (i + 1).to_string() + " below the white housing",
    )
  }
  for
    i, x in [
      110, 127, 144, 162, 179, 196, 213, 230, 248, 265, 282, 299, 317, 334, 351,
    ] {
    let n = (i + 1).to_string()
    for (row, y) in [("A", 783), ("B", 831)] {
      site(
        "J2:" + row + n,
        true,
        x + i / 4,
        y - i / 4,
        "White connector, " +
        (if row == "A" { "upper" } else { "lower" }) +
        " spring " +
        n +
        " from left. Use a mating breakout.",
      )
    }
  }
  for id in ["F1", "F2", "F3"] {
    let part = part(id).unwrap()
    for land in pads(part) {
      site(
        id + ":" + land.id,
        part.back,
        land.x,
        land.y,
        id + " exposed land · " + land.id,
      )
    }
  }
  for
    (id, x, y) in [
      ("J1.R3", 716, 947),
      ("J1.R4", 728, 947),
      ("J1.R7", 746, 947),
      ("J1.R8", 751, 947),
      ("J1.R11", 770, 947),
      ("J1.R12", 779, 947),
      ("J1.R15", 797, 947),
      ("J1.R16", 807, 947),
      ("J1.R19", 826, 947),
      ("J1.R22", 846, 947),
      ("J1.R25", 866, 947),
      ("J1.R28", 886, 947),
      ("J3.R13", 836, 1595),
      ("J3.R16", 857, 1595),
      ("J3.R19", 879, 1595),
      ("J3.R22", 900, 1595),
      ("J3.R25", 920, 1595),
      ("F2.R1", 591, 846),
      ("F2.R2", 601, 846),
      ("F2.R3", 610, 846),
      ("F2.R4", 620, 846),
    ] {
    site(
      id,
      !id.has_prefix("J1"),
      x,
      y,
      "Nearest visible bank fillet at the marked column. Confirm metal under magnification.",
    )
  }
  for
    (id, back, x, y, label) in [
      ("J4.R1", true, 946, 974, "Upper end of the small vertical part by J4"),
      ("J4.R2", true, 946, 989, "Lower end of the same part"),
      ("J4.R3", true, 949, 1028, "Upper end of the lowest part in the recess"),
      (
        "H.WC", false, 658, 1428, "Lower fillet of the passive immediately above H.W",
      ),
      ("R.WC", true, 408, 1360, "Left fillet immediately beside R.W"),
      ("H.EC", false, 969, 1385, "Left fillet immediately right of H.E"),
      ("EM.C1", true, 412, 1152, "Right end of the short passive left of EM.1"),
      ("EM.C2", true, 465, 1151, "Left fillet of the passive above EM.3"),
      ("EM.C3", true, 477, 1151, "Left fillet of the passive above EM.4"),
      (
        "MEM.L", true, 180, 1471, "Left fillet of the upper of two parts above U7",
      ),
      ("MEM.R", true, 188, 1471, "Right fillet of that same part"),
      ("MEM.C", true, 260, 1467, "Left fillet of the tan part under TB28"),
      ("PM.N", true, 142, 998, "Lower fillet of the vertical part above F3 N1"),
      ("PM.S", true, 223, 1128, "Left fillet of the part just above TB19"),
      ("L1.N", false, 238, 1108, "Upper solder edge on the 4R7 body"),
      ("L1.S", false, 238, 1181, "Lower solder edge on the 4R7 body"),
      (
        "L1.C", false, 300, 1130, "Left fillet on the large tan part right of 4R7",
      ),
      ("L1.D", false, 321, 1130, "Right fillet on that same part"),
      ("L2.W", false, 366, 1049, "Left solder edge of L2"),
      ("L2.E", false, 420, 1049, "Right solder edge of L2"),
      ("L2.C", false, 373, 1116, "Left fillet of the upper large part below L2"),
      ("L2.D", false, 395, 1116, "Right fillet on that same part"),
      ("L3.N", true, 723, 1019, "Upper exposed strip of the left rear coil"),
      ("L3.S", true, 723, 1094, "Lower exposed strip of the left rear coil"),
      ("L3.C", true, 691, 1111, "Left fillet of the first large part below L3"),
      ("L3.D", true, 718, 1111, "Right fillet on that same part"),
      ("L4.N", true, 832, 1018, "Upper exposed strip of the right rear coil"),
      ("L4.S", true, 832, 1094, "Lower exposed strip of the right rear coil"),
      ("L4.C", true, 856, 1110, "Left fillet of the outermost part below L4"),
      ("L4.D", true, 885, 1110, "Right fillet on that same part"),
    ] {
    site(id, back, x, y, label)
  }
  for i, x in [125, 139, 152, 165, 180] {
    let k = "PM.C" + (i + 1).to_string()
    site(
      k + "N",
      true,
      x,
      1142,
      "Top fillet of F3 capacitor-like body " +
      (i + 1).to_string() +
      " from left",
    )
    site(k + "S", true, x, 1155, "Bottom fillet of the same body")
  }
  out
}

///|
pub let probe_sites : Array[ProbeSite] = build_sites()

///|
let site_index : Map[String, ProbeSite] = Map(probe_sites.map(p => (p.id, p)))

///|
pub fn probe_site(id : String) -> ProbeSite? {
  site_index.get(id)
}
