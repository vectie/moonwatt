///|
/// Keep every connector, mounting hole, PHY and power stage on the D datum.
/// The two rear LQFP cells have independent locations and orientations.
#derive(Eq, ToJson, FromJson)
pub(all) struct EPlacement {
  ax : Int32
  ay : Int32
  bx : Int32
  by : Int32
  a_turns : Int32
  b_turns : Int32
}

///|
pub fn placements_e() -> Array[EPlacement] {
  let options = []
  for
    (ax, ay) in [(39300, 75750), (43700, 77550), (41100, 76750), (39300, 77550)] {
    for (bx, by) in [(95100, 63750), (95100, 65050), (94300, 63950)] {
      for (a_turns, b_turns) in [(3, 3), (3, 0)] {
        options.push({ ax, ay, bx, by, a_turns, b_turns, })
      }
    }
  }
  options
}

///|
/// Move local capacitors from the underside of each MCU to its perimeter.
/// The body and oscillator now share the same face as their bypass lands.
/// Use original pin IDs for power and ground, even on reversed passives.
fn local_cap(p : @t1.Part, i : Int32, x : Int32, y : Int32) -> @t1.Part {
  let (dx, dy, r) = [
      (-7620, -4150, 0),
      (-7700, 3750, 0),
      (3890, 7600, 3),
      (7700, -3750, 2),
      (-3750, -7600, 1),
      (1750, 7600, 3),
      (-3500, 8200, 0),
      (1750, 9550, 1),
    ][i]
  // D's shunts already have pin one on the right.
  place(p, x + dx, y + dy, turns=r)
}

///|
fn controller_cell(
  p : @t1.Part,
  anchor : @t1.Part,
  x : Int32,
  y : Int32,
  tag : String,
  turns : Int32,
) -> @t1.Part {
  let q = if p.id == "R" + tag {
    place(p, anchor.x - 1650, anchor.y - 8100)
  } else if p.id.has_prefix("C" + tag) && p.id.length() == 3 {
    local_cap(p, try! @string.parse_int(p.id[2:]), anchor.x, anchor.y)
  } else {
    p
  }
  let dx = q.x - anchor.x
  let dy = q.y - anchor.y
  let (u, v) = if turns == 3 { (dy, dx) } else { (-dx, dy) }
  let mirrored = flip(q)
  let part = place(mirrored, x + u, y + v, turns~)
  { ..part, group: if rear(q) { q.group } else { mirrored.group }, }
}

///|
pub const E_SELECTED : Int32 = 20

///|
pub fn rev_e(index~ : Int32 = E_SELECTED) -> Array[@t1.Part] {
  let t = placements_e()[index]
  let ps = rev_d()
  let a = ps.iter().find_first(p => p.id == "U20").unwrap()
  let b = ps.iter().find_first(p => p.id == "U21").unwrap()
  ps.map(p => {
    for tag in ["A", "B"] {
      let first = tag == "A"
      let chip = if first { a } else { b }
      if p.id == chip.id ||
        p.id == "Y" + tag ||
        p.id == "CY" + tag ||
        p.id == "R" + tag ||
        p.id.has_prefix("TP_" + tag + "_") ||
        (p.id.has_prefix("C" + tag) && p.id.length() <= 3) {
        return if first {
          controller_cell(p, a, t.ax, t.ay, tag, t.a_turns)
        } else {
          controller_cell(p, b, t.bx, t.by, tag, t.b_turns)
        }
      }
    }
    p
  })
}

///|
/// Names deliberately exclude CAN*_H and CAN*_L, the two bus wires.
pub fn can_control(n : String) -> Bool {
  for i in 0..<6 {
    if n == "TX\{i}" || n == "RX\{i}" || n == "STB\{i}" {
      return true
    }
  }
  false
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct DrillStats {
  ground : Int32
  supply : Int32
  signal : Int32
  can_changes : Int32
  through_smd : Int32
  small : Int32
}

///|
/// Count barrels once even when the drill passes through two pad faces.
/// Use the hole disc against rect lands or the actual FTG256 circle.
pub fn drill_stats(ps : Array[@t1.Part], ts : Array[@t1.Track]) -> DrillStats {
  let mut ground = 0
  let mut supply = 0
  let mut signal = 0
  let mut can_changes = 0
  let mut through_smd = 0
  let mut small = 0
  for t in ts {
    if t.layer != "via" {
      continue
    }
    if t.net == "GND" {
      ground += 1
    } else if is_signal(t.net) {
      signal += 1
    } else {
      supply += 1
    }
    if can_control(t.net) {
      can_changes += 1
    }
    if t.width == 350 {
      small += 1
    }
    if ps.any(p => crosses_land(t, p)) {
      through_smd += 1
    }
  }
  { ground, supply, signal, can_changes, through_smd, small, }
}

///|
/// Count the drill disc, not the larger annular ring. A barrel can
/// intersect more than one part, e.g. in the two-sided FPGA cell.
pub fn crosses_land(t : @t1.Track, p : @t1.Part) -> Bool {
  if t.layer != "via" {
    return false
  }
  let hole = via_drill(t.width) / 2
  p.pads.any(a => {
    if a.drill != 0 {
      return false
    }
    let circle = p.footprint == "FTG256"
    let r = if circle { hole + a.w / 2 } else { hole }
    let dx = ((t.x - a.x).abs() - (if circle { 0 } else { a.w / 2 })).max(0)
    let dy = ((t.y - a.y).abs() - (if circle { 0 } else { a.h / 2 })).max(0)
    dx < r && dy < r && dx * dx + dy * dy < r * r
  })
}

///|
pub fn via_drill(w : Int32) -> Int32 {
  match w {
    600 => 300
    350 => 150
    400 | 450 => 200
    _ => 250
  }
}
