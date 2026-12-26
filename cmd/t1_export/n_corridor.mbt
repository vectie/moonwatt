///|
/// Orthogonal projection onto a single straight run. Coordinates of the
/// returned interval are mm along a, clearance is edge-to-edge in µm.
/// An end near a bend with no parallel overlap contributes nothing.
fn n_overlap(a : @t1.Track, b : @t1.Track) -> (Double, Double, Double)? {
  let dx = a.u - a.x
  let dy = a.v - a.y
  if a.layer != b.layer ||
    (a.layer != "F.Cu" && a.layer != "B.Cu") ||
    (dx == 0 && dy == 0) ||
    (b.u - b.x).to_int64() * dy.to_int64() !=
    (b.v - b.y).to_int64() * dx.to_int64() {
    return None
  }
  let len = @opt.length(a)
  let x = dx.to_double() / len / 1000
  let y = dy.to_double() / len / 1000
  fn along(u : Int32, v : Int32) {
    ((u - a.x).to_double() * x + (v - a.y).to_double() * y) / 1000
  }
  let l = along(b.x, b.y)
  let r = along(b.u, b.v)
  let start = l.min(r).max(0)
  let end = l.max(r).min(len)
  if end <= start + 0.0000001 {
    return None
  }
  let gap = ((b.x - a.x).to_double() * y - (b.y - a.y).to_double() * x).abs() -
    (a.width + b.width).to_double() / 2
  Some((start, end, gap))
}

///|
fn n_union(parts : Array[(Double, Double)]) -> (Double, Double) {
  parts.sort_by((a, b) => a.0.compare(b.0))
  let mut mm = 0.0
  let mut longest = 0.0
  let mut start = 0.0
  let mut end = 0.0
  for (a, b) in parts {
    if a > end + 0.0000001 {
      mm += end - start
      longest = longest.max(end - start)
      start = a
    }
    end = end.max(b)
  }
  (mm + end - start, longest.max(end - start))
}

///|
/// Count the positive leg once, coalescing split or overlapping mate
/// segments. Exposure is summed over both victims, never over aggressors.
fn n_measure(traces : Array[@t1.Track], root : String) -> Json {
  let p = root + "_P"
  let n = root + "_N"
  let mut paired = 0.0
  let mut foreign = 0.0
  let mut longest = 0.0
  let mut min_gap = 999.0
  let mut max_gap = 0.0
  let mut worst = 0.0
  let goal = t_goal(root).to_double()
  let mut samples = 0
  for t in traces {
    if t.layer == "via" || (t.net != p && t.net != n) {
      continue
    }
    let overlap = []
    let near = []
    for q in traces {
      if q.net == t.net || q.net == "GND" || q.layer != t.layer {
        continue
      }
      guard n_overlap(t, q) is Some((a, b, gap)) else { continue }
      if q.net == n || q.net == p {
        if t.net == p && gap > 0 && gap <= 400 {
          overlap.push((a, b))
          samples += 1
          min_gap = min_gap.min(gap)
          max_gap = max_gap.max(gap)
          for w in [t.width, q.width] {
            worst = worst.max((t_z(w, gap) - goal).abs())
          }
        }
      } else if gap < 3 * t.width.to_double() {
        near.push((a, b))
      }
    }
    let (mm, run) = n_union(overlap)
    paired += mm
    longest = longest.max(run)
    foreign += n_union(near).0
  }
  {
    "root": root,
    "paired_mm": paired,
    "longest_mm": longest,
    "foreign_mm": foreign,
    "overlaps": samples,
    "gap_min_um": if samples > 0 {
      @json.to_json(min_gap)
    } else {
      Json::null()
    },
    "gap_max_um": if samples > 0 {
      @json.to_json(max_gap)
    } else {
      Json::null()
    },
    "error_ohm": if samples > 0 {
      @json.to_json(worst)
    } else {
      Json::null()
    },
  }
}

///|
fn n_report(base : Geometry, g : Geometry) -> Json {
  let sections = ["USB3_OTG0_SSRX1", "TYPEC0_RX1"]
  {
    "before": sections.map(root => n_measure(base.traces, root)),
    "after": sections.map(root => n_measure(g.traces, root)),
  }
}

///|
/// Pin the channel, comparison direction and physical objectives. Rebuilding
/// N may never pass on an empty overlap or a better midpoint score alone.
fn n_gate(report : Json, retain~ : Bool = false) -> Unit raise {
  guard report is { "before": Array(before), "after": Array(after), .. } &&
    before.length() == 2 &&
    after.length() == 2 else {
    fail("Missing RX corridor")
  }
  for i, root in ["USB3_OTG0_SSRX1", "TYPEC0_RX1"] {
    guard before[i]
      is {
        "root": String(a),
        "paired_mm": Number(old, ..),
        "foreign_mm": Number(near, ..),
        "longest_mm": Number(run, ..),
        "error_ohm": Number(peak, ..),
        ..
      } &&
      after[i]
      is {
        "root": String(b),
        "paired_mm": Number(mm, ..),
        "foreign_mm": Number(exposed, ..),
        "longest_mm": Number(next, ..),
        "error_ohm": Number(err, ..),
        "gap_min_um": Number(clearance, ..),
        ..
      } &&
      a == root &&
      b == root &&
      (if retain {
        mm + 0.000001 >= old &&
        next + 0.000001 >= run &&
        exposed <= near + 0.000001 &&
        err <= peak + 0.000001
      } else {
        mm > old && next >= run && exposed < near && err < peak
      }) &&
      err <= 9 &&
      clearance >= 100 else {
      fail("RX overlap, proximity or impedance regression " + root)
    }
  }
}
