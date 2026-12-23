///|
/// A path between solder lands / branch points can move without
/// changing the tree. Keep the other polarity in the clearance raster.
fn g_choices(
  g : Geometry,
  b : FGroup,
  n : String,
  choices : Array[Array[@t1.Track]],
) -> Unit {
  let runs = g_runs(g, n)
  if runs.is_empty() {
    return
  }
  let fixed = g.traces.filter(t => t.net != n)
  let r = { ..k_router(g), traces: fixed, width: 122000, }
  let grid = RGrid::new(r, split=true)
  let net : SNet = { name: n, id: grid.owners[n], tree: [], }
  let mask = FixedArray::make(RC, false)
  for t in fixed {
    if t.net == "GND" && t.layer == "via" {
      t_cover(mask, t.x, t.y, radius=1490)
    }
  }
  for p in g.parts {
    for a in p.pads {
      if a.net == "GND" && a.drill > 0 {
        t_cover(mask, a.x, a.y, radius=1490)
      }
    }
  }
  let s = SRoute::new(grid, returns=mask)
  let head = fixed.length()
  let rest = fixed.filter(t => {
    b.nets.contains(t.net) && t.net.has_suffix(n[n.length() - 2:].to_owned())
  })
  for i, path in runs {
    let first = path[0]
    let last = path.last().unwrap()
    if first.layer == "via" || last.layer == "via" || k_sum(path) < 1 {
      continue
    }
    let a : RPin = {
      address: n,
      cell: r_cell(first.x, first.y, t_layer(first.layer)),
      hole: false,
    }
    let z : RPin = {
      address: n,
      cell: r_cell(last.u, last.v, t_layer(last.layer)),
      hole: false,
    }
    if a.cell / RC > 1 || z.cell / RC > 1 {
      continue
    }
    let kept = []
    for j, other in runs {
      if i != j {
        kept.append(other)
      }
    }
    let branch = u_branch(a, z)
    for fee in [-1, -2, -3] {
      s.fee = fee
      for rev in [true, false] {
        for transfer in [0, 770, -140] {
          let p = s.search(
            net,
            branch,
            rev,
            external=true,
            laminate=true,
            transfer~,
          )
          if p.is_empty() {
            continue
          }
          branch.path = p
          s.emit(net, branch)
          let ts = fixed[head:].to_owned()
          while fixed.length() > head {
            ignore(fixed.pop())
          }
          if ts.is_empty() ||
            ts.any(t => f_rt5(t) || kept.any(q => foreign_touch(t, q))) {
            continue
          }
          let next = f_canonical(kept + ts) + rest
          if !choices.contains(next) {
            choices.push(next)
          }
        }
      }
    }
  }
}

///|
struct GLegOption {
  tracks : Array[@t1.Track]
  ends : Array[EPath]
  stubs : Int32
  length : Double
  holes : Int32
}

///|
fn g_splice(g : Geometry, b : FGroup, direct : Set[String]) -> Geometry raise {
  let fixed = g.traces.filter(t => !b.nets.contains(t.net))
  let layers = g.traces.filter(t => b.nets.contains(t.net))
  let base = b.keys.map(k => e_pair(g, k, direct))
  let current_delta = base.fold(init=0, (a, p) => a + p.gap())
  let names = Set::from_iter(b.nets.iter())
  let current_holes = layers.filter(t => t.layer == "via").length()
  let current_stubs = layers
    .filter(t => t.layer == "via" && t_stub_layers(t, layers) != (1, 6))
    .length() -
    g_drill_plan({ ..g, traces: layers, }, names).length()
  let menu : Array[Array[GLegOption]] = []
  for suffix in ["_P", "_N"] {
    let choices = [layers.filter(t => t.net.has_suffix(suffix))]
    for n in b.nets {
      if n.has_suffix(suffix) {
        g_choices(g, b, n, choices)
      }
    }
    if b.roots.length() == 2 {
      let n = b.roots[0] + suffix
      let m = b.roots[1] + suffix
      let left = choices.map(q => q.filter(t => t.net == n))
      let right = choices.map(q => q.filter(t => t.net == m))
      for a in left {
        for c in right {
          if a == left[0] ||
            c == right[0] ||
            a.any(t => c.any(q => foreign_touch(t, q, clearance=100))) {
            continue
          }
          let mixed = a + c
          if !choices.contains(mixed) {
            choices.push(mixed)
          }
        }
      }
    }
    let list = []
    for ts in choices {
      let view = { ..g, traces: ts, }
      let blind = g_drill_plan(view, names) catch { _ => continue }
      let holes = ts.filter(t => t.layer == "via")
      let mut stubs = 0
      for t in holes {
        if !g_landed(t, blind, t_stub_layers(t, ts)) {
          stubs += 1
        }
      }
      let ends = b.keys.map(k => {
        let (p, n, side) = e_nets(k, direct)
        e_leg(view, if suffix == "_P" { p } else { n }, side)
      }) catch {
        _ => continue
      }
      list.push(GLegOption::{
        tracks: ts,
        ends,
        holes: holes.length(),
        stubs,
        length: k_sum(ts),
      })
    }
    menu.push(list)
  }
  let candidates = []
  for p in menu[0] {
    for n in menu[1] {
      let mut gap = 0
      let mut fork = 0.0
      let mut delay = 0.0
      let mut skew = 0.0
      for i, pin in p.ends {
        fork = fork.max(
          (pin.mm - n.ends[i].mm - p.ends[0].mm + n.ends[0].mm).abs(),
        )
        delay = delay.max(
          (pin.ps - n.ends[i].ps - (pin.mm - n.ends[i].mm) * 5.92).abs(),
        )
        gap += (pin.vias - n.ends[i].vias).abs()
        skew = skew.max((pin.mm - n.ends[i].mm).abs())
      }
      let stubs = p.stubs + n.stubs
      let holes = p.holes + n.holes
      if gap > current_delta ||
        stubs > current_stubs ||
        skew > 6 ||
        holes > current_holes + 2 {
        continue
      }
      if gap == current_delta &&
        stubs == current_stubs &&
        holes >= current_holes {
        continue
      }
      if p.tracks.any(t => n.tracks.any(q => foreign_touch(t, q, clearance=100))) {
        continue
      }
      let price = (gap * 50 + stubs * 30 + holes * 4).to_double() +
        p.length +
        n.length +
        skew * 3 +
        (if b.keys.length() > 1 { fork * 200 + delay * 0.8 } else { 0.0 })
      candidates.push((price, p.tracks + n.tracks))
    }
  }
  candidates.sort_by((x, y) => x.0.compare(y.0))
  let mut result = g
  let mut label = "hold"
  let mut lowest = 1.0e10
  if !candidates.is_empty() {
    let s = SRoute::new(
      RGrid::new({ ..k_router(g), traces: fixed, width: 122000, }),
    )
    s.bundle = true
    s.fee = -1
    let previous = RAudit::new(g.parts, Set([]))
    previous.pairs(g, sections=b.roots)
    for i, (cost, ts) in candidates {
      if i >= (if b.keys.length() > 1 { 60 } else { 32 }) {
        break
      }
      let (board, _, msg) = g_grade(
        s,
        { ..g, traces: fixed + ts, },
        [b],
        direct,
        ts,
      ) catch {
        _ => continue
      }
      let after = b.keys.map(k => e_pair(board, k, direct))
      let worst = after.fold(init=0.0, (a, p) => a.max(p.delay()))
      if after.any(p => p.skew() > 0.25) || worst > 8.1 {
        continue
      }
      let audit = RAudit::new(g.parts, Set([]))
      audit.pairs(board, sections=b.roots)
      if b.roots.any(n => {
          audit.screens[n].outside() ||
          (audit.screens[n].coupled == 0 && previous.screens[n].coupled > 0)
        }) {
        continue
      }
      let price = cost + worst * 1.2
      if price < lowest {
        lowest = price
        result = board
        label = msg
      }
    }
  }
  println(
    "tree " +
    b.roots[0] +
    " \{menu[0].length()} × \{menu[1].length()} / \{candidates.length()} " +
    label,
  )
  result
}
