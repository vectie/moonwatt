///|
fn g_grade(
  s : SRoute,
  board : Geometry,
  groups : Array[FGroup],
  direct : Set[String],
  all : Array[@t1.Track],
) -> (Geometry, Double, String) raise {
  let roots = groups.map(b => b.roots).flatten()
  let outside = board.traces[:board.traces.length() - all.length()].to_owned()
  let fixed = f_local({ ..board, traces: outside, }, all)
  let mut g = { ..fixed, traces: fixed.traces + all, }
  let u = UField::{ engine: s, pins: Map([]), ends: Map([]), disks: Map([]), }
  for b in groups {
    let draft = g_timing(g, b, direct)
    let raw = g
    g = draft
    for n in b.nets {
      let names = if n.has_prefix("SERVICE_") || n.has_prefix("TYPEC0_OTG_") {
        ["A", "B"]
      } else {
        [""]
      }
      u.ends[n] = names.map(side => t_terminals(board, n, side))
    }
    let mut da = 0.0
    let mut db = 0.0
    for k in b.roots {
      let p = u.dist(g.traces, k + "_P").unwrap()
      let n = u.dist(g.traces, k + "_N").unwrap()
      da += p.0 - n.0
      db += p.1 - n.1
    }
    let r = k_router({ ..g, traces: g.traces.copy(), })
    for _ in 0..<2 {
      for k in b.roots {
        if da.abs().max(db.abs()) < 0.1 {
          break
        }
        let (x, y) = u_add(r, u, k, da, db)
        da = x
        db = y
      }
    }
    g = g_timing({ ..g, traces: r.traces, }, b, direct)
    if b.keys.length() == 1 && e_pair(g, b.keys[0], direct).skew() > 0.25 {
      let saved = g
      let init = e_pair(raw, b.keys[0], direct)
      let simple = k_router({ ..raw, traces: raw.traces.copy(), })
      let mut rem = init.legs[0].mm - init.legs[1].mm
      for k in b.roots {
        let (x, _) = u_add(simple, u, k, rem, rem)
        rem = x
      }
      let other = g_timing({ ..raw, traces: simple.traces, }, b, direct)
      if e_pair(other, b.keys[0], direct).skew() <
        e_pair(saved, b.keys[0], direct).skew() {
        g = other
      }
    }
  }
  g = e_impedance(g, sections=roots, strict=true)
  let copper = g.traces[fixed.traces.length():].to_owned()
  let board_next = { ..board, traces: outside + copper, }
  let audit = RAudit::new(board_next.parts, Set([]))
  audit.pairs(g, sections=roots)
  let mut cost = k_sum(copper) + copper.length().to_double() * 0.5
  let mut msg = ""
  let mut sample = 0.0
  let mut near = 0.0
  for b in groups {
    for key in b.keys {
      let p = e_pair(board_next, key, direct)
      msg += " \{p.legs[0].vias}/\{p.legs[1].vias}/" + r_fmt(p.skew())
      cost += p.gap().to_double() * 18000 +
        (if p.skew() > 0.25 {
          50000.0 + p.skew() * 400.0
        } else {
          p.skew() * 60.0 + p.delay() * 8.0
        })
    }
    for k in b.roots {
      let v = audit.screens[k]
      sample += v.coupled
      near += v.spacing
      if v.outside() {
        msg += "!" + k + "=" + r_fmt(v.worst)
        cost += 3000 + v.worst * 10
      }
      if v.coupled == 0 {
        msg += "?" + k
        cost += 4000
      }
      cost += v.spacing * 1.8 - v.coupled * 0.3 + v.worst
    }
  }
  let vias = copper.filter(t => t.layer == "via").length()
  cost += vias.to_double() * 12.0
  (
    board_next,
    cost,
    "\{vias}v " +
    r_fmt(k_sum(copper)) +
    "mm \{copper.length()}s " +
    r_fmt(near) +
    "near " +
    r_fmt(sample) +
    "coupled" +
    msg,
  )
}
