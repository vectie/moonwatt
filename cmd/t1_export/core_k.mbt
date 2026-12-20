///|
/// Local descent keeps the existing F.Cu ball and B.Cu bypass topology.
/// Each proposed via moves every attached endpoint. Preserve direct
/// supply drops, even for balls without a dedicated bypass.
fn k_chip(r : Router) -> @t1.Part {
  r.parts.iter().find_first(p => p.id == "U22").unwrap()
}

///|
fn k_leg(r : Router, p : @t1.Part, a : @t1.Pad) -> @t1.Track {
  r.traces
  .iter()
  .find_first(t => {
    t.layer == j_layer(p) && a.net == t.net && i_land_gap(p, a, t.x, t.y) <= 0.0
  })
  .unwrap()
}

///|
fn k_caps(r : Router) -> Array[@t1.Part] {
  r.parts.filter(p => p.id.has_prefix("CF0") && p.pads[0].net == "FP10")
}

///|
fn k_rails(r : Router) -> Array[@t1.Track] {
  let p = k_chip(r)
  p.pads.filter(a => a.net == "FP10").map(a => k_leg(r, p, a))
}

///|
fn k_pitch(a : @t1.Track, b : @t1.Track) -> Double {
  @opt.distance(a.u, a.v, b.u, b.v)
}

///|
fn k_return(t : @t1.Track, vs : Array[@t1.Track]) -> Double {
  vs.fold(init=10.0, fn(d, g) { d.min(k_pitch(t, g)) })
}

///|
fn k_grounds(r : Router) -> Array[@t1.Track] {
  r.traces.filter(t => t.layer == "via" && t.net == "GND")
}

///|
fn k_move(r : Router, old : XY, step : Int32, weight : Double) -> Unit {
  let v = r.traces
    .iter()
    .find_first(t => t.layer == "via" && (t.x, t.y) == old)
    .unwrap()
  let attached = r.traces.filter(t => {
    t.layer != "via" && (t.u, t.v) == old && t.net == v.net
  })
  let rest = {
    ..r,
    traces: r.traces.filter(t => t != v && !attached.contains(t)),
  }
  let gs = k_grounds(rest)
  let front = k_rails(r)
  let before = k_grounds(r)
  let caps = k_caps(r).map(p => (k_leg(r, p, p.pads[0]), k_leg(r, p, p.pads[1])))
  let mut best = 1.0e9
  let mut choice = old
  fn evaluate(at : XY) -> Unit {
    let (x, y) = at
    if at != old && !h_clear(rest, v.net, "via", x, y, 225, same=260) {
      return
    }
    fn next(t : @t1.Track) -> @t1.Track {
      if (t.u, t.v) == old {
        { ..t, u: x, v: y, }
      } else {
        t
      }
    }
    let mut cost = 0.0
    for lead in attached {
      let after = @opt.length(next(lead))
      if lead.net == "FP10" && after > @opt.length(lead) + 0.00001 {
        return
      }
      if lead.net == "GND" && after > @opt.length(lead).max(0.69) + 0.00001 {
        return
      }
      cost += after * (if lead.net == "FP10" { 2.2 } else { 0.65 })
    }
    for leg in front {
      let a = next(leg)
      let d = k_return(a, gs)
      let now = if v.net == "GND" { d.min(k_pitch(a, next(v))) } else { d }
      if now > k_return(leg, before) + 0.00001 {
        return
      }
      cost += weight * now
    }
    for pair in caps {
      let d = k_pitch(next(pair.0), next(pair.1))
      if d > k_pitch(pair.0, pair.1) + 0.00001 {
        return
      }
      cost += weight * 0.35 * d
    }
    if cost >= best {
      return
    }
    if at != old &&
      !attached.all(t => {
        h_lead_clear(rest, t.net, t.layer, (t.x, t.y), at, t.width)
      }) {
      return
    }
    best = cost
    choice = at
  }
  evaluate(old)
  let radius = 250 / step
  for i in -radius..<=radius {
    for j in -radius..<=radius {
      evaluate((old.0 + i * step, old.1 + j * step))
    }
  }
  r.shift_i(old, choice)
}

///|
/// Slide each rear 0402, explicitly checking both leads, body clearance,
/// drill annuli, and the other rear-side conductors.
fn k_slide(r : Router, p : @t1.Part, step : Int32) -> Unit {
  let leads = p.pads.map(a => k_leg(r, p, a))
  let rest = {
    ..r,
    parts: r.parts.filter(q => q != p && @opt.rear(q)),
    traces: r.traces.filter(t => !leads.contains(t) && t.layer != "F.Cu"),
  }
  let mut best = @opt.length(leads[0]) * 1.7 + @opt.length(leads[1])
  let mut choice = p
  let mut links = leads
  fn evaluate(x : Int32, y : Int32) -> Unit {
    if rest.parts.any(q => {
        (q.x - x).abs() < (q.w + p.w) / 2 + 150 &&
        (q.y - y).abs() < (q.h + p.h) / 2 + 150
      }) {
      return
    }
    let at = @opt.place(p, x, y)
    let patch = leads.mapi((i, t) => {
      let (a, b) = j_contact(at, at.pads[i], (t.u, t.v))
      { ..t, x: a, y: b, }
    })
    let score = @opt.length(patch[0]) * 1.7 + @opt.length(patch[1])
    if score >= best ||
      @opt.length(patch[0]) > @opt.length(leads[0]) + 0.00001 ||
      @opt.length(patch[1]) > @opt.length(leads[1]) + 0.00001 {
      return
    }
    for i, a in at.pads {
      for t in rest.traces {
        if t.layer == "via" {
          if i_land_gap(at, a, t.x, t.y) <
            (if t.net == a.net { 260.0 } else { 325.0 }) {
            return
          }
        } else if a.net != t.net &&
          to_segment(t, a.x, a.y) < (t.width / 2 + 510).to_double() {
          return
        }
      }
      let lead = patch[i]
      if to_segment(lead, at.pads[1 - i].x, at.pads[1 - i].y) < 625.0 ||
        !h_lead_clear(
          rest,
          a.net,
          "B.Cu",
          (lead.x, lead.y),
          (lead.u, lead.v),
          lead.width,
        ) {
        return
      }
    }
    choice = at
    best = score
    links = patch
  }
  let n = 400 / step
  for i in -n..<=n {
    for j in -n..<=n {
      evaluate(p.x + i * step, p.y + j * step)
    }
  }
  r.parts[r.parts.search(p).unwrap()] = choice
  for i, t in leads {
    r.traces[r.traces.search(t).unwrap()] = links[i]
  }
}

///|
fn k_tune(r : Router, step : Int32, weight : Double) -> Unit {
  // Restrict the inner loop to the BGA neighborhood. Keep every trace
  // whose bounding box enters the area, including long crossing traces.
  let cell = {
    ..r,
    parts: r.parts.filter(p => {
      (p.x - 83000).abs() < p.w / 2 + 5900 &&
      (p.y - 16500).abs() < p.h / 2 + 6800
    }),
    traces: r.traces.filter(t => {
      t.x.min(t.u) <= 89000 &&
      t.x.max(t.u) >= 77000 &&
      t.y.min(t.v) <= 23500 &&
      t.y.max(t.v) >= 9500
    }),
  }
  let old = cell.traces.copy()
  for _ in 0..<3 {
    for p in k_caps(cell) {
      k_slide(cell, p, step)
    }
    for leg in k_rails(cell) {
      k_move(cell, (leg.u, leg.v), step, weight)
    }
    let grounds = k_grounds(cell)
    for v in grounds {
      if k_rails(cell).any(t => k_pitch(t, v) < 1.0) &&
        (v.x, v.y) != (83300, 14700) &&
        cell.traces.all(t => t.layer == "via" || (t.x, t.y) != (v.x, v.y)) {
        k_move(cell, (v.x, v.y), step, weight)
      }
    }
  }
  for i, t in old {
    if t != cell.traces[i] {
      r.traces[r.traces.search(t).unwrap()] = cell.traces[i]
    }
  }
  for p in k_caps(cell) {
    for i, q in r.parts {
      if q.id == p.id {
        r.parts[i] = p
      }
    }
  }
}
