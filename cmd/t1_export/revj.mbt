///|
fn j_parts() -> Array[@t1.Part] {
  @opt.rev_g().map(p => {
    if ["RF0", "RF3", "TP_TDO", "RP22", "TP_PG2"].contains(p.id) {
      return { ..p, group: "Rear " + p.group, }
    }
    if !j_bypass(p.id) {
      return p
    }
    let (_, x, y, turns, _, _) = j_pairs()
      .iter()
      .find_first(a => a.0 == p.id)
      .unwrap()
    @opt.place(p, x, y, turns~)
  })
}

///|
fn j_lands(
  ps : Array[@t1.Part],
  t : @t1.Track,
  gap : Int32,
) -> Array[(@t1.Part, @t1.Pad)] {
  let out = []
  for p in ps {
    for a in p.pads {
      if a.drill == 0 &&
        (a.x - t.x).abs() < a.w / 2 + gap &&
        (a.y - t.y).abs() < a.h / 2 + gap &&
        i_land_gap(p, a, t.x, t.y) < gap.to_double() {
        out.push((p, a))
      }
    }
  }
  out
}

///|
/// End inside the land. Keep the original ball centre for the supply audit.
fn j_contact(p : @t1.Part, a : @t1.Pad, at : XY) -> XY {
  if p.footprint == "FTG256" {
    return (a.x, a.y)
  }
  let dx = (a.w / 2 - 105).max(0)
  let dy = (a.h / 2 - 105).max(0)
  (at.0.max(a.x - dx).min(a.x + dx), at.1.max(a.y - dy).min(a.y + dy))
}

///|
fn j_near(r : Router, v : @t1.Track) -> Router {
  {
    ..r,
    parts: r.parts.filter(p => {
      (p.x - v.x).abs() < p.w / 2 + 4500 && (p.y - v.y).abs() < p.h / 2 + 4500
    }),
    traces: r.traces.filter(t => t != v && to_segment(t, v.x, v.y) < 4.0e3),
  }
}

///|
fn j_layer(p : @t1.Part) -> String {
  if @opt.rear(p) {
    "B.Cu"
  } else {
    "F.Cu"
  }
}

///|
fn Router::escape_j(
  r : Router,
  v : @t1.Track,
  step : Int32,
  gap : Int32,
) -> Unit {
  let owners = j_lands(r.parts, v, gap)
  if owners.is_empty() || owners.any(o => o.0.id == "U23" && o.1.id == "57") {
    return
  }
  let window = j_near(r, v)
  let old = (v.x, v.y)
  let attached = window.traces.filter(s => {
    s.net == v.net && ((s.x, s.y) == old || (s.u, s.v) == old)
  })
  let mut best = 1.0e9
  let mut plan = None
  fn try_at(at : XY) -> Unit {
    let dist = @opt.distance(at.0, at.1, v.x, v.y)
    if dist > 1.65 ||
      dist * 0.5 >= best ||
      !h_clear(window, v.net, "via", at.0, at.1, 225, same=gap) {
      return
    }
    let patch = { ..window, traces: [], }
    let mut cost = dist * 0.50
    fn lead(l : String, a : XY, b : XY, w : Int32) -> Bool {
      if a == b {
        return true
      }
      if !h_lead_clear(window, v.net, l, a, b, w) {
        return false
      }
      patch.line(v.net, l, a, b, w)
      true
    }
    for (p, a) in owners {
      let l = j_layer(p)
      let w = if @opt.is_signal(v.net) {
        120
      } else if p.id.has_prefix("LP") {
        400
      } else {
        220
      }
      if !lead(l, j_contact(p, a, at), at, w) {
        return
      }
    }
    for s in attached {
      let end = if (s.x, s.y) == old { (s.u, s.v) } else { (s.x, s.y) }
      if owners.any(o => {
          j_layer(o.0) == s.layer && i_land_gap(o.0, o.1, end.0, end.1) <= 0.0
        }) {
        continue
      }
      if @opt.distance(end.0, end.1, v.x, v.y) < 4.0 &&
        lead(s.layer, end, at, s.width) {
        cost -= @opt.length(s)
      } else {
        patch.traces.push(s)
        if !lead(s.layer, old, at, s.width) {
          return
        }
        cost -= @opt.length(s)
      }
    }
    for t in patch.traces {
      cost += @opt.length(t)
    }
    if cost < best {
      best = cost
      patch.line(v.net, "via", at, at, 450)
      plan = Some(patch.traces)
    }
  }
  let n = 1600 / step
  for i in -n..<=n {
    for k in -n..<=n {
      try_at((v.x + i * step, v.y + k * step))
    }
  }
  // Narrow BGA corridors between adjacent 1 mm rows and JTAG lines.
  if plan is None && gap == 256 {
    for (p, a) in owners {
      if p.footprint != "FTG256" {
        continue
      }
      for (dx, dy) in [(465, 40), (455, 110), (460, 100), (450, 125)] {
        for sx in [-1, 1] {
          for sy in [-1, 1] {
            try_at((a.x + dx * sx, a.y + dy * sy))
            try_at((a.x + dy * sx, a.y + dx * sy))
          }
        }
      }
    }
  }
  if plan is Some(add) {
    r.traces.retain(s => s != v && !attached.contains(s))
    r.traces.append(add)
  }
}

///|
fn j_trial(
  ps : Array[@t1.Part],
  seed : Array[@t1.Track],
  step : Int32,
  reverse : Bool,
) -> Array[@t1.Track] {
  let r : Router = {
    parts: ps,
    width: @opt.D_WIDTH,
    height: @opt.D_HEIGHT,
    mode: 9,
    pads: Map([]),
    traces: seed.copy(),
  }
  r.core_j()
  r.bypass_j()
  r.links_j()
  for gap in [325, 256] {
    let vias = r.traces.filter(t => t.layer == "via")

    for v in (if reverse { vias.rev() } else { vias }) {
      if v.net == "A_RX" ||
        @opt.local_returns().contains(v.net) ||
        (v.x >= 79900 && v.x <= 86400 && v.y >= 13000 && v.y <= 21500) {
        continue
      }
      r.escape_j(v, step, gap)
    }
  }
  r.surface_j()
  r.tidy_j()
  r.traces
}
