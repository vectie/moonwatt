///|
/// Differential nets are identified by their two named legs. For multi-pin
/// nets only the path between matching endpoint classes may be adjusted.
fn t_pairs(parts : Array[@t1.Part]) -> Array[String] {
  let names = net_ids(parts)
  let out = []
  for n, _ in names {
    if n.has_suffix("_P") {
      let root = n[:n.length() - 2].to_owned()
      if names.contains(root + "_N") {
        out.push(root)
      }
    }
  }
  out.sort()
  out
}

///|
fn t_layer(layer : String) -> Int32 {
  match layer {
    "F.Cu" => 0
    "B.Cu" => 1
    "In2.Cu" => 2
    "In3.Cu" => 3
    _ => -1
  }
}

///|
/// Chamfered constant-width compensation on straight runs. Both flanks
/// retain at least three grid intervals. No extra vias or sharp reversals.
fn t_lobe(
  t : @t1.Track,
  offset : Int32,
  side : Int32,
  depth : Int32,
  cap : Int32,
) -> Array[@t1.Track] {
  let dx = (t.u - t.x).clamp(min=-1, max=1) * RS
  let dy = (t.v - t.y).clamp(min=-1, max=1) * RS
  let corner = depth.min(2)
  let points = [(t.x, t.y)]
  fn step(n : Int32, h : Int32) -> Unit {
    let (x, y) = points.last().unwrap()
    if n != 0 || h != 0 {
      points.push((x + n * dx - h * side * dy, y + n * dy + h * side * dx))
    }
  }
  step(offset, 0)
  step(corner, corner)
  step(0, depth - corner)
  step(corner, corner)
  step(cap, 0)
  step(corner, -corner)
  step(0, corner - depth)
  step(corner, -corner)
  points.push((t.u, t.v))
  let out = []
  for i in 1..<points.length() {
    let (x, y) = points[i - 1]
    let (u, v) = points[i]
    out.push({ ..t, x, y, u, v, })
  }
  out
}

///|
/// Sample local copper at 25 µm intervals. Exclude the original segment
/// only. This also rejects lobes shorted by adjacent same-net pads/tracks.
fn t_room(r : Router, index : Int32, trial : Array[@t1.Track]) -> Bool {
  let src = r.traces[index]
  let mut x0 = src.x.min(src.u)
  let mut x1 = src.x.max(src.u)
  let mut y0 = src.y.min(src.v)
  let mut y1 = src.y.max(src.v)
  let samples = []
  for i, a in trial {
    if i == 0 || i == trial.length() - 1 {
      continue
    }
    x0 = x0.min(a.x)
    x1 = x1.max(a.x)
    y0 = y0.min(a.y)
    y1 = y1.max(a.y)
    let count = (@opt.length(a) * 40).to_int() + 1
    for j in 0..<=count {
      samples.push(
        (a.x + (a.u - a.x) * j / count, a.y + (a.v - a.y) * j / count),
      )
    }
  }
  if x0 < 650 || x1 > 121350 || y0 < 650 || y1 > 112350 {
    return false
  }
  for i, u in r.traces {
    if i == index ||
      (u.layer != src.layer && u.layer != "via") ||
      u.x.min(u.u) > x1 + 850 ||
      u.x.max(u.u) < x0 - 850 ||
      u.y.min(u.v) > y1 + 850 ||
      u.y.max(u.v) < y0 - 850 {
      continue
    }
    let joint = u.net == src.net &&
      ((u.x, u.y) == (src.u, src.v) || (u.u, u.v) == (src.x, src.y))
    let need = (src.width + u.width) / 2 +
      (if joint { 70 } else if u.net == src.net { 156 } else { 122 })
    for (x, y) in samples {
      if to_segment(u, x, y) < need.to_double() {
        return false
      }
    }
  }
  for p in r.parts {
    if p.x + p.w / 2 < x0 - 1200 ||
      p.x - p.w / 2 > x1 + 1200 ||
      p.y + p.h / 2 < y0 - 1200 ||
      p.y - p.h / 2 > y1 + 1200 {
      continue
    }
    for a in p.pads {
      if a.drill == 0 &&
        src.layer != (if @opt.rear(p) { "B.Cu" } else { "F.Cu" }) {
        continue
      }
      let need = src.width / 2 + (if a.drill > 0 { 230 } else { 130 })
      for (x, y) in samples {
        if i_land_gap(p, a, x, y) < need.to_double() {
          return false
        }
      }
    }
  }
  true
}

///|
fn t_total(r : Router, net : String) -> Double {
  k_sum(r.traces.filter(t => t.net == net))
}

///|
fn t_compensate(r : Router, net : String, delta : Double) -> Double {
  let candidates = []
  for i, t in r.traces {
    if t.net == net && t_layer(t.layer) >= 0 {
      let n = (t.x - t.u).abs().max((t.y - t.v).abs()) / RS
      if n >= 12 {
        candidates.push((i, n))
      }
    }
  }
  candidates.sort_by((a, b) => b.1.compare(a.1))
  let mut added = 0.0
  for (i, n) in candidates {
    let left = delta - added
    if left < 0.19 || added >= 8.0 {
      break
    }
    let t = r.traces[i]
    let diag = t.x != t.u && t.y != t.v
    let unit = if diag { 0.08 * 2.0.sqrt() } else { 0.08 }
    let mut done = false
    for depth = 22; depth >= 2; depth = depth - 1 {
      let chamfer = depth.min(2)
      let gain = (
          2.0 * (depth - chamfer).to_double() +
          4.0 * chamfer.to_double() * (2.0.sqrt() - 1.0)
        ) *
        unit
      if gain > left + 0.10 {
        continue
      }
      let cap = if depth > 4 { 5 } else { 3 }
      let len = 4 * chamfer + cap
      let margin = (n - len) / 2
      if n < len + 6 {
        continue
      }
      for
        offset in [
          margin,
          3,
          n - len - 3,
          margin / 2 + 2,
          n - len - margin / 2 - 2,
          (6).min(margin),
          n - len - (6).min(margin),
        ] {
        for side in [1, -1] {
          let row = t_lobe(t, offset, side, depth, cap)
          if t_room(r, i, row) {
            r.traces[i] = row[0]
            for k in 1..<row.length() {
              r.traces.push(row[k])
            }
            added += k_sum(row) - @opt.length(t)
            done = true
            break
          }
        }
        if done {
          break
        }
      }
      if done {
        break
      }
    }
  }
  added
}

///|
fn t_goal(root : String) -> Int32 {
  if root.contains("PCIE") && !root.contains("CLK") {
    85
  } else if ["TX", "RX", "D", "SSTX", "SSRX", "HOST0", "SERVICE"].contains(root) ||
    root.contains("USB") ||
    root.has_prefix("TYPEC") {
    90
  } else {
    100
  }
}

///|
fn t_z(width : Int32, gap : Double) -> Double {
  174.0 /
  5.51.sqrt() *
  @math.ln(5.98 * 99.4 / (0.8 * width.to_double() + 35)) *
  (1.0 - 0.48 * @math.exp(-0.96 * gap / 99.4))
}

///|
/// Adjust within the verified width envelope. Bound width steps between
/// neighbouring segments. The metric uses only the nominal outer stack.
fn t_widths(r : Router, pairs : Array[String]) -> Int32 {
  let mut edits = 0
  for root in pairs {
    let both = [root + "_N", root + "_P"]
    let indices = []
    for i, t in r.traces {
      if both.contains(t.net) && (t.layer == "F.Cu" || t.layer == "B.Cu") {
        indices.push(i)
      }
    }
    let target = t_goal(root).to_double()
    for i in indices {
      let t = r.traces[i]
      let (ceiling, parallel) = t_limit(
        r,
        t,
        if t.net == both[0] {
          both[1]
        } else {
          both[0]
        },
      )
      let mut best = 1.0e6
      let mut pick = t.width
      for w in [120, 130, 140, 150, 160, 170, 180, 190, 200] {
        if w > ceiling {
          continue
        }
        let mut coupled = false
        let mut error = 0.0
        let mut mismatch = 0
        for j in indices {
          let u = r.traces[j]
          if u.layer != t.layer || i == j {
            continue
          }
          if u.net == t.net {
            if (u.x, u.y) == (t.u, t.v) || (u.u, u.v) == (t.x, t.y) {
              mismatch = mismatch.max((w - u.width).abs())
            }
          } else if (u.u - u.x).to_int64() * (t.v - t.y).to_int64() ==
            (u.v - u.y).to_int64() * (t.u - t.x).to_int64() {
            let d = to_segment(u, (t.x + t.u) / 2, (t.y + t.v) / 2)
            let gap = d - (w + u.width).to_double() / 2
            if gap <= 400.0 {
              coupled = true
              error = error.max((t_z(w, gap) - target).abs())
            }
          }
        }
        if !coupled {
          error = (t_z(w, 1000.0) - target).abs()
        }
        let cost = error +
          mismatch.to_double() * 0.055 +
          (if error > target * 0.10 { 24.0 } else { 0.0 }) +
          (if parallel < 3.5 * w.to_double() { 15.0 } else { 0.0 })
        if cost < best {
          best = cost
          pick = w
        }
      }
      if t.width != pick {
        r.traces[i] = { ..t, width: pick, }
        edits += 1
      }
    }
  }
  edits
}

///|
fn t_tune(r : Router, dir : String) -> Unit raise {
  let pairs = t_pairs(r.parts)
  let changes : Array[Json] = []
  for root in pairs {
    let p = root + "_P"
    let n = root + "_N"
    let delta = t_total(r, p) - t_total(r, n)
    let name = if delta > 0 { n } else { p }
    if delta.abs() > 0.25 {
      let extra = t_compensate(r, name, delta.abs())
      if extra > 0 {
        changes.push({
          "name": name,
          "extra_mm": extra,
          "before_mm": delta.abs(),
          "after_mm": (delta.abs() - extra).abs(),
        })
      }
    }
  }
  let shifts = t_spread(r, pairs)
  for root in pairs {
    let p = root + "_P"
    let n = root + "_N"
    let delta = t_total(r, p) - t_total(r, n)
    if delta.abs() <= 0.25 {
      continue
    }
    let name = if delta > 0 { n } else { p }
    let extra = t_fine(r, name, delta.abs())
    if extra > 0 {
      changes.push({
        "name": name,
        "extra_mm": extra,
        "before_mm": delta.abs(),
        "after_mm": (delta.abs() - extra).abs(),
        "fine": true,
      })
    }
  }
  let widths = t_widths(r, pairs)
  let packet : Json = {
    "corrections": changes,
    "widths": widths,
    "shifts": shifts,
  }
  @fs.write_string_to_file(dir + "/T1-T.tuning.json", packet.stringify())
}

///|
/// Find the largest width with 100 µm edge clearance. Closest points of
/// disjoint line segments include an endpoint. For arbitrary pad contours
/// use 12 µm sampling with an additional 8 µm bound.
fn t_limit(r : Router, t : @t1.Track, mate : String) -> (Int32, Double) {
  let x0 = t.x.min(t.u) - 1100
  let x1 = t.x.max(t.u) + 1100
  let y0 = t.y.min(t.v) - 1100
  let y1 = t.y.max(t.v) + 1100
  let mut space = 101
  let mut parallel = 1000.0
  for u in r.traces {
    if t.net == u.net ||
      (t.layer != u.layer && u.layer != "via") ||
      u.x.max(u.u) < x0 ||
      u.x.min(u.u) > x1 ||
      u.y.max(u.v) < y0 ||
      u.y.min(u.v) > y1 {
      continue
    }
    let d = to_segment(u, t.x, t.y)
      .min(to_segment(u, t.u, t.v))
      .min(to_segment(t, u.x, u.y))
      .min(to_segment(t, u.u, u.v))
    space = space.min(d.to_int() - u.width / 2 - 102)
    if u.net != mate &&
      u.net != "GND" &&
      u.layer == t.layer &&
      (u.u - u.x).to_int64() * (t.v - t.y).to_int64() ==
      (u.v - u.y).to_int64() * (t.u - t.x).to_int64() {
      parallel = parallel.min(
        to_segment(u, (t.x + t.u) / 2, (t.y + t.v) / 2) -
        u.width.to_double() / 2,
      )
    }
  }
  let steps = (@opt.length(t) * 1000 / 12).to_int() + 1
  if space * 2 > t.width {
    for p in r.parts {
      if p.x + p.w / 2 < x0 ||
        p.x - p.w / 2 > x1 ||
        p.y + p.h / 2 < y0 ||
        p.y - p.h / 2 > y1 {
        continue
      }
      for a in p.pads {
        if a.net == t.net ||
          (
            a.drill == 0 &&
            t.layer != (if @opt.rear(p) { "B.Cu" } else { "F.Cu" })
          ) {
          continue
        }
        for j in 0..<=steps {
          space = space.min(
            i_land_gap(
              p,
              a,
              t.x + (t.u - t.x) * j / steps,
              t.y + (t.v - t.y) * j / steps,
            ).to_int() -
            (if a.drill == 0 { 108 } else { 208 }),
          )
        }
      }
    }
  }
  ((space * 2).max(t.width), parallel)
}

///|
/// Move the long parallel portion away from unrelated signals with two
/// 45-degree launches. Hold the first and last 0.24 mm and do not move
/// a coupled run away from its mate.
fn t_spread(r : Router, pairs : Array[String]) -> Int32 {
  let mut count = 0
  for root in pairs {
    let p = root + "_P"
    let n = root + "_N"
    let mut delta = t_total(r, p) - t_total(r, n)
    for i in 0..<r.traces.length() {
      let t = r.traces[i]
      if (t.net != p && t.net != n) ||
        (t.layer != "F.Cu" && t.layer != "B.Cu") ||
        @opt.length(t) < 1.28 {
        continue
      }
      let dx = (t.u - t.x).clamp(min=-1, max=1) * RS
      let dy = (t.v - t.y).clamp(min=-1, max=1) * RS
      let steps = (t.u - t.x).abs().max((t.y - t.v).abs()) / RS
      let neighbors = r.traces.filter(u => {
        u.layer == t.layer &&
        u.net != t.net &&
        u.net != "GND" &&
        (u.u - u.x) * dy == (u.v - u.y) * dx &&
        u.x.min(u.u) < t.x.max(t.u) + 1500 &&
        u.x.max(u.u) > t.x.min(t.u) - 1500 &&
        u.y.min(u.v) < t.y.max(t.v) + 1500 &&
        u.y.max(u.v) > t.y.min(t.v) - 1500
      })
      fn clearance(d : Int32) -> (Double, Double) {
        let mut nearest = 1000.0
        let mut mate = 1000.0
        for u in neighbors {
          for f in [2, 4, 5, 6, 8] {
            let x = t.x + (t.u - t.x) * f / 10 - d * dy
            let y = t.y + (t.v - t.y) * f / 10 + d * dx
            let gap = to_segment(u, x, y) - (t.width + u.width).to_double() / 2
            if u.net == p || u.net == n {
              mate = mate.min(gap)
            } else {
              nearest = nearest.min(gap)
            }
          }
        }
        (nearest, mate)
      }
      let (old, paired) = clearance(0)
      if old >= 3 * t.width.to_double() {
        continue
      }
      for d in [1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6] {
        let m = d.abs()
        if steps < 11 + 2 * m {
          break
        }
        let (gap, couple) = clearance(d)
        if gap < 3 * t.width.to_double() + 15 ||
          gap < old + 40 ||
          (paired < 410 && couple > paired + 0.1) {
          continue
        }
        fn point(k : Int32, b : Int32) -> XY {
          (t.x + dx * k - dy * b, t.y + dy * k + dx * b)
        }
        let pts = [
          point(0, 0),
          point(3, 0),
          point(3 + m, d),
          point(steps - 3 - m, d),
          point(steps - 3, 0),
          point(steps, 0),
        ]
        let path = []
        for j in 1..<pts.length() {
          let (x, y) = pts[j - 1]
          let (u, v) = pts[j]
          path.push({ ..t, x, y, u, v, })
        }
        let extra = k_sum(path) - @opt.length(t)
        let next = delta + (if t.net == p { extra } else { -extra })
        if next.abs() > delta.abs().max(0.23) || !t_room(r, i, path) {
          continue
        }
        delta = next
        count += 1
        r.traces[i] = path[0]
        for k in 1..<path.length() {
          r.traces.push(path[k])
        }
        break
      }
    }
  }
  count
}

///|
/// Where a full U-shaped trombone will not fit, use an offset straight
/// with two 45 degree launches. Keep both endpoints and the layer fixed.
fn t_fine(r : Router, name : String, delta : Double) -> Double {
  let candidates = []
  for i, t in r.traces {
    if t.net == name && t_layer(t.layer) >= 0 && @opt.length(t) >= 0.96 {
      candidates.push((i, @opt.length(t)))
    }
  }
  candidates.sort_by((a, b) => b.1.compare(a.1))
  let mut added = 0.0
  for (i, _) in candidates {
    if delta - added <= 0.18 || added > 4.0 {
      break
    }
    let t = r.traces[i]
    let dx = (t.u - t.x).clamp(min=-1, max=1) * RS
    let dy = (t.v - t.y).clamp(min=-1, max=1) * RS
    let steps = (t.u - t.x).abs().max((t.v - t.y).abs()) / RS
    if steps < 11 {
      continue
    }
    let unit = if dx != 0 && dy != 0 { 0.08 * 2.0.sqrt() } else { 0.08 }
    let mut moved = false
    for h = ((steps - 9) / 2).min(16); h >= 1; h = h - 1 {
      if 2.0 * h.to_double() * (2.0.sqrt() - 1.0) * unit > delta - added + 0.03 {
        continue
      }
      for d in [h, -h] {
        fn point(a : Int32, b : Int32) -> XY {
          (t.x + dx * a - dy * b, t.y + dy * a + dx * b)
        }
        for cap in [(steps - 6 - 2 * h).min(14), 4, 3] {
          let slack = steps - cap - 2 * h
          if slack < 6 {
            continue
          }
          for k in [slack / 2, 3, slack - 3, 2 * slack / 3, slack / 3] {
            if k < 3 || k > slack - 3 {
              continue
            }
            let pts = [
              point(0, 0),
              point(k, 0),
              point(k + h, d),
              point(k + h + cap, d),
              point(k + 2 * h + cap, 0),
              (t.u, t.v),
            ]
            let path = []
            for j in 1..<pts.length() {
              let (x, y) = pts[j - 1]
              let (u, v) = pts[j]
              path.push({ ..t, x, y, u, v, })
            }
            if !t_room(r, i, path) {
              continue
            }
            let extra = k_sum(path) - @opt.length(t)
            if extra <= 0.0 || extra > delta - added + 0.04 {
              continue
            }
            added += extra
            moved = true
            r.traces[i] = path[0]
            for k in 1..<path.length() {
              r.traces.push(path[k])
            }
            break
          }
          if moved {
            break
          }
        }
        if moved {
          break
        }
      }
      if moved {
        break
      }
    }
  }
  added
}
