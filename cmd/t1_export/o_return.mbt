///|
/// Predict a straight launch inside a 400 µm land and 110 µm clearance.
/// The archived refill rounds the 24-sided opening to integer microns.
/// This envelope is only a search estimate. Acceptance re-reads the pours.
fn o_loss(
  ts : Array[@t1.Track],
  fine_scale~ : Double = 100.0,
) -> (Double, Double, Double) {
  let mut fine = 0.0
  let mut coarse = 0.0
  let mut mm = 0.0
  for v in ts {
    if v.layer != "via" {
      continue
    }
    let mut count = 0
    for t in ts {
      if t.layer == "via" {
        continue
      }
      let dir = if (t.x, t.y) == (v.x, v.y) {
        1
      } else if (t.u, t.v) == (v.x, v.y) {
        -1
      } else {
        continue
      }
      let d = @opt.length(t)
      if d < 0.312 {
        return (99, 99, 99)
      }
      let x = (t.u - t.x) * dir
      let y = (t.v - t.y) * dir
      let r = if x != 0 && y != 0 {
        0.439 / 2.0.sqrt()
      } else if x + y > 0 {
        0.311
      } else {
        0.310
      }
      fn sample(scale : Double) {
        let step = d / (d * scale).ceil()
        (r / step).round() * step
      }
      fine += sample(fine_scale)
      coarse += sample(50)
      mm += r
      count += 1
    }
    if count != 2 {
      return (99, 99, 99)
    }
  }
  (fine, coarse, mm)
}

///|
fn o_screen(g : Geometry, root : String) -> TScreen {
  let r = RAudit::new(g.parts, Set([]))
  r.pairs(g, sections=[root])
  r.screens[root]
}

///|
fn o_set(g : Geometry, n : String, lines : Array[@t1.Track]) -> Geometry {
  { ..g, traces: g.traces.filter(t => t.net != n) + lines, }
}

///|
fn o_returns(
  g : Geometry,
  n : String,
  goal : (Double, Double, Double),
) -> Geometry raise {
  let root = n[:n.length() - 2].to_owned()
  let original = g.traces.filter(t => t.net == n)
  let area = f_local(g, original)
  let before = o_screen(area, root)
  let mut h = g
  let mut best = 1.0e9
  let hdmi = n.has_prefix("HDMI")
  let mate = root + "_P"
  let tune : Map[Int32, Array[Array[@t1.Track]]] = Map([])
  let mut found = 0
  let mut seen = 0
  fn show(ts : Array[@t1.Track]) {
    let (x, y, z) = o_loss(ts)
    println(n + " " + x.to_string() + " " + y.to_string() + " " + z.to_string())
  }
  show(original)
  for _ in 0..<4 {
    let mut proposal = None
    o_windows(
      h,
      n,
      10,
      if n.has_prefix("HDMI") {
        1250000
      } else {
        0
      },
      (ts, delta) => {
        let (x, y, z) = o_loss(ts)
        if z > goal.2 + 0.0010001 || ts.length() > original.length() + 3 {
          return
        }
        if hdmi {
          if x > goal.0 + 0.000001 || y > goal.1 + 0.000001 {
            return
          }
          let budget = delta.abs().to_double() / 100000
          if budget >= best {
            return
          }
          let trial = o_set(area, n, ts)
          let sc = o_screen(trial, root)
          if sc.spacing > before.spacing + 0.5 || sc.worst > before.worst + 0.1 {
            return
          }
          fn consider(next : Geometry) {
            let s = o_screen(next, root)
            if s.coupled == 0 ||
              s.worst > before.worst + 0.000001 ||
              s.spacing > before.spacing + 0.12 {
              return
            }
            let price = budget +
              s.spacing +
              (z - goal.2).max(0) * 1000 +
              (next.traces.length() - area.traces.length()).to_double() * 0.05
            if price < best {
              let lines = next.traces.filter(t => t.net == n)
              let (a, b, c) = o_loss(lines)
              if a > goal.0 + 0.000001 ||
                b > goal.1 + 0.000001 ||
                c > goal.2 + 0.0010001 {
                return
              }
              best = price
              proposal = Some(
                o_set(
                  o_set(h, n, lines),
                  mate,
                  next.traces.filter(t => t.net == mate),
                ),
              )
              found += 1
              println(
                "Steer " + n + " Δnm=\{delta} cost=\{price} near=\{s.spacing}",
              )
            }
          }
          if delta == 0 {
            consider(trial)
            return
          }
          seen += 1
          o_trim(trial, n, -delta, lines => consider(o_set(trial, n, lines)))
          let alt = tune.get_or_init(delta, () => {
            let xs = []
            o_trim(area, mate, delta, lines => xs.push(lines))
            xs
          })
          for lines in alt {
            if !lines.any(t => ts.any(q => foreign_touch(t, q, clearance=100))) {
              consider(o_set(trial, mate, lines))
            }
          }
          return
        }
        seen += 1
        let penalty = (x - goal.0).max(0) + (y - goal.1).max(0)
        let cost = penalty * 1.0e6 + z * 1000 + (x + y) * 4
        if cost >= best {
          return
        }
        let next = o_set(area, n, ts)
        let screen = o_screen(next, root)
        if screen.coupled == 0 ||
          screen.worst > before.worst + 0.000001 ||
          screen.spacing > before.spacing + 0.000001 {
          return
        }
        let loss = cost + screen.spacing + 0.05 * ts.length().to_double()
        if loss >= best {
          return
        }
        let trial = o_set(h, n, ts)
        if !(try {
            m_check_forks(trial)
            true
          } catch {
            _ => false
          }) {
          return
        }
        found += 1
        best = loss
        proposal = Some(trial)
      },
      split=true,
      spokes=hdmi,
      growth=if n.has_prefix("HDMI") { 1250000 } else { 0 },
    )
    guard proposal is Some(trial) else { break }
    h = trial
    let lines = h.traces.filter(t => t.net == n)
    show(lines)
    let (a, b, _) = o_loss(lines)
    if a <= goal.0 && b <= goal.1 {
      break
    }
  }
  println(
    "screened \{seen} improved \{found} " +
    @json.to_json(h.traces.filter(t => t.net == n && t.layer == "via")).stringify(),
  )
  guard best < 1.0e9 else { fail("No valid return move " + n) }
  h
}
