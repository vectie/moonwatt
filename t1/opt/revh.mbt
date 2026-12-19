///|
/// Six copper layers. The two reference planes remain continuous. The
/// cutouts between supplies are drawn from the actual drop locations in
/// board coordinates (µm). Keep all plane pairs disjoint before pouring.
pub fn h_planes() -> Array[@t1.Zone] {
  let prior = d_planes()
  fn zone(net, layer, polygon) -> @t1.Zone {
    { net, layer, polygon, }
  }
  let a = "In2.Cu"
  let b = "In3.Cu"
  [
    prior[0],
    { ..prior[1], layer: "In4.Cu", },
    zone("SOM12", a, [
      (500, 71000),
      (21700, 71000),
      (21700, 112500),
      (500, 112500),
    ]),
    zone("CTRL12", a, [
      (43500, 43000),
      (81000, 43000),
      (81000, 56500),
      (93000, 56500),
      (93000, 43000),
      (109500, 43000),
      (109500, 89500),
      (105600, 89500),
      (105600, 83500),
      (96500, 83500),
      (96500, 90000),
      (92200, 90000),
      (92200, 83500),
      (72000, 83500),
      (72000, 65000),
      (60000, 65000),
      (60000, 83500),
      (43500, 83500),
    ]),
    zone("VIO", a, [
      (60500, 65500),
      (71500, 65500),
      (71500, 84600),
      (60500, 84600),
    ]),
    zone("FP33", a, [
      (59000, 500),
      (98000, 500),
      (98000, 41000),
      (91800, 41000),
      (91800, 28900),
      (86600, 28900),
      (86600, 33200),
      (84500, 33200),
      (84500, 28900),
      (59000, 28900),
    ]),
    zone("AUX5", a, [
      (36000, 500),
      (58500, 500),
      (58500, 29400),
      (84000, 29400),
      (84000, 33700),
      (87100, 33700),
      (87100, 29400),
      (91300, 29400),
      (91300, 42000),
      (92500, 42000),
      (92500, 56000),
      (81500, 56000),
      (81500, 42000),
      (36000, 42000),
    ]),
    zone("RT5", a, [
      (22200, 84000),
      (59500, 84000),
      (59500, 85100),
      (72500, 85100),
      (72500, 84000),
      (91700, 84000),
      (91700, 90500),
      (97000, 90500),
      (97000, 84000),
      (105100, 84000),
      (105100, 90000),
      (110000, 90000),
      (110000, 63000),
      (121500, 63000),
      (121500, 112500),
      (22200, 112500),
    ]),
    zone("FP10", b, [
      (55000, 500),
      (90500, 500),
      (90500, 14600),
      (85200, 14600),
      (85200, 14250),
      (82900, 14250),
      (82900, 14600),
      (81900, 14600),
      (81900, 15500),
      (83900, 15500),
      (83900, 23000),
      (79900, 27000),
      (79900, 30800),
      (73500, 30800),
      (73500, 40500),
      (55000, 40500),
    ]),
    zone("FP18", b, [
      (82100, 14800),
      (83100, 14800),
      (83100, 14450),
      (85000, 14450),
      (85000, 14800),
      (98000, 14800),
      (98000, 40500),
      (74000, 40500),
      (74000, 31300),
      (80400, 31300),
      (80400, 27200),
      (84100, 23500),
      (84100, 15300),
      (82100, 15300),
    ]),
    { ..prior[9], layer: b, },
  ]
}

///|
/// A lower bound on the change required to enlarge via lands. Only pairs
/// of immutable signal barrels and foreign SMD pads are considered.
#derive(Eq, ToJson, FromJson)
pub(all) struct WidthConflict {
  net : String
  x : Int32
  y : Int32
  pad : String
  gap_um : Int32
}

///|
pub fn fixed_conflicts(
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
  diameter : Int32,
) -> Array[WidthConflict] {
  let pairs = []
  for t in ts {
    if t.layer != "via" || !is_signal(t.net) {
      continue
    }
    for p in ps {
      let round = p.footprint == "FTG256"
      for a in p.pads {
        if a.net == t.net || a.drill != 0 {
          continue
        }
        let dx = ((t.x - a.x).abs() - (if round { 0 } else { a.w / 2 })).max(0)
        let dy = ((t.y - a.y).abs() - (if round { 0 } else { a.h / 2 })).max(0)
        let r = diameter / 2 + (if round { a.w / 2 } else { 0 })
        if dx >= r + 100 ||
          dy >= r + 100 ||
          dx * dx + dy * dy >= (r + 100) * (r + 100) {
          continue
        }
        pairs.push({
          net: t.net,
          x: t.x,
          y: t.y,
          pad: p.id + ":" + a.id,
          gap_um: (dx * dx + dy * dy).to_double().sqrt().floor().to_int() - r,
        })
      }
    }
  }
  pairs
}

///|
/// U22 only. Associate by physical intersection, including cases where
/// the original escape did not coincide with the nominal ball centre.
pub fn ball_holes(
  chip : @t1.Part,
  ts : Array[@t1.Track],
) -> Map[String, @t1.Track] {
  let result = Map([])
  guard chip.footprint == "FTG256" else { return result }
  for t in ts {
    if t.layer != "via" ||
      (t.x - chip.x).abs() > chip.w / 2 ||
      (t.y - chip.y).abs() > chip.h / 2 {
      continue
    }
    for a in chip.pads {
      let dx = t.x - a.x
      let dy = t.y - a.y
      let r = (a.w + via_drill(t.width)) / 2
      if dx.abs() < r && dy.abs() < r && dx * dx + dy * dy < r * r {
        result[a.id] = t
      }
    }
  }
  result
}

///|
/// Minimum uninterrupted vertical copper span along the FP18 branch to
/// G8. 5 µm midpoint cells over a fixed local window. Not ampacity.
pub fn fp18_sections(
  path : String,
  top~ : Int32 = 14450,
  bottom~ : Int32 = 15300,
) -> Int32 raise {
  let rows = contours(path)
  let mut worst = bottom - top
  for x in 0..<340 {
    let mut best = 0
    let mut run = 0
    for y in 0..<((bottom - top) / 5) {
      if covered(
          rows,
          (82700 + 5 * x).to_double() + 2.5,
          (top + 5 * y).to_double() + 2.5,
        ) {
        run += 5
        best = best.max(run)
      } else {
        run = 0
      }
    }
    worst = worst.min(best)
  }
  worst
}
