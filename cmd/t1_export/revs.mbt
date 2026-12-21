///|
/// R provides the complete pin contract. Rip up affected control nets, but
/// retain the qualified geometry of the FPGA fanout and the local converters.
fn s_rewire(n : String) -> Bool {
  n.has_prefix("CAN") ||
  [
    "DEBUG_TX", "DEBUG_RX", "VBUS", "D_N", "D_P", "TX_N", "TX_P", "RX_N", "RX_P",
    "SSTX_N", "SSTX_P", "SSRX_N", "SSRX_P",
  ].contains(n)
}

///|
fn s_floor(r : Geometry, q : Geometry) -> Router {
  let parts = r.parts.map(p => {
    let slot = ["J10", "J11", "J12", "J22", "J13", "J14", "J15", "J25"]
    for i, id in slot {
      if p.id == id {
        return r_move(p, 26800 + i * 11700, 107600)
      }
    }
    match p.id {
      "J1" => r_move(p, 14300, p.y)
      "J3" => r_move(p, 37000, p.y)
      "F1" | "C7" => r_move(p, p.x + 1450, p.y)
      "R1" | "R2" | "C8" | "C9" => r_move(p, p.x + 2000, 19300)
      "J4" => r_move(p, 36600, 24900)
      "C21" => r_move(p, 48000, 24500)
      "J40" => r_move(p, 115750, 30200)
      "J41" => r_move(p, 58000, 21000)
      "L201" => r_move(p, 20500, 90900)
      "R324" => r_move(p, 43600, 8400)
      "C263" => r_move(p, 21200, 41400)
      "C264" => r_move(p, 21200, 40400)
      _ => p
    }
  })
  let traces = q.traces.filter(t => {
    !s_rewire(t.net) &&
    !(t.net == "GND" && t.x > 45000 && t.x < 48000 && t.y == 13400)
  })
  for i, t in traces {
    if t.net == "AUX5" && t.y == 10000 {
      traces[i] = { ..t, x: t.x + 1450, u: t.u + 1450, }
    }
  }
  for t in r.traces {
    if t.layer == "via" && t.width == 600 {
      traces.push(t)
    }
  }
  { ..k_router({ ..r, parts, traces, }), width: 122000, }
}

///|
struct SBranch {
  pin : RPin
  to : RPin?
  mut path : Array[Int32]
  mut dirty : Bool
}

///|
struct SNet {
  name : String
  id : Int32
  tree : Array[SBranch]
}

///|
fn s_forest(g : RGrid, base : Int32) -> Array[SNet] {
  let pins : Map[String, Array[RPin]] = Map([])
  let live : Set[String] = Set([])
  for i, p in g.r.parts {
    for a in p.pads {
      let n = a.net
      if n == "" {
        continue
      }
      if i >= base || s_rewire(n) {
        live.insert(n)
      }
      if n == "GND" &&
        (
          a.drill > 0 ||
          (i < base && p.id != "C7") ||
          ((p.id == "U207" || p.id == "U407" || p.id == "U217") && a.w >= 3600)
        ) {
        continue
      }
      if n == "SOM12" && i < base && p.id != "J1" {
        continue
      }
      pins
      .get_or_init(n, () => [])
      .push({
        address: p.id + ":" + a.id,
        cell: r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 }),
        hole: a.drill > 0,
      })
    }
  }
  let names = live.to_array()
  names.sort_by((x, y) => {
    let d = r_priority(x) - r_priority(y)
    if d == 0 {
      x.compare(y)
    } else {
      d
    }
  })
  let nets = []
  for n in names {
    let tree = []
    let todo = pins[n]
    let group : Array[RPin] = []
    if n != "GND" {
      group.push(todo.remove(0))
    }
    while !todo.is_empty() {
      let mut best = 999999
      let mut pick = 0
      let mut target = None
      for i, a in todo {
        let (x, y) = r_xy(a.cell)
        for b in group {
          let (u, v) = r_xy(b.cell)
          let dist = (x - u).abs() +
            (y - v).abs() +
            (if a.cell / RC == b.cell / RC || a.hole || b.hole {
              0
            } else {
              2300
            })
          if dist < best {
            pick = i
            target = Some(b)
            best = dist
          }
        }
      }
      let pin = todo.remove(pick)
      tree.push(SBranch::{ pin, to: target, path: [], dirty: true, })
      if n != "GND" {
        group.push(pin)
      }
    }
    nets.push(SNet::{ name: n, id: g.owners[n], tree, })
  }
  nets
}

///|
fn s_design(dir : String) -> Router raise {
  let r = i_baseline("public/t1-r/T1-R.")
  let q = i_baseline("public/t1-q/T1-Q.")
  let board = s_floor(r, q)
  let old : Array[RSite] = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-r/T1-R.sites.json")),
  )
  let sites = old.map(p => {
    ..p,
    edge: if p.id == "J40" {
      "E"
    } else {
      p.edge
    },
    sites: 1,
    tested: 1,
  })
  let locations : Array[Json] = []
  for i, p in board.parts {
    let initial = r.parts[i]
    let prior = sites.iter().find_first(s => s.id == p.id)
    if prior is None && (initial.x, initial.y) == (p.x, p.y) {
      continue
    }
    let edge = if p.id == "J3" {
      "N"
    } else {
      prior.map(s => s.edge).unwrap_or("")
    }
    locations.push({
      "id": p.id,
      "edge": edge,
      "group": p.group,
      "x": p.x,
      "y": p.y,
      "start_x": initial.x,
      "start_y": initial.y,
      "sites": 1,
      "tested": 1,
    })
  }
  @fs.write_string_to_file(
    dir + "/T1-S.sites.json",
    @json.to_json(locations).stringify(),
  )
  let audit = RAudit::new(board.parts, Set([]))
  audit.mechanics(sites)
  for row in audit.rows {
    if row is { "state": "Risk", .. } {
      fail(row.stringify())
    }
  }
  let grid = RGrid::new(board)
  let nets = s_forest(grid, q.parts.length())
  let engine = SRoute::new(grid)
  engine.solve(nets, dir)
  s_spans(board)
  board
}

///|
/// Leave L2/L5 solid. Use the unoccupied west of L3 for the I/O 3V3
/// taps. Pull back the west edge of LOGIC33 on L4 to connect the 5 V
/// output filter and the west I/O bank without cutting the CAN supplies.
fn s_planes(reference : Array[@t1.Zone]) -> Array[@t1.Zone] {
  let result = reference.map(z => {
    if z.net != "LOGIC33" {
      z
    } else {
      {
        ..z,
        polygon: [
          (21300, 41000),
          (98500, 41000),
          (98500, 500),
          (121500, 500),
          (121500, 112500),
          (36000, 112500),
          (36000, 95000),
          (21300, 95000),
        ],
      }
    }
  })
  result.push({
    net: "IO33",
    layer: "In2.Cu",
    polygon: [
      (500, 500),
      (35500, 500),
      (35500, 42500),
      (43000, 42500),
      (43000, 83500),
      (22200, 83500),
      (22200, 70500),
      (500, 70500),
    ],
  })
  result.push({
    net: "IO5",
    layer: "In3.Cu",
    polygon: [
      (500, 500),
      (54500, 500),
      (54500, 40500),
      (20800, 40500),
      (20800, 95500),
      (35500, 95500),
      (35500, 112500),
      (500, 112500),
    ],
  })
  result
}
