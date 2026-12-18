///|
fn add_power(rows : Array[ProbePair]) -> Unit {
  fn add(
    id : String,
    title : String,
    a : String,
    b : String,
    basis : String,
    limit : String,
    related : Array[String],
  ) {
    rows.push({ id, area: "Power", title, a, b, basis, limit, related, })
  }
  for
    (id, a, b, title, group) in [
      ("V01", "U5.S7", "U5.N7", "Core 21 and 50", "U5.CORE"),
      ("V02", "U5.S7", "U5.W10", "Core to PLL 10", "U5.VDDPLL"),
      ("V03", "U5.S7", "U5.S3", "Core to USB PLL 17", "U5.VDDUSBPLL"),
      ("V04", "U5.W4", "U5.W9", "Analog 4 and 9", "U5.VDD33A"),
      ("V05", "U5.W9", "U5.S1", "Analog 9 and 15", "U5.VDD33A"),
      ("V06", "U5.N6", "U5.S11", "Digital 51 and 25", "U5.VDD33IO"),
      ("V07", "U5.N8", "U5.N6", "TEST1 to digital 49 and 51", "U5.VDD33IO"),
      ("V08", "U5.S11", "U5.W4", "Digital to analog", "U5.VDD33A"),
      ("V09", "U5.W13", "U5.E10", "TEST2 to TEST3 return", "U5.VSS"),
    ] {
    add(
      id,
      "U5 · " + title,
      a,
      b,
      "Use the exposed fillets, counting down or from the left. Signal names require the LAN9500A with pin 1 NW.",
      "Check V01–V09 separately. A ferrite can read close to lead resistance between distinct supply domains. No voltage follows.",
      [group],
    )
  }
  for
    (id, a, b, title, group) in [
      ("V10", "U4.N2", "U4.W11", "VSS 23 and 35", "U4.VSS"),
      ("V11", "U4.W11", "U4.S11", "VSS 35 and 47", "U4.VSS"),
      ("V12", "U4.N1", "U4.W12", "VDD 24 and 36", "U4.VDD"),
      ("V13", "U4.W12", "U4.S12", "VDD 36 and 48", "U4.VDD"),
      ("V14", "U4.W11", "U5.W13", "U4 VSS to U5 TEST2", "U4.VSS"),
      ("V15", "U4.W11", "F3:centre", "U4 VSS to F3 centre", "U4.VSS"),
    ] {
    add(
      id,
      title,
      a,
      b,
      "Compare the marked fillets after checking orientation. Assumes U4 pin 1 SE and U5 pin 1 NW. F3 is unpopulated.",
      "Test V09–V13 first when comparing returns across devices. A low reading cannot establish the board input, polarity or voltage.",
      [group],
    )
  }
  for i, land in ["E10", "E3", "N5", "W3", "W10", "S8"] {
    let pose = if i < 4 { "SE" } else { "NW" }
    let pin = f3_lookup(pose, land).unwrap()
    add(
      "G" + (i + 1).to_string(),
      "F3 " + pose + " · " + pin.signal,
      "F3:centre",
      "F3:" + land,
      "If the empty site used ACT8846 with pin 1 " +
      pose +
      ", this would compare the thermal pad with " +
      pin.signal +
      ".",
      "W3 and E10 occur in both patterns. Compare E3 and N5 against W10 and S8. A mismatch challenges the part or rotation. No ground has been confirmed.",
      [],
    )
  }
  for i in 1..<=5 {
    let k = i.to_string()
    let land = "S" + (i + 1).to_string()
    let se = f3_lookup("SE", land).unwrap().signal
    let nw = f3_lookup("NW", land).unwrap().signal
    add(
      "P" + k,
      "F3 " + land + " · " + se + " or " + nw,
      "F3:" + land,
      "PM.C" + k + "N",
      "Follow the south fan-out toward the top terminal of body " +
      k +
      ". Under ACT8846, " +
      land +
      " would be " +
      se +
      " in SE and " +
      nw +
      " in NW.",
      "Check the opposite terminal separately. The mask does not reveal the final junction or the part type.",
      [],
    )
    add(
      "P" + k + "R",
      "Body " + k + " · possible return",
      "PM.C" + k + "S",
      "F3:centre",
      "Test the other terminal of the same body for a return path to the large exposed centre.",
      "Compare with P" +
      k +
      ". A common return would support a bypass network but cannot identify an output voltage.",
      [],
    )
  }
  for
    (id, a, b, why) in [
      (
        "P6", "N1", "PM.N", "A short northbound line reaches the vicinity of the vertical part.",
      ),
      (
        "P7", "S9", "TB18", "The long south escape bends beside the round disc. The exact end is obscured.",
      ),
      (
        "P8", "S10", "PM.4", "This is an adjacent control. The S10 escape continues past this dot.",
      ),
      (
        "P9", "W10", "PM.6", "The west escape turns down above the tiny vertical part. Test the upper end.",
      ),
      (
        "P10", "W11", "PM.1", "A short vertical run reaches the area of the upper disc. Compare P14.",
      ),
      (
        "P11", "E3", "PM.3", "The small disc sits at the height of E3. Compare its reading with G2.",
      ),
      (
        "P12", "E12", "PM.4", "A short diagonal exits the lower right corner. The white arrow obscures the last section.",
      ),
      (
        "P13", "S12", "PM.S", "The rightmost south land faces a small horizontal passive.",
      ),
      (
        "P14", "W12", "PM.2", "The next escape bends near the lower disc. Compare P10 and swap discs as a control.",
      ),
      (
        "P15", "S1", "PM.5", "Check the dot directly under S1. A short line also runs west toward W12.",
      ),
    ] {
    add(
      id,
      "F3 " + a + " · " + b,
      "F3:" + a,
      b,
      why,
      "ACT8846 would give " +
      f3_lookup("SE", a).unwrap().signal +
      " in SE or " +
      f3_lookup("NW", a).unwrap().signal +
      " in NW. Neither the chip nor the destination is confirmed.",
      [],
    )
  }
  for
    (coil, first, other) in [
      ("L1", "N", "S"),
      ("L2", "W", "E"),
      ("L3", "N", "S"),
      ("L4", "N", "S"),
    ] {
    let note = "A winding can read low between both ends. Check both capacitor terminals and compare with the opposite coil end. Switch side, load and voltage remain unresolved."
    add(
      coil + "A",
      coil + " · winding control",
      coil + "." + first,
      coil + "." + other,
      "Compare the two exposed solder edges of this coil-like part before interpreting a nearby bypass bank.",
      note,
      [coil + ".SW"],
    )
    for term in ["C", "D"] {
      add(
        coil + term,
        coil + " · adjacent capacitor " + term,
        coil + "." + other,
        coil + "." + term,
        "Compare the marked coil edge with one end of the nearby ceramic body. Check the other end in a separate step.",
        note,
        [coil + ".OUT"],
      )
    }
  }
}
