///|
/// A line in the mask is useful evidence even when neither end can be
/// established. A contact names the *nearby* land, never a continuity claim.
#derive(Eq, ToJson, Debug)
pub(all) struct Fragment {
  near : String
  contact : String
  points : Array[(Int32, Int32)]
  stop : String
}

///|
fn paths() -> Array[Fragment] {
  let rows : Array[Fragment] = []
  fn trace(
    near : String,
    contact : String,
    points : Array[(Int32, Int32)],
    stop : String,
  ) {
    rows.push({ near, contact, points, stop, })
  }
  // Selected well-separated lanes, from the edge of the solder mask to
  // the last readable bend. Do not extrapolate under the connector.
  for
    (id, x, bend, high, left) in [
      ("P11", 549, 929, 894, 457),
      ("P10", 541, 923, 897, 438),
      ("P9", 533, 924, 902, 439),
      ("P8", 524, 925, 907, 439),
      ("P7", 516, 924, 912, 441),
      ("P6", 508, 925, 917, 440),
      ("P5", 499, 925, 921, 445),
    ] {
    trace(
      "F1",
      id,
      [(x, 933), (x, bend), (x - bend + high, high), (left, high + 1)],
      "Contrast fades near the left bracket.",
    )
  }
  for
    (id, x, dx) in [
      ("P21", 255, 3),
      ("P24", 294, -4),
      ("P28", 346, 6),
      ("P30", 372, -7),
      ("P32", 407, 5),
      ("P34", 433, -5),
      ("P37", 472, 6),
      ("P40", 511, 4),
    ] {
    trace(
      id,
      "",
      [(x, 1256), (x + dx, 1262), (x + dx, 1270)],
      "Disappears at the FPGA edge. Ball unknown.",
    )
  }
  trace(
    "U1",
    "",
    [
      (524, 1262),
      (539, 1262),
      (546, 1269),
      (546, 1304),
      (536, 1314),
      (536, 1341),
    ],
    "Parallel edge run. Both ends obscured.",
  )
  trace(
    "U1",
    "",
    [(526, 1247), (542, 1247), (559, 1264), (559, 1337), (548, 1348)],
    "Bends around the FPGA corner. Both ends obscured.",
  )
  trace(
    "U4",
    "",
    [(441, 1011), (441, 1101), (455, 1115)],
    "Runs beside the controller and under the frame.",
  )
  trace(
    "U4",
    "",
    [(435, 1012), (435, 1105), (452, 1122)],
    "The last bend disappears beside a pad.",
  )
  trace(
    "F2",
    "A1",
    [(596, 785), (596, 792), (573, 815), (566, 822), (541, 847)],
    "Ends near a group of round pads. No via match.",
  )
  trace(
    "F2",
    "A2",
    [(603, 785), (603, 792), (580, 815), (573, 822), (557, 838), (557, 845)],
    "The bracket interrupts the second upper diagonal.",
  )
  trace(
    "F2",
    "",
    [(535, 865), (535, 891), (530, 896)],
    "Below TB4. Disappears near the frame.",
  )
  trace(
    "F2",
    "",
    [(557, 864), (557, 873), (540, 890)],
    "Below TB5. Frame blocks the continuation.",
  )
  for (land, x, tip) in [("B1", 596, 587), ("B2", 603, 595), ("B3", 610, 604)] {
    trace(
      "F2",
      land,
      [(x, 830), (x, 834), (tip, 840)],
      "Disappears above the passive row.",
    )
  }
  trace(
    "F3",
    "W10",
    [(130, 1085), (126, 1085), (114, 1097), (114, 1107)],
    "Turns above a small vertical passive.",
  )
  trace(
    "F3",
    "W11",
    [(130, 1092), (125, 1098), (125, 1109)],
    "Short run above the upper southwest dot.",
  )
  trace(
    "F3",
    "W12",
    [(135, 1103), (135, 1110), (131, 1117), (129, 1120)],
    "Interrupted near the lower southwest dot.",
  )
  trace(
    "F3",
    "S1",
    [(141, 1112), (135, 1112)],
    "Short horizontal neck by the southwest bend.",
  )
  trace(
    "F3",
    "N1",
    [(144, 1007), (142, 1003), (142, 1000)],
    "Short neck toward a small passive.",
  )
  trace(
    "F3",
    "S6",
    [(179, 1117), (179, 1120), (182, 1124)],
    "The short bend ends under the horizontal part.",
  )
  trace(
    "F3",
    "E12",
    [(237, 1098), (241, 1102), (241, 1110), (238, 1113)],
    "The white arrow interrupts the line.",
  )
  trace(
    "F3",
    "S2",
    [(152, 1117), (148, 1125), (135, 1132), (129, 1137)],
    "Concealed by the passive bank.",
  )
  trace(
    "F3",
    "S3",
    [(159, 1118), (150, 1130), (140, 1137)],
    "Concealed by the passive bank.",
  )
  trace(
    "F3",
    "S4",
    [(165, 1118), (155, 1127), (154, 1137)],
    "Concealed by the passive bank.",
  )
  trace(
    "F3",
    "S5",
    [(172, 1118), (163, 1128), (163, 1136)],
    "Concealed by the passive bank.",
  )
  trace(
    "F3",
    "S9",
    [(199, 1118), (192, 1125), (192, 1184), (189, 1190)],
    "Near a test pad. Endpoint unclear.",
  )
  trace(
    "F3",
    "S10",
    [(206, 1118), (197, 1134), (197, 1179), (214, 1179), (232, 1197)],
    "Fades at a bend beyond the land field.",
  )
  trace(
    "U6",
    "",
    [(306, 1149), (337, 1180), (451, 1180), (468, 1163)],
    "Above the passive bank. No exposed terminal.",
  )
  trace(
    "U6",
    "",
    [(301, 1154), (333, 1186), (456, 1186), (476, 1166)],
    "Parallel line. No exposed terminal.",
  )
  trace(
    "U7",
    "",
    [(194, 1480), (194, 1459), (203, 1450), (256, 1450), (316, 1390)],
    "Fades at the dense component group.",
  )
  trace(
    "U7",
    "",
    [(185, 1473), (185, 1454), (195, 1444), (249, 1444)],
    "Concealed near the memory package.",
  )
  trace(
    "F4",
    "",
    [(370, 1213), (404, 1247), (404, 1308)],
    "Left of the exposed array. No visible destination.",
  )
  trace(
    "F4",
    "",
    [(391, 1223), (412, 1244), (412, 1290)],
    "Near the same array. Neither end identified.",
  )
  // The short necks below are independent image observations. No segment
  // crosses a package edge, a face change, or a hidden break as electrical proof.
  for
    pts in [
      [(639, 1271), (645, 1277), (645, 1304), (660, 1319)],
      [(646, 1271), (653, 1278), (653, 1301), (675, 1323)],
      [(652, 1271), (659, 1278), (659, 1300), (676, 1317)],
      [(657, 1429), (657, 1434), (659, 1437)],
      [(655, 1349), (655, 1344), (660, 1339), (675, 1339)],
    ] {
    trace("U2", "", pts, "H6 edge escape. No visible package termination.")
  }
  for
    pts in [
      [(431, 1140), (426, 1145)],
      [(455, 1140), (455, 1145)],
      [(467, 1170), (461, 1176)],
      [(482, 1170), (474, 1178)],
      [(318, 1088), (318, 1109)],
      [(329, 1088), (329, 1109)],
    ] {
    trace(
      "U6", "", pts, "Short run beside the eMMC. Confirm the small round feature is bare.",
    )
  }
  trace(
    "F4",
    "",
    [(366, 1359), (385, 1359), (393, 1360)],
    "Horizontal run near the R.W dot.",
  )
  trace(
    "U7",
    "",
    [(266, 1452), (254, 1455), (192, 1455), (186, 1461), (186, 1467)],
    "Turns past the group of dots above U7.",
  )
  trace(
    "U7",
    "",
    [(291, 1437), (319, 1409), (319, 1393), (328, 1384)],
    "Part of a paired bend near TB28.",
  )
  rows
}

///|
pub let fragments : Array[Fragment] = paths()

///|
/// Block-level relationships deliberately have no pin or net fields. They
/// cannot become copper routes or simulator nodes by name matching.
#derive(Eq, ToJson, Debug)
pub(all) struct Proposal {
  a : String
  b : String
  bus : String
  support : String
  refs : Array[String]
  basis : String
  check : String
}

///|
pub let proposals : Array[Proposal] = [
  {
    a: "U2",
    b: "U6",
    bus: "eMMC",
    support: "Comparator",
    refs: ["sec", "wm231", "wm232"],
    basis: "Two different H6 assemblies also carry KLMAG1JETD storage. This supports a host candidate only.",
    check: "Start with U6 M6, M5 and A3. Identify their far ends before extending the bus.",
  },
  {
    a: "U2",
    b: "U3",
    bus: "DRAM",
    support: "Comparator",
    refs: ["hyn", "wm231"],
    basis: "The HR-series pinout fits the marking and body. A different H6 assembly uses the same SK hynix family.",
    check: "Trace each channel clock independently to a known controller ball.",
  },
  {
    a: "U2",
    b: "U7",
    bus: "LPDDR4?",
    support: "Conditional",
    refs: ["code", "dram", "wm232"],
    basis: "The back package aligns with U3. If the code is D9WRB, its memory family also appears beside H6 on PP002283.01.",
    check: "Confirm the final letter, pin-one marks and both clock destinations.",
  },
  {
    a: "U1",
    b: "U2",
    bus: "Data?",
    support: "Speculative",
    refs: ["amd"],
    basis: "The FPGA and H6 could exchange image data. The package file identifies possible I/O, with no assigned application signals.",
    check: "Obtain board constraints or a same-revision schematic. No data standard or lane count follows from the FPGA model.",
  },
  {
    a: "U4",
    b: "U2",
    bus: "Control?",
    support: "Speculative",
    refs: ["st"],
    basis: "MCU supervision is plausible. No bus or reset destination can be selected from the alternate functions.",
    check: "Trace a control signal to both devices. A header could be the actual destination.",
  },
  {
    a: "U2",
    b: "U5",
    bus: "USB?",
    support: "Speculative",
    refs: ["lan"],
    basis: "U5 has a USB upstream pair. A processor on this board is one possible host, alongside an external host.",
    check: "Trace 11 and 12 and check the swap configuration before deciding polarity.",
  },
  {
    a: "U5",
    b: "X2",
    bus: "Clock?",
    support: "Placement",
    refs: ["lan", "evb"],
    basis: "The metal can below U5 is a candidate for its required 25 MHz reference. The part type is unknown.",
    check: "Compare XI/XO under all pin-one rotations. A driven XI would leave XO open.",
  },
  {
    a: "U4",
    b: "X1",
    bus: "Clock?",
    support: "Placement",
    refs: ["st", "st-example"],
    basis: "A can beside the MCU could serve PH0/PH1. The low-speed pins or a different clock consumer are alternatives.",
    check: "Identify the frequency and pin-one corner before tracing the clock pair.",
  },
  {
    a: "U8",
    b: "L3",
    bus: "Switch?",
    support: "Placement",
    refs: [],
    basis: "One of two similar package and coil pairs in photo 2.",
    check: "Identify the regulator and switch node. Rail voltage is unknown.",
  },
  {
    a: "U9",
    b: "L4",
    bus: "Switch?",
    support: "Placement",
    refs: [],
    basis: "The repeated placement suggests a second power stage.",
    check: "Determine whether the stages share an output. No supply pin is assigned.",
  },
  {
    a: "U15",
    b: "L1",
    bus: "Switch?",
    support: "Placement",
    refs: [],
    basis: "This package is next to the 4R7 body and a capacitor cluster.",
    check: "Check the package code and continuity to the coil on an unpowered sample.",
  },
  {
    a: "U16",
    b: "L2",
    bus: "Switch?",
    support: "Placement",
    refs: [],
    basis: "A short gap separates the package and the shielded body.",
    check: "Identify the part and trace the adjacent lands.",
  },
]

///|
pub fn manifest(readings~ : Array[Reading] = []) -> Json {
  let positions = projections()
  let comparisons : Array[Json] = []
  for pt in positions {
    if pt.owner == "U3" && facing(pt) is Some(other) {
      comparisons.push({
        "assumed_a1_both_photos": pt.pin_one,
        "front_ball": pt.number,
        "projected_on_back": pt.opposite_px,
        "back_ball": other.number,
        "back_centre": [other.x, other.y],
      })
    }
  }
  let footprints = parts.map(p => {
    let data : Json = {
      "part": p,
      "local_pads": pads(p),
      "opposite_centre_px": opposite(p.back, p.x, p.y),
    }
    data
  })
  {
    "schema": "moonwatt.photo-reference.v1",
    "board": "PP002111.02",
    "scope": "T1 reference only. Local IDs. Pixel extents and heights estimated. No power pinout.",
    "frame": "Original 1080 x 2400 image pixels, origin upper left, y down. Back as photographed.",
    "geometry": "Part and pad x,y are centres. w,h are image extents. Rise is illustrative. Small regular banks use approximate spacing.",
    "confidence": "Part identities are interpretations of markings and package shapes. Fragments are mask features with no confirmed electrical connection. Contacts use local visual order.",
    "front_sha256": photo_hash(false),
    "back_sha256": photo_hash(true),
    "mounts_front_back": mounts,
    "check_opening_front_back": [opening(false), opening(true)],
    "outlines": [outline(false), outline(true)],
    "shield_frames": [shield(false), shield(true)],
    "inventory": footprints,
    "visible_fragments": fragments,
    "sources": sources,
    "package_pinouts": pinouts,
    "projection_scope": "Hypothetical terminal centres for alternate pin-one corners in the local photo. No measured contact or net. LPDDR4 assumes a horizontal long axis.",
    "estimated_positions": positions,
    "u3_u7_geometry_only": comparisons,
    "inferred_circuits": expectations,
    "pin_scope": "Package functions only, conditional on device identification. Grouped pins do not denote a single net. Peers are candidates and blank peers are unresolved.",
    "unverified_block_links": proposals,
    "wiring_scope": "Independent conditional nodes only. Empty pin means unlocated role. ? prefixes are placeholders. Local supplies are isolated per device. Geometry checks assign no signals or power.",
    "inferred_nets": inferred_nets,
    "possible_rail_ties": possible_rail_ties,
    "geometric_test_pairs": test_pairs,
    "unassigned_terminals": unresolved(),
    "reference_studies": reference_studies(),
    "probe_guide": probe_manifest(),
    "probe_readings": reading_log(readings),
    "probe_findings": findings(readings),
    "measurement_scope": "User-entered resistance observations and conditional interpretations only. No automatic net assignment.",
    "verified_nets": [],
  }
}
