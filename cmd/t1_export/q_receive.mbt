///|
/// The diagonal endpoints move together. Their spans remain whole routing
/// cells. Account for sub-cell axial length on the two flanking segments.
fn q_nm(lines : Array[@t1.Track]) -> Int32 {
  lines.fold(init=o_nm(lines), (d, t) => {
    if t.x == t.u || t.y == t.v {
      d + ((t.x - t.u).abs() + (t.y - t.v).abs()) % RS * 1000
    } else {
      d
    }
  })
}

///|
/// Reserve one more 80 µm cell on the socket side of the 0 Ω jumper,
/// reclaimed from the host leg. Join launch, spine and ESD windows by
/// length. Keep P's polygon envelope and check all three sample pitches.
fn q_rx(base : Geometry) -> Geometry raise {
  let n = "TYPEC0_RX1_N"
  let rx = "TYPEC0_RX1"
  let r = base.traces.filter(t => t.net == n)
  guard r.length() == 31 &&
    r[2].layer == "via" &&
    r[9].layer == "via" &&
    r[25].layer == "via" else {
    fail("P receive topology")
  }
  let oldpart = e_part(base, "R309")
  let p = @opt.place(oldpart, oldpart.x, 65888)
  guard oldpart.x == 15360 && oldpart.y == 65816 && p_feed(base, 80) is Some(g0) else {
    fail("Expected P R309 and IO33 escape")
  }
  let fixed = {
    ..g0,
    parts: g0.parts.map(t => if t.id == p.id { p } else { t }),
    traces: g0.traces.map(t => {
      if t.net == "USB3_OTG0_SSRX1_N" && t.u == 15680 && t.v == 65840 {
        { ..t, v: 65920, }
      } else {
        t
      }
    }),
  }
  let area = f_local(fixed, r)
  let g = { ..area, traces: area.traces.filter(t => t.net != n), }
  let original = o_screen(area, rx)
  let old = o_loss(r)
  let legacy = o_loss(r, fine_scale=5.0).0
  let oo = i_baseline("public/t2-o/T2.")
  let bound = o_loss(oo.traces.filter(t => t.net == n))
  let limit = q_launch(oo)
  let upper = r[15:20].to_owned()
  let end = r[29:].to_owned()
  let target = o_nm(r) + 80000 - o_nm(upper) - o_nm(end)
  let port_limit = o_loss(r[0:7].to_owned(), fine_scale=5.0).0
  let starts : Map[Int32, Array[Array[@t1.Track]]] = Map([])
  let exits : Map[Int32, Array[Array[@t1.Track]]] = Map([])
  fn clear(t : @t1.Track) {
    e_clear(g, t)
  }
  for i in -3..<=4 {
    let x = 4720 + i * RS
    for j in -2..<=2 {
      let y = 66720 + j * RS
      let v = o_via(n, x, y)
      let a = x + 67120 - y
      if a >= 5520 || y < 66640 || !clear(v) {
        continue
      }
      let lead = [{ ..r[0], u: a, }, { ..r[1], x: a, u: x, v: y, }, v]
      if !lead.all(clear) {
        continue
      }
      for k in 4..<=18 {
        let u = x + k * RS
        let w = u + y - 66640
        if w >= 6720 {
          continue
        }
        let t = lead +
          o_chain(n, "B.Cu", [(x, y), (u, y)], 170) +
          o_chain(n, "B.Cu", [(u, y), (w, 66640)], 120) +
          [{ ..r[5], x: w, }, r[6]]
        if o_loss(t, fine_scale=5.0).0 <= port_limit + 0.000001 &&
          t.all(clear) &&
          o_loss(t).2 < 1.0 {
          starts.get_or_init(o_nm(t), () => []).push(t)
        }
      }
    }
  }
  guard upper.all(clear) else { fail("Inner bend") }
  for dx in 4..<=9 {
    for dy in 6..<=12 {
      let x = 6880 - dx * RS
      let y = 66480 - dy * RS
      let v = o_via(n, x, y)
      if dy <= dx || !clear(v) {
        continue
      }
      for split in 3..<dx {
        let d = RS * split
        let last = [
          v,
          { ..r[26], x, y, u: x + d, v: y + d, },
          { ..r[27], x: x + d, u: x + d, y: y + d, v: 66480 - (6880 - x - d), },
          { ..r[28], x: x + d, y: 66480 - (6880 - x - d), },
        ]
        if !last.all(clear) {
          continue
        }
        for k in 4..<=9 {
          for q in 1..<=6 {
            let cy = y - k * RS
            for i in 1..<=12 {
              let a = q * RS
              let b = i * RS
              if 7600 - b <= x + a || cy - a - b <= 63280 {
                continue
              }
              let body = o_chain(
                n,
                "F.Cu",
                [
                  (7600, 63280),
                  (7600, cy - a - b),
                  (7600 - b, cy - a),
                  (x + a, cy - a),
                  (x, cy),
                  (x, y),
                ],
                120,
              )
              if !body.all(clear) {
                continue
              }
              let t = body + last
              exits.get_or_init(o_nm(t), () => []).push(t)
            }
          }
        }
      }
    }
  }
  let mut best = 1.0e9
  let mut win = None
  for i in 1..<=6 {
    let x = 15040 - RS * i
    for j in 4..<=11 {
      let y = 65840 + RS * (i + j)
      let v = o_via(n, x, y)
      let gap = @opt.reference_gap(v, area.parts, area.traces).unwrap_or(99)
      if gap > limit + 0.000001 || !clear(v) {
        continue
      }
      let lead = o_chain(
          n,
          "B.Cu",
          [(15040, 65920), (14960, 65920), (x, 65920 + 14960 - x), (x, y)],
          120,
        ) +
        [v]
      if !lead.all(clear) {
        continue
      }
      // Slide the 45° segment in 5 µm steps without changing its span.
      for k in 64..<=192 {
        for turn in 2..<=10 {
          let cy = y - 5 * k
          let ex = 13680 - turn * RS
          let t = lead +
            o_chain(
              n,
              "F.Cu",
              [
                (x, y),
                (x, cy),
                (13680, cy - x + 13680),
                (13680, 62720 + 13680 - ex),
                (ex, 62720),
              ],
              120,
            ) +
            [{ ..r[14], x: ex, }]
          if !t.all(clear) {
            continue
          }
          for a, heads in starts {
            guard exits.get(target - a - q_nm(t)) is Some(tails) else {
              continue
            }
            for head in heads {
              for tail in tails {
                let lines = head + t + upper + tail + end
                let loss = o_loss(lines)
                if loss.2 > old.2 + 0.00000001 {
                  continue
                }
                if loss.0 > bound.0 + 0.00000001 ||
                  loss.1 > bound.1 + 0.00000001 {
                  continue
                }
                if o_loss(lines, fine_scale=5.0).0 > legacy + 0.00000001 {
                  continue
                }
                let trial = { ..g, traces: g.traces + lines, }
                let s = o_screen(trial, rx)
                if s.worst > original.worst + 0.000001 ||
                  s.spacing > original.spacing + 0.000001 ||
                  s.coupled + 0.000001 < original.coupled {
                  continue
                }
                let cost = gap + loss.2 + s.spacing - s.coupled
                if cost < best &&
                  (try {
                    n_gate(n_report(area, trial), retain=true)
                    true
                  } catch {
                    _ => false
                  }) {
                  best = cost
                  win = Some(lines)
                }
              }
            }
          }
        }
      }
    }
  }
  guard win is Some(lines) else { fail("No launch") }
  let result = {
    ..fixed,
    traces: fixed.traces.filter(t => t.net != n) + lines,
  }
  guard k_fits(result, p, []) else { fail("R309 courtyard") }
  result
}

///|
fn q_launch(h : Geometry) -> Double raise {
  let r = e_part(h, "R309")
  let v = h.traces.filter(t => {
    t.net == "TYPEC0_RX1_N" &&
    t.layer == "via" &&
    (t.x - r.x).abs() < 1500 &&
    (t.y - r.y).abs() < 1500
  })
  guard v.length() == 1 &&
    @opt.reference_gap(v[0], h.parts, h.traces) is Some(d) else {
    fail("Missing R309 launch or ground")
  }
  d
}
