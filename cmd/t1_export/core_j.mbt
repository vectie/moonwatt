///|
fn j_bypass(id : String) -> Bool {
  id.has_prefix("CF0") || id.has_prefix("CF1")
}

///|
fn Router::core_j(r : Router) -> Unit {
  r.traces.retain(t => {
    if t.net == "TMS" && t.x == 81200 && t.y == 20600 && t.u == 74400 {
      return false
    }
    if t.net == "TCK" &&
      ((t.y == 19600 && t.x == 81200) || (t.v == 19600 && t.u == 81200)) {
      return false
    }
    if t.net == "PROGRAM_B" &&
      (
        (
          t.layer == "F.Cu" &&
          t.x >= 83000 &&
          t.x <= 85000 &&
          t.y >= 19200 &&
          t.u <= 85000
        ) ||
        (t.x == 83600 && t.y == 19200)
      ) {
      return false
    }
    if t.net == "TDO" && t.y >= 21000 && t.x <= 84200 {
      return false
    }
    !(["FP10", "FP18", "GND", "FP33"].contains(t.net) &&
    t.x >= 79900 &&
    t.x <= 86400 &&
    t.y >= 13000 &&
    t.y <= 21500 &&
    !(t.x == 80000 && t.y == 21400))
  })
  r.path(
    "TMS",
    "F.Cu",
    [
      (81200, 20600),
      (79000, 20600),
      (78500, 20650),
      (76500, 20650),
      (76000, 20600),
      (74400, 20600),
    ],
    w=120,
  )
  r.line("TCK", "F.Cu", (71200, 19600), (74400, 19800), 120)
  r.line("PROGRAM_B", "via", (84000, 19400), (84000, 19400), 450)
  r.path(
    "PROGRAM_B",
    "F.Cu",
    [(83500, 19200), (84000, 19400), (84000, 19800), (85000, 19800)],
    w=120,
  )
  r.line("PROGRAM_B", "B.Cu", (83200, 18800), (84000, 19400), 120)
  r.line("TDO", "via", (82000, 21400), (82000, 21400), 450)
  r.line("TDO", "F.Cu", (82500, 21200), (82000, 21400), 120)
  r.path("TDO", "B.Cu", [(82000, 21400), (82400, 21800), (85800, 21800)], w=120)
  let chip = r.parts.iter().find_first(p => p.id == "U22").unwrap()
  for
    (id, x, y) in [
      ("E10", 85000, 13000),
      ("F10", 85000, 13800),
      ("F11", 86000, 14600),
      ("F6", 81000, 14400),
      ("G6", 81000, 15000),
      ("F7", 81300, 13700),
      ("F8", 82150, 13700),
      ("F9", 83000, 13700),
      ("G7", 82000, 15000),
      ("G8", 82750, 14700),
      ("G9", 83300, 14700),
      ("G10", 85000, 15400),
      ("H6", 80000, 16415),
      ("H7", 82000, 16050),
      ("H8", 83000, 16400),
      ("H9", 84000, 16400),
      ("J6", 81000, 17400),
      ("J7", 82000, 16650),
      ("J8", 83000, 17400),
      ("J9", 84000, 17000),
      ("J10", 85000, 17000),
      ("J11", 86000, 16800),
      ("K6", 81000, 18000),
      ("K9", 83000, 18000),
      ("K11", 86000, 18400),
      ("L6", 80000, 19400),
      ("L8", 82000, 19400),
      ("L10", 85000, 19400),
      ("L11", 86000, 19400),
      ("M8", 82000, 20000),
      ("M9", 83000, 20400),
      ("M10", 84000, 20400),
      ("M11", 86000, 20400),
      ("N10", 84000, 21000),
    ] {
    let a = chip.pads.iter().find_first(a => a.id == id).unwrap()
    r.line(a.net, "via", (x, y), (x, y), 450)
    r.line(a.net, "F.Cu", (a.x, a.y), (x, y), 220)
  }
}

///|
/// Search the rear face for a bypass across two existing ball escapes.
/// Rank by both lead lengths and displacement. Every power drop can
/// host at most one capacitor. Never share the lead between capacitors.
fn Router::pair_caps(r : Router, caps : Array[@t1.Part]) -> Unit {
  let used : Array[XY] = []
  let cell = {
    ..r,
    traces: r.traces.filter(t => {
      t.layer != "F.Cu" &&
      t.x >= 75500 &&
      t.x <= 90000 &&
      t.y >= 9000 &&
      t.y <= 25000
    }),
    parts: r.parts.filter(p => {
      @opt.rear(p) &&
      p.x >= 75500 &&
      p.x <= 90000 &&
      p.y >= 9000 &&
      p.y <= 25000
    }),
  }
  for c in caps {
    let mut best = 5.0
    let mut choice = None
    fn drop(p : @t1.Part, a : @t1.Pad) -> (@t1.Track, Double)? {
      let mut min = 1.7
      let mut hit = None
      for v in cell.traces {
        if v.layer != "via" {
          if v.net != a.net &&
            to_segment(v, a.x, a.y) < (v.width / 2 + 510).to_double() {
            return None
          }
          continue
        }
        if (v.x - a.x).abs() > 2100 || (v.y - a.y).abs() > 2100 {
          continue
        }
        let gap = i_land_gap(p, a, v.x, v.y)
        if gap < (if a.net == v.net { 245.0 } else { 325.0 }) {
          return None
        }
        if v.net != a.net || (v.net != "GND" && used.contains((v.x, v.y))) {
          continue
        }
        let from = j_contact(p, a, (v.x, v.y))
        let d = @opt.distance(v.x, v.y, from.0, from.1)
        if d < min && h_lead_clear(cell, v.net, "B.Cu", from, (v.x, v.y), 220) {
          min = d
          hit = Some(
            ({ ..v, x: from.0, y: from.1, layer: "B.Cu", width: 220, }, d),
          )
        }
      }
      hit
    }
    for dx in -40..<=40 {
      for dy in -40..<=40 {
        let x = c.x + dx * 100
        let y = c.y + dy * 100
        let base = @opt.distance(x, y, c.x, c.y) * 0.5
        if base + 0.68 >= best {
          continue
        }
        for turns in 0..<4 {
          let p = @opt.place(c, x, y, turns~)
          if cell.parts.any(q => {
              (q.x - x).abs() < (p.w + q.w) / 2 + 150 &&
              (q.y - y).abs() < (p.h + q.h) / 2 + 150
            }) {
            continue
          }
          if drop(p, p.pads[0]) is Some((a, u)) &&
            drop(p, p.pads[1]) is Some((b, v)) {
            if to_segment(a, p.pads[1].x, p.pads[1].y) < 605.0 ||
              to_segment(b, p.pads[0].x, p.pads[0].y) < 605.0 {
              continue
            }
            let score = base + u + v + 0.22 * @opt.distance(a.u, a.v, b.u, b.v)
            if score < best {
              best = score
              choice = Some((p, a, b, turns))
            }
          }
        }
      }
    }
    if choice is Some((p, a, b, turns)) {
      println("\{p.id} \{p.x} \{p.y} \{turns} \{a.u} \{a.v} \{b.u} \{b.v}")
      used.push((a.u, a.v))
      cell.traces.append([a, b])
      cell.parts.push(p)
      r.traces.append([a, b])
      r.parts.push(p)
    } else {
      println("NO CAP " + c.id)
    }
  }
}

///|
fn j_pairs() -> Array[(String, Int32, Int32, Int32, XY, XY)] {
  [
    ("CF03", 83200, 15800, 0, (84000, 16400), (83000, 16400)),
    ("CF10", 84500, 17600, 0, (85000, 17000), (84000, 17000)),
    ("CF13", 84800, 20500, 3, (85000, 19400), (84000, 20400)),
    ("CF12", 84900, 18600, 0, (86000, 18400), (84000, 17000)),
    ("CF11", 85200, 16200, 2, (85000, 15400), (86000, 16800)),
    ("CF06", 81400, 19900, 3, (82000, 19400), (82000, 20000)),
    ("CF05", 82400, 17700, 1, (83000, 18000), (82000, 16650)),
    ("CF04", 80400, 17700, 3, (81000, 17400), (81000, 18000)),
    ("CF02", 80400, 15400, 3, (81000, 15000), (80000, 16415)),
    ("CF01", 83800, 13400, 1, (83000, 13700), (83250, 12750)),
    ("CF00", 80400, 13600, 3, (81300, 13700), (81000, 14400)),
  ]
}

///|
fn Router::bypass_j(r : Router) -> Unit {
  r.line("GND", "via", (86000, 13950), (86000, 13950), 450)
  for (id, _, _, _, power, ground) in j_pairs() {
    let p = r.parts.iter().find_first(p => p.id == id).unwrap()
    for i, at in [power, ground] {
      let a = p.pads[i]
      r.line(a.net, "B.Cu", j_contact(p, a, at), at, 220)
    }
  }
}
