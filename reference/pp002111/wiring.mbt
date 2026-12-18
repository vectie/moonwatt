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
    [(596, 785), (596, 795), (545, 846)],
    "Ends near a group of round pads. No via match.",
  )
  trace(
    "F2",
    "B1",
    [(593, 821), (583, 821), (558, 846)],
    "The silkscreen interrupts the line.",
  )
  trace(
    "F3",
    "S2",
    [(152, 1117), (135, 1134), (124, 1134)],
    "Concealed by the passive bank.",
  )
  trace(
    "F3",
    "S3",
    [(159, 1118), (143, 1134)],
    "Concealed by the passive bank.",
  )
  trace(
    "F3",
    "S4",
    [(166, 1118), (150, 1134)],
    "Concealed by the passive bank.",
  )
  trace(
    "F3",
    "S5",
    [(173, 1118), (157, 1134)],
    "Concealed by the passive bank.",
  )
  trace(
    "F3",
    "S9",
    [(200, 1118), (200, 1132), (204, 1136), (204, 1181), (194, 1191)],
    "Near a test pad. Endpoint unclear.",
  )
  trace(
    "F3",
    "S10",
    [(207, 1118), (207, 1128), (214, 1135), (214, 1178), (261, 1225)],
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
pub fn manifest() -> Json {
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
    "verified_nets": [],
  }
}
