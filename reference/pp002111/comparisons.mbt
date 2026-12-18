///|
/// Comparison records have no local net ID, H6 ball, or connector pin function.
#derive(Eq, Debug, ToJson)
pub(all) struct HostGroup {
  name : String
  evidence : String
  limit : String
  candidate_ids : Array[String]
  refs : Array[String]
}

///|
fn host_groups() -> Array[HostGroup] {
  let groups : Array[HostGroup] = []
  fn add(
    id : String,
    name : String,
    evidence : String,
    limit : String,
    refs : Array[String],
  ) {
    let cases = inferred_nets.filter(n => {
      n.ends[0].owner == id && n.ends.any(e => e.owner == "U2")
    })
    groups.push({
      name,
      evidence,
      limit,
      candidate_ids: cases.map(n => n.id),
      refs,
    })
  }
  add(
    "U6",
    "eMMC host",
    "WM231 and WM232 pair H6 V100 with KLMAG1JETD-B041. Check CLK, CMD and DAT0 first.",
    "Wide bus and strobe use depend on mode. K5 reset could come from another source.",
    ["wm231", "wm232", "sec"],
  )
  add(
    "U3",
    "SK hynix LPDDR4",
    "WM231 carries H6 with the same SK hynix family. A separate teardown reports another H6 and SK hynix pairing.",
    "Channel labels describe U3. Do not infer controller channel order, rank or data swaps.",
    ["wm231", "teardown", "hyn"],
  )
  add(
    "U7",
    "Possible second LPDDR4",
    "WM232 reports two D9WRB packages beside H6. Here the apparent markings indicate two different memory vendors.",
    "The last character and the host are uncertain. Do not combine U3 and U7 into a single bus.",
    ["wm232", "code", "dram"],
  )
  add(
    "U5",
    "USB host alternative",
    "LAN9500A needs an upstream USB peer. The H6 host proposal has no matching board diagram.",
    "A cable host is also possible. Check PORT_SWAP and VBUS_DET before interpreting the pair.",
    ["lan", "lan-check"],
  )
  groups
}

///|
/// All labels refer to device-side functions. No H6 package coordinate is implied.
pub let h6_groups : Array[HostGroup] = host_groups()

///|
#derive(Eq, Debug, ToJson)
pub(all) struct SignalGroup {
  name : String
  chip : String
  numbers : Array[String]
  condition : String
  refs : Array[String]
}

///|
/// Local candidate sources. The DJI development kit provides interface
/// families only, never local contact order, polarity or power assignments.
pub let signal_groups : Array[SignalGroup] = [
  {
    name: "Ethernet PHY",
    chip: "U5",
    numbers: ["2", "3", "5", "6"],
    condition: "Only if PHY_SEL (34) is low. Look for four independent terminations and a path to magnetics. A network adapter on the DJI kit does not establish Ethernet here.",
    refs: ["lan-check", "psdk"],
  },
  {
    name: "Upstream USB",
    chip: "U5",
    numbers: ["11", "12"],
    condition: "Alternative to an on-board USB host. Check PORT_SWAP (54) and VBUS_DET (20). The host could instead be H6.",
    refs: ["lan", "evb"],
  },
  {
    name: "MCU USART1",
    chip: "U4",
    numbers: ["30", "31"],
    condition: "USART1 is one firmware-dependent possibility. The DJI adapter exposes UART separately from its network port.",
    refs: ["st", "psdk"],
  },
  {
    name: "MCU USART2",
    chip: "U4",
    numbers: ["12", "13"],
    condition: "DJI uses PA2 and PA3 on an external STM32F407 board. These alternate functions also exist on the F401. The kit cannot identify this firmware or its cable.",
    refs: ["st", "psdk"],
  },
  {
    name: "MCU USB",
    chip: "U4",
    numbers: ["32", "33"],
    condition: "These are OTG FS alternate functions. There is no evidence for a common pair with U5.",
    refs: ["st"],
  },
  {
    name: "MCU debug",
    chip: "U4",
    numbers: ["34", "37"],
    condition: "SWDIO and SWCLK may instead end at test pads. A connector would also need a reference return.",
    refs: ["st"],
  },
]

///|
#derive(Eq, Debug, ToJson)
pub(all) struct Window {
  connector : String
  contacts : Array[String]
  distance : Int32
  group : String
  corner : String
}

///|
/// A geometric starting point for examining an escape region. Search
/// contiguous runs on one row, with no ordering between signals and pads.
/// Distances are in the same rectified board frame on both faces.
///
/// ```mbt check
/// test {
///   assert_eq(@pp002111.windows("Ethernet PHY", "NW").length(), 4)
/// }
/// ```
pub fn windows(group : String, corner : String) -> Array[Window] {
  guard signal_groups.filter(g => g.name == group) is [g] &&
    corners(g.chip).contains(corner) else {
    return []
  }
  let count = g.numbers.length()
  let mut sx = 0.0
  let mut sy = 0.0
  for num in g.numbers {
    let pos = estimate(g.chip, num, corner).unwrap()
    let (x, y) = board_point(part(g.chip).unwrap().back, pos.x, pos.y)
    sx += x
    sy += y
  }
  let result : Array[Window] = []
  for connector in ["J1", "J2", "J3", "J4"] {
    let owner = part(connector).unwrap()
    let lands = pads(owner)
    let mut best = 1.0e20
    let mut contacts : Array[String] = []
    for start in 0..<=(lands.length() - count) {
      let run = lands[start:start + count]
      if connector == "J2" &&
        run[0].id.has_prefix("A") &&
        run[count - 1].id.has_prefix("B") {
        continue
      }
      let mut dx = sx
      let mut dy = sy
      for p in run {
        let (x, y) = board_point(owner.back, p.x, p.y)
        dx -= x
        dy -= y
      }
      let cost = dx * dx + dy * dy
      if cost < best {
        best = cost
        contacts = run.to_owned().map(p => p.id)
      }
    }
    result.push({
      connector,
      contacts,
      distance: (best.sqrt() / count.to_double() + 0.5).to_int(),
      group,
      corner,
    })
  }
  result.sort_by((a, b) => a.distance.compare(b.distance))
  result
}

///|
#derive(Eq, Debug, ToJson)
pub(all) struct RailConstraint {
  nodes : Array[String]
  reference : String
  condition : String
  refs : Array[String]
}

///|
/// Device requirements only. No measured values or supply input pins.
pub let rail_constraints : Array[RailConstraint] = [
  {
    nodes: ["U5.CORE", "U5.VDDPLL", "U5.VDDUSBPLL"],
    reference: "1.2 V internal",
    condition: "Each PLL has its own ferrite feed from the core. No external loads assumed.",
    refs: ["lan-check", "lan"],
  },
  {
    nodes: ["U5.VDD33IO", "U5.VDD33A"],
    reference: "3.3 V",
    condition: "Digital supply and separately filtered analog branch. PWR_SEL concerns USB power policy.",
    refs: ["lan-check"],
  },
  {
    nodes: ["U4.VDD"],
    reference: "1.8–3.6 V · MCU",
    condition: "UFQFPN48 with internal reset. VDDA at pin 9 should have the same potential. Pin 22 is the regulator capacitor node.",
    refs: ["st"],
  },
  {
    nodes: ["U6.VCC"],
    reference: "2.7–3.6 V",
    condition: "Flash array. The C2 bypass node is internal.",
    refs: ["sec"],
  },
  {
    nodes: ["U6.VCCQ"],
    reference: "1.70–1.95 or 2.7–3.6 V",
    condition: "Controller I/O. Determine the mode independently of VCC.",
    refs: ["sec"],
  },
  {
    nodes: ["U3.VDD1", "U7.VDD1"],
    reference: "1.70–1.95 V",
    condition: "Conditional LPDDR4 supply. Each device remains independent.",
    refs: ["hyn", "dram"],
  },
  {
    nodes: ["U3.VDD2", "U7.VDD2"],
    reference: "1.06–1.17 V",
    condition: "LPDDR4 device range. Separate from VDDQ even if the nominal voltages match.",
    refs: ["hyn", "dram"],
  },
  {
    nodes: ["U3.VDDQ", "U7.VDDQ"],
    reference: "1.06–1.17 V if LPDDR4",
    condition: "Check both part codes and operating modes. The Micron LPDDR4X alternative permits 0.57–0.65 V. Do not assume a shared rail.",
    refs: ["hyn", "code", "dram"],
  },
  {
    nodes: ["U1.VCCINT", "U1.VCCBRAM"],
    reference: "1.0 V nominal · standard FPGA",
    condition: "Check grade. The 0.95 V option changes both rails. The 0.9 V core option keeps BRAM at 1.0 V. Compare J11 and N13 only after checking the variant.",
    refs: ["ds181"],
  },
  {
    nodes: ["U1.VCCAUX"],
    reference: "1.71–1.89 V · FPGA auxiliary",
    condition: "Identify the supply separately from the memory and I/O banks.",
    refs: ["ds181"],
  },
  {
    nodes: inferred_nets.filter(n => n.id.has_prefix("U1.VCCO_")).map(n => n.id),
    reference: "1.2–3.3 V nominal · FPGA I/O",
    condition: "Check the I/O standard and actual feed for each bank. Valid nominal choices include 1.2, 1.35, 1.5, 1.8, 2.5 and 3.3 V.",
    refs: ["ds181"],
  },
  {
    nodes: ["U1.MGTAVCC_G10", "U1.MGTAVCC_G11"],
    reference: "0.97–1.03 V · GTP analog",
    condition: "Filtered supplies if transceivers are used. Check each group independently.",
    refs: ["ds181"],
  },
  {
    nodes: ["U1.MGTAVTT_G10", "U1.MGTAVTT_G11"],
    reference: "1.17–1.23 V · GTP termination",
    condition: "Separate filtering and use conditions. The nominal voltage does not identify another 1.2 V supply as the source.",
    refs: ["ds181"],
  },
]

///|
fn reference_studies() -> Json {
  let spans : Array[Window] = []
  for g in signal_groups {
    for c in corners(g.chip) {
      spans.append(windows(g.name, c))
    }
  }
  {
    "scope": "Reference comparisons only. No local electrical edges or verified levels. Signal bundles are unordered and proximity does not predict pin function.",
    "h6_interfaces": h6_groups,
    "h6_ball_assignments": [],
    "h6_sources": ["eagle", "stencil", "wm231", "wm232", "teardown"],
    "connector_sources": signal_groups,
    "connector_windows": spans,
    "window_method": "Closest contiguous run by centroid distance in board drawing units for each orientation. No lane assignment, pin numbering or polarity. Spaced contacts and intervening returns may invalidate this model.",
    "connector_assignments": [],
    "device_rail_constraints": rail_constraints,
    "f3_hypothesis": "ACT8846QM, conditional on part and rotation. Physical marks on the four adjacent bodies have not been resolved.",
    "f3_sources": ["act", "act-size", "st", "wm231", "wm232", "teardown"],
    "f3_pin_groups": f3_groups,
    "f3_rotations": f3_fits,
  }
}
