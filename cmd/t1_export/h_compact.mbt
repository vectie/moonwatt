///|
/// Remove duplicate copper and unnecessary corners in a differential
/// tree only if *both* active endpoint paths retain timing and sequence.
fn h_compact(
  g : Geometry,
  all : Array[FGroup],
  direct : Set[String],
) -> Geometry raise {
  let mut h = g
  for b in all {
    let before = b.keys.map(k => e_pair(h, k, direct))
    let locked = h.traces.filter(t => !b.nets.contains(t.net))
    let group = h.traces.filter(t => b.nets.contains(t.net))
    let local_board = f_local(h, group)
    let mut live = group
    for n in b.nets {
      let old = live.filter(t => t.net == n)
      let runs = g_runs(h, n)
      if runs.is_empty() {
        continue
      }
      let rest = live.filter(t => t.net != n)
      let root = n[:n.length() - 2].to_owned()
      let area = {
        ..local_board,
        traces: local_board.traces.filter(t => !b.nets.contains(t.net)) + live,
      }
      let screen = RAudit::new(h.parts, Set([]))
      screen.pairs(area, sections=[root])
      let init = screen.screens[root]
      for i, run in runs {
        if run.length() < 2 ||
          run[0].layer == "via" ||
          run.last().unwrap().layer == "via" {
          continue
        }
        let result = g_shortcut(area, run)
        if result.length() >= run.length() ||
          h_order(result) != h_order(run) ||
          result.any(t => t.layer != "via" && !u_cells(t).all(s_usable)) {
          continue
        }
        runs[i] = result
        let q = { ..h, traces: rest + runs.flatten(), }
        let keep = b.keys.all(k => {
          let p = e_pair(q, k, direct) catch { _ => return false }
          before.contains(p)
        })
        if !keep {
          runs[i] = run
        }
      }
      let next = runs.flatten()
      if next.length() > old.length() || k_sum(next) > k_sum(old) + 0.00001 {
        continue
      }
      if next.length() == old.length() && k_sum(next) > k_sum(old) - 0.001 {
        continue
      }
      let check = {
        ..area,
        traces: area.traces.filter(t => t.net != n) + next,
      }
      let tested = RAudit::new(h.parts, Set([]))
      tested.pairs(check, sections=[root])
      let m = tested.screens[root]
      if m.outside() || m.coupled <= 0 || m.spacing > init.spacing + 0.01 {
        continue
      }
      if !b.keys.all(k => {
          let p = e_pair(check, k, direct) catch { _ => return false }
          before.contains(p)
        }) {
        continue
      }
      live = rest + next
    }
    if live.length() < group.length() || k_sum(live) < k_sum(group) - 0.001 {
      println(
        "dedup " +
        b.roots[0] +
        " " +
        r_fmt(k_sum(group) - k_sum(live)) +
        "mm \{group.length()-live.length()}s",
      )
      h = { ..h, traces: locked + live, }
    }
  }
  h
}
