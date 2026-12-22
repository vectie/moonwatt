///|
/// Track resistance is a separate axis per net. Penalize the extra
/// copper on switching nodes independently instead of summing branches.
fn width_tradeoff(base : Geometry, cfg : RobustSpec) -> (Geometry, Json) raise {
  let points : Array[OptionPoint] = []
  let designs = Map([])
  let axes = cfg.supplies.map(n => n + " segment sum mOhm")
  axes.append(["narrow mm", "switch mm2", "widened segments"])
  for width in [0] + cfg.widths_um {
    let g = robust_layout(base, {
      ..cfg,
      widths_um: cfg.widths_um.filter(w => w <= width),
    })
    let costs = []
    let mut narrow = 0.0
    let mut area = 0.0
    let mut changes = 0
    for n in cfg.supplies {
      guard power_trace(g, n)
        is {
          "track_sum_mohm": Number(r, ..),
          "below_200um_mm": Number(mm, ..),
          "track_mm": Number(length, ..),
          ..
        } &&
        length > 0 else {
        fail("No connected route evidence for " + n)
      }
      costs.push(r)
      narrow += mm
      for t in g.traces {
        if t.net != n || t.layer == "via" {
          continue
        }
        if n == "NetC8_1" || n == "NetL2_1" {
          area += @opt.length(t) * t.width.to_double() / 1000
        }
        if !base.traces.contains(t) {
          changes += 1
        }
      }
    }
    costs.append([narrow, area, changes.to_double()])
    let name = width.to_string()
    designs[name] = g
    points.push({
      name,
      costs,
      constraints: [
        Some(g.planes == base.planes),
        Some(k_sum(g.traces) <= k_sum(base.traces) + 4.0),
      ],
    })
  }
  let front = frontier(points, axes.length(), required=2)
  // Among equal residual narrow lengths prefer lower summed relative
  // segment resistance. Break exact ties with smaller switch copper.
  let m = cfg.supplies.length()
  let mut best = ""
  let mut best_mm = 1.0e9
  let mut best_r = 1.0e9
  let mut best_area = 1.0e9
  for p in front {
    let mut sum = 0.0
    for i in 0..<m {
      sum += p.costs[i] / points[0].costs[i]
    }
    let mm = p.costs[m]
    let area = p.costs[m + 1]
    if mm < best_mm ||
      (mm == best_mm && (sum < best_r || (sum == best_r && area < best_area))) {
      best = p.name
      best_mm = mm
      best_r = sum
      best_area = area
    }
  }
  guard designs.get(best) is Some(g) else {
    fail("No width option within route budget")
  }
  (
    g,
    {
      "axes": axes,
      "points": points,
      "front": front.map(p => p.name),
      "chosen_um": best,
    },
  )
}
