///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Transfer {
  x : Int32
  y : Int32
  gx : Int32
  gy : Int32
  mm : Double
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct LocalReturn {
  net : String
  changes : Array[Transfer]
  gap_mm : Double
  outside_mm : Double
}

///|
/// Nearest actual GND barrel, including plated connector contacts.
/// Sort by X for stable U20 / U21 pairing between revisions.
pub fn transfers(
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
  net : String,
) -> Array[Transfer] raise {
  let changes : Array[Transfer] = []
  for t in ts {
    if t.net != net || t.layer != "via" {
      continue
    }
    guard nearest_ground(t, ps, ts) is Some((gx, gy, mm)) else {
      fail("No ground for " + net)
    }
    changes.push({ x: t.x, y: t.y, gx, gy, mm, })
  }
  changes.sort_by((a, b) => a.x.compare(b.x))
  changes
}

///|
/// Sample adjacent refills every 25 µm or less. For the six local signals
/// all drilled contacts are round (J5 pins 2–5 or signal vias). Classify
/// missing copper inside their nominal clearance circles separately.
/// This subdivision does not alter the board-wide 200 µm comparison.
pub fn local_audit(
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
  top : String,
  bottom : String,
) -> Array[LocalReturn] raise {
  let gap = if ts.any(t => t.layer == "via" && t.width == 450) {
    135
  } else {
    160
  }
  let upper = contours(top)
  let lower = contours(bottom)
  let rows : Array[LocalReturn] = []
  for net in local_returns() {
    let changes = transfers(ps, ts, net)
    // Ground copper must reach the annulus on both adjacent planes.
    // Test within the 0.10–0.20 mm land ring, away from the drill.
    for z in changes {
      for face in [upper, lower] {
        guard [(150, 0), (-150, 0), (0, 150), (0, -150)].any(d => {
          covered(face, (z.gx + d.0).to_double(), (z.gy + d.1).to_double())
        }) else {
          fail("No adjacent copper at return for " + net)
        }
      }
    }
    let holes : Array[(Int32, Int32, Int32)] = []
    for p in ps {
      for a in p.pads {
        if a.net == net && a.drill > 0 {
          guard p.id == "J5" && a.w == a.h && a.id != "1" else {
            fail("Unexpected drilled contact on " + net)
          }
          holes.push((a.x, a.y, a.w / 2))
        }
      }
    }
    for t in ts {
      if t.net == net && t.layer == "via" {
        holes.push((t.x, t.y, t.width / 2))
      }
    }
    let mut gap_mm = 0.0
    let mut outside_mm = 0.0
    let mut traced = false
    for t in ts {
      if t.net != net || t.layer == "via" {
        continue
      }
      let plane = match t.layer {
        "F.Cu" => upper
        "B.Cu" => lower
        _ => fail("Unknown face")
      }
      let l = length(t)
      if l <= 0 {
        continue
      }
      traced = true
      let n = (l * 40).ceil().to_int()
      let step = l / n.to_double()
      for j in 0..<n {
        let f = (j.to_double() + 0.5) / n.to_double()
        let x = t.x.to_double() + f * (t.u - t.x).to_double()
        let y = t.y.to_double() + f * (t.v - t.y).to_double()
        if covered(plane, x, y) {
          continue
        }
        gap_mm += step
        // Match the exported zone gap, with 5 µm for
        // polygon tessellation and µm quantization in the readback.
        if !holes.any(h => {
            let dx = x - h.0.to_double()
            let dy = y - h.1.to_double()
            let radius = (h.2 + gap + 5).to_double()
            dx * dx + dy * dy <= radius * radius
          }) {
          outside_mm += step
        }
      }
    }
    guard traced && !changes.is_empty() else {
      fail("Missing transfer or trace on " + net)
    }
    rows.push({ net, changes, gap_mm, outside_mm, })
  }
  rows
}
