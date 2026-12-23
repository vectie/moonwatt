///|
/// Reconnecting forks can close a redundant loop. Try removing each
/// transfer branch, checking every pin (including protection parts) and
/// preserving the connector-to-PHY length, delay and drill count.
fn j_tree(g : Geometry, root : String, direct : Set[String]) -> Geometry raise {
  guard root.has_prefix("ETH") else { fail("Expected a PHY pair") }
  let pair = e_pair(g, root, direct)
  let mut h = g
  for suffix in ["_P", "_N"] {
    let n = root + suffix
    let (src, _) = t_terminals(g, n, "")
    let pins = []
    for p in g.parts {
      for a in p.pads {
        if a.net == n {
          pins.push(RPin::{
            address: p.id + ":" + a.id,
            cell: r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 }),
            hole: a.drill > 0,
          })
        }
      }
    }
    let fixed = h.traces.filter(t => t.net != n)
    for _ in 0..<6 {
      let runs = g_runs(h, n)
      let mut best = 0.0
      let mut pick = None
      for k, path in runs {
        if !path.any(t => t.layer == "via") {
          continue
        }
        let left = runs.copy()
        ignore(left.remove(k))
        let rest = left.flatten()
        if !pins.all(pin => {
            ignore(t_measure(rest, n, src, pin)) catch {
              _ => return false
            }
            true
          }) {
          continue
        }
        let cand = { ..h, traces: fixed + rest, }
        if e_pair(cand, root, direct) != pair || g_runs(cand, n).is_empty() {
          continue
        }
        let score = k_sum(path)
        if score > best {
          best = score
          pick = Some(cand)
        }
      }
      guard pick is Some(q) else { break }
      println("Pruned parallel branch " + n + " " + r_fmt(best) + " mm")
      h = q
    }
  }
  h
}

///|
/// Split a tapped PHY escape at the first transfer. Let both connector
/// barrels start on the rear foil and retain the separate clamp branches.
fn j_port(
  g : Geometry,
  root : String,
  step : Json,
  all : Array[FGroup],
  direct : Set[String],
) -> Geometry raise {
  guard step is { "seed": Number(seed, ..), "extra": Number(extra, ..), .. } &&
    extra >= 0 &&
    root.has_prefix("ETH") &&
    all.iter().find_first(b => b.roots.contains(root)) is Some(group) else {
    fail("Missing port")
  }
  let names = [root + "_P", root + "_N"]
  let fixed = g.traces.filter(t => !names.contains(t.net))
  let jobs = []
  let removed = []
  if step is { "flip": true, .. } {
    names.rev_in_place()
  }
  for name in names {
    let (a, z) = t_terminals(g, name, "")
    let pin = if a.hole { a } else { z }
    guard pin.hole else { fail("No through pin") }
    let runs = g_runs(g, name)
    let mut found = false
    for path in runs {
      if path.filter(t => t.layer == "via").length() < 3 {
        fixed.append(path)
        continue
      }
      guard !found && path[0].layer == "F.Cu" else { fail("Not a front fork") }
      let mut at = 0
      while path[at].layer != "via" {
        at += 1
      }
      at += 1
      let mut i = extra.to_int()
      while i > 0 && at < path.length() - 1 && path[at].layer == "B.Cu" {
        at += 1
        i -= 1
      }
      guard path[at].layer == "B.Cu" else { fail("No rear tap") }
      fixed.append(path[at:].to_owned())
      removed.append(path[:at].to_owned())
      jobs.push((name, r_xy(pin.cell), (path[at].x, path[at].y)))
      found = true
    }
    guard found else { fail("No long fork") }
  }
  let board = { ..g, traces: fixed, }
  let open = h_unstitch(board, removed)
  let grid = RGrid::new(
    { ..k_router(open), traces: open.traces.copy(), width: 122000, },
    split=true,
    bores=g_bores(g),
  )
  let ts = []
  for (n, a, z) in jobs {
    let order = if step is { "front": true, .. } { "01" } else { "1" }
    let q = h_walk(
      grid,
      n,
      a,
      z,
      order,
      seed.to_int(),
      FixedArray::make(0, false),
    )
    guard !q.is_empty() else { fail("No rear corridor " + n) }
    for t in q {
      grid.paint(t)
      grid.r.traces.push(t)
    }
    ts.append(q)
  }
  let keep = fixed.filter(t => {
    t.net != "GND" ||
    t.layer != "via" ||
    open.traces.contains(t) ||
    !ts.any(q => foreign_touch(q, t, clearance=105))
  })
  let h = { ..g, traces: keep + ts, }
  h_change(
    h,
    { "grade": true, "phase": true, "surface": true, "match": [root] },
    group,
    direct,
  )
}
