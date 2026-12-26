///|
/// Exchange part of a ground fan's clearance for signal launch space.
/// Preserve the ground terminals on both faces, including stars that
/// originally had overlapping leads, and recheck all returns afterwards.
fn m_relief(h : Geometry, origin : XY, goal : XY) -> Geometry raise {
  let (x, y) = goal
  guard h.traces
    .iter()
    .find_first(t => t.net == "GND" && t.layer == "via" && (t.x, t.y) == origin)
    is Some(ground) &&
    @opt.distance(x, y, ground.x, ground.y) <= 0.5 else {
    fail("Unknown return fan")
  }
  let (open, ends) = if h.traces.any(t => {
      t.net == "GND" &&
      t.layer != "via" &&
      ((t.x, t.y) == origin || (t.u, t.v) == origin)
    }) {
    k_release(h, ground.x, ground.y)
  } else {
    ({ ..h, traces: h.traces.filter(t => t != ground), }, [])
  }
  guard h_clear(k_router(open), "GND", "via", x, y, ground.width / 2 + 2) else {
    // h_clear adds its own 100 µm copper clearance.
    fail("Return space " + pos(x, y))
  }
  let added = [{ ..ground, x, y, u: x, v: y, }]
  for e in ends {
    let options = [true, false].map(first => {
      g_octant(e, (e.x, e.y), goal, first)
    })
    guard options.iter().find_first(path => path.all(t => e_clear(open, t)))
      is Some(path) else {
      fail("Return lead")
    }
    added.append(path)
  }
  { ..h, traces: open.traces + f_canonical(added), }
}

///|
/// Co-design both outer launches of a through via. The run graph keeps
/// forks and pads locked. Integrate the exposed path inside the nominal
/// antipad on both reference planes before independent zone refill.
fn m_shadow(lines : Array[@t1.Track], v : @t1.Track) -> Double {
  let mut mm = 0.0
  let radius = v.width / 2 + 110
  for t in lines {
    if t.layer == "via" || to_segment(t, v.x, v.y) >= radius.to_double() {
      continue
    }
    let steps = (@opt.length(t) * 200).ceil().to_int().max(1)
    let mut hit = 0
    for i in 0..<steps {
      let x = t.x + (t.u - t.x) * (2 * i + 1) / (2 * steps) - v.x
      let y = t.y + (t.v - t.y) * (2 * i + 1) / (2 * steps) - v.y
      if x * x + y * y < radius * radius {
        hit += 1
      }
    }
    mm += @opt.length(t) * hit.to_double() / steps.to_double()
  }
  mm
}

///|
fn m_launch(
  board : Geometry,
  groups : Array[FGroup],
  direct : Set[String],
  targets : Array[String],
  limit : Double,
  refit~ : Bool = false,
  recover~ : Bool = false,
) -> Geometry raise {
  let mut h = board
  let grounds = h.traces.filter(t => t.net == "GND" && t.layer == "via")
  for via in board.traces {
    if via.layer != "via" || !s_monitored(via.net) {
      continue
    }
    let n = via.net
    let remote = @opt.reference_gap(via, h.parts, grounds).unwrap_or(99) > limit
    if (!remote || recover) && !targets.contains(n) {
      continue
    }
    let runs = g_runs(h, n)
    guard groups.iter().find_first(b => b.nets.contains(n)) is Some(group) &&
      group.roots.iter().find_first(s => n == s + "_N" || n == s + "_P")
      is Some(root) else {
      continue
    }
    let old = group.keys.map(k => e_pair(h, k, direct))
    let base = h.traces.filter(t => t.net == n)
    let view = f_local(h, base)
    let fixed = view.traces.filter(t => t.net != n)
    let audit = RAudit::new(view.parts, Set([]))
    fn screen(lines : Array[@t1.Track]) {
      audit.pairs({ ..view, traces: fixed + lines, }, sections=[root])
      audit.screens[root]
    }
    let prev = screen(base)
    let start = m_shadow(base, via)
    if !remote && start < 0.626 {
      continue
    }
    let mut best = if remote { 99.0 } else { start - 0.008 }
    let mut choice = None
    let frame = e_box(
      { ..view, traces: fixed + base.filter(t => t != via), },
      via.x,
      via.y,
      9400,
      9400,
    )
    let router = k_router(frame)
    for id, path in runs {
      for k, t in path {
        if t != via || k == 0 || k + 1 >= path.length() {
          continue
        }
        let reach = if refit { 0 } else if recover { 10 } else { 7 }
        for dx in -reach..<=reach {
          for dy in -reach..<=reach {
            let x = t.x + dx * RS
            let y = t.y + dy * RS
            let v = { ..t, x, y, u: x, v: y, }
            if @opt.reference_gap(v, h.parts, grounds).unwrap_or(99) >
              (if recover && n == "USB3_OTG0_SSTX1_N" { 1.92 } else { limit }) ||
              !h_clear(router, n, "via", x, y, 205) ||
              frame.parts.any(p => {
                p.pads.any(a => a.drill > 0 && i_land_gap(p, a, x, y) < 401)
              }) {
              continue
            }
            for a in 1..<=k.min(5) {
              let left = path[k - a]
              if left.layer != path[k - 1].layer {
                break
              }
              let head = path[:k - a].to_owned()
              let p = (left.x, left.y)
              if p == (x, y) {
                continue
              }
              for b in 1..<=(path.length() - k - 1).min(5) {
                let right = path[k + b]
                if right.layer != path[k + 1].layer {
                  break
                }
                let q = (right.u, right.v)
                if q == (x, y) {
                  continue
                }
                let tail = path[k + b + 1:].to_owned()
                let orig = path[k - a:k + b + 1].to_owned()
                let delta = k_sum(g_octant(left, p, (x, y), true)) +
                  k_sum(g_octant(right, (x, y), q, true)) -
                  k_sum(orig)
                if delta.abs() >
                  (if recover {
                    1.2
                  } else if remote || refit {
                    0.00001
                  } else {
                    0.5
                  }) {
                  continue
                }
                let slide = (
                    refit || n.has_prefix("HDMI_") || n == "TYPEC0_TX2_N"
                  ) &&
                  dx == 0 &&
                  dy == 0 &&
                  delta.abs() < 0.00001
                let ls = if recover {
                  n_arms(left, p, (x, y), true)
                } else if slide {
                  m_shapes(left, (x, y))
                } else {
                  [
                    g_octant(left, p, (x, y), true),
                    g_octant(left, p, (x, y), false),
                  ]
                }
                for l in ls {
                  if (
                      head.last() is Some(z) &&
                      z.layer == left.layer &&
                      !n_join(z, l[0], recover)
                    ) ||
                    !l.all(s => e_clear(frame, s)) {
                    continue
                  }
                  let rs = if recover {
                    n_arms(right, (x, y), q, false)
                  } else if slide {
                    m_shapes({ ..right, x, y, }, q)
                  } else {
                    [
                      g_octant(right, (x, y), q, true),
                      g_octant(right, (x, y), q, false),
                    ]
                  }
                  for r in rs {
                    if (
                        tail is [z, ..] &&
                        z.layer == right.layer &&
                        !n_join(r.last().unwrap(), z, recover)
                      ) ||
                      !r.all(s => e_clear(frame, s)) {
                      continue
                    }
                    let repl = head + l + [v] + r + tail
                    runs[id] = repl
                    let next = runs.flatten()
                    runs[id] = path
                    let exposure = m_shadow(next, v)
                    let score = if recover {
                      exposure +
                      0.0001 * (dx.abs() + dy.abs()).to_double() +
                      delta.abs() * 0.005
                    } else {
                      exposure +
                      0.0002 * (dx.abs() + dy.abs()).to_double() +
                      delta.abs() * 0.02
                    }
                    if score >= best ||
                      next
                      .filter(s => s.layer != "via" && to_segment(s, x, y) < 1)
                      .length() !=
                      2 {
                      continue
                    }
                    let now = screen(next)
                    if now.outside() ||
                      now.coupled <= 0 ||
                      now.worst > prev.worst.max(now.target.to_double() * 0.095) ||
                      (
                        !recover &&
                        now.spacing >
                        prev.spacing + (if refit { 0.00001 } else { 0.8 })
                      ) {
                      continue
                    }
                    let mut trial = {
                      ..h,
                      traces: h.traces.filter(s => s.net != n) + next,
                    }
                    if delta.abs() > 0.00001 {
                      if !recover && group.keys.length() != 1 {
                        continue
                      }
                      let tune = if recover && group.keys.length() > 1 {
                        { ..group, nets: ["USB2_OTG0_D_P", "USB2_OTG0_D_N"], }
                      } else {
                        group
                      }
                      trial = g_window(
                        trial,
                        tune,
                        surface=true,
                        direct,
                        phase=!recover,
                        fine=true,
                      ) catch {
                        _ => continue
                      }
                      let tuned = trial.traces.filter(s => s.net == n)
                      if m_shadow(tuned, v) > exposure + 0.001 {
                        continue
                      }
                      let check = screen(tuned)
                      if check.outside() ||
                        check.coupled <= 0 ||
                        (!recover && check.spacing > prev.spacing + 0.8) {
                        continue
                      }
                    }
                    if !group.keys.all(key => {
                        let pair = e_pair(trial, key, direct) catch {
                          _ => return false
                        }
                        pair.skew() < 0.1 &&
                        pair.gap() == 0 &&
                        old.any(o => {
                          o.name == key &&
                          o.delay() + (if recover { 0.012 } else { 0.02 }) >=
                          pair.delay() &&
                          o.legs[0].vias == pair.legs[0].vias
                        })
                      }) {
                      continue
                    }
                    best = score
                    choice = Some((trial, v, exposure))
                  }
                }
              }
            }
          }
        }
      }
    }
    if choice is Some((trial, v, exp)) {
      let cost = m_spacing(trial) - m_spacing(h)
      if recover ||
        (refit && cost <= 0.00001) ||
        (!refit && (remote || cost <= 0.8 || start - exp > 0.08)) {
        println(
          "Launch " +
          n +
          " " +
          pos(via.x, via.y) +
          " → " +
          pos(v.x, v.y) +
          " shadow " +
          r_fmt(start) +
          " → " +
          r_fmt(exp) +
          " 3W " +
          r_fmt(cost),
        )
        h = trial
      } else {
        println("Retain " + n + " 3W " + r_fmt(cost))
      }
    } else {
      println(
        "Locked " + n + " " + pos(via.x, via.y) + " shadow " + r_fmt(start),
      )
    }
  }
  h
}

///|
fn m_spacing(g : Geometry) -> Double {
  let audit = RAudit::new(g.parts, Set([]))
  audit.pairs(g)
  audit.screens.values().fold(init=0.0, (s, v) => s + v.spacing)
}
