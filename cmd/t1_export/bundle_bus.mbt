///|
fn f_bus(
  u : UField,
  g : Geometry,
  groups : Array[FGroup],
  bank : Map[String, Array[@t1.Track]],
  direct : Set[String],
  audit : RAudit,
  prefix : String,
  log : Array[Json],
) -> Geometry raise {
  let lanes = groups.filter(b => b.keys[0].has_prefix(prefix))
  let nets = lanes.map(b => b.nets).flatten()
  let roots = lanes.map(b => b.roots[0])
  let fixed = f_local(
    { ..g, traces: g.traces.filter(t => !nets.contains(t.net)), },
    g.traces.filter(t => nets.contains(t.net)),
  )
  let mut best = []
  let mut cost = 1000000.0
  let mut count = 0
  let mut complete = 0
  let mut tuned = 0
  for name in nets {
    u.stamp(bank[name], -1)
  }
  let styles : Array[UStyle] = [
    { via: 380, stub: 1600, inner: 6, bend: 16, parallel: 0, split: 0, },
    { via: 790, stub: 1600, inner: 9, bend: 32, parallel: 2, split: 0, },
    { via: 210, stub: 1500, inner: 3, bend: 9, parallel: 1, split: 0, },
  ]
  let sorted = nets.copy()
  fn y(name : String) {
    let (a, b) = u.ends[name][0]
    (if a.address.has_prefix("P") { a.cell } else { b.cell }) % RC / RX
  }
  sorted.sort_by((a, b) => y(a).compare(y(b)))
  let s = u.engine
  let market = {
    ..s,
    history: FixedArray::make(5 * RC, 0),
    use_count: FixedArray::make(5 * RC, 0),
  }

  let masks = if prefix.has_suffix("DSI_TX_") {
    [0, 1, 2, 3, 4, 5, 6, 7]
  } else {
    [0]
  }
  for mask in masks {
    let keep = roots.filter(r => {
      (r.has_suffix("_D3") && mask % 2 == 1) ||
      (r.has_suffix("_CLK") && mask / 2 % 2 == 1) ||
      (r.has_suffix("_D0") && mask >= 4)
    })
    let active = sorted.filter(n => {
      !keep.any(r => n == r + "_P" || n == r + "_N")
    })
    let locked = sorted
      .filter(n => !active.contains(n))
      .map(n => bank[n])
      .flatten()
    if locked.any(t => {
        fixed.traces.any(q => {
          q.net == "GND" && foreign_touch(t, q, clearance=100)
        })
      }) {
      continue
    }
    u.stamp(locked, 1)
    for stage in 0..<2 {
      for rev in [false, true] {
        for style in styles {
          count += 1
          let all = f_negotiate(u, market, active, rev, style, stage)
          if all.is_empty() {
            continue
          }
          complete += 1
          let mut ts = all + locked
          let mut ok = true
          for root in roots {
            let pair = ts.filter(t => {
              t.net == root + "_P" || t.net == root + "_N"
            })
            guard u.choice(root, pair) is Some(c) else {
              ok = false
              break
            }
            let rest = ts.filter(t => !pair.contains(t))
            let balanced = u.balance([root], c, fixed.traces + rest)
            if balanced.error() > 0.25 {
              ok = false
              break
            }
            ts = rest + balanced.copper
          }
          if !ok {
            continue
          }
          tuned += 1
          let h = e_impedance(
            { ..fixed, traces: fixed.traces + ts, },
            sections=roots,
          )
          let trial = h.traces[fixed.traces.length():].to_owned()
          if trial.any(t => e_keepout(e_part(g, "X202"), t, 300)) {
            continue
          }
          let layout = { ..g, traces: h.traces, }
          let paths = roots.map(k => e_pair(layout, k, direct))
          if paths.any(p => {
              p.skew() > 0.25 ||
              p.delay() > e_pair(g, p.name, direct).delay() + 1.0 ||
              p.gap() > e_pair(g, p.name, direct).gap()
            }) {
            continue
          }
          audit.pairs(layout, sections=roots)
          let mut price = k_sum(trial) * 3.0 + trial.length().to_double()
          for k in roots {
            let q = audit.screens[k]
            price += q.worst +
              q.spacing * 8.0 -
              q.coupled +
              (if q.spacing > 0 { 90.0 } else { 0.0 })
          }
          price += paths.fold(init=0.0, fn(v, p) {
            v + p.gap().to_double() * 35
          })

          if roots.all(k => {
              !audit.screens[k].outside() && audit.screens[k].coupled > 0
            }) &&
            price < cost {
            best = trial
            cost = price
          }
        }
      }
    }

    u.stamp(locked, -1)
  }
  log.push({
    "family": if prefix.has_suffix("DSI_TX_") {
      "MIPI DSI"
    } else {
      "MIPI CSI0"
    },
    "complete": complete,
    "tuned": tuned,
    "trials": count,
    "changed": !best.is_empty(),
  })
  if !best.is_empty() {
    for n in nets {
      bank[n] = best.filter(t => t.net == n)
    }
  }
  for name in nets {
    u.stamp(bank[name], 1)
  }
  if best.is_empty() {
    g
  } else {
    { ..g, traces: g.traces.filter(t => !nets.contains(t.net)) + best, }
  }
}

///|
/// History applies only to the selected bus. Fixed copper and unrelated
/// channels stay hard obstacles. One layer transfer per opposite-face leg.
fn f_negotiate(
  u : UField,
  m : SRoute,
  seq : Array[String],
  reverse : Bool,
  style : UStyle,
  stage : Int32,
) -> Array[@t1.Track] {
  let s = u.engine
  let paths : Map[String, SBranch] = Map([])
  let used = Set([])
  let mut missing = false
  let mut success = false
  for pass in 0..<38 {
    m.fee = 12 + pass * 4
    for j in 0..<seq.length() {
      let name = seq[(j + stage * 3 + pass) % seq.length()]
      let node = u.pins[name]
      let (a, b) = u.ends[name][0]
      let leg = paths.get_or_init(name, () => u_branch(a, b))
      if !leg.path.is_empty() {
        m.paint(leg, -1)
      }
      let rev = if stage == 2 { reverse != (pass % 2 == 0) } else { reverse }
      leg.path = s.search(node, leg, rev, style~, market=m)
      if leg.path.is_empty() {
        missing = true
        break
      }
      m.paint(leg, 1)
    }
    if missing {
      break
    }
    let mut conflicts = 0
    for _, leg in paths {
      m.paint(leg, -1)
      for i, k in leg.path {
        let via = i > 0 && leg.path[i - 1] / RC != k / RC
        let pos = if via { 4 * RC + k % RC } else { k }
        if m.use_count[pos] > 0 {
          conflicts += 1

          m.history[pos] += if via { 80 } else { 18 }
          used.insert(pos)
        }
      }
      m.paint(leg, 1)
    }
    if conflicts == 0 {
      success = true
      break
    }
  }
  let start = s.g.r.traces.length()
  for name, leg in paths {
    if !leg.path.is_empty() {
      m.paint(leg, -1)
    }
    if success {
      s.emit(u.pins[name], leg)
    }
  }
  for k in used {
    m.history[k] = 0
  }
  let result = s.g.r.traces[start:].to_owned()
  while s.g.r.traces.length() > start {
    ignore(s.g.r.traces.pop())
  }

  result
}
