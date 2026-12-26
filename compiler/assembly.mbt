///|
/// Proposed purchases never change the design's netlist or population flags.
#derive(Eq, ToJson)
pub(all) struct Proposal {
  id : String
  package_name : String
  value : String
  action : String
  offer : Offer
}

///|
#derive(Eq, ToJson)
pub(all) struct Divider {
  rail : String
  upper : String
  lower : String
  top_k : Int32
  bottom_k : Int32
  nominal : Double
  low : Double
  high : Double
}

///|
pub(all) struct AssemblyReview {
  offers : Map[String, Proposal]
  pairs : Array[Divider]
  rf : String
  fitted_tbd : Int32
  dnp_tbd : Int32
  hold_specs : Int32
  missing : Array[String]
}

///|
/// The imported R_* identifiers are design references, not package codes.
/// Check the pad pitch and terminal sizes before interpreting a library alias.
fn passive_size(p : @t1.Part) -> String? {
  guard p.pads is [a, b] &&
    a.drill == 0 &&
    b.drill == 0 &&
    a.w == b.w &&
    a.h == b.h &&
    (a.x == b.x || a.y == b.y) else {
    return None
  }
  let pitch = (a.x - b.x).abs() + (a.y - b.y).abs()
  let size = match (pitch, a.w.min(a.h), a.w.max(a.h)) {
    (686, 381, 470) => "0201"
    (1016, 533, 610) | (1000, 550, 600) => "0402"
    (1574, 800, 900) => "0603"
    (2032, 1150, 1450) | (1800, 950, 1300) => "0805"
    _ => return None
  }
  if p.footprint == size ||
    (
      p.footprint == "R_" + p.id &&
      (
        p.mpn.has_suffix(":" + size + "C") ||
        p.mpn.has_suffix(":" + size + "R") ||
        (size == "0402" && p.mpn.has_suffix(" · review")) ||
        (size == "0805" && p.mpn == "1uF 16V X7R 10% low profile · review")
      )
    ) {
    Some(size)
  } else {
    None
  }
}

///|
fn value_key(value : String) -> String {
  match value {
    "4k7" => "4.7K"
    "10k" => "10K"
    "12p" | "100n" | "470n" | "1u" | "10u" | "22u" => value + "F"
    _ => if value.strip_suffix("_1%") is Some(v) { v.to_owned() } else { value }
  }
}

///|
fn needs_offer(p : @t1.Part) -> Bool {
  p.mpn == "" ||
  p.mpn.contains("TBD") ||
  p.mpn.has_suffix(" · review") ||
  ["0201", "0402", "0603", "0805"].any(size => {
    p.mpn.has_suffix(":" + size + "R") || p.mpn.has_suffix(":" + size + "C")
  })
}

///|
/// Unpolarized two-terminal components can be placed in either direction.
fn passive_between(p : @t1.Part, a : String, b : String) -> Bool {
  p.pads is [x, y] && ((x.net == a && y.net == b) || (x.net == b && y.net == a))
}

///|
fn proposal(p : @t1.Part) -> Proposal? {
  // A single resistor is never a substitute for a feedback network.
  if ["RP10", "RP11", "RP20", "RP21", "RP30", "RP31"].contains(p.id) {
    return None
  }
  let size = match p.footprint {
    "XO3225" if p.pads.map(a => a.name) == ["OE", "GND", "OUT", "VDD"] &&
      p.pads[1].net == "GND" &&
      p.pads[0].net == p.pads[3].net &&
      ["LOGIC33", "FP33"].contains(p.pads[3].net) => "XO3225"
    "XTAL3225" if p.pads.map(a => a.net) == ["XP", "GND", "XN", "GND"] =>
      "XTAL3225"
    "Coax" if p.pads.map(a => a.net) == ["RF_OUT", "GND", "GND"] => "Coax"
    _ => {
      guard passive_size(p) is Some(s) else { return None }
      s
    }
  }
  let value = value_key(p.value)
  let power12 = p.pads.any(a => ["SOM12", "CTRL12", "CTRL_IN"].contains(a.net))
  let suffix = if power12 && value == "22uF" {
    "@12"
  } else if size == "0805" &&
    value == "1uF" &&
    p.mpn == "1uF 16V X7R 10% low profile · review" {
    "@low"
  } else if size == "0805" && value == "22uF" && p.height < 1450 {
    "@low"
  } else {
    ""
  }
  guard catalog.get(size + "/" + value + suffix) is Some(offer) else {
    return None
  }
  if power12 &&
    value.has_suffix("F") &&
    !offer.rating.has_prefix("25V") &&
    !offer.rating.has_prefix("50V") {
    return None
  }
  let action = if p.id == "J6" || p.id == "LE1" {
    "RF"
  } else if size == "XO3225" ||
    size == "XTAL3225" ||
    ["CX1", "CX2"].contains(p.id) {
    "Clock"
  } else if screened_heights.get(offer.mpn) is Some(maximum) &&
    p.height < maximum {
    "Height"
  } else if p.mpn.has_suffix("R") && value.has_suffix("F") {
    "Land"
  } else {
    "Review"
  }
  Some({ id: p.id, package_name: size, value, offer, action, })
}

///|
/// Endpoint and series population evidence only. No impedance or RF inference.
fn radio_path(by_ref : Map[String, @t1.Part]) -> String {
  guard by_ref.get("U23") is Some(chip) &&
    chip.mpn == "ESP32-S3FN8" &&
    by_ref.get("J6") is Some(jack) &&
    chip.pads.any(a => a.id == "1" && a.name == "LNA_IN" && a.net == "RF_IN") &&
    jack.pads.any(a => a.id == "1" && a.net == "RF_OUT") else {
    return "Unknown"
  }
  guard by_ref.get("LM1") is Some(link) &&
    passive_between(link, "RF_IN", "RF_OUT") else {
    return "Unknown"
  }
  if [link, chip, jack].any(p => p.fit == "DNP") {
    return "Open"
  }
  if ![link, chip, jack].all(p => p.fit == "FIT" && !needs_offer(p)) ||
    link.value == "TUNE" {
    return "Unknown"
  }
  "Populated"
}

///|
/// TLV62569P, TI SLVSDG1C §6.5 and §8.2.2.2. Accept only a complete
/// pair with the same nominal ratio. kΩ arithmetic keeps products exact.
fn find_divider(
  by_ref : Map[String, @t1.Part],
  n : Int32,
  rail : String,
) -> Divider? {
  let k = n.to_string()
  let fb = "FB" + k
  guard by_ref.get("U3" + k) is Some(u) &&
    u.fit == "FIT" &&
    u.mpn == "TLV62569PDDCR" &&
    u.value == rail &&
    u.pads.any(a => a.name == "FB" && a.net == fb) &&
    by_ref.get("RP" + k + "0") is Some(a) &&
    by_ref.get("RP" + k + "1") is Some(b) &&
    passive_between(a, rail, fb) &&
    passive_between(b, "GND", fb) &&
    [a, b].all(p => {
      p.fit == "FIT" && needs_offer(p) && passive_size(p) == Some("0402")
    }) &&
    a.value == (if rail == "FP18" { "60000R" } else { "135000R" }) &&
    b.value == "30000R" else {
    return None
  }
  let original = if rail == "FP18" { 60 } else { 135 }
  let pool = [18, 36, 162].filter(v => {
    catalog.get("0402/" + v.to_string() + "000R")
    is Some({ rating: "0.1%", .. })
  })
  for top in pool {
    for bottom in pool {
      if bottom > 200 || top * 30 != bottom * original {
        continue
      }
      let ratio = top.to_double() / bottom.to_double()
      return Some({
        rail,
        upper: a.id,
        lower: b.id,
        top_k: top,
        bottom_k: bottom,
        nominal: 0.6 * (1 + ratio),
        low: 0.588 * (1 + ratio * 0.999 / 1.001),
        high: 0.612 * (1 + ratio * 1.001 / 0.999),
      })
    }
  }
  None
}

///|
/// Review a T1-U/T2 population without changing the source design. Missing
/// candidates are counted independently from DNP and hardware approval.
pub fn assembly_review(parts : Array[@t1.Part]) -> AssemblyReview {
  let by_ref = Map([])
  for p in parts {
    by_ref[p.id] = p
  }
  let offers : Map[String, Proposal] = Map([])
  let pairs = []
  for i, rail in ["FP18", "FP33", "LOGIC33"] {
    if find_divider(by_ref, i + 1, rail) is Some(pair) {
      pairs.push(pair)
      for (id, k) in [(pair.upper, pair.top_k), (pair.lower, pair.bottom_k)] {
        let value = k.to_string() + "000R"
        offers[id] = {
          id,
          package_name: "0402",
          value,
          action: "Pair",
          offer: catalog["0402/" + value],
        }
      }
    }
  }
  let mut fitted_tbd = 0
  let mut dnp_tbd = 0
  let mut hold_specs = 0
  let missing = []
  for p in parts {
    if !needs_offer(p) || p.fit == "BARE" {
      continue
    }
    if p.fit == "DNP" {
      if p.mpn.contains("TBD") {
        dnp_tbd += 1
      }
      continue
    }
    if p.mpn.contains("TBD") {
      fitted_tbd += 1
    } else if p.fit == "HOLD" {
      hold_specs += 1
    }
    if offers.contains(p.id) {
      continue
    }
    if proposal(p) is Some(o) {
      offers[p.id] = o
    } else {
      missing.push(p.id)
    }
  }
  {
    offers,
    pairs,
    rf: radio_path(by_ref),
    fitted_tbd,
    dnp_tbd,
    hold_specs,
    missing,
  }
}

///|
/// Keep the site CSV and the interactive review on the same disposition.
pub fn AssemblyReview::action(
  r : AssemblyReview,
  id : String,
  fit : String,
) -> String {
  if r.offers.get(id) is Some(o) {
    return o.action
  }
  if id == "LM1" && r.rf == "Open" && fit == "DNP" {
    return "RF SERIES OPEN"
  }
  if fit == "DNP" || fit == "BARE" {
    return "Excluded"
  }
  if r.missing.contains(id) {
    return "Unresolved"
  }
  "Original entry only"
}
