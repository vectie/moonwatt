///|
/// Shift an IO33 barrel along its existing inner feed, then rejoin R301.
/// Keep all other branches intact, including its second feed.
fn p_feed(g : Geometry, dy : Int32) -> Geometry? {
  let rail = "IO33"
  let pin = e_part(g, "R301").pads[0]
  let (u, v) = r_xy(r_cell(pin.x, pin.y, 1))
  let lines = g.traces.filter(t => t.net == rail)
  guard lines
    .iter()
    .find_first(t => t.layer == "B.Cu" && t.u == u && t.v == v && t.width == 400)
    is Some(tail) &&
    lines
    .iter()
    .find_first(t => {
      t.layer == "B.Cu" && t.u == tail.x && t.v == tail.y && t.width == 400
    })
    is Some(lead) &&
    lines
    .iter()
    .find_first(t => {
      t.layer == "In3.Cu" && t.u == lead.x && t.v == lead.y && t.x == t.u
    })
    is Some(inner) else {
    return None
  }
  let x = lead.x
  let y = lead.y + dy
  let hole = o_via(rail, x, lead.y)
  let next = o_via(rail, x, y)
  let old = [tail, lead, hole, inner]
  if !lines.contains(hole) || y >= v || y >= inner.y {
    return None
  }
  let free = { ..g, traces: g.traces.filter(t => !old.contains(t)), }
  let ts = [{ ..inner, v: y, }, next] +
    o_chain(rail, "B.Cu", [(x, y), (x + v - y, v), (u, v)], lead.width)
  if !ts.all(t => e_clear(free, t)) ||
    k_sum(ts) > k_sum(old) ||
    @opt.reference_gap(next, g.parts, g.traces).unwrap_or(99) >
    @opt.reference_gap(hole, g.parts, g.traces).unwrap_or(99) {
    return None
  }
  Some({ ..free, traces: free.traces + ts, })
}

///|
/// R309 and DT218 have independent escape windows but share a single delay
/// constraint. Index the feasible ESD exits by integer centreline length.
fn p_receive(
  base : Geometry,
  complete : (Geometry) -> Geometry?,
) -> Geometry raise {
  let n = "TYPEC0_RX1_N"
  let rx = "TYPEC0_RX1"
  let r = g_runs(base, n)
  guard r is [front, h, bridge, pad] &&
    h.length() == 18 &&
    h[2].layer == "via" &&
    h[15].layer == "via" else {
    fail("RX1 fork topology")
  }
  let area = f_local(base, r.flatten())
  let old = e_part(area, "R309")
  let free = { ..area, traces: area.traces.filter(t => t.net != n), }
  let old_loss = o_loss(r.flatten())
  let control = i_baseline("public/t2-n/T2.")
  let target = o_loss(control.traces.filter(t => t.net == n)).2
  guard target < old_loss.2 else {
    fail("Expected the RX1 launch regression in O")
  }
  let original = o_screen(area, rx)
  let (tx, ty) = (h[17].u, h[17].v)
  let (ax, ay) = (h[12].x, h[12].y)
  let pin = e_part(base, "DT218")
  guard pin.pads.iter().find_first(a => a.id == "4") is Some(land) &&
    i_land_gap(pin, land, tx, ty) <= 0 else {
    fail("RX1 ESD tap")
  }
  let ends : Map[Int32, Array[Array[@t1.Track]]] = Map([])
  for dx in 4..<=9 {
    for dy in 7..<=11 {
      let x = tx - dx * RS
      let y = ty - dy * RS
      let hole = o_via(n, x, y)
      if !e_clear(free, hole) || dy <= dx {
        continue
      }
      for split in 3..<dx {
        let b = split * RS
        let tail = o_chain(
          n,
          "B.Cu",
          [(x, y), (x + b, y + b), (x + b, ty - (tx - x - b)), (tx, ty)],
          120,
        )
        if !tail.all(t => e_clear(free, t)) {
          continue
        }
        for j in 4..<=6 {
          let cy = y - RS * j
          for k in 1..<=3 {
            let q = k * RS
            for i in 1..<=10 {
              let d = i * RS
              if ax - d <= x + q || cy - q - d <= ay {
                continue
              }
              let body = o_chain(
                n,
                "F.Cu",
                [
                  (ax, ay),
                  (ax, cy - q - d),
                  (ax - d, cy - q),
                  (x + q, cy - q),
                  (x, cy),
                  (x, y),
                ],
                120,
              )
              if !body.all(t => e_clear(free, t)) {
                continue
              }
              let path = body + [hole] + tail
              ends.get_or_init(o_nm(path), () => []).push(path)
            }
          }
        }
      }
    }
  }
  let mut win = None
  let mut best = 1.0e9
  let (u, v) = (h[0].x, h[0].y)
  let (bx, by) = (h[4].x, h[5].v)
  let fixed = h[7:12].to_owned()
  let budget = o_nm(h) - o_nm(fixed)
  for offset in [0, 16, 24, 32, 40] {
    let q = @opt.place(old, old.x, old.y - offset)
    let g = {
      ..free,
      parts: free.parts.map(p => if p.id == q.id { q } else { p }),
    }
    if !k_fits(g, q, []) ||
      q.pads.any(a => {
        !old.pads.any(b => {
          a.id == b.id && r_cell(a.x, a.y, 1) == r_cell(b.x, b.y, 1)
        })
      }) {
      continue
    }
    for step in 1..<=3 {
      guard p_feed(g, RS * step) is Some(tuned) else { continue }
      for i in 1..<=5 {
        let x = u - i * RS
        for j in 4..<=8 {
          let y = v + i * RS + j * RS
          let z = o_via(n, x, y)
          let lead = o_chain(n, "B.Cu", [(u, v), (x, v + u - x), (x, y)], 120)
          if !e_clear(tuned, z) || !lead.all(t => e_clear(tuned, t)) {
            continue
          }
          for k in 4..<=9 {
            let cy = y - RS * k
            for turn in 3..<=6 {
              let ex = bx - turn * RS
              let body = o_chain(
                  n,
                  "F.Cu",
                  [
                    (x, y),
                    (x, cy),
                    (bx, cy - x + bx),
                    (bx, by + bx - ex),
                    (ex, by),
                  ],
                  120,
                ) +
                [{ ..h[6], x: ex, }]
              let first = lead + [z] + body
              guard ends.get(budget - o_nm(first)) is Some(options) &&
                body.all(t => e_clear(tuned, t)) else {
                continue
              }
              for tail in options {
                let raw = front + first + fixed + tail + bridge + pad
                let loss = o_loss(raw)
                if loss.0 > old_loss.0 + 0.001 || loss.2 > target + 0.0000001 {
                  continue
                }
                for width in [160, 165, 170, 175, 180] {
                  fn resize(t : @t1.Track) {
                    if t.layer == "B.Cu" &&
                      t.x == t.u &&
                      t.x < tx + 400 &&
                      t.x > tx - 400 &&
                      t.net.has_prefix(rx) &&
                      t.y.min(t.v) >= ty - 960 &&
                      t.y.max(t.v) <= ty {
                      { ..t, width, }
                    } else {
                      t
                    }
                  }
                  let traces = tuned.traces.map(resize) + raw.map(resize)
                  let trial = { ..tuned, traces, }
                  if traces.any(t => {
                      t.net.has_prefix(rx) &&
                      t.width == width &&
                      t.x == t.u &&
                      !e_clear(trial, t)
                    }) {
                    continue
                  }
                  let s = o_screen(trial, rx)
                  if s.worst > original.worst + 0.000001 ||
                    s.spacing > original.spacing + 0.000001 ||
                    s.coupled + 0.000001 < original.coupled {
                    continue
                  }
                  let gap = @opt.reference_gap(z, tuned.parts, tuned.traces).unwrap_or(
                    99,
                  )
                  let cost = s.spacing +
                    2.0 * loss.0 +
                    loss.1 +
                    gap +
                    0.001 * (offset + step).to_double() +
                    0.01 * raw.length().to_double()
                  if cost < best &&
                    (try {
                      n_gate(n_report(area, trial), retain=true)
                      true
                    } catch {
                      _ => false
                    }) {
                    // A locally valid RX launch is eligible only when the power
                    // fork, shared ground and host launch can be routed together.
                    guard p_feed(base, step * RS) is Some(next) else {
                      continue
                    }
                    let pair = traces.filter(t => t.net.has_prefix(rx))
                    let full = {
                      ..next,
                      parts: next.parts.map(p => {
                        if p.id == q.id {
                          q
                        } else {
                          p
                        }
                      }),
                      traces: next.traces.filter(t => !t.net.has_prefix(rx)) +
                      pair,
                    }
                    if complete(full) is Some(board) {
                      best = cost
                      win = Some(board)
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  guard win is Some(board) else { fail("No complete J33 routing window") }
  board
}

///|
/// Re-evaluate the SOM side of the series parts against the newly
/// occupied J33 area. Keep the endpoint length, not just the skew.
fn p_host(g : Geometry) -> Geometry raise {
  let root = "USB3_OTG0_SSRX1"
  let n = root + "_P"
  let ts = g.traces.filter(t => t.net == n)
  let old = o_loss(ts)
  let view = f_local(g, ts)
  let screen = o_screen(view, root)
  let mut best = 1.0e9
  let mut win = None
  let prev = ts.filter(t => t.layer == "via")
  guard prev is [v] else { fail("Unexpected SSRX1 host launch") }
  let limit = @opt.reference_gap(v, g.parts, g.traces).unwrap_or(99)
  o_windows(
    view,
    n,
    3,
    0,
    fn(t, _) {
      if t.length() > ts.length() + 1 {
        return
      }
      let a = o_loss(t)
      if a.2 >= old.2 || a.0 >= old.0 || a.1 >= old.1 {
        return
      }
      guard t.iter().find_first(q => q.layer == "via") is Some(z) else {
        return
      }
      let gap = @opt.reference_gap(z, view.parts, view.traces).unwrap_or(99)
      if gap > limit {
        return
      }
      let trial = { ..view, traces: view.traces.filter(q => q.net != n) + t, }
      let s = o_screen(trial, root)
      let cost = s.spacing + gap + a.0 + a.1 + 0.01 * t.length().to_double()
      if cost >= best ||
        s.worst > screen.worst + 0.000001 ||
        s.spacing > screen.spacing + 0.000001 ||
        s.coupled + 0.000001 < screen.coupled {
        return
      }
      if (try {
          n_gate(n_report(view, trial), retain=true)
          true
        } catch {
          _ => false
        }) {
        best = cost
        win = Some(t)
      }
    },
    split=true,
  )
  guard win is Some(lines) else { fail("No SSRX1 host escape") }
  { ..g, traces: g.traces.filter(q => q.net != n) + lines, }
}

///|
/// An improvement at the receptacle must not hide a loss at a neighbour.
fn p_sections(before : Json, after : Json) -> Unit raise {
  guard before is { "samples": Array(prior), .. } &&
    after is { "samples": Array(current), .. } &&
    prior.length() == 54 &&
    current.length() == prior.length() else {
    fail("Missing P sections")
  }
  let seen = Set([])
  for x in prior {
    guard x
      is {
        "root": String(root),
        "target": target,
        "coupled": Number(length, ..),
        "error": Number(err, ..),
        "spacing": Number(near, ..),
        ..
      } &&
      !seen.contains(root) else {
      fail("Invalid section baseline")
    }
    seen.insert(root)
    guard current
      .iter()
      .find_first(z => z is { "root": String(id), .. } && root == id)
      is Some(
        {
          "target": goal,
          "coupled": Number(next, ..),
          "error": Number(e, ..),
          "spacing": Number(other, ..),
          ..
        },
      ) &&
      target == goal &&
      next + 0.000001 >= length &&
      e <= err + 0.000001 &&
      other <= near + 0.000001 else {
      fail("J33 neighbourhood regression " + root)
    }
  }
}
