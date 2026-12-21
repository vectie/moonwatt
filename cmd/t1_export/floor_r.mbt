///|
fn r_box(
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  u : Int32,
  v : Int32,
  a : Int32,
  b : Int32,
) -> Bool {
  (x - u).abs() * 2 < w + a && (y - v).abs() * 2 < h + b
}

///|
/// Test the body, hidden side of each barrel and Q's fixed copper. SMDs
/// may face one another. The SSD and heat spreader reserve different sides.
fn r_space(r : Router, p : @t1.Part, x : Int32, y : Int32) -> Bool {
  let back = @opt.rear(p)
  if x < p.w / 2 ||
    y < p.h / 2 ||
    x + p.w / 2 > r.width ||
    y + p.h / 2 > r.height {
    return false
  }
  if !back && r_box(x, y, p.w, p.h, 36500, 63000, 51000, 69000) {
    return false
  }
  for q in r.parts {
    if back &&
      q.id == "J39" &&
      r_box(x, y, p.w, p.h, q.x - 15750, q.y, 28100, 22500) {
      return false
    }
    if !r_box(x, y, p.w + 4500, p.h + 4500, q.x, q.y, q.w, q.h) {
      continue
    }
    if p.id == "J40" &&
      p.pads.any(a => {
        a.drill > 0 &&
        r_box(
          x + a.x - p.x,
          y + a.y - p.y,
          a.w + 300,
          a.h + 300,
          q.x,
          q.y,
          q.w,
          q.h,
        )
      }) {
      return false
    }
    if p.id == "J35" && q.id == "J31" && y < 30500 {
      return false
    }
    // The flex mouth has a 0.4 mm body exclusion. The wider service
    // envelope is checked separately in Fit, including insertion access.
    let spacing = if p.id.has_prefix("J") {
      300
    } else if q.id == "J37" && p.height >= 2000 {
      800
    } else if q.id == "U207" || q.id == "U407" || q.id == "U217" {
      4300
    } else if q.id.has_prefix("U") || q.id.has_prefix("P") {
      3000
    } else {
      1350
    }
    if (back == @opt.rear(q) || q.footprint == "NPTH" || q.id == "H30") &&
      r_box(x, y, p.w + spacing, p.h + spacing, q.x, q.y, q.w, q.h) {
      return false
    }
    for b in q.pads {
      if b.drill > 0 && r_box(x, y, p.w + 500, p.h + 500, b.x, b.y, b.w, b.h) {
        return false
      }
      for a in p.pads {
        if a.drill > 0 &&
          r_box(
            x + a.x - p.x,
            y + a.y - p.y,
            a.w + 500,
            a.h + 500,
            b.x,
            b.y,
            b.w,
            b.h,
          ) {
          return false
        }
      }
    }
  }
  for t in r.traces {
    let cross = t.layer == "via" ||
      t.layer == (if back { "B.Cu" } else { "F.Cu" })
    if !r_box(
        x,
        y,
        p.w + 1400,
        p.h + 1400,
        (t.x + t.u) / 2,
        (t.y + t.v) / 2,
        (t.x - t.u).abs(),
        (t.y - t.v).abs(),
      ) {
      continue
    }
    for a in p.pads {
      if (cross || a.drill > 0) &&
        to_segment(t, x + a.x - p.x, y + a.y - p.y) <
        (t.width / 2 + 125).to_double() +
        0.5 *
        (a.w.to_double() * a.w.to_double() + a.h.to_double() * a.h.to_double()).sqrt() {
        return false
      }
    }
  }
  true
}

///|
struct RFloor {
  r : Router
  lib : Map[String, RSource]
  log : Array[Json]
}

///|
/// Scan the connector edge or a local square spiral. Minimise data and
/// power path estimates to placed neighbours; penalise nearby hot devices.
fn RFloor::place(
  f : RFloor,
  id : String,
  source_id : String,
  g : String,
  x : Int32,
  y : Int32,
  back : Bool,
  turn~ : Int32 = 0,
  edge~ : String = "",
  pitch~ : Int32 = 500,
) -> @t1.Part {
  let p = f.lib[source_id].part(g, id, x, y, back, turn)
  let targets : Array[(Int32, Int32, Int32)] = []
  for q in f.r.parts {
    for a in q.pads {
      if a.net == "" || a.net == "GND" || !p.pads.any(b => b.net == a.net) {
        continue
      }
      targets.push(
        (
          a.x,
          a.y,
          if ["IO33", "IO5", "IO18", "SOM12"].contains(a.net) {
            1
          } else {
            12
          },
        ),
      )
    }
  }
  let mut best = 2000000000
  let mut count = 0
  let mut ok = 0
  let mut chosen = p
  let mut stop = 100
  let seen : Set[(Int32, Int32)] = Set([])
  for d in 0..<=100 {
    if d > stop {
      break
    }
    for i in -d..<=d {
      for
        (a, b) in (if edge == "N" {
          [(i, 0)]
        } else if edge == "E" || edge == "W" {
          [(0, i)]
        } else {
          [(i, d), (i, -d), (d, i), (-d, i)]
        }) {
        if (edge != "" && i.abs() != d) || (d == 0 && count > 0) {
          continue
        }
        if seen.contains((a, b)) {
          continue
        }
        seen.insert((a, b))
        let u = x + a * pitch
        let v = y + b * pitch
        count += 1
        if !r_space(f.r, p, u, v) {
          continue
        }
        if source_id == "P24" &&
          (
            !r_space(
              f.r,
              f.lib["P25"].part("Storage", "H30", u - 29750, v, true, 0),
              u - 29750,
              v,
            ) ||
            f.r.parts.any(q => {
              (@opt.rear(q) || q.footprint == "NPTH") &&
              r_box(u - 15750, v, 28100, 22500, q.x, q.y, q.w, q.h)
            })
          ) {
          continue
        }
        ok += 1
        stop = stop.min(d + (if edge != "" { 12 } else { 3 }))
        let mut cost = (a.abs() + b.abs()) * pitch * (12 + targets.length())
        for (tx, ty, k) in targets {
          cost += k * ((tx - u).abs() + (ty - v).abs())
        }
        for
          (tx, ty) in [
            (83000, 16700),
            (36500, 63000),
            (109000, 21600),
            (81500, 47800),
          ] {
          cost += 6 * (15500 - (tx - u).abs() - (ty - v).abs()).max(0)
        }
        if cost < best {
          chosen = r_move(p, u, v)
          best = cost
        }
      }
    }
  }
  if ok == 0 {
    abort("No site: " + id)
  }
  if edge != "" || p.pads.length() > 8 {
    f.log.push({
      "id": id,
      "group": g,
      "tested": count,
      "sites": ok,
      "x": chosen.x,
      "y": chosen.y,
      "edge": edge,
      "cost": best,
    })
  }
  f.r.parts.push(chosen)
  chosen
}

///|
fn r_series(prefix : String, lo : Int32, hi : Int32) -> Array[String] {
  [
    for i in lo..<=hi => prefix + i.to_string()
  ]
}

///|
fn r_floor(q : Geometry, src : Array[RSource]) -> RFloor {
  let r = { ..k_router(q), width: 122000, }
  let f : RFloor = { r, lib: Map([]), log: [], }
  for p in src {
    f.lib[p.source_id] = p
  }
  fn port(id, source_id, g, x, y, back, turn, edge) {
    ignore(f.place(id, source_id, g, x, y, back, turn~, edge~, pitch=250))
  }
  port("J30", "P13", "LAN0", 111250, 46100, false, 0, "E")
  port("J31", "P13", "LAN1", 17800, 10600, false, 90, "N")
  port("J32", "P8", "Host0", 59000, 8450, false, 90, "N")
  port("J40", "P21", "Audio", 115750, 92500, true, 0, "E")
  port("J33", "P18", "TypeC", 4250, 69000, false, 0, "W")
  port("J34", "P10", "Service", 4250, 55100, false, 0, "W")
  port("J35", "P17", "HDMI", 5630, 31500, true, 0, "W")
  let ssd = f.place("J39", "P24", "Storage", 65450, 46900, true, pitch=250)
  let stud = f.lib["P25"].part("Storage", "H30", ssd.x - 29750, ssd.y, true, 0)
  r.parts.push({ ..stud, w: 6000, h: 6000, height: 3500, })
  port("J36", "P15", "Display", 3200, 86000, true, -90, "W")
  port("J37", "P14", "Imaging", 22600, 78000, true, 90, "")
  port("J38", "P16", "Stereo", 63600, 82900, true, 0, "")
  port("J41", "P19", "Audio", 57200, 15200, false, 0, "")
  port("MK1", "P20", "Audio", 61400, 21600, false, 0, "")
  fn cluster(
    g : String,
    refs : Array[String],
    x : Int32,
    y : Int32,
    rear : Bool,
    base : Int32,
    anchor : String,
  ) {
    let centre = f.lib[anchor]
    for source_id in refs {
      let obj = f.lib[source_id]
      let kind = if source_id.has_prefix("DT") {
        "DT"
      } else if source_id.has_prefix("FB") {
        "FB"
      } else {
        source_id[:1].to_owned()
      }
      let id = kind +
        (base + r_num(source_id[kind.length():].to_owned())).to_string()
      let mut u = x +
        (r_um(obj.at[1]) - r_um(centre.at[1])).max(-8000).min(8000)
      let mut v = y +
        (r_um(obj.at[2]) - r_um(centre.at[2])).max(-8000).min(8000)
      if g == "LAN0" || g == "LAN1" {
        if source_id == "U8" || source_id == "U9" {
          u = x + 9000
          if g == "LAN1" {
            u = if source_id == "U8" { 14500 } else { 20000 }
            v = 20600
          }
        }
      }
      if g == "TypeC" && source_id.has_prefix("DT") {
        v = v.max(64000)
        u = u.min(9500)
      }
      if g == "Storage" {
        u = ssd.x + 6900
        v = ssd.y +
          (if ["R153", "R154"].contains(source_id) {
            -4200
          } else if ["R156", "R158"].contains(source_id) {
            -1800
          } else {
            700
          })
      }
      let p = f.place(
        id,
        source_id,
        g,
        u,
        v,
        rear,
        turn=if g == "Storage" { 180 } else { 0 },
      )
      if g == "Service" && (source_id == "R135" || source_id == "R136") {
        r.parts[r.parts.length() - 1] = {
          ..p,
          pads: p.pads.map(a => {
            if a.net == "IO5" {
              { ..a, net: "VBUS_SERVICE", name: "VBUS_SERVICE", }
            } else {
              a
            }
          }),
        }
      }
    }
  }
  let lan = [
    "U7",
    "X1",
    "L3",
    "U8",
    "U9",
    "Q7",
    "D4",
    "FB1",
    "FB2",
    ..r_series("R", 49, 77),
    ..r_series("C", 36, 49),
  ]
  cluster("LAN0", lan, 89400, 57000, true, 200, "U7")
  cluster("LAN1", lan, 30900, 63300, true, 400, "U7")
  cluster(
    "Media power",
    [
      "U3",
      "L1",
      "U4",
      "L2",
      "U1",
      "Q1",
      "Q2",
      "C3",
      "C4",
      "C5",
      "C6",
      ..r_series("C", 8, 11),
      "C13",
      "C14",
      "C15",
      "C16",
      "C18",
      "C19",
      "C21",
      "C22",
      "C23",
      "C24",
      "C25",
      "R15",
      ..r_series("R", 21, 27),
      ..r_series("R", 29, 32),
    ],
    21800,
    96000,
    true,
    200,
    "U3",
  )
  cluster(
    "HDMI",
    ["U13", "U14", ..r_series("C", 63, 70)],
    14000,
    40900,
    true,
    200,
    "U13",
  )
  cluster(
    "HDMI bias",
    [
      "D5",
      "D7",
      ..r_series("Q", 8, 16),
      ..r_series("DT", 11, 16),
      ..r_series("R", 81, 94),
      ..r_series("R", 96, 99),
      ..r_series("C", 71, 76),
    ],
    14700,
    30700,
    true,
    200,
    "Q10",
  )
  cluster(
    "TypeC",
    [
      "U15",
      "U16",
      "D8",
      ..r_series("DT", 17, 21),
      ..r_series("C", 77, 93),
      ..r_series("R", 100, 115),
      "R1",
      "R2",
    ],
    12000,
    73000,
    true,
    200,
    "U16",
  )
  cluster(
    "Service",
    ["R34", "R35", "DT8", "R135", "R136"],
    8200,
    53300,
    true,
    200,
    "R34",
  )
  cluster("Host0", ["F5", "DT31", "DT33"], 21100, 18600, false, 200, "F5")
  cluster(
    "Storage",
    [
      "R153", "R154", "R156", "R158", "R159", "R160", "R149", "R150", "R151", "C135",
      "C136", "C137", "C138", "C139",
    ],
    ssd.x,
    ssd.y,
    true,
    200,
    "R153",
  )
  cluster(
    "Imaging",
    [
      "U10",
      "U11",
      "U12",
      "X2",
      "R3",
      "R4",
      "FB3",
      "FB4",
      "R78",
      "R79",
      "R80",
      ..r_series("C", 50, 62),
    ],
    30200,
    74500,
    true,
    200,
    "U11",
  )
  cluster("Stereo", ["FB5", "R5", "R6"], 63800, 89100, true, 200, "FB5")
  cluster(
    "Audio",
    ["U17", "U18", "U19", ..r_series("R", 116, 134), ..r_series("DT", 22, 25)],
    51800,
    16000,
    true,
    200,
    "U17",
  )
  cluster(
    "Audio bias",
    [..r_series("C", 94, 120), "C122"],
    51800,
    16000,
    true,
    200,
    "U17",
  )
  // Self-powered device sensing. Neither VBUS may source the SOM rail.
  for
    (group, prefix, bus, sense, pull, x, y) in [
      ("Service", "0", "VBUS_SERVICE", "USB2_OTG1_VBUSDET", "R335", 8500, 51000),
      ("TypeC", "1", "VBUS_TYPEC0", "USB2_OTG0_VBUSDET", "R315", 9000, 67000),
    ] {
    for i, p in r.parts {
      if p.id == pull {
        r.parts[i] = {
          ..p,
          value: "15k 0.1%",
          mpn: "15k 0.1% · review",
          pads: p.pads.map(a => {
            if a.net == sense {
              a
            } else {
              { ..a, net: "GND", name: "GND", }
            }
          }),
        }
      } else if p.id == "R336" {
        r.parts[i] = { ..p, value: "10k 0.1%", mpn: "10k 0.1% · review", }
      }
    }
    for
      (id, source, top, value) in [
        ("C60" + prefix, "C93", "GND", "100nF"),
        ("R60" + prefix, "R136", bus, "10k 0.1%"),
      ] {
      if id == "R600" {
        continue
      }
      let p = f.place(id, source, group, x, y, true)
      r.parts[r.parts.length() - 1] = {
        ..p,
        value,
        mpn: value + " · review",
        pads: p.pads.mapi((i, a) => {
          let net = if i == 0 { top } else { sense }
          { ..a, net, name: net, }
        }),
      }
    }
  }
  let active = net_ids(r.parts)
  for i in 0..<4 {
    let p = r.parts[i]
    r.parts[i] = {
      ..p,
      pads: p.pads.map(a => {
        if a.net != "" {
          return a
        }
        let net = r_override(p.id, r_num(a.id)).unwrap_or(
          r_net(a.name, "SOM", p.id),
        )
        if !active.contains(net) {
          return a
        }
        { ..a, net, name: net, }
      }),
    }
  }
  f
}
