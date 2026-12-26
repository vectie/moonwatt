///|
/// Translate a group along its mating edge. Carry the actual power lands,
/// mounting holes, ground leads and clamp pins together. Cut at the first
/// fixed vertex on each boundary trace and try both 45-degree elbows.
/// This pass only proposes candidates. A change to a rail must be reviewed
/// separately before the frozen supply contract can accept the board.
fn k_sector(
  g : Geometry,
  ids : Array[String],
  dx : Int32,
  dy : Int32,
  rejected~ : Map[String, Int32] = Map([]),
) -> Geometry? {
  fn reject(reason : String) -> Geometry? {
    rejected[reason] = rejected.get(reason).unwrap_or(0) + 1
    None
  }
  let group = g.parts.filter(p => ids.contains(p.id))
  guard group.length() == ids.length() &&
    group.length() > 0 &&
    ids.contains("J39") == ids.contains("H30") &&
    group.all(p => {
      !p.id.has_prefix("J") ||
      (p.x < 11000 && dx == 0) ||
      (p.y < 11000 && dy == 0) ||
      p.id == "J39"
    }) else {
    return reject("registration")
  }
  let others = g.parts.filter(p => !ids.contains(p.id))
  let moved = group.map(p => @opt.place(p, p.x + dx, p.y + dy, turns=0))
  for q in moved {
    if q.x < q.w / 2 ||
      q.x + q.w / 2 > 122000 ||
      q.y < q.h / 2 ||
      q.y + q.h / 2 > 111500 ||
      !e_fits({ ..g, parts: others, traces: [], }, q) {
      return reject("mechanical")
    }
  }
  let contacts = Set([])
  for p in group {
    for a in p.pads {
      if a.net == "" {
        continue
      }
      for
        layer in (if a.drill > 0 {
          ["F.Cu", "B.Cu", "In2.Cu", "In3.Cu"]
        } else if @opt.rear(p) {
          ["B.Cu"]
        } else {
          ["F.Cu"]
        }) {
        for point in [(a.x, a.y), r_xy(r_cell(a.x, a.y, 0))] {
          contacts.insert((a.net, layer, point))
        }
      }
    }
  }
  let fixed = []
  let boundary = []
  for t in g.traces {
    let a = (t.x, t.y)
    let b = (t.u, t.v)
    let first = contacts.contains((t.net, t.layer, a))
    let last = contacts.contains((t.net, t.layer, b))
    if !first && !last {
      if moved.any(q => copper_on_body(q, t, rounded=true, clearance=102)) {
        return reject(if t.layer == "via" { "barrel" } else { "fixed track" })
      }
      fixed.push(t)
    } else {
      let x = if first { (a.0 + dx, a.1 + dy) } else { a }
      let z = if last { (b.0 + dx, b.1 + dy) } else { b }
      if x == z ||
        g.traces.any(v => {
          v.layer == "via" &&
          v.net == t.net &&
          ((first && a == (v.x, v.y)) || (last && b == (v.x, v.y)))
        }) {
        return reject("anchored vertex")
      }
      boundary.push((t, x, z))
    }
  }
  let parts = g.parts.map(p => {
    moved.iter().find_first(q => q.id == p.id).unwrap_or(p)
  })
  let frame = { ..g, parts, traces: fixed, }
  for (t, a, b) in boundary {
    let mut ok = false
    for diag in [false, true] {
      let path = g_octant(t, a, b, diag)
      if path.all(q => e_clear(frame, q)) {
        fixed.append(path)
        ok = true
        break
      }
    }
    if !ok {
      return reject("boundary escape")
    }
  }
  Some(frame)
}

///|
/// Probe the rigid connector, then the larger functional region. Terminate
/// at the board outline. Compare terminal sequence and electrical delay
/// on actual candidate geometry, never on projected straight-line rats.
fn k_sectors(
  g : Geometry,
  sets : Array[Array[String]],
  direct : Set[String],
  radius : Int32,
) -> Unit raise {
  guard radius >= 1 && radius <= 100 else { fail("Invalid slide extent") }
  let keys = t_channels(g, direct~).keys().collect()
  for ids in sets {
    guard ids.length() > 0 && ids.all(id => g.parts.any(p => p.id == id)) else {
      fail("No region")
    }
    let mut clean = 0
    let mut matched = 0
    let rejected : Map[String, Int32] = Map([])
    let mut best = None
    let mut cost = 1.0e10
    let base = e_part(g, ids[0])
    let affected = keys.filter(k => {
      let (p, n, _) = e_nets(k, direct)
      g.parts.any(x => {
        ids.contains(x.id) &&
        x.pads.any(a => p.contains(a.net) || n.contains(a.net))
      })
    })
    for axis in [0, 1] {
      if (axis == 0 && base.x < 11000) || (axis == 1 && base.y < 11000) {
        continue
      }
      for i in -radius..<=radius {
        if i == 0 {
          continue
        }
        let dx = if axis == 0 { i * RS } else { 0 }
        let dy = if axis == 1 { i * RS } else { 0 }
        guard k_sector(g, ids, dx, dy, rejected~) is Some(h) else { continue }
        clean += 1
        let mut good = true
        for k in affected {
          let (p, n, side) = e_nets(k, direct)
          let valid = try {
            let v = e_pair(h, k, direct)
            v.skew() <= 0.25 &&
            v.delay() <= e_pair(g, k, direct).delay() + 1 &&
            v.gap() == 0 &&
            h_seq(h, p, side) == h_seq(h, n, side)
          } catch {
            _ => false
          }
          if !valid {
            good = false
            break
          }
        }
        if !good {
          continue
        }
        matched += 1
        let delta = k_sum(h.traces) - k_sum(g.traces)
        if delta < cost {
          best = Some((dx, dy))
          cost = delta
        }
      }
    }
    println(
      ids.join("+") +
      " feasible \{clean} timing \{matched} best " +
      @json.to_json(best).stringify() +
      " µm · first blockers " +
      @json.to_json(rejected).stringify(),
    )
  }
}
