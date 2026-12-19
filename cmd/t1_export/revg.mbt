///|
/// Rev F is rebuilt by the native router. Carry its finished copper forward
/// including the USB lanes, CAN bank and both sides of the host UART.
fn refine_g(
  ps : Array[@t1.Part],
  seed : Array[@t1.Track],
  index : Int32,
) -> Array[@t1.Track] raise {
  let (row, pull, probe) = @opt.placements_g()[index]
  let traces = seed.filter(t => {
    match t.net {
      "HOST33" => false
      "VIO" => !(t.layer == "F.Cu" && t.y >= 77800)
      "GND" =>
        ![
          (72400, 88800),
          (75200, 85000),
          (89400, 75400),
          (86400, 75400),
          (51200, 70400),
          (52000, 71200),
        ].contains((t.u, t.v))
      "CTRL_IN" => t.u != 86300
      "IMU_CS" | "IMU_MOSI" | "IMU_MISO" | "IMU_SCK" => false
      "AB" => !(t.x <= 46000 && t.u <= 47200)
      // BA already lands directly in U21:43. Omit F's redundant 0.4 mm in-pad segment.
      "BA" => !(t.x == 45600 && t.y == 78600) && t.layer != "B.Cu"
      _ => true
    }
  })
  let r : Router = {
    parts: ps,
    traces,
    pads: Map([]),
    width: @opt.D_WIDTH,
    height: @opt.D_HEIGHT,
    mode: 6,
  }
  // Keep each 5 V and ground escape in line with its recentered CAN
  // bypass. Both barrel centres now clear the paste apertures.
  for i, t in traces {
    if t.layer != "B.Cu" || (t.net != "RT5" && t.net != "GND") {
      continue
    }
    if t.y == 88800 && t.v == 86700 {
      traces[i] = { ..t, u: near(t.u) * STEP, v: 87000, }
    } else if t.y == 86800 && t.v == 86200 {
      traces[i] = { ..t, y: 87000, }
    }
  }
  r.imu_fan()
  r.path("AB", "B.Cu", [(46000, 78600), (46000, 79600)], w=120)
  r.via("AB", (46000, 79600))
  r.path("AB", "F.Cu", [(46000, 79600), (46000, 79400), (47200, 78200)], w=120)
  r.via("BA", (45600, 79000))
  r.path("BA", "F.Cu", [(45600, 79000), (45200, 79000), (45000, 79200)], w=120)
  // The chip-select pull-up branches upstream of J5's plated hole.
  r.path(
    "IMU_CS",
    "F.Cu",
    [(73000, 58400), (75000, 56400), (75000, 55600)],
    w=120,
  )
  r.line("CTRL_IN", "F.Cu", (93520, 73150), (87500, 73150), 600)
  r.path(
    "VIO",
    "F.Cu",
    [(63800, 77800), (63800, probe), (pull, row), (67800, row)],
    w=240,
  )
  r.path("HOST33", "F.Cu", [(69400, 87800), (69400, row), (71600, row)], w=240)
  for
    (x, y, dx, dy) in [
      (87500, 76250, 0, 1000),
      (89900, 76250, 0, 1000),
      (pull, row + 1600, -800, 0),
      (71600, row + 1600, -800, 0),
    ] {
    let end = (x + dx, y + dy)
    r.line("GND", "F.Cu", (x, y), end, 220)
    r.via("GND", end)
  }
  r.pair_socket_returns()
  r.split_long_taps()
  r.shorten_drops()
  r.local_stitches()
  traces
}

///|
/// Only the outboard rows with no routed data or power between the pair.
/// Keep the P4 host launches, USB references and all SOM12 pins independent.
fn Router::pair_socket_returns(r : Router) -> Unit {
  let skip : Set[XY] = Set([])
  for p in r.parts {
    if !["P1", "P2", "P3"].contains(p.id) {
      continue
    }
    let dir = if p.id == "P2" { 1 } else { -1 }
    let row = p.pads.filter(a => {
      a.net == "GND" &&
      (a.x - p.x) * dir > 0 &&
      a.y < (if p.id == "P3" { 86000 } else { 52000 })
    })
    for i in 1..<row.length() {
      let a = row[i - 1]
      let b = row[i]
      if b.y - a.y != 1200 ||
        p.pads.any(c => {
          c.x == a.x &&
          c.net != "" &&
          c.net != "GND" &&
          c.y >= a.y - 2000 &&
          c.y <= b.y + 2000
        }) {
        continue
      }
      let old = r.traces.filter(t => {
        t.net == "GND" &&
        t.layer == "F.Cu" &&
        t.x == a.x &&
        (t.y == a.y || t.y == b.y) &&
        (t.u - t.x) * dir >= 950
      })
      if old.length() != 2 || old.any(t => skip.contains((t.u, t.v))) {
        continue
      }
      if old.any(v => {
          r.traces.any(t => {
            t.layer != "via" && t != v && near_track(t, v.u, v.v, 200)
          })
        }) {
        continue
      }
      if r.traces.any(t => {
          (t.layer == "via" || t.layer == "B.Cu") &&
          t.net != "GND" &&
          t.x.min(t.u) <= a.x + 3500 &&
          t.x.max(t.u) >= a.x - 3500 &&
          t.y.min(t.v) <= b.y + 2300 &&
          t.y.max(t.v) >= a.y - 2300
        }) {
        continue
      }
      let site = (a.x + 1100 * dir, a.y + 600)
      for t in old {
        skip.insert((t.u, t.v))
        r.path("GND", "F.Cu", [(a.x, t.y), (a.x + 500 * dir, t.y), site], w=180)
      }
      r.via("GND", site)
    }
  }
  r.traces.retain(t => t.net != "GND" || !skip.contains((t.u, t.v)))
}

///|
/// Add the shortest clear, off-pad reference crossing next to a transfer.
/// Reuse nearby barrels when they already serve two neighbouring lines.
fn Router::local_stitches(r : Router) -> Unit raise {
  let targets = r.traces.filter(t => {
    t.layer == "via" && @opt.local_returns().contains(t.net)
  })
  for t in targets {
    let gap = @opt.reference_gap(t, r.parts, r.traces).unwrap()
    if gap <= 0.8 {
      continue
    }
    let block = r.block("GND", 220, stitch=true)
    let mut best = gap
    let mut score = gap
    let mut pick = None
    for dx in -6..<=6 {
      for dy in -6..<=6 {
        let u = near(t.x) + dx
        let v = near(t.y) + dy
        if block.drill[index(u, v, 0)] {
          continue
        }
        let d = @opt.distance(t.x, t.y, u * STEP, v * STEP)
        let shared = targets.any(a => {
          a != t && @opt.distance(a.x, a.y, u * STEP, v * STEP) <= 0.8
        })
        let cost = d - (if shared && d <= 0.8 { 0.2 } else { 0.0 })
        if d < gap && cost < score {
          best = d
          score = cost
          pick = Some((u * STEP, v * STEP))
        }
      }
    }
    if pick is Some(pt) {
      r.via("GND", pt)
    }
    guard best <= 0.8 else { fail("No nearby return on " + t.net) }
  }
}
