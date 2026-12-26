///|
/// Decompose a line through a waypoint into diagonal and axial pieces.
/// Both orders matter near a fanout. Do not emit a point segment.
fn g_octant(t : @t1.Track, a : XY, b : XY, first : Bool) -> Array[@t1.Track] {
  let dx = b.0 - a.0
  let dy = b.1 - a.1
  let m = dx.abs().min(dy.abs())
  let x = dx.clamp(min=-1, max=1) * m
  let y = dy.clamp(min=-1, max=1) * m
  let c = if first { (a.0 + x, a.1 + y) } else { (b.0 - x, b.1 - y) }
  let ts = []
  for (p, q) in [(a, c), (c, b)] {
    if p != q {
      ts.push({ ..t, x: p.0, y: p.1, u: q.0, v: q.1, })
    }
  }
  ts
}

///|
fn g_smooth(a : @t1.Track, b : @t1.Track) -> Bool {
  let x = (a.u - a.x).clamp(min=-1, max=1)
  let y = (a.v - a.y).clamp(min=-1, max=1)
  let u = (b.u - b.x).clamp(min=-1, max=1)
  let v = (b.v - b.y).clamp(min=-1, max=1)
  x * u + y * v > 0
}

///|
/// A pad or barrel is an anchor. Try an entire window of several short
/// segments when there is no single long straight to tune. Restrict the
/// window to inner foil to keep outer impedance observations intact.
fn g_window(
  board : Geometry,
  pair : FGroup,
  direct : Set[String],
  phase~ : Bool = false,
  surface~ : Bool = false,
  fine~ : Bool = false,
) -> Geometry raise {
  let key = pair.keys[0]
  let mut h = board
  for _ in 0..<5 {
    let path = e_pair(h, key, direct)
    let skew = path.legs[0].mm - path.legs[1].mm
    // Reserve some length tolerance for end-to-end delay on mixed layers.
    let target = if phase {
      (skew - (path.legs[0].ps - path.legs[1].ps) / 6.4).clamp(
        min=-0.23,
        max=0.23,
      )
    } else {
      0.0
    }
    let delta = skew - target
    if delta.abs() < (if fine { 0.003 } else { 0.07 }) {
      break
    }
    let mut best = delta.abs() - (if fine { 0.0001 } else { 0.01 })
    let mut winner = None
    for n in pair.nets {
      let goal = if n.has_suffix("_P") { -delta } else { delta }
      let tracks = h.traces.filter(t => t.net == n)
      let region = f_local(h, tracks)
      let zones = g_runs(h, n)
      for run in zones {
        for i, t in run {
          if t.layer == "via" ||
            (!surface && t.layer != "In2.Cu" && t.layer != "In3.Cu") {
            continue
          }
          for j in i..<run.length().min(i + 10) {
            if run[j].layer != t.layer || best < 0.004 {
              break
            }
            let cut = run[i:j + 1].to_owned()
            let old = k_sum(cut)
            if old < 0.4 || old > 6 {
              continue
            }
            let a = (t.x, t.y)
            let b = (run[j].u, run[j].v)
            let rest = tracks.filter(q => {
              !cut.any(z => {
                q == z ||
                (
                  z.layer == q.layer &&
                  (q.x, q.y, q.u, q.v) == (z.u, z.v, z.x, z.y)
                )
              })
            })
            if rest.length() + cut.length() != tracks.length() {
              continue
            }
            let z = t_layer(t.layer)
            for u in (a.0.min(b.0) / RS - 10)..<=(a.0.max(b.0) / RS + 10) {
              for v in (a.1.min(b.1) / RS - 10)..<=(a.1.max(b.1) / RS + 10) {
                let p = (u * RS, v * RS)
                if p == a || p == b || !s_usable(r_cell(p.0, p.1, z)) {
                  continue
                }
                let mut length = 0.0
                for q in [a, b] {
                  let x = (q.0 - p.0).abs()
                  let y = (q.1 - p.1).abs()
                  length += (
                      x.max(y).to_double() + 0.41421356 * x.min(y).to_double()
                    ) /
                    1000
                }
                if (length - old - goal).abs() >= best {
                  continue
                }
                for left in [true, false] {
                  for right in [true, false] {
                    let parts = g_octant(t, a, p, left) +
                      g_octant(t, p, b, right)
                    if (
                        i > 0 &&
                        run[i - 1].layer == t.layer &&
                        !g_smooth(run[i - 1], parts[0])
                      ) ||
                      (
                        j + 1 < run.length() &&
                        run[j + 1].layer == t.layer &&
                        !g_smooth(parts.last().unwrap(), run[j + 1])
                      ) {
                      continue
                    }
                    let mut ok = true
                    for k, q in parts {
                      if (k > 0 && !g_smooth(parts[k - 1], q)) ||
                        !e_clear(region, q) ||
                        rest.any(r => {
                          if r.layer != t.layer && r.layer != "via" {
                            return false
                          }
                          let joint = [(r.x, r.y), (r.u, r.v)].any(x => {
                            x == a || x == b
                          })
                          !joint &&
                          foreign_touch(q, { ..r, net: "", }, clearance=110)
                        }) {
                        ok = false
                        break
                      }
                    }
                    if !ok {
                      continue
                    }
                    let candidate = {
                      ..h,
                      traces: h.traces.filter(q => q.net != n) + rest + parts,
                    }
                    let pp = e_pair(candidate, key, direct) catch {
                      _ => continue
                    }
                    let err = (pp.legs[0].mm - pp.legs[1].mm - target).abs()
                    if err < best &&
                      (
                        !phase ||
                        (pp.delay() < path.delay() && pp.skew() <= 0.25)
                      ) &&
                      pp.gap() == path.gap() &&
                      parts.all(t => u_cells(t).all(k => s_usable(k))) {
                      winner = Some(candidate)
                      best = err
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
    guard winner is Some(result) else { break }
    h = result
  }
  let p = e_pair(h, key, direct)
  println(
    "inner " + key + " " + r_fmt(p.skew()) + " mm, " + r_fmt(p.delay()) + " ps",
  )
  h
}

///|
/// Protect both legs of a connector fork. A minimum spanning tree through
/// its solder lands does not necessarily preserve the branch on the PCB.
fn g_forks(
  g : Geometry,
  n : String,
  policy : String,
  locked : Array[@t1.Track],
) -> Array[SBranch] raise {
  let runs = g_runs(g, n)
  guard !runs.is_empty() else { fail("Ambiguous fork " + n) }
  let paths = []
  let vias = g.traces.filter(t => t.net == n)
  for i, run in runs {
    let first = run[0]
    let last = run.last().unwrap()
    let cross = run.filter(t => t.layer == "via")
    let mut stub = false
    for t in cross {
      let span = t_stub_layers(t, vias)
      if span == (1, 4) || span == (3, 6) {
        stub = true
      }
    }
    let release = match policy {
      "branches" => true
      "stub" => stub
      "transfers" => cross.length() >= 2
      _ => policy.split(",").any(s => s == i.to_string()[:])
    }
    println(
      "fork " +
      n +
      " \{i} \{first.x},\{first.y} to \{last.u},\{last.v} \{cross.length()}v stub=\{stub} free=\{release}",
    )
    if !release {
      locked.append(run)
      continue
    }
    guard first.layer != "via" && last.layer != "via" else {
      fail("Barrel at junction")
    }
    let a : RPin = {
      address: n,
      cell: r_cell(first.x, first.y, t_layer(first.layer)),
      hole: false,
    }
    let b : RPin = {
      address: n,
      cell: r_cell(last.u, last.v, t_layer(last.layer)),
      hole: false,
    }
    paths.push(u_branch(a, b))
  }
  guard !paths.is_empty() else { fail("No matching branch " + n) }
  paths
}

///|
/// A previously dedicated stitch may be redundant when the transition
/// moves away. Keep pad fanout and power returns. The nearest stitch
/// for any remaining transfer must still be inside the distance budget.
fn g_retire(
  g : Geometry,
  parent : Geometry,
  radius~ : Double = 1.47,
) -> Geometry {
  let fixed = Set([])
  let vias = g.traces.filter(t => t.layer == "via")
  let stitches = vias.filter(t => t.net == "GND")
  for t in vias {
    if !@opt.is_signal(t.net) &&
      t.net != "GND" &&
      @opt.nearest_ground(t, g.parts, stitches) is Some((x, y, _)) {
      fixed.insert((x, y))
    }
  }
  let old = parent.traces.filter(t => {
    t.layer == "via" &&
    (t.net.has_suffix("_P") || t.net.has_suffix("_N")) &&
    !vias.contains(t)
  })
  let kept = stitches.copy()
  let next = g.traces.filter(t => {
    if t.net != "GND" ||
      t.layer != "via" ||
      t.width != 400 ||
      (t.x > 45000 && t.y > 73000) ||
      fixed.contains((t.x, t.y)) {
      return true
    }
    if !old.any(q => @opt.distance(t.x, t.y, q.x, q.y) <= 3.0) {
      return true
    }
    if g.traces.any(q => {
        q.net == "GND" &&
        q.layer != "via" &&
        to_segment(q, t.x, t.y) < (q.width / 2 + 240).to_double()
      }) ||
      g.parts.any(p => {
        p.pads.any(a => a.net == "GND" && i_land_gap(p, a, t.x, t.y) < 240)
      }) {
      return true
    }
    let alt = kept.filter(q => q != t)
    if @opt.reference_gap(t, g.parts, alt).unwrap_or(1000.0) > 2.0 {
      return true
    }
    for via in vias {
      if via.net == "GND" || @opt.distance(via.x, via.y, t.x, t.y) > 1.5 {
        continue
      }
      let here = @opt.reference_gap(via, g.parts, kept).unwrap_or(1000.0)
      let other = @opt.reference_gap(via, g.parts, alt).unwrap_or(1000.0)
      if other > here.min(radius) + 0.5 || other > radius {
        return true
      }
    }
    kept.clear()
    kept.append(alt)
    false
  })
  println("retired \{g.traces.length()-next.length()} obsolete stitches")
  { ..g, traces: next, }
}

///|
/// A steering point is not a pad. If the two walks merged before
/// reaching it, cut off only the unsupported inner-foil tail. A via
/// or a laterally touching branch still anchors the end of the track.
fn g_trim_guide(g : Geometry, names : Array[String]) -> Geometry {
  let result = g.traces.copy()
  for name in names {
    let net = g.traces.filter(t => t.net == name)
    for i, t in g.traces {
      if t.net != name || (t.layer != "In2.Cu" && t.layer != "In3.Cu") {
        continue
      }
      let other = net.filter(q => {
        q != t && (q.layer == t.layer || q.layer == "via")
      })
      fn stop(p : XY) -> Bool {
        other.any(q => to_segment(q, p.0, p.1) < 0.001)
      }
      let cells = u_cells(t)
      let a = stop((t.x, t.y))
      let b = stop((t.u, t.v))
      if a == b {
        continue
      }
      if a {
        cells.rev_in_place()
      }
      for k in 1..<(cells.length() - 1) {
        let (x, y) = r_xy(cells[k])
        if !stop((x, y)) {
          continue
        }
        result[i] = if a { { ..t, u: x, v: y, } } else { { ..t, x, y, } }
        break
      }
    }
  }
  { ..g, traces: result, }
}
