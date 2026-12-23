///|
#derive(FromJson, ToJson)
struct GSite {
  id : String
  x : Int32
  y : Int32
  rotate : Int32
  range : Int32
}

///|
/// Free only the selected ground fanout, including its own return via.
/// Leave the shared plane and other launches in place.
fn g_free(
  parts : Array[@t1.Part],
  traces : Array[@t1.Track],
) -> Array[@t1.Track] {
  let ends = Set([])
  for p in parts {
    for a in p.pads {
      if a.net == "GND" && a.drill == 0 {
        ends.insert(r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 }))
      }
    }
  }
  let mut again = true
  while again {
    again = false
    for t in traces {
      if !["F.Cu", "B.Cu"].contains(t.layer) || t.net != "GND" {
        continue
      }
      let z = if t.layer == "B.Cu" { 1 } else { 0 }
      let a = r_cell(t.x, t.y, z)
      let b = r_cell(t.u, t.v, z)
      if ends.contains(a) != ends.contains(b) {
        ends.insert(a)
        ends.insert(b)
        again = true
      }
    }
  }
  traces.filter(t => {
    t.net != "GND" ||
    (match t.layer {
      "via" =>
        !ends.contains(r_cell(t.x, t.y, 1)) &&
        !ends.contains(r_cell(t.x, t.y, 0))
      "B.Cu" => !ends.contains(r_cell(t.x, t.y, 1))
      "F.Cu" => !ends.contains(r_cell(t.x, t.y, 0))
      _ => true
    })
  })
}

///|
fn g_place(
  base : Geometry,
  staged : Array[GSite],
  fixed : Array[@t1.Track],
) -> (Geometry, Array[String]) raise {
  let ids = staged.map(x => x.id)
  let free = base.parts.filter(p => {
    ids.contains(p.id) && p.pads.any(a => a.net == "GND" && a.drill == 0)
  })
  let drops = free.map(p => p.id)
  let traces = g_free(free, fixed)
  let parts = base.parts.filter(p => !ids.contains(p.id))
  let chosen = Map([])
  for design in staged {
    let p = e_part(base, design.id)
    let nearby = e_box(
      { ..base, parts, traces, },
      design.x,
      design.y,
      design.range + p.w + p.h + 2400,
      design.range + p.w + p.h + 2400,
    )
    let mut best = None
    let mut score = 1.0e20
    let step = 160
    let d = design.range / step
    for i in -d..<=d {
      for j in -d..<=d {
        let a = @opt.place(
          p,
          design.x + i * step,
          design.y + j * step,
          turns=design.rotate,
        )
        if a.id.has_prefix("J") &&
          a.pads.any(b => {
            // Keep existing fixed rail contacts inside the relocated elongated pad.
            if b.net == "" || b.net == "GND" || !fixed.any(q => q.net == b.net) {
              return false
            }
            !fixed.any(q => {
              q.net == b.net &&
              q.layer != "via" &&
              (
                b.drill > 0 ||
                q.layer == (if @opt.rear(p) { "B.Cu" } else { "F.Cu" })
              ) &&
              [(q.x, q.y), (q.u, q.v)].any(xy => {
                (xy.0 - b.x).abs() + 45 < b.w / 2 &&
                (xy.1 - b.y).abs() + 45 < b.h / 2
              })
            })
          }) {
          continue
        }
        let drift = (i * i + j * j).to_double()
        if drift >= score ||
          a.x < a.w / 2 ||
          a.y < a.h / 2 ||
          a.x + a.w / 2 > 122000 ||
          a.y + a.h / 2 > 111500 ||
          !e_fits({ ..nearby, traces: [], }, a) ||
          nearby.traces.any(t => {
            copper_on_body(a, t, rounded=true, clearance=102)
          }) {
          continue
        }
        let mut cost = drift
        // Inspect the escape around each exposed pad before accepting the body.
        for b in a.pads {
          for t in nearby.traces {
            if t.layer == "via" &&
              (b.x - t.x).abs() < 1200 &&
              (b.y - t.y).abs() < 1200 {
              let gap = i_land_gap(a, b, t.x, t.y) - t.width.to_double() / 2
              if gap < 350 {
                cost += (350 - gap) * 0.045
              }
            }
          }
        }
        for b in a.pads {
          for q in nearby.parts {
            for pad in q.pads {
              if b.net != "" && b.net != "GND" && b.net == pad.net {
                cost += ((b.x - pad.x).abs() + (b.y - pad.y).abs()).to_double() /
                  800.0
              }
            }
          }
        }
        if cost < score {
          score = cost
          best = Some(a)
        }
      }
    }
    guard best is Some(q) else { fail("site " + p.id) }
    println("\{q.id} \{q.x} \{q.y}")
    chosen[q.id] = q
    parts.push(q)
  }
  let placed = base.parts.map(p => chosen.get(p.id).unwrap_or(p))
  ({ ..base, parts: placed, traces, }, drops)
}
