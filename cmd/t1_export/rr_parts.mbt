///|
/// Preserve rail targets, not the absolute impedances. Replays the source
/// divider topology independently on both the logical and routed BOM.
fn rr_dividers(parts : Array[@t1.Part]) -> Array[@t1.Part] raise {
  let r = @compiler.assembly_review(parts)
  guard r.pairs.length() == 3 &&
    r.pairs.all(d => {
      d.bottom_k <= 200 &&
      d.top_k * 30 == d.bottom_k * (if d.rail == "FP18" { 60 } else { 135 })
    }) else {
    fail("Incomplete feedback pairs")
  }
  parts.map(p => {
    if r.offers.get(p.id) is Some(o) && o.action == "Pair" {
      { ..p, value: o.value, }
    } else {
      p
    }
  })
}

///|
/// Static PG0 check at powered AUX5 only. FIT selects the engineering
/// population. VIN collapse, dynamic sequencing and actual leakage need
/// scope traces before release.
fn rr_pg0(parts : Array[@t1.Part]) -> Json raise {
  let pg = parts.filter(p => p.pads.any(a => a.net == "PG0"))
  guard pg.length() == 4 &&
    pg.any(p => p.id == "TP_PG0" && p.fit == "BARE") &&
    pg.iter().find_first(p => p.id == "U30") is Some(u) &&
    u.footprint == "DRL8" &&
    u.mpn == "TPS628503DRLR" &&
    u.pads.map(a => a.net) ==
    ["AUX5", "AUX5", "AUX5", "GND", "FB0", "PG0", "SW0", "GND"] &&
    u.pads.all(a => a.w == 670 && a.h == 300) &&
    u.pads[4].x - u.pads[0].x == 1480 &&
    u.pads[1].y - u.pads[0].y == 500 &&
    pg.any(p => {
      p.id == "RP02" &&
      p.mpn == "RC0402FR-0710KL" &&
      p.footprint == "0402" &&
      p.value == "10k" &&
      p.pads.map(a => a.net) == ["AUX5", "PG0"]
    }) &&
    pg.any(p => {
      p.id == "U31" &&
      p.mpn == "TLV62569PDDCR" &&
      p.pads.map(a => a.net) == ["PG0", "GND", "SW1", "AUX5", "PG1", "FB1"]
    }) else {
    fail("AUX5/PG0 topology")
  }
  let low = 5.0 / 9.9
  let budget = (5.0 - 1.2) * 1000 / 10.1 - 0.1
  guard low < 2 && budget > 0 else { fail("PG0 pull-up") }
  {
    "sink_ma": low,
    "pullup_mw": low * 5,
    "low_margin_v": 0.4 - 0.3,
    "en_leakage_budget_ua": budget,
    "measured": false,
  }
}

///|
fn rr_parts(parts : Array[@t1.Part]) -> Array[@t1.Part] raise {
  ignore(rr_pg0(parts))
  // The model is valid for this switch, socket and pin assignment only.
  // Require the parts independently of the population transformation.
  guard parts.filter(p => p.id == "U215") is [u] &&
    u.value == "SGM2588C" &&
    u.pads.map(a => a.id) == ["1", "2", "3", "4", "5"] &&
    u.pads.map(a => a.net) ==
    ["VBUS_TYPEC0", "GND", "NetR102_1", "NetR101_2", "IO5"] &&
    parts.filter(p => p.id == "J33") is [j] &&
    j.pads.filter(a => a.net == "VBUS_TYPEC0").map(a => a.id) ==
    ["A4", "A9", "B4", "B9"] &&
    ["A1", "A12", "B1", "B12"].all(id => {
      j.pads.any(p => p.id == id && p.net == "GND")
    }) &&
    parts.any(p => {
      p.id == "R301" && p.pads.map(a => a.net) == ["IO33", "NetR101_2"]
    }) &&
    parts.any(p => {
      p.id == "R302" && p.pads.map(a => a.net) == ["NetR102_1", "IO33"]
    }) &&
    parts.any(p => {
      p.id == "R303" && p.pads.map(a => a.net) == ["TYPEC0_PWREN", "NetR101_2"]
    }) &&
    parts.any(p => {
      p.id == "P4" && p.pads.any(a => a.id == "4" && a.net == "TYPEC0_PWREN")
    }) else {
    fail("J33 switch or contact topology")
  }
  let r = @compiler.assembly_review(parts)
  guard r.fitted_tbd == 81 && r.missing.is_empty() else {
    fail("Review Q purchase list")
  }
  rr_dividers(parts).map(p => {
    if p.id == "RP02" || p.id == "U30" {
      return { ..p, fit: "FIT", }
    }
    if p.id == "U215" {
      return { ..p, mpn: "SGM2588CYN5G/TR", }
    }
    if p.fit == "FIT" && p.mpn.contains("TBD") {
      guard r.offers.get(p.id) is Some(o) &&
        o.action != "Height" &&
        o.action != "Land" &&
        o.offer.url != "" else {
        fail("Unresolved " + p.id)
      }
      return { ..p, mpn: o.offer.mpn, }
    }
    p
  })
}
