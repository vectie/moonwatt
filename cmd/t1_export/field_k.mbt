///|
/// One half of a symmetric pair with an odd-mode electric wall at x=0.
/// Node coordinates include all dielectric and copper interfaces exactly.
/// Expand the remote mesh instead of truncating the field at the trace.
fn k_axis(intervals : Array[(Double, Double)]) -> Array[Double] {
  let axis = [0.0]
  let mut start = 0.0
  for (end, pitch) in intervals {
    let n = ((end - start) / pitch).ceil().to_int().max(1)
    for i in 1..<=n {
      axis.push(
        if i == n {
          end
        } else {
          start + (end - start) * i.to_double() / n.to_double()
        },
      )
    }
    start = end
  }
  axis
}

///|
/// Relative odd-mode capacitance via finite-volume flux. Substrate and
/// coating share the very same mesh as the vacuum reference solution.
fn k_cap(
  width : Double,
  gap : Double,
  h : Double,
  dk : Double,
  mask : Double,
  pitch : Double,
) -> Double raise {
  let l = gap / 2
  let r = l + width
  let top = h + 35
  let left = if l > 400 {
    [(l - 300, 30.0), (l - 100, 15.0), (l, pitch)]
  } else {
    [(l, pitch)]
  }
  let xs = k_axis(
    left +
    [
      (r, pitch),
      (r + 15.24, pitch),
      (r + 100, pitch),
      (r + 300, 15.0),
      (r + 700, 35.0),
      (r + 1600, 80.0),
    ],
  )
  let ys = k_axis([
    (h, pitch),
    (h + 30.48, pitch),
    (top, pitch),
    (top + 15.24, pitch),
    (top + 100, pitch),
    (top + 300, 15.0),
    (top + 700, 35.0),
    (top + 1600, 80.0),
  ])
  let nx = xs.length()
  let ny = ys.length()
  let n = nx * ny
  let east = FixedArray::make(n, 0.0)
  let north = FixedArray::make(n, 0.0)
  let conductor = []
  let free = []
  for j, y in ys {
    for i, x in xs {
      let k = j * nx + i
      if x >= l && x <= r && y >= h && y <= top {
        conductor.push(k)
      } else if i > 0 && j > 0 {
        free.push(k)
      }
      if i == nx - 1 || j == ny - 1 {
        continue
      }
      let dx = xs[i + 1] - x
      let dy = ys[j + 1] - y
      let e = if y < h {
        dk
      } else if y < h + 30.48 || (x >= l && x < r && y < top + 15.24) {
        mask
      } else {
        1.0
      }
      let a = e * dy / dx * 0.5
      let b = e * dx / dy * 0.5
      east[k] += a
      east[k + nx] += a
      north[k] += b
      north[k + 1] += b
    }
  }
  // One extra row of zeros removes far-boundary special cases.
  let phi = FixedArray::make(n + nx, 0.0)
  for i in conductor {
    phi[i] = 1.0
  }
  let mut residual = 1.0
  for _ in 0..<9000 {
    residual = 0.0
    for i in free {
      let a = east[i - 1]
      let b = east[i]
      let c = north[i - nx]
      let d = north[i]
      let err = (
          a * phi[i - 1] + b * phi[i + 1] + c * phi[i - nx] + d * phi[i + nx]
        ) /
        (a + b + c + d) -
        phi[i]
      phi[i] += 1.94 * err
      residual = residual.max(err.abs())
    }
    if residual < 1.0e-8 {
      break
    }
  }
  guard residual < 1.0e-8 else { fail("Section did not converge") }
  conductor.fold(init=0.0, fn(q, i) {
    q +
    east[i - 1] * (1 - phi[i - 1]) +
    east[i] * (1 - phi[i + 1]) +
    north[i - nx] * (1 - phi[i - nx]) +
    north[i] * (1 - phi[i + nx])
  })
}

///|
fn k_z(
  width : Double,
  gap : Double,
  pitch~ : Double = 5.0,
  h~ : Double = 99.4,
  dk~ : Double = 4.1,
) -> Double raise {
  guard width > 0 && gap > 0 && pitch > 0 && h > 0 && dk >= 1 else {
    fail("Invalid section")
  }
  let c0 = k_cap(width, gap, h, 1.0, 1.0, pitch)
  let c = k_cap(width, gap, h, dk, 3.8, pitch)
  2 * 376.730313668 / (c0 * c).sqrt()
}

///|
/// Match only parallel centreline samples with an interior projection on
/// the partner. Keep bends, uncoupled tuning and vias outside the field
/// solution. Counts are summed over both legs, never an end-to-end Z.
fn k_usb(ts : Array[@t1.Track]) -> Json raise {
  let lengths : Map[(Int32, Int32), Double] = Map([])
  let pairs : Array[Json] = []
  for id in ["D", "TX", "RX"] {
    fn leg(suffix : String) -> Array[@t1.Track] {
      ts.filter(t => t.net == id + suffix || t.net == "SS" + id + suffix)
    }
    let plus = leg("_P")
    let minus = leg("_N")
    let p = k_sum(plus)
    let n = k_sum(minus)
    guard p > 0 && (p - n).abs() < 0.001 else {
      fail("USB length mismatch " + id)
    }
    let mut rest = 0.0
    let mut transitions = 0
    for (path, other) in [(plus, minus), (minus, plus)] {
      for t in path {
        if t.layer == "via" {
          transitions += 1
          continue
        }
        let dx = t.u - t.x
        let dy = t.v - t.y
        let count = (@opt.length(t) * 40).ceil().to_int()
        let unit = @opt.length(t) / count.to_double()
        for i in 0..<count {
          let f = (i.to_double() + 0.5) / count.to_double()
          let x = t.x.to_double() + f * dx.to_double()
          let y = t.y.to_double() + f * dy.to_double()
          let mut best = 1.0e9
          for b in other {
            let vx = (b.u - b.x).to_double()
            let vy = (b.v - b.y).to_double()
            if t.layer != b.layer ||
              t.width != b.width ||
              dx.to_double() * vy != dy.to_double() * vx {
              continue
            }
            let rx = x - b.x.to_double()
            let ry = y - b.y.to_double()
            let along = rx * vx + ry * vy
            let denom = vx * vx + vy * vy
            if along <= 0 || along >= denom {
              continue
            }
            best = best.min((rx * vy - ry * vx).abs() / denom.sqrt())
          }
          if best > 2100 {
            rest += unit
            continue
          }
          let gap = (best + 0.5).to_int() - t.width
          guard gap >= 100 else { fail("USB spacing") }
          let key = (t.width, gap)
          lengths[key] = lengths.get(key).unwrap_or(0.0) + unit
        }
      }
    }
    pairs.push({
      "id": id,
      "plus_mm": p,
      "minus_mm": n,
      "unpaired_mm": rest,
      "vias": transitions,
    })
  }
  let sections : Array[Json] = []
  for (key, len) in lengths {
    let (w, gap) = key
    let z = k_z(w.to_double(), gap.to_double())
    guard z >= 81 && z <= 99 else {
      fail(
        "Outside 90 ohm window: " + key.0.to_string() + "/" + gap.to_string(),
      )
    }
    sections.push({ "width_um": w, "gap_um": gap, "ohm": z, "mm": len })
  }
  let corners : Array[Json] = []
  for
    (w, g) in [(160.0, 240.0), (190.0, 610.0), (190.0, 1010.0), (190.0, 1810.0)] {
    let fine = k_z(w, g, pitch=3.0)
    let low = k_z(w + 10, g - 10, h=94.4, dk=4.2)
    let high = k_z(w - 10, g + 10, h=104.4, dk=4.0)
    guard lengths.contains((w.to_int(), g.to_int())) else {
      fail("Missing USB geometry")
    }
    corners.push({
      "width_um": w,
      "gap_um": g,
      "fine_ohm": fine,
      "low": low,
      "high": high,
    })
  }
  {
    "pairs": pairs,
    "sections": sections,
    "corners": corners,
    "stack": "JLC06161H-3313",
    "measured": false,
  }
}
