///|
pub fn ProbeSite::face(s : ProbeSite) -> String {
  if s.back {
    "Back"
  } else {
    "Front"
  }
}

///|
/// Report a regional clue for a dot projecting onto the other side of H6.
/// Distance from a package edge does not determine a ball coordinate.
pub fn ProbeSite::projection(s : ProbeSite) -> String {
  let (x, y) = opposite(s.back, s.x, s.y)
  let side = if s.back { "Front" } else { "Back" }
  let zone = if s.back && x >= 681 && x <= 938 && y >= 1290 && y <= 1540 {
    let dx = (x - 681).min(938 - x)
    let dy = (y - 1290).min(1540 - y)
    let edge = if dx < dy {
      if x < 810 {
        "west"
      } else {
        "east"
      }
    } else if y < 1415 {
      "north"
    } else {
      "south"
    }
    " · under H6, nearest " + edge + " edge"
  } else {
    ""
  }
  "\{side} (\{x}, \{y})" + zone
}

///|
pub fn probe_options(id : String) -> Array[ProbePair] {
  probe_pairs.filter(pair => pair.related.contains(id))
}

///|
pub fn probe_limit(n : Candidate) -> String {
  if n.ends.any(e => e.owner == "U2") {
    return if n.group == "USB" {
      "Only the U5 escape is accessible. HX checks search the H6 edge. Neither the host nor its ball is known."
    } else {
      "The memory and H6 balls are hidden. The Memory checks investigate nearby escapes only. A breakout map is required to name this lane."
    }
  }
  if n.group == "Test pair" {
    return "Local geometry only. Use the guide for individually sampled metal centres."
  }
  if n.ends.any(e => e.owner is ("U1" | "U3" | "U6" | "U7")) {
    return "A BGA endpoint is covered. No specific exposed breakout was identified. Do not touch the projected ball position."
  }
  if !probe_options(n.id).is_empty() {
    return "Check the visible portion only. Confirm package orientation and any intervening components."
  }
  "No identified pair of visible endpoints for this candidate. Confirm the missing terminal or obtain board-specific routing."
}

///|
pub let probe_safety : String = "Disconnect every supply and cable. Confirm the board is discharged and at zero volts before using resistance mode. Probe bare metal only. Skip masked, recessed or ambiguous sites."

///|
fn probe_manifest() -> Json {
  let sites = probe_sites.map(s => {
    let item : Json = {
      "site": s,
      "face": s.face(),
      "opposite_px": opposite(s.back, s.x, s.y),
      "projection": s.projection(),
    }
    item
  })
  let coverage = [..inferred_nets, ..possible_rail_ties, ..test_pairs].map(n => {
    let row : Json = {
      "candidate": n.id,
      "surface_checks": probe_options(n.id).map(p => p.id),
      "limit": probe_limit(n),
    }
    row
  })
  {
    "scope": "Surface questions only. IDs refer to visible metal in original screenshots. Projections and package labels are not probe targets. No inferred or verified edges are added.",
    "safety": probe_safety,
    "sites": sites,
    "checks": probe_pairs,
    "candidate_access": coverage,
    "opposed_offsets_px": probe_pairs
    .filter(p => p.offset() is Some(_))
    .map(p => {
      let row : Json = {
        "id": p.id,
        "B_minus_projected_A": p.offset().unwrap(),
      }
      row
    }),
  }
}

///|
/// Preserve the original blank worksheet format without readings.
/// Custom pairs go after the presets. Orient the values to match the
/// displayed columns even if a pair was originally recorded backwards.
pub fn probe_sheet(readings~ : Array[Reading] = []) -> String {
  let saved = Map(readings.map(r => (r.key(), r)))
  let extra = readings
    .filter(r => probe_pair(r.key()) is None)
    .map(r => r.pair())
  let rows = [
    "check,area,question,A,face_A,x_A_px,y_A_px,landmark_A,B,face_B,x_B_px,y_B_px,landmark_B,basis,limit,related_candidates,safety,lead_ohms,reading_ohms,reverse_ohms,notes",
  ]
  if !readings.is_empty() {
    rows[0] += ",tolerance_ohms,observed_result"
  }
  for p in [..probe_pairs, ..extra] {
    let (a, b) = p.points()
    let cells = [
      p.id,
      p.area,
      p.title,
      a.id,
      a.face(),
      a.x.to_string(),
      a.y.to_string(),
      a.landmark,
      b.id,
      b.face(),
      b.x.to_string(),
      b.y.to_string(),
      b.landmark,
      p.basis,
      p.limit,
      p.related.join(" | "),
      probe_safety,
    ]
    if saved.get(p.id) is Some(entry) {
      let r = entry.orient(a.id)
      let note = if r.note.trim().get_char(0) is Some('=' | '+' | '-' | '@') {
        "'" + r.note
      } else {
        r.note
      }
      cells.append([r.lead, r.forward, r.reverse, note, r.margin, r.status()])
    } else {
      cells.append(["", "", "", ""])
      if !readings.is_empty() {
        cells.append(["", ""])
      }
    }
    rows.push(
      cells
      .map(s => "\"" + s.replace_all(old="\"", new="\"\"") + "\"")
      .join(","),
    )
  }
  rows.join("\r\n") + "\r\n"
}
