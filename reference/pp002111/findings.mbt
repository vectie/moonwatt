///|
/// A testable interpretation of one observed pair in the context of its
/// controls. These IDs are questions to ask next, never graph endpoints.
#derive(Eq, Debug, ToJson)
pub(all) struct Finding {
  text : String
  next : Array[String]
}

///|
let fillet_roles : Map[String, (String, Array[String])] = {
  let roles : Map[String, (String, Array[String])] = Map([])
  for g in signal_groups {
    for n in g.numbers {
      let id = signal_fillet(g.chip, n)
      let role = g.chip +
        " " +
        corners(g.chip)[0] +
        " pin " +
        n +
        " · " +
        terminal(g.chip, n).unwrap().signal +
        "?"
      // Adjacent dots on signal pins are possible escapes, never required
      // continuity. Only use the package role as a name in manual comparisons.
      roles[id] = (role, [])
    }
  }
  for
    (name, checks) in [
      ("U5 NW core?", ["V01"]),
      ("U5 NW analog?", ["V04", "V05"]),
      ("U5 NW digital?", ["V06", "V07"]),
      ("U5 NW return?", ["V09"]),
      ("U4 SE return?", ["V10", "V11"]),
      ("U4 SE supply?", ["V12", "V13"]),
    ] {
    for key in checks {
      let pair = probe_pair(key).unwrap()
      roles[pair.a] = (name, checks)
      roles[pair.b] = (name, checks)
    }
  }
  roles
}

///|
fn interpret(p : ProbePair, states : Map[String, String]) -> Finding {
  let id = p.id
  fn status(key : String) -> String {
    states.get(key).unwrap_or("")
  }
  fn low(key : String) -> Bool {
    status(key) == "Low Ω"
  }
  fn higher(key : String) -> Bool {
    status(key) is ("OL both ways" | "Above band")
  }
  fn result(text : String, group : Array[String]) -> Finding {
    let next = group.filter(k => k != id && !low(k) && !higher(k))
    { text, next, }
  }
  let repeat = if p.area == "Custom" { [] } else { [id] }
  if status(id) == "One way" {
    return {
      text: "Record the other direction before comparing paths.",
      next: repeat,
    }
  }
  if status(id) == "Recheck" {
    return {
      text: "The two directions disagree or a reading falls below the lead band. Recheck contact and the lead reference.",
      next: repeat,
    }
  }
  let direct = if low(id) {
    "Both readings are within the lead band."
  } else {
    "A direct low path is less likely. Recheck contact and any series parts."
  }
  let west = ["H01", "H08", "H02", "H03"]
  let east = ["H04", "H05", "H07", "H06"]
  if west.contains(id) || east.contains(id) {
    let is_west = west.contains(id)
    let order = if is_west { west } else { east }
    let target = order[0]
    let ctrl = order[1]
    let edge = if is_west { "west" } else { "east" }
    let clue = if higher(target) {
      target + " weakens the opposed-pad match."
    } else if !low(target) {
      "Check " + target + " across the two faces first."
    } else if low(ctrl) || (!is_west && low("H07")) {
      "A nearby control also reads low. A common return could explain this match."
    } else if higher(ctrl) {
      target +
      " reads low while " +
      ctrl +
      " does not. Prioritize this " +
      edge +
      " escape."
    } else {
      target +
      " reads low. Compare " +
      ctrl +
      " before relying on the alignment."
    }
    return result(
      "H6 " + edge + " · " + clue + " No barrel or ball identified.",
      order,
    )
  }
  if id.has_prefix("HX") || id is ("U11" | "U12") {
    let group = [
      "U11", "U12", "HX1", "HX2", "HX3", "HX4", "HX5", "HX6", "HX7", "HX8",
    ]
    let anchor = if id == "U11" || p.a == "LAN.1" { "U11" } else { "U12" }
    let source = probe_pair(anchor).unwrap()
    let hits = probe_pairs.filter(q => {
      q.a == source.b && q.id.has_prefix("HX") && low(q.id)
    })
    let desc = if higher(anchor) {
      anchor + " weakens the local U5 escape. Recheck the adjacent fillet."
    } else if !low(anchor) {
      "Check " + anchor + " at U5 before interpreting the H6 dots."
    } else if hits.length() == 0 {
      "Local U5 escape supported. No low path to a tested H6 dot yet."
    } else if hits.length() > 1 ||
      hits.any(h => probe_pairs.any(q => q.b == h.b && q.a != h.a && low(q.id))) {
      "Several low paths overlap. Check for a shared node before assigning either lane."
    } else {
      source.a +
      " via " +
      source.b +
      " to " +
      hits[0].b +
      " is a possible northwest escape. Check the other lane and crossed order."
    }
    return result(
      desc + " U5 assumes NW. Host, polarity and H6 ball remain open.",
      group,
    )
  }
  if p.area == "Cable" {
    let connector = p.b[:2].to_owned()
    let nearby = probe_pairs.filter(q => {
      q.area == "Cable" &&
      q.b.has_prefix(connector) &&
      (q.a == p.a || q.b == p.b)
    })
    let others = nearby.filter(q => q.id != id && low(q.id))
    let ordered = nearby.filter(q => q.a == p.a && q.id != id)
    let hits = ordered.filter(q => low(q.id))
    let clues = if low(id) && !others.is_empty() {
      "Multiple low paths share a source or contact. Compare " +
      others.map(q => q.id).join(", ") +
      "."
    } else if low(id) && ordered.all(q => higher(q.id)) {
      p.b +
      " is the only contact in this window reading low to " +
      p.a +
      ". Check competing sources and the tail."
    } else if low(id) {
      p.a +
      " ↔ " +
      p.b +
      " is a candidate escape. Check the neighbouring contacts and competing source pins."
    } else if !hits.is_empty() {
      "Deprioritize this contact. Compare " +
      hits.map(q => q.b).join(", ") +
      " at " +
      p.a +
      "."
    } else {
      "Deprioritize this direct path. Series parts can block DC."
    }
    let next : Array[String] = []
    if connector == "J2" {
      let n = p.b[4:].to_owned()
      next.push("J2.B" + n)
      next.push("J2.A" + n)
    }
    for q in nearby {
      next.push(q.id)
    }
    let pose = if p.a.has_prefix("U5.") { "U5 NW" } else { "U4 SE" }
    let springs = if connector == "J2" {
      let n = p.b[4:].to_owned()
      if low("J2.A" + n) && low("J2.B" + n) {
        " Both springs also read low to the same tail."
      } else if higher("J2.B" + n) {
        " The B spring to tail match is weak."
      } else {
        ""
      }
    } else {
      ""
    }
    return result(
      clues +
      springs +
      " " +
      pose +
      " only. Cable function remains conditional.",
      next,
    )
  }
  if id.has_prefix("J2.") {
    let n = id[4:].to_owned()
    let a = "J2.A" + n
    let b = "J2.B" + n
    let text = if low(a) && low(b) {
      "Both springs read low to this tail. Row order is ambiguous."
    } else if (low(a) && higher(b)) || (low(b) && higher(a)) {
      (if low(a) { a } else { b }) +
      " is the stronger match for " +
      p.b +
      ". This does not identify a cable signal."
    } else {
      direct + " Compare the opposite spring and check the tail numbering."
    }
    return result(text, [a, b])
  }
  if id is ("F01" | "F02" | "F03" | "F04" | "F08" | "F09") {
    let desc = if low("F08") ||
      ((low("F01") || low("F02")) && (low("F03") || low("F04"))) {
      "The two diagonals are ambiguous. Recheck TB4 and TB5 for a shared path."
    } else if low("F01") && low("F02") && higher("F03") && higher("F04") {
      "The readings favor A1 to TB4 and A2 to TB5."
    } else if higher("F01") && higher("F02") && low("F03") && low("F04") {
      "The crossed order fits better. Check A1 to TB5 and A2 to TB4."
    } else {
      direct + " Test both orders at the upper F2 lands."
    }
    return result(desc, ["F08", "F01", "F02", "F03", "F04", "F09"])
  }
  if p.area == "Power" {
    if id.has_prefix("G") || id == "V15" {
      let shared = ["G1", "G4"]
      let se = ["G2", "G3"]
      let nw = ["G5", "G6"]
      let fit = if shared.any(higher) {
        "A shared return check challenges both rotations."
      } else if se.any(low) && nw.any(low) {
        "Both sets have low paths. The two rotations are ambiguous."
      } else if shared.all(low) && se.all(low) && nw.all(higher) {
        "The F3 return pattern favors SE over NW."
      } else if shared.all(low) && nw.all(low) && se.all(higher) {
        "The F3 return pattern favors NW over SE."
      } else {
        "Compare the common return sites and both sets of rotation-specific sites."
      }
      return result(
        fit + " ACT8846 identity and ground remain hypothetical.",
        [..shared, ..se, ..nw, "V10", "V11", "V15"],
      )
    }
    if id.has_prefix("L") {
      let coil = id[:2].to_owned()
      let clue = if low(coil + "C") && low(coil + "D") {
        "Both capacitor ends read low. Recheck shared paths."
      } else {
        direct
      }
      return result(
        clue +
        " The winding can bridge the two sides at DC. Switch side and voltage are unresolved.",
        [coil + "A", coil + "C", coil + "D"],
      )
    }
    for i in 1..<=5 {
      let leg = "P" + i.to_string()
      let ret = leg + "R"
      if id == leg || id == ret {
        let hint = if low(leg) && low(ret) {
          "Both legs fit a possible F3 bypass branch. Check the two ends for a common path."
        } else {
          direct + " Check the upper escape and the lower return separately."
        }
        return result(hint + " No voltage identified.", [leg, ret, "G1", "G4"])
      }
    }
    if id.has_prefix("P") {
      return result(
        direct + " Confirm the F3 rotation before using a land function.",
        ["G1", "G4", "G2", "G3", "G5", "G6"],
      )
    }
    if id is ("V02" | "V03" | "V08") {
      return result(
        direct +
        " A ferrite may bridge distinct supplies at DC. Keep the branches separate.",
        ["V01", "V02", "V03", "V04", "V06", "V08"],
      )
    }
    let group = match id {
      "V04" | "V05" => ["V04", "V05", "V08"]
      "V06" | "V07" => ["V06", "V07", "V08"]
      "V09" | "V10" | "V11" | "V14" => ["V09", "V10", "V11", "V14", "V15"]
      "V12" | "V13" => ["V12", "V13"]
      _ => ["V01", "V02", "V03"]
    }
    let hint = if low(id) && group.all(low) {
      "The tested terminals show a consistent low path."
    } else {
      direct
    }
    return result(
      hint +
      " Compare local terminals before crossing devices. No supply voltage follows.",
      group,
    )
  }
  if p.area == "Custom" {
    let regions : Array[String] = []
    for site in [p.a, p.b] {
      let point = probe_site(site).unwrap()
      if point.projection().contains("under H6") {
        regions.push(site + " projects to " + point.projection() + ".")
      }
    }
    for (site, peer) in [(p.a, p.b), (p.b, p.a)] {
      if peer.has_prefix("J") || peer.has_prefix("H.") || peer.has_prefix("R.") {
        let roles = fillet_roles.get(site)
        if roles is Some((name, checks)) {
          let hint = if !low(id) {
            "The direct path is less likely."
          } else if checks.any(higher) {
            "A local check disagrees. Recheck the assumed orientation."
          } else if checks.length() > 0 && checks.all(low) {
            "The local checks also read low. Inspect this possible escape."
          } else {
            "Check nearby terminals before assigning a signal."
          }
          return result(
            peer +
            " compared with " +
            name +
            " " +
            regions.join(" ") +
            " " +
            hint,
            checks,
          )
        }
      }
    }
    return result(
      direct + " " + regions.join(" ") + " No hidden pin is assigned.",
      [],
    )
  }
  let related = probe_pairs
    .filter(q => {
      q.area == p.area && (q.a == p.a || q.b == p.b || q.a == p.b || q.b == p.a)
    })
    .map(q => q.id)
  let limit = match p.area {
    "Memory" =>
      "The nearby escape does not identify a covered memory or H6 ball."
    "Signals" =>
      "The package orientation and selected peripheral function still need confirmation."
    "Ports" =>
      "Only the local contact is tested. Cable order and polarity remain unknown."
    _ => "This custom pair carries no assigned signal."
  }
  result(direct + " " + limit, related)
}

///|
/// Interpret a selected measurement without recalculating every unrelated
/// finding on a keystroke in the guide.
pub fn Reading::finding(r : Reading, rows : Array[Reading]) -> Finding {
  let states = Map(rows.map(v => (v.key(), v.status())))
  states[r.key()] = r.status()
  interpret(r.pair(), states)
}

///|
/// Re-evaluate controls after every edit or removal. Each inference uses
/// measured pairs only. There is no transitive union of low readings.
pub fn findings(rows : Array[Reading]) -> Map[String, Finding] {
  let states = Map(rows.map(r => (r.key(), r.status())))
  Map(rows.map(r => (r.key(), interpret(r.pair(), states))))
}
