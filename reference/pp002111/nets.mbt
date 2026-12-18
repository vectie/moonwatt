///|
/// A numbered package terminal, local photo contact, or unresolved role.
/// Roles never get a pin number. A site may be a search area for a test.
#derive(Eq, Debug, ToJson)
pub(all) struct End {
  owner : String
  pin : String
  signal : String
  kind : String
  site : (Int32, Int32)?
}

///|
/// A single conditional node. Series components always have different
/// endpoints on opposite sides. No inference is transitive across cases.
#derive(Eq, Debug, ToJson)
pub(all) struct Candidate {
  id : String
  group : String
  ends : Array[End]
  basis : String
  check : String
  refs : Array[String]
}

///|
fn ball(id : String, number : String) -> End {
  let pin = terminal(id, number).unwrap()
  { owner: id, pin: number, signal: pin.signal, kind: "package", site: None, }
}

///|
fn role(id : String, signal : String) -> End {
  { owner: id, pin: "", signal, kind: "unlocated", site: None, }
}

///|
fn site(id : String, signal : String, xy : (Int32, Int32)) -> End {
  { owner: id, pin: "", signal, kind: "search area", site: Some(xy), }
}

///|
fn contacts(id : String) -> Array[End] {
  pads(part(id).unwrap()).map(p => {
    owner: id,
    pin: p.id,
    signal: "Unassigned",
    kind: "photo",
    site: Some((p.x, p.y)),
  })
}

///|
fn build_nets() -> Array[Candidate] {
  let nets : Array[Candidate] = []
  fn node(
    id : String,
    group : String,
    ends : Array[End],
    basis : String,
    check : String,
    refs : Array[String],
  ) {
    nets.push({ id, group, ends, basis, check, refs, })
  }
  fn rail(
    id : String,
    name : String,
    pins : Array[String],
    extra : Array[End],
    basis : String,
  ) {
    node(
      id + "." + name,
      "Rail",
      [..pins.map(n => ball(id, n)), ..extra],
      basis,
      "Compare individual breakout points on an unpowered sample. Check for beads and split planes before combining domains.",
      pinout(id).unwrap().refs,
    )
  }
  rail(
    "U5",
    "CORE",
    ["21", "50"],
    [role("?FB_PLL", "core side"), role("?FB_USB", "core side")],
    "Internal 1.2 V regulator in the LAN9500A example. Two separate ferrite branches feed pins 10 and 17. PWR_SEL describes USB power policy.",
  )
  for (n, bead) in [("10", "?FB_PLL"), ("17", "?FB_USB")] {
    rail(
      "U5",
      terminal("U5", n).unwrap().signal,
      [n],
      [role(bead, "PLL side")],
      "Microchip specifies a dedicated ferrite from U5.CORE. A low DC reading can cross the ferrite. The fitted part is unidentified.",
    )
  }
  rail(
    "U5",
    "VDD33A",
    ["4", "9", "15"],
    [role("?FB_ANA", "analog side")],
    "The reference analog supply is filtered from the 3.3 V source. Internal PHY termination resistors would return here.",
  )
  for n in ["2", "3", "5", "6"] {
    let signal = terminal("U5", n).unwrap().signal
    node(
      "U5." + signal,
      "Ethernet",
      [ball("U5", n), role("?PHY", signal + " path?")],
      "Internal PHY hypothesis only. Look for a separate 49.9 Ω termination to VDD33A on this leg. External PHY mode would change the circuit.",
      "Check PHY_SEL at pin 34 and follow the four legs separately. Check for magnetics and pair swapping before naming a cable.",
      ["lan", "lan-check", "evb"],
    )
  }
  for
    (id, names) in [
      (
        "U1",
        [
          "VCCINT", "VCCAUX", "VCCBRAM", "VCCO_0", "VCCO_12", "VCCO_13", "VCCO_14",
          "VCCO_15", "VCCO_16", "VCCO_33", "VCCO_34", "VCCO_35", "MGTAVCC_G10", "MGTAVCC_G11",
          "MGTAVTT_G10", "MGTAVTT_G11", "GND",
        ],
      ),
      ("U4", ["VDD", "VSS"]),
      ("U6", ["VCC", "VCCQ", "VSS"]),
      ("U3", ["VDD1", "VDD2", "VDDQ", "VSS"]),
      ("U7", ["VDD1", "VDD2", "VDDQ", "VSS"]),
    ] {
    for name in names {
      let pins = pinout(id).unwrap().terminals
        .filter(t => t.signal == name)
        .map(t => t.number)
      let extra = if id == "U4" && name == "VSS" {
        [role("?C_VCAP", "return")]
      } else if id == "U6" && name == "VSS" {
        [role("?C_VDDi", "return?")]
      } else {
        []
      }
      rail(
        id, name, pins, extra, "Same supply function on this device. Assume a local common node only. Voltage, source, filtering and ties to other devices remain unresolved.",
      )
    }
  }
  rail(
    "U5",
    "VDD33IO",
    ["25", "35", "48", "51", "52", "49"],
    [role("?FB_ANA", "source side?")],
    "The reference uses 3.3 V for digital I/O and TEST1. A separate ferrite feeds VDD33A.",
  )
  rail(
    "U5",
    "VSS",
    ["EP", "13", "33"],
    [role("?R_PHY", "return"), role("?R_USB", "return")],
    "TEST2, TEST3 and the exposed pad require VSS. Both bias resistors likely return here. Physical resistors unidentified.",
  )
  for (n, r) in [("8", "?R_PHY"), ("16", "?R_USB")] {
    node(
      "U5." + terminal("U5", n).unwrap().signal,
      "Bias",
      [ball("U5", n), role(r, "bias end")],
      "LAN9500A expects a separate 12 kΩ bias resistor here. Its other terminal belongs to the return candidate.",
      "Identify the resistor and both pads separately. Confirm the A revision.",
      ["lan", "evb"],
    )
  }
  for (id, n, cap) in [("U4", "22", "?C_VCAP"), ("U6", "C2", "?C_VDDi")] {
    let name = terminal(id, n).unwrap().signal
    node(
      id + "." + name,
      "Bias",
      [ball(id, n), role(cap, "bypass?")],
      "Internal regulator node. A local bypass is plausible. No external feed is assumed.",
      "Locate the bypass and check its return separately.",
      pinout(id).unwrap().refs,
    )
  }
  for (n, leg) in [("18", "A"), ("19", "B")] {
    node(
      "U5." + terminal("U5", n).unwrap().signal,
      "Clock",
      [ball("U5", n), role("X2", "leg " + leg + "?")],
      "The 25 MHz crystal example and package placement favour X2. A driven XI may leave XO unused.",
      "Check each can terminal against XI and XO. A/B are functional ends only.",
      ["lan", "evb"],
    )
  }
  for
    (n, leg, mode) in [
      ("5", "A", "HSE"),
      ("6", "B", "HSE"),
      ("3", "A", "LSE"),
      ("4", "B", "LSE"),
    ] {
    node(
      "U4." + mode + "." + leg,
      "Clock",
      [ball("U4", n), role("X1", "leg " + leg + "?")],
      "Alternative " +
      mode +
      " oscillator hypothesis. HSE and LSE are mutually exclusive assignments of X1. Can orientation unknown.",
      "Distinguish PH0/PH1 from PC14/PC15 by tracing each leg independently.",
      ["st", "st-example"],
    )
  }
  for (n, label) in [("11", "USB −?"), ("12", "USB +?")] {
    node(
      "U5." + terminal("U5", n).unwrap().signal,
      "USB",
      [ball("U5", n), role("U2", label)],
      "U2 is a plausible host by function only. PORT_SWAP can reverse the pair. The actual host and its balls are unknown.",
      "Check U5 pin 54 strapping and follow both escapes before assigning polarity.",
      ["lan", "evb"],
    )
  }
  for pkg in pinouts {
    let id = pkg.owner
    if id != "U6" && id != "U3" && id != "U7" {
      continue
    }
    for pin in pkg.terminals {
      let name = pin.signal
      if name.has_prefix("V") ||
        name is ("NC" | "DNU" | "ZQ0" | "RSTN" | "RESET_n") ||
        name.has_prefix("ODT") {
        continue
      }
      let emmc = id == "U6"
      node(
        id + "." + name,
        if emmc {
          "eMMC"
        } else {
          "LPDDR4"
        },
        [ball(id, pin.number), role("U2", name + "?")],
        if emmc {
          "H6 appears with this eMMC family on other modules. CLK, CMD and DAT0 form the minimum bus. Additional lanes and strobe depend on mode."
        } else {
          "Conditional memory interface to H6. Channel and lane names refer to the memory side only. Host mapping, rank and lane swaps are unresolved."
        },
        if emmc {
          "Trace this ball independently. Check bus width and strobe use."
        } else {
          "Check package code and follow this lane through the stack. No U3–U7 short is assumed."
        },
        [..pkg.refs, if id == "U3" { "wm231" } else { "wm232" }],
      )
    }
  }
  // SW and OUT denote distinct sides, even if the winding has low DC resistance.
  for
    (chip, coil, cap) in [
      ("U8", "L3", "P227"),
      ("U9", "L4", "P230"),
      ("U15", "L1", "P43"),
      ("U16", "L2", "P46"),
    ] {
    node(
      coil + ".SW",
      "Switch",
      [role(chip, "SW?"), role(coil, "switch end?")],
      "Repeated short IC-to-coil placement suggests a switching stage. Neither package pin nor winding orientation is known.",
      "Identify the IC and follow its switching pad. Keep the filtered side separate.",
      [],
    )
    node(
      coil + ".OUT",
      "Output",
      [role(coil, "filtered end?"), role(cap, "filter end?")],
      "The nearby ceramic bank is a possible output filter. " +
      cap +
      " represents one visible body. Its value, polarity and actual function remain open.",
      "Identify the output capacitor bank and feedback path. Low winding resistance can mask the distinction.",
      [],
    )
  }
  nets
}

///|
pub let inferred_nets : Array[Candidate] = build_nets()

///|
/// Possible ties between supplies, without unioning local nodes.
/// Use a representative pair of balls per hypothesis. The ordering is
/// chosen for inspection and never implies signal flow or a specific via.
fn tie_cases() -> Array[Candidate] {
  let ties : Array[Candidate] = [
    {
      id: "U1.CORE-BRAM",
      group: "Rail tie",
      ends: [ball("U1", "J11"), ball("U1", "N13")],
      basis: "AMD recommends a common source if VCCINT and VCCBRAM have the same operating voltage. The 0.9 V core variant needs a different BRAM supply.",
      check: "Establish speed grade and operating mode. Trace the two feeds independently before claiming a common source.",
      refs: ["amd", "ds181"],
    },
  ]
  for
    (rail, a, b) in [
      ("VDD1", "U1", "F1"),
      ("VDD2", "AB4", "A4"),
      ("VDDQ", "AA3", "B3"),
      ("VSS", "AB3", "A3"),
    ] {
    ties.push({
      id: "DRAM." + rail,
      group: "Rail tie",
      ends: [ball("U3", a), ball("U7", b)],
      basis: "Same function on opposite LPDDR4 packages. These balls nearly coincide with both A1 marks assumed lower left. Separate channels may still use isolated or filtered supplies.",
      check: "Confirm both devices, voltage domains and A1 marks. Compare the two local planes independently. Registration cannot establish a via.",
      refs: ["hyn", "code", "dram"],
    })
  }
  for
    (a, x, b, y) in [
      ("U1", "A26", "U4", "47"),
      ("U4", "47", "U5", "13"),
      ("U4", "47", "U6", "N2"),
      ("U1", "AA26", "U3", "A10"),
    ] {
    ties.push({
      id: a + "-" + b + ".RETURN",
      group: "Rail tie",
      ends: [ball(a, x), ball(b, y)],
      basis: "A shared logic return would support non-isolated signalling. These are representative ground terminals. The two local nodes remain separate.",
      check: "Check for isolation and split grounds before inferring a common return. There is no evidence for a direct routed segment.",
      refs: [..pinout(a).unwrap().refs, ..pinout(b).unwrap().refs],
    })
  }
  ties
}

///|
pub let possible_rail_ties : Array[Candidate] = tie_cases()

///|
/// Geometric checks are a separate collection, never electrical edges.
/// Search near visible joints, without naming a manufacturer pin or signal.
fn connector_checks() -> Array[Candidate] {
  let checks : Array[Candidate] = []
  for i, contact in contacts("J2") {
    if i < 15 {
      continue
    }
    let j = i - 15
    let tail = site(
      "J2",
      "tail " + (j + 1).to_string() + "?",
      (123 + (235 * j + 7) / 14, 886 - j / 3),
    )
    checks.push({
      id: "J2." + contact.pin,
      group: "Test pair",
      ends: [contact, tail],
      basis: "Fifteen exposed tails follow the header pitch. Test photo row B in order first. Row A or a different ordering could reach the same tails.",
      check: "Compare the selected spring and visible solder tail with the alternate row. No external signal assigned.",
      refs: [],
    })
  }
  for (id, first, last) in [("J1", 131, 164), ("J3", 369, 382)] {
    for contact in contacts(id) {
      let (x, _) = contact.site.unwrap()
      for n in first..<=last {
        let p = part("P" + n.to_string()).unwrap()
        // Only closely aligned columns within the adjacent passive bank.
        if (x - p.x).abs() > 2 {
          continue
        }
        let y = if id == "J1" { p.y - p.h / 2 } else { p.y + p.h / 2 }
        checks.push({
          id: id + "." + contact.pin,
          group: "Test pair",
          ends: [contact, site(p.id, "near end?", (p.x, y))],
          basis: "Photo columns align within two pixels in the adjacent bank. Positions are approximate. This is only a place to check.",
          check: "Inspect the actual land and both passive ends. Reject chance alignment before assigning any net.",
          refs: [],
        })
      }
    }
  }
  let pad = part("TB14").unwrap()
  checks.push({
    id: "J4.C6",
    group: "Test pair",
    ends: [contacts("J4")[5], site(pad.id, "round pad?", (pad.x, pad.y))],
    basis: "The sixth visible lead and the round pad to its left align within one pixel. A nearby test point may be unrelated.",
    check: "Inspect the recess for a visible escape and check the two sites independently.",
    refs: [],
  })
  checks
}

///|
pub let test_pairs : Array[Candidate] = connector_checks()

///|
pub fn End::position(end : End, corner : String) -> (Int32, Int32)? {
  if end.kind == "package" {
    let use_corner = if corner == "" { corners(end.owner)[0] } else { corner }
    return estimate(end.owner, end.pin, use_corner).map(pt => (pt.x, pt.y))
  }
  end.site
}

///|
pub fn End::key(end : End) -> String {
  if end.pin == "" {
    end.owner
  } else {
    end.owner + ":" + end.pin
  }
}

///|
/// One row per exposed contact or conditional package pin without a
/// proposed node. NC/DNU describe the part only, never the board.
pub fn unresolved() -> Array[End] {
  let used : Map[String, Bool] = Map([])
  for net in inferred_nets {
    for end in net.ends {
      used[end.key()] = true
    }
  }
  let result : Array[End] = []
  for pkg in pinouts {
    for t in pkg.terminals {
      if !used.contains(pkg.owner + ":" + t.number) {
        result.push(ball(pkg.owner, t.number))
      }
    }
  }
  for p in parts {
    if !pads(p).is_empty() {
      result.append(contacts(p.id))
    }
  }
  result
}
