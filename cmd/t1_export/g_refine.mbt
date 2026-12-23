///|
/// Revisit a pair without disturbing its pad escapes or shared branches.
/// An inner-to-inner move must move the actual copper between the two
/// barrels. A change to the nominal drill table alone is never a candidate.
fn g_refine(g : Geometry, b : FGroup, direct : Set[String]) -> Geometry raise {
  let high = Set::from_iter(b.nets.iter())
  let old = g.traces.filter(t => high.contains(t.net))
  let fixed = g.traces.filter(t => !high.contains(t.net))
  let view = { ..g, traces: old, }
  let partial = g_drill_plan(view, high)
  let count = b.roots.fold(init=0, (a, k) => {
    a + t_pair(view, k, bores=partial).stubs
  })
  let before = b.keys.map(k => e_pair(g, k, direct))
  let audit = RAudit::new(g.parts, Set([]))
  audit.pairs(g, sections=b.roots)
  let gaps = before.fold(init=0, (x, p) => x + p.gap())
  let bad = b.roots.filter(n => audit.screens[n].outside()).length()
  if count + gaps + bad == 0 {
    return g
  }
  let r = { ..k_router(g), traces: fixed, width: 122000, }
  let grid = RGrid::new(r)
  let s = SRoute::new(grid)
  s.bundle = true
  s.fee = -1
  let mut best = 1.0e18
  let mut solution = g
  let mut label = ""
  let tries = []
  for name in b.nets {
    let net : SNet = { id: grid.owners[name], name, tree: [], }
    for (cut, left, right) in e_excursions(view, name) {
      let first = cut[0]
      let last = cut.last().unwrap()
      for z in 0..<4 {
        let layer = r_layer(z)
        if last.width == 0 && right != "*" && right != layer {
          continue
        }
        let gone = cut.filter(t => {
          t.width > 0 &&
          (t != first || layer == left) &&
          (t != last || layer == right)
        })
        let saved = gone.filter(t => t.layer == "via").length()
        if saved == 0 && (cut[1].layer == layer || count == 0) {
          continue
        }
        if saved > gaps {
          continue
        }
        let rest = old.filter(t => !gone.contains(t))
        let a : RPin = {
          address: name,
          cell: r_cell(first.x, first.y, z),
          hole: false,
        }
        let d : RPin = { ..a, cell: r_cell(last.x, last.y, z), }
        for rev in [true, false] {
          let p = s.search(net, u_branch(a, d), rev, single_layer=true)
          if p.length() < 2 || p.any(k => k / RC != z) {
            continue
          }
          let add = []
          u_emit(p, name, add)
          if tries.contains(add) ||
            add.any(t => {
              rest.any(q => foreign_touch(t, q, clearance=101)) || f_rt5(t)
            }) {
            continue
          }
          tries.push(add)
          let ts = rest + add
          if k_sum(ts) > k_sum(old) + 3 {
            continue
          }
          let probe = { ..view, traces: ts, }
          let spans = g_drill_plan(probe, high) catch { _ => continue }
          let stubs = b.roots.fold(init=0, (a, k) => {
            a + t_pair(probe, k, bores=spans).stubs
          })
          if stubs > count || (saved == 0 && stubs == count && bad == 0) {
            continue
          }
          let pairs = b.keys.map(k => e_pair(probe, k, direct)) catch {
            _ => continue
          }
          let mut delta = 0
          for i, pair in pairs {
            if pair.gap() > before[i].gap() || pair.skew() > 5 {
              delta += 100
            }
            delta += pair.gap()
          }
          if delta > gaps {
            continue
          }
          let board = { ..g, traces: fixed + ts, }
          let (candidate, _, msg) = g_grade(s, board, [b], direct, ts) catch {
            _ => continue
          }
          let updated = b.keys.map(k => e_pair(candidate, k, direct))
          if updated.any(p => p.skew() > 0.25) {
            continue
          }
          if updated.fold(init=0.0, (a, p) => a.max(p.delay())) >
            before.fold(init=0.0, (a, p) => a.max(p.delay())).max(2.0) +
            0.000001 {
            continue
          }
          let post = RAudit::new(g.parts, Set([]))
          post.pairs(candidate, sections=b.roots)
          let faults = b.roots.filter(n => post.screens[n].outside()).length()
          if faults > bad ||
            b.roots.any(n => {
              post.screens[n].coupled == 0 && audit.screens[n].coupled > 0
            }) {
            continue
          }
          if faults == bad && delta == gaps && stubs == count {
            continue
          }
          let revised = candidate.traces[fixed.length():].to_owned()
          let price = (faults * 100 + delta * 100 + stubs * 30).to_double() +
            k_sum(revised) +
            updated.fold(init=0.0, (a, p) => a + p.delay()) +
            revised.length().to_double() * 0.08
          if price < best {
            solution = candidate
            label = name +
              " " +
              layer +
              " stubs \{count}→\{stubs} via Δ \{gaps}→\{delta} " +
              msg
            best = price
          }
        }
      }
    }
  }
  if label != "" {
    println(label)
  }
  solution
}
