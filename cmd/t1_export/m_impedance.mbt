///|
/// Refine both directed impedance observations at each coupled segment.
/// Forbid losing a sample, opening a new 3W proximity in either direction
/// or making the local peak worse. The nominal outer stack is unchanged.
fn m_widths(board : Geometry) -> Geometry {
  let h = { ..board, traces: board.traces.copy(), }
  let mut edits = 0
  for root in t_pairs(h.parts) {
    let pos = root + "_P"
    let neg = root + "_N"
    let goal = t_goal(root).to_double()
    let ids = []
    for i, q in h.traces {
      if (q.net == pos || q.net == neg) &&
        (q.layer == "F.Cu" || q.layer == "B.Cu") {
        ids.push(i)
      }
    }
    for sweep in 0..<2 {
      for i in ids {
        let t = h.traces[i]
        let mate = if t.net == pos { neg } else { pos }
        let region = f_local(h, [t])
        let matches = []
        let mut cap = 200
        for q in region.traces {
          if q.layer != t.layer ||
            q.net == t.net ||
            q.net == "GND" ||
            (t.u - t.x).to_int64() * (q.v - q.y).to_int64() !=
            (q.u - q.x).to_int64() * (t.v - t.y).to_int64() {
            continue
          }
          let x = to_segment(q, (t.x + t.u) / 2, (t.y + t.v) / 2) * 2 -
            q.width.to_double()
          let y = to_segment(t, (q.x + q.u) / 2, (q.y + q.v) / 2) * 2 -
            q.width.to_double()
          if q.net == mate {
            if x <= 1010 || y <= 1010 {
              matches.push((x, y, q.width))
            }
          } else {
            if x >= 7 * t.width.to_double() {
              cap = cap.min((x / 7).floor().to_int())
            }
            let limit = y - 6 * q.width.to_double()
            if limit >= t.width.to_double() {
              cap = cap.min(limit.floor().to_int())
            }
          }
        }
        if matches.is_empty() {
          continue
        }
        fn quality(width : Int32) -> (Double, Double) {
          let mut peak = 0.0
          let mut total = 0.0
          for (x, y, other) in matches {
            for (twice, w) in [(x, width), (y, other)] {
              let gap = (twice - width.to_double()) / 2
              if gap <= 0 || (gap > 400 && twice - t.width.to_double() <= 800) {
                return (999.0, 999.0)
              }
              if gap <= 400 {
                let err = (t_z(w, gap) - goal).abs()
                peak = peak.max(err)
                total += err
              }
            }
          }
          (peak, total)
        }
        let (peak, avg) = quality(t.width)
        if peak < 0.5 || peak > goal / 10 {
          continue
        }
        let mut cost = peak + 0.12 * avg
        let mut pick = t
        for w = 120; w <= cap; w = w + 5 {
          if (w - t.width).abs() > (if sweep == 0 { 30 } else { 15 }) {
            continue
          }
          let (next, sum) = quality(w)
          let price = next + 0.12 * sum
          if next > peak || price >= cost - 0.02 {
            continue
          }
          let trial = { ..t, width: w, }
          if w > t.width &&
            (
              region.traces.any(q => foreign_touch(q, trial, clearance=102)) ||
              region.parts.any(p => {
                copper_on_body(p, trial, rounded=true, clearance=102) ||
                p.pads.any(a => {
                  a.drill > 0 &&
                  a.net == "" &&
                  to_segment(t, a.x, a.y) < (a.drill + w + 406).to_double() / 2
                })
              })
            ) {
            continue
          }
          cost = price
          pick = trial
        }
        if pick != t {
          edits += 1
          h.traces[i] = pick
        }
      }
    }
  }
  println("Width refinements " + edits.to_string())
  h
}
