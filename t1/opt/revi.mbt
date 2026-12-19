///|
/// Expand the FP10 feed on In3 where it leaves the LP0 bank and step
/// around the FP18 feedback tap at 74.2/32.4. Keep the two rails separate.
pub fn i_planes() -> Array[@t1.Zone] {
  h_planes().map(z => {
    let polygon = []
    for pt in z.polygon {
      match (z.net, pt) {
        ("FP10", (73500, 40500)) => {
          polygon.push((73500, 33200))
          polygon.push((77300, 33200))
          polygon.push((77300, 40500))
        }
        ("FP18", (74000, 40500)) => {
          polygon.push((77800, 40500))
          polygon.push((77800, 33700))
          polygon.push((74000, 33700))
        }
        ("FP10", (x, 15500)) => polygon.push((x, 15750))
        ("FP18", (x, 15300)) => polygon.push((x, 15550))
        ("FP10", (x, 14250)) => polygon.push((x, 14100))
        ("FP18", (x, 14450)) => polygon.push((x, 14300))
        _ => polygon.push(pt)
      }
    }
    { ..z, polygon, }
  })
}

///|
/// Minimum aggregate horizontal In3 fill across the LP0 launch before
/// the inductor barrels (x 55–80, y 33.7–35.2 mm). Includes cut-outs.
/// This is a repeatable local width measurement, not the ampacity.
pub fn fp10_feed(path : String) -> Int32 raise {
  let rows = contours(path)
  let mut worst = 25000
  for j in 0..<150 {
    let y = 33705.0 + 10.0 * j.to_double()
    let mut span = 0
    for i in 0..<2500 {
      if covered(rows, 55005.0 + 10.0 * i.to_double(), y) {
        span += 10
      }
    }
    worst = worst.min(span)
  }
  worst
}

///|
/// Resolve the nine FP10 balls by the via inside the land or by its
/// direct escape, excluding the separate bypass-only and buck barrels.
#derive(Eq, ToJson, FromJson)
pub(all) struct CoreReturn {
  ball : String
  supply : @t1.Track
  ground : Transfer
}

///|
pub fn core_returns(
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
) -> Array[CoreReturn] raise {
  guard ps.iter().find_first(p => p.id == "U22") is Some(chip) else {
    fail("Missing U22")
  }
  guard chip.footprint == "FTG256" else { fail("Unexpected U22 package") }
  let holes = ball_holes(chip, ts)
  let result : Array[CoreReturn] = []
  for a in chip.pads {
    if a.net != "FP10" {
      continue
    }
    let via = match holes.get(a.id) {
      Some(t) => t
      None => {
        guard ts
          .iter()
          .find_first(t => {
            t.layer == "F.Cu" &&
            t.net == a.net &&
            (t.x - a.x).abs() <= 100 &&
            (t.y - a.y).abs() <= 100
          })
          is Some(lead) &&
          ts
          .iter()
          .find_first(t => {
            t.net == a.net && t.layer == "via" && (t.x, t.y) == (lead.u, lead.v)
          })
          is Some(v) else {
          fail("No direct supply at " + a.id)
        }
        v
      }
    }
    guard via.net == a.net && nearest_ground(via, ps, ts) is Some((gx, gy, mm)) else {
      fail("No return at " + a.id)
    }
    result.push({
      ball: a.id,
      supply: via,
      ground: { x: via.x, y: via.y, gx, gy, mm, },
    })
  }
  guard result.length() == 9 else { fail("FP10 ball map changed") }
  result
}

///|
pub fn core_max(rows : Array[CoreReturn]) -> Double {
  rows.fold(init=0.0, fn(n, r) { n.max(r.ground.mm) })
}

///|
/// Require actual refilled copper on each supply land and on the nearest
/// ground land on both reference layers. One annular contact does not
/// establish the direction or impedance of the return current.
pub fn check_core_pours(
  core : Array[CoreReturn],
  supply : String,
  top : String,
  bottom : String,
) -> Unit raise {
  let power = contours(supply)
  let ground = [contours(top), contours(bottom)]
  fn contact(rows : Map[Int32, Array[Edge]], x : Int32, y : Int32) -> Bool {
    [(150, 0), (-150, 0), (0, 150), (0, -150)].any(d => {
      covered(rows, (x + d.0).to_double(), (y + d.1).to_double())
    })
  }
  for r in core {
    guard contact(power, r.supply.x, r.supply.y) &&
      ground.all(face => contact(face, r.ground.gx, r.ground.gy)) else {
      fail("Missing refilled copper at U22." + r.ball)
    }
  }
}
