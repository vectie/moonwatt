///|
/// Retain the supply trunk. Rebuild only the branch from the last
/// stationary vertex to the jack. Preserve width and refuse more copper
/// length or a new power via. A rectangular edge connector slides only
/// along its mating edge. Never move an unrelated fixed terminal.
fn l_edge(g : Geometry, edge : XY) -> Geometry raise {
  let (index, dy) = edge
  guard (index == 33 || index == 35) && dy.abs() <= 4000 && dy % RS == 0 else {
    fail("Invalid mating edge")
  }
  let p = e_part(g, "J" + index.to_string())
  let q = @opt.place(p, p.x, p.y + dy, turns=0)
  let parts = g.parts.map(x => if x.id == p.id { q } else { x })
  guard e_fits({ ..g, parts: parts.filter(x => x.id != q.id), traces: [], }, q) else {
    fail("Connector body")
  }
  let face = if @opt.rear(p) { "B.Cu" } else { "F.Cu" }
  let mut frame = { ..g, parts, traces: [], }
  let touched = []
  for t in g.traces {
    fn target(x : Int32, y : Int32) -> XY {
      for a in p.pads {
        if a.net == t.net &&
          (a.drill > 0 || face == t.layer) &&
          r_xy(r_cell(a.x, a.y, 0)) == (x, y) {
          return (x, y + dy)
        }
      }
      (x, y)
    }
    let a = target(t.x, t.y)
    let z = target(t.u, t.v)
    if a != (t.x, t.y) || z != (t.u, t.v) {
      guard a != z && (t.net == "GND" || g_control(t.net) || l_rail(t.net)) else {
        fail("Unreleased " + t.net)
      }
      touched.push((t, a, z))
    } else {
      if copper_on_body(q, t, rounded=true, clearance=102) {
        fail("Edge obstructed " + t.net + " " + pos(t.x, t.y))
      }
      frame.traces.push(t)
    }
  }
  for (t, a, end) in touched {
    let mut z = end
    // Collapse the first unbranched dogleg. No change through a pad,
    // via, branch junction or width transition.
    if l_rail(t.net) &&
      z == (t.u, t.v) &&
      !parts.any(part => {
        part.pads.any(p => p.net == t.net && r_xy(r_cell(p.x, p.y, 0)) == z)
      }) &&
      g.traces
      .filter(s => s.net == t.net && ((s.x, s.y) == z || (s.u, s.v) == z))
      .length() ==
      2 &&
      frame.traces
      .iter()
      .find_first(s => {
        s.net == t.net &&
        s.layer == t.layer &&
        s.width == t.width &&
        (s.x, s.y) == z
      })
      is Some(next) {
      z = (next.u, next.v)
      frame = { ..frame, traces: frame.traces.filter(s => s != next), }
    }
    let mut won = false
    for first in [false, true] {
      let path = g_octant(t, a, z, first)
      if path.all(k => e_clear(frame, k)) {
        frame.traces.append(path)
        won = true
        break
      }
    }
    if !won {
      fail("Edge branch " + t.net + " " + pos(t.x, t.y))
    }
  }
  frame
}

///|
fn l_rail(n : String) -> Bool {
  n == "VCC5V_HDMI_TX0" || n == "VBUS_TYPEC0"
}

///|
/// Re-evaluate only marginal drill exclusions near a launch. Test a
/// complete through barrel against all fixed foil and contacts. Signal
/// trace spacing and the independent full-board audit do not change.
fn l_detail(
  grid : RGrid,
  g : Geometry,
  fixed : Array[@t1.Track],
  jobs : Array[SNet],
) -> Unit {
  let done = Set([])
  for n in jobs {
    for a in n.tree {
      for pin in [a.pin, a.to.unwrap_or(a.pin)] {
        if done.contains(pin.cell) {
          continue
        }
        done.insert(pin.cell)
        let (x, y) = r_xy(pin.cell)
        let region = e_box({ ..g, traces: fixed, }, x, y, 3500, 3500)
        let r = k_router(region)
        for i in -28..<=28 {
          for j in -28..<=28 {
            let u = x + i * RS
            let v = y + j * RS
            if u < 800 || v < 800 || u > 121200 || v > 110700 {
              continue
            }
            let k = r_cell(u, v, 0)
            if grid.drill[k] &&
              h_clear(r, "@drill", "via", u, v, 206) &&
              region.parts.all(p => {
                p.pads.all(t => t.drill == 0 || i_land_gap(p, t, u, v) >= 401)
              }) {
              grid.drill[k] = false
            }
          }
        }
      }
    }
  }
}

///|
/// A late impedance pass can widen an escape against the next land.
/// Bound it at the moved package, leaving the impedance audit independent.
fn l_land_clearance(
  h : Geometry,
  base : Geometry,
  groups : Array[FGroup],
) -> Geometry {
  let moved = h.parts.filter(p => !base.parts.contains(p))
  let active = Set::from_iter(groups.map(b => b.nets).flatten().iter())
  let ts = h.traces.map(t => {
    if t.width <= 120 ||
      !active.contains(t.net) ||
      !(t.layer == "F.Cu" || t.layer == "B.Cu") {
      return t
    }
    let mut q = t
    while q.width > 120 &&
          moved.any(p => copper_on_body(p, q, rounded=true, clearance=102)) {
      q = { ..q, width: ((q.width - 1) / 5 * 5).max(120), }
    }
    if q != t {
      println(
        "Launch " +
        q.net +
        " " +
        pos(q.x, q.y) +
        " width " +
        q.width.to_string(),
      )
    }
    q
  })
  { ..h, traces: ts, }
}

///|
/// A launch between two 0.4 mm pitch connector lands sometimes needs
/// more than a single bevel. Search for a direct local ground plane drop
/// before discarding the candidate. Retain the pad's original gauge.
fn l_close(g : Geometry, leads : Array[@t1.Track]) -> Geometry raise {
  let mut h = g
  for lead in leads {
    h = k_close(h, [lead]) catch {
      _ => {
        let (x, y) = (lead.x, lead.y)
        let region = e_box(h, x, y, 5700, 5700)
        let live = region.traces.copy()
        let grid = RGrid::new({
          ..k_router(region),
          traces: live,
          width: 122000,
        })
        let s = SRoute::new(grid)
        s.fee = -1
        let pin : RPin = {
          address: "GND",
          cell: r_cell(x, y, t_layer(lead.layer)),
          hole: false,
        }
        let branch : SBranch = { pin, to: None, dirty: true, path: [], }
        let net : SNet = {
          name: "GND",
          id: grid.owners["GND"],
          tree: [branch],
        }
        branch.path = s.search(net, branch, false)
        let start = live.length()
        s.emit(net, branch)
        let path = live[start:]
          .to_owned()
          .map(t => {
            if t.layer == "via" {
              t
            } else {
              { ..t, width: lead.width, }
            }
          })
        guard !path.is_empty() &&
          k_sum(path) <= 2.6 &&
          path.all(t => e_clear(region, t)) else {
          fail("No local return " + pos(x, y) + " " + r_fmt(k_sum(path)))
        }
        { ..h, traces: h.traces + path, }
      }
    }
  }
  h
}
