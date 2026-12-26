///|
/// The two top VBUS transfers share a reference with the RX1 escape.
/// The VBUS source is not in the CPU rail list. Match physical barrels
/// across revisions, never their indices in the reordered trace arrays.
fn p_distances(g : Geometry) -> Array[(Int32, Int32, Double)] {
  let vs = g.traces.filter(t => t.net == "VBUS_TYPEC0" && t.layer == "via")
  vs.sort_by((a, b) => {
    if a.y == b.y {
      a.x.compare(b.x)
    } else {
      a.y.compare(b.y)
    }
  })
  vs.map(t => (t.x, t.y, @opt.reference_gap(t, g.parts, g.traces).unwrap_or(99)))
}

///|
/// Follow a directed terminal branch in the parent export. Other VBUS
/// consumers can be routed or stored in a different order.
fn p_branch(
  rail : Array[@t1.Track],
  layer : String,
  start : XY,
  end : XY,
) -> Array[@t1.Track] raise {
  let path = []
  fn walk(at : XY) -> Bool {
    if at == end {
      return true
    }
    for t in rail {
      if t.layer == layer && (t.x, t.y) == at && !path.contains(t) {
        path.push(t)
        if walk((t.u, t.v)) {
          return true
        }
        ignore(path.pop())
      }
    }
    false
  }
  guard walk(start) else { fail("Missing VBUS branch on " + layer) }
  path
}

///|
fn p_vbus(h : Geometry) -> Geometry raise {
  let u = "VBUS_TYPEC0"
  let io = "IO5"
  let rail = h.traces.filter(t => t.net == u)
  let f = "F.Cu"
  let back = "B.Cu"
  let j = e_part(h, "J33")
  fn contact(name : String) -> XY raise {
    guard j.pads.iter().find_first(p => p.id == name && p.net == u) is Some(pin) else {
      fail("Expected J33 " + name)
    }
    r_xy(r_cell(pin.x, pin.y, 1))
  }
  let a4 = contact("A4")
  let a9 = contact("A9")
  let side = contact("B9")
  let b4 = contact("B4")
  let a = o_via(u, 4720, 67440)
  let b = o_via(u, 4320, 67040)
  let tap = o_via(u, 3760, 69280)
  let lower = o_via(u, 4240, 69440)
  guard [a, b, tap, lower].all(q => rail.contains(q)) else {
    fail("Unrecognized J33 via field")
  }
  let cap = (3520, 68160)
  let far = (4240, 65760)
  let esd = (5520, 68240)
  let top = p_branch(rail, f, a4, side)
  let lower_path = p_branch(rail, f, (lower.x, lower.y), a9)
  let removed = top +
    p_branch(rail, f, a4, (a.x, a.y)) +
    lower_path +
    p_branch(rail, f, a9, b4) +
    p_branch(rail, f, side, (b.x, b.y)) +
    p_branch(rail, back, (b.x, b.y), esd) +
    p_branch(rail, back, cap, far) +
    p_branch(rail, back, (tap.x, tap.y), esd)
  let old_io = h.traces.filter(t => {
    t.net == io &&
    t.layer == "In3.Cu" &&
    t.x <= 4960 &&
    t.x >= 3840 &&
    t.y >= 65600 &&
    t.y <= 68240
  })
  guard old_io is [bend, stem] && stem.x == stem.u && bend.v == stem.y else {
    fail("IO5 feed changed")
  }
  let free = {
    ..h,
    traces: h.traces.filter(t => !removed.contains(t) && !old_io.contains(t)),
  }
  let region = e_box(free, 4800, 67500, 4400, 3600)
  // Merge duplicate front-side feeds into a single wide pin-to-pin
  // connection through both holes. Keep the tap on the back to DT217.
  let corner = (b.x + (side.1 - b.y), side.1)
  let upper_path = top + o_chain(u, f, [side, corner, (b.x, b.y)], 320)
  guard upper_path.any(t => to_segment(t, a.x, a.y) < 0.001) &&
    lower_path.any(t => to_segment(t, b4.0, b4.1) <= (t.width / 2).to_double()) else {
    fail("Lost J33 front tap")
  }
  let taps = o_chain(u, back, [(b.x, b.y), (b.x, cap.1)], 400) +
    o_chain(u, back, [(tap.x, tap.y), (tap.x, cap.1)], 320)
  let joint = upper_path + lower_path + taps
  for t in joint {
    if !e_clear(region, t) {
      fail("Blocked VBUS trunk " + @json.to_json(t).stringify())
    }
  }
  let now = { ..region, traces: region.traces + joint, }
  // Keep the two VBUS barrels at their physical coordinates. Restore
  // their distance to ground relative to N while sharing space with IO5.
  let origin = p_distances(i_baseline("public/t2-n/T2."))
  fn limit(t : @t1.Track) -> Double raise {
    guard origin.iter().find_first(p => p.0 == t.x && p.1 == t.y)
      is Some((_, _, mm)) else {
      fail("Missing Rev N VBUS barrel")
    }
    mm
  }
  let maxa = limit(a)
  let maxb = limit(b)
  let mut best = 1.0e9
  let mut win = None
  for shift in 0..<=3 {
    let x = stem.x + shift * RS
    let y = stem.y + shift * RS
    let neck = stem.v + RS * 14
    for thickness in [200, 180, 160, 140, 120] {
      let feed = o_chain(
          io,
          "In3.Cu",
          [(stem.u, stem.v), (x, stem.v + shift * RS), (x, neck)],
          320,
        ) +
        o_chain(io, "In3.Cu", [(x, neck), (x, y), (bend.x, bend.y)], thickness)
      if !feed.all(t => e_clear(now, t)) ||
        k_sum(feed) > k_sum(old_io) + 0.000001 {
        continue
      }
      for i in 0..<=8 {
        let elbow = cap.0 - (5 + i) * RS
        let yy = far.1 + far.0 - elbow
        if cap.1 - cap.0 + elbow < yy {
          continue
        }
        let spur = o_chain(
            u,
            back,
            [cap, (elbow, cap.1 - cap.0 + elbow), (elbow, yy)],
            400,
          ) +
          o_chain(u, back, [(elbow, yy), far], 160)
        if !spur.all(t => e_clear(now, t)) {
          continue
        }
        for dx in 45..<=81 {
          for dy in -20..<=26 {
            let z = o_via("GND", b.x - dx * 10, b.y + dy * 10)
            let da = @opt.distance(z.x, z.y, a.x, a.y)
            let db = @opt.distance(z.x, z.y, b.x, b.y)
            let cost = da +
              db +
              0.1 * k_sum(spur) +
              0.005 * (200 - thickness).to_double()
            if cost >= best ||
              da > maxa + 0.000001 ||
              db > maxb + 0.000001 ||
              !e_clear(now, z) ||
              (feed + spur).any(t => foreign_touch(z, t)) {
              continue
            }
            best = cost
            win = Some(joint + feed + spur + [z])
          }
        }
      }
    }
  }
  guard win is Some(paths) else { fail("No shared J33 reference") }
  let routed = { ..free, traces: free.traces + paths, }
  let g = {
    ..routed,
    traces: routed.traces.map(t => {
      if (
          t.net == io &&
          t.x <= 11520 &&
          t.y >= 62000 &&
          t.v >= 62000 &&
          t.y <= 72600 &&
          t.layer != "via" &&
          t.width < 200
        ) ||
        (t.net == u && top.contains(t)) {
        for w in [400, 360, 320, 280, 240, 200] {
          if w > t.width && e_clear(routed, { ..t, width: w, }) {
            return { ..t, width: w, }
          }
        }
      }
      t
    }),
  }
  g
}

///|
fn p_optimize(base : Geometry) -> Geometry raise {
  p_receive(base, fn(candidate) {
    Some(p_complete(candidate)) catch {
      _ => None
    }
  })
}

///|
fn p_complete(candidate : Geometry) -> Geometry raise {
  let joined = p_vbus(candidate)
  let out : Array[@t1.Track] = []
  // Retain the actual copper once at the shared DT218 return.
  for t in joined.traces {
    if t.net == "GND" &&
      t.layer == "B.Cu" &&
      t.x < 10000 &&
      t.y >= 66000 &&
      t.y <= 68000 &&
      out.contains(t) {
      continue
    }
    out.push(t)
  }
  p_host({ ..joined, traces: out, })
}

///|
fn p_report(base : Geometry, h : Geometry) -> Json raise {
  let u = "VBUS_TYPEC0"
  let n = p_distances(i_baseline("public/t2-n/T2."))
  let o = p_distances(base)
  let p = p_distances(h)
  guard n.length() == 7 && o.length() == 7 && p.length() == 7 else {
    fail("J33 barrel count")
  }
  let rows : Array[Json] = []
  for i, t in p {
    let (x, y, d) = t
    let (a, b, q) = o[i]
    let (j, k, r) = n[i]
    guard x == a && x == j && y == b && y == k && d <= q.min(r) + 0.000001 else {
      fail("Lost VBUS reference")
    }
    rows.push({ "x": x, "y": y, "n": r, "o": q, "p": d })
  }
  let rails : Array[Json] = []
  for net in [u, "IO5", "IO33", "GND"] {
    let old = power_trace(base, net)
    let next = power_trace(h, net)
    for metric in ["track_mm", "below_200um_mm", "track_sum_mohm", "vias"] {
      guard old is Object(first) &&
        next is Object(last) &&
        first[metric] is Number(a, ..) &&
        last[metric] is Number(b, ..) &&
        b <= a + 0.000001 else {
        fail(
          net + " " + metric + " " + old.stringify() + " " + next.stringify(),
        )
      }
    }
    rails.push([old, next])
  }
  { "barrels": rows, "rails": rails }
}
