///|
#derive(FromJson, ToJson)
priv struct GlobalSpec {
  parent : String
  width : Int32
  layers : Int32
  heights : Array[Int32]
  beam : Int32
  phy_dx : Array[Int32]
  phy_dy : Array[Int32]
  bank_dx : Array[Int32]
  bank_turns : Array[Int32]
  supply_dx : Array[Int32]
  supply_dy : Array[Int32]
  radio_dx : Array[Int32]
  radio_dy : Array[Int32]
  audio_dy : Array[Int32]
  imu_dx : Array[Int32]
  imu_dy : Array[Int32]
  link_xy : Array[Int32]
  via_costs : Array[Int32]
  area_weight : Double
}

///|
fn cell_name(p : @t1.Part) -> String {
  if p.group.has_prefix("Rear CAN") {
    return p.group
  }
  if p.group.has_prefix("CAN") && p.id.has_prefix("J") {
    return if ["J10", "J11"].contains(p.id) {
      "CAN A"
    } else if ["J12", "J22"].contains(p.id) {
      "CAN B"
    } else if ["J13", "J14"].contains(p.id) {
      "CAN C"
    } else {
      "CAN D"
    }
  }
  if p.group == "RT5" {
    return "RT5"
  }
  if ["U33", "LP3", "CP30", "CP31", "RP30", "RP31", "RP32", "TP_PG3", "TP_OUT3"].contains(
      p.id,
    ) {
    return "LOGIC33"
  }
  if p.x > 99000 && p.y < 33000 && p.id != "J40" && p.id != "H2" {
    return "Radio"
  }
  match p.id {
    "R7" | "R11" | "J40" | "J5" => p.id
    "TP3" | "TP4" => "Probes"
    "H3" | "H4" => "Mount"
    "J1" => "Input"
    _ => "Fixed"
  }
}

///|
/// The two common-plane nets have several independent islands of *routed*
/// copper. Move the local escapes with the package, never the plane itself.
fn cell_copper(t : @t1.Track) -> String {
  if t.y == 33600 && t.x == 115200 && t.net == "GND" {
    return "J40"
  }
  if t.y == 102000 &&
    t.x >= 15000 &&
    t.x <= 18800 &&
    (t.net == "GND" || t.net == "SOM12") {
    return "Probes"
  }
  if t.net == "SOM12" && t.y >= 105760 {
    return "Input"
  }
  if ["FB3", "SW3", "PG3"].contains(t.net) {
    return "LOGIC33"
  }
  if t.net.has_prefix("ESP_") ||
    t.net.has_prefix("RF") ||
    ["XN", "XP", "VDD_SPI", "STRAP45", "STRAP46"].contains(t.net) {
    return "Radio"
  }
  if !["CTRL12", "LOGIC33", "RT5", "GND"].contains(t.net) {
    return "Fixed"
  }
  if t.x >= 99000 &&
    t.y < 33000 &&
    (t.y < 28000 || t.width >= 200) &&
    t.x < 114000 {
    return "Radio"
  }
  if t.x >= 114000 && t.y < 26000 {
    return "Radio"
  }
  if t.width < 200 || (t.layer == "via" && t.width != 450) {
    return "Fixed"
  }
  if t.x >= 108000 && t.y > 64000 && t.y < 73000 {
    return "LOGIC33"
  }
  if t.x >= 106500 && t.y > 85000 && t.y < 89500 {
    return "RT5"
  }
  if t.y >= 86200 && t.y <= 100400 && (t.layer == "via" || t.layer == "B.Cu") {
    for i, x in [28200, 39900, 52400, 73500, 85400, 104000] {
      if ((t.x - x).abs() < 1400 && (t.y <= 88110 || t.y == 100400)) ||
        (t.y >= 92500 && t.y <= 95500 && t.x >= x - 5000 && t.x <= x + 4100) {
        return "Rear CAN\{i}"
      }
    }
  }
  "Fixed"
}

///|
fn partition_board(g : Geometry, signals : Array[String]) -> Map[String, Cell] {
  let cells : Map[String, Cell] = Map([])
  for p in g.parts {
    let name = cell_name(p)
    if !cells.contains(name) {
      cells[name] = { name, parts: [], tracks: [], dx: 0, dy: 0, turns: 0, }
    }
    cells[name].parts.push(p)
  }
  for t in g.traces {
    if !signals.contains(t.net) {
      cells[cell_copper(t)].tracks.push(t)
    }
  }
  cells
}

///|
fn global_sites(
  c : Cell,
  fixed : Cell,
  h : Int32,
  cfg : GlobalSpec,
) -> Array[Cell] {
  let choices = []
  fn add(dx : Int32, dy : Int32, turns : Int32) -> Unit {
    let next = cell_move(c, dx, dy, turns)
    if next.parts.any(p => {
        p.x - p.w / 2 < 300 ||
        p.x + p.w / 2 > cfg.width - 300 ||
        p.y + p.h / 2 > h - 350 ||
        (!@opt.rear(p) && r_box(p.x, p.y, p.w, p.h, 36500, 63000, 51000, 69000))
      }) {
      return
    }
    if c.name == "Input" {
      // J1:1 is plated into SOM12 on In2. Replace the entire old rear
      // dogleg with a local plane feed beside C209. Check J1:2 too.
      next.tracks.clear()
      let a = c.tracks[0]
      let pad = fixed.parts.iter().find_first(p => p.id == "C209").unwrap().pads[1]
      let x = pad.x + 440
      let y = pad.y + pad.h / 2 + 530
      next.tracks.push({ ..a, x, y, u: pad.x, v: pad.y, width: 620, })
      next.tracks.push({ ..a, x, y, u: x, v: y, width: 600, layer: "via", })
      if next.tracks.any(t => next.parts.any(p => copper_on_body(p, t))) {
        return
      }
    }
    if (c.name == "Input" || dx != 0 || dy != 0 || turns != 0) &&
      cells_clash(next, fixed) {
      return
    }
    choices.push(next)
  }
  match c.name {
    "J40" =>
      for y in cfg.audio_dy {
        add(0, y, 0)
      }
    "J5" =>
      for x in cfg.imu_dx {
        for y in cfg.imu_dy {
          add(x, y, 0)
        }
      }
    "R7" | "R11" =>
      for x in cfg.link_xy {
        for y in cfg.link_xy {
          add(x, y, 0)
          add(x, y, 2)
        }
      }
    "Mount" => add(0, h - 113000, 0)
    "Probes" =>
      for x in [-11000, -9500, -8500, 0] {
        add(x, if x == 0 { 0 } else { -1800 }, 0)
      }
    "Input" =>
      for x in [0, 300, 600, 900, 1200, 1500] {
        for y in [5400, 5000, 5750] {
          add(x, h - y - 107600, 0)
        }
      }
    "Radio" =>
      for x in cfg.radio_dx {
        for y in cfg.radio_dy {
          add(x, y, 0)
        }
      }
    "LOGIC33" | "RT5" =>
      for x in cfg.supply_dx {
        for y in cfg.supply_dy {
          if c.name == "LOGIC33" || y == 0 {
            add(x, y, 0)
          }
        }
      }
    "Rear CAN3" => add(0, 0, 0) // shared ground lead at U21
    s if s.has_prefix("Rear") =>
      for x in cfg.phy_dx {
        for y in cfg.phy_dy {
          add(x, y, 0)
        }
      }
    _ =>
      for turns in cfg.bank_turns {
        for x in cfg.bank_dx {
          for offset in [5400, 4800, 4200, 3800] {
            add(x, h - offset - 107600, turns)
          }
        }
      }
  }
  choices
}

///|
fn wire_estimate(a : Cell, b : Cell, names : Array[String]) -> Double {
  let mut cost = 0.0
  for p in a.parts {
    for u in p.pads {
      if !names.contains(u.net) {
        continue
      }
      let mut shortest = 1.0e8
      for q in b.parts {
        for v in q.pads {
          if v.net == u.net {
            let dx = (u.x - v.x).abs()
            let dy = (u.y - v.y).abs()
            shortest = shortest.min(
              dx.max(dy).to_double() + 0.4142 * dx.min(dy).to_double(),
            )
          }
        }
      }
      if shortest < 1.0e8 {
        cost += shortest / 1000
      }
    }
  }
  cost
}

///|
fn cell_power_cost(c : Cell, fixed : Cell, names : Array[String]) -> Double {
  let mut cost = wire_estimate(c, fixed, names)
  if (c.name == "R11" || c.name == "R7") &&
    (c.dx != 0 || c.dy != 0 || c.turns != 0) {
    cost += 22.0
  }
  for p in c.parts {
    if p.id == "U2" {
      cost += @opt.distance(p.x, p.y, 93800, 82000) * 2
    }
    if p.id == "U33" {
      cost += @opt.distance(p.x, p.y, 72500, 78500)
    }
    if p.id == "U23" {
      cost += @opt.distance(p.x, p.y, 101000, 40000) * 0.3
    }
    if p.id == "J1" {
      cost += @opt.distance(p.x, p.y, 17900, 102400)
    }
  }
  if c.name.has_prefix("CAN ") && c.turns == 0 {
    cost += 4.0
  }
  cost
}

///|
fn global_pair(c : Cell, d : Cell, signals : Array[String]) -> Double? {
  if cells_clash(c, d) {
    return None
  }
  if c.name == "LOGIC33" && d.name == "RT5" {
    if c.dx != d.dx {
      return None
    }
    return Some(
      1.4 * @opt.distance(111000 + d.dx, 82000, 112000 + c.dx, 69400 + c.dy),
    )
  }
  if c.name.has_prefix("CAN ") && d.name.has_prefix("CAN ") {
    if c.turns != d.turns {
      return None
    }
    for p in c.parts {
      for q in d.parts {
        if (p.x - q.x).abs() < 11600 {
          return None
        }
      }
    }
    return Some((c.dy - d.dy).abs().to_double() / 1000)
  }
  if c.name.has_prefix("Rear") && d.name.has_prefix("CAN ") {
    return Some(wire_estimate(d, c, signals))
  }
  if c.name == "Radio" && d.name == "LOGIC33" {
    return Some(
      0.45 *
      @opt.distance(109000 + c.dx, 21600 + c.dy, 112000 + d.dx, 69400 + d.dy),
    )
  }
  if c.name == "R7" && d.name == "Radio" {
    return Some(wire_estimate(c, d, signals))
  }
  Some(0.0)
}

///|
fn global_planes(g : Geometry, h : Int32, dx : Int32) -> Array[@t1.Zone] {
  g.planes.map(z => {
    ..z,
    polygon: z.polygon.map(pt => {
      let (x, y) = pt
      let step = (z.net == "CTRL12" && (x == 109500 || x == 105600)) ||
        (z.net == "RT5" && (x == 105100 || x == 110000))
      (if step { x + dx } else { x }, if y == 112500 { h - 500 } else { y })
    }),
  })
}
