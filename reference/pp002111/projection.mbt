///|
/// Top view in the local photograph. Candidates are deliberately separate
/// from pads(): no pickable copper or continuity is created by this model.
#derive(Eq, Debug, ToJson)
pub(all) struct Estimate {
  owner : String
  number : String
  pin_one : String
  x : Int32
  y : Int32
  opposite_px : (Int32, Int32)
}

///|
pub fn corners(id : String) -> Array[String] {
  match id {
    "U3" | "U7" => ["SW", "NE"] // long side horizontal, dot tentatively lower left
    "U4" => ["SE", "SW", "NW", "NE"]
    "U5" => ["NW", "NE", "SE", "SW"]
    _ => []
  }
}

///|
fn dram_offset(
  owner : String,
  number : String,
  corner : String,
) -> (Double, Double)? {
  // A1 lower left. When the other short edge faces left, invert both axes.
  let rows = [
    "A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M", "N", "P", "R", "T",
    "U", "V", "W", "Y", "AA", "AB",
  ]
  for r, row in rows {
    if !number.has_prefix(row) {
      continue
    }
    for c in 1..<=12 {
      if row + c.to_string() == number {
        let scale = if corner == "SW" { 1.0 } else { -1.0 }
        let length = if owner == "U3" { 15.0 } else { 14.5 }
        return Some(
          (
            (r.to_double() - 10.5) * 0.65 * scale / length,
            (6.5 - c.to_double()) * 0.8 * scale / 10.0,
          ),
        )
      }
    }
  }
  None
}

///|
fn qfn_offset(
  owner : String,
  number : String,
  corner : String,
) -> (Double, Double)? {
  if number == "EP" {
    return Some((0.0, 0.0))
  }
  let n = if owner == "U4" { 12 } else { 14 }
  let size = if owner == "U4" { 7.0 } else { 8.0 }
  let turn = match corner {
    "NW" => 0
    "NE" => 1
    "SE" => 2
    _ => 3
  }
  for i in 0..<(4 * n) {
    if (i + 1).to_string() == number {
      let t = ((i % n).to_double() - (n.to_double() - 1) / 2) * 0.5 / size
      // Standard counterclockwise pin order as seen from above.
      return Some(
        match (i / n + 4 - turn) % 4 {
          0 => (-0.5, t)
          1 => (t, 0.5)
          2 => (0.5, -t)
          _ => (-t, -0.5)
        },
      )
    }
  }
  None
}

///|
pub fn estimate(owner : String, number : String, corner : String) -> Estimate? {
  guard corners(owner).contains(corner) && terminal(owner, number) is Some(_) else {
    return None
  }
  guard part(owner) is Some(body) else { return None }
  let location = if owner == "U4" || owner == "U5" {
    qfn_offset(owner, number, corner)
  } else {
    dram_offset(owner, number, corner)
  }
  guard location is Some((dx, dy)) else { return None }
  let x = (body.x.to_double() + dx * body.w.to_double() + 0.5).to_int()
  let y = (body.y.to_double() + dy * body.h.to_double() + 0.5).to_int()
  Some({
    owner,
    number,
    pin_one: corner,
    x,
    y,
    opposite_px: opposite(body.back, x, y),
  })
}

///|
/// Compare the same grid position after flipping the board. This only
/// applies to the equal-A1-corner hypothesis and the selected LPDDR4 balls.
/// No inference about signals sharing a via follows from this correspondence.
pub fn facing(pt : Estimate) -> Estimate? {
  let peer = match pt.owner {
    "U3" => "U7"
    "U7" => "U3"
    _ => return None
  }
  for
    (a, b) in [
      ("J8", "P8"),
      ("J9", "P9"),
      ("H4", "R4"),
      ("J4", "P4"),
      ("D3", "W3"),
      ("E3", "V3"),
      ("B2", "AA2"),
    ] {
    if pt.number == a {
      return estimate(peer, b, pt.pin_one)
    }
    if pt.number == b {
      return estimate(peer, a, pt.pin_one)
    }
  }
  None
}

///|
pub fn projections() -> Array[Estimate] {
  let result = []
  for pkg in pinouts {
    for corner in corners(pkg.owner) {
      for pin in pkg.terminals {
        if estimate(pkg.owner, pin.number, corner) is Some(pt) {
          result.push(pt)
        }
      }
    }
  }
  result
}
