///|
/// Enumerate negative-leg escapes around J33's plated shell. The two paths
/// must meet *inside* DT218's land. Keep the complete flow-through copper
/// between both protection pins, including the segment to the pad centre.
fn o_escape(g : Geometry) -> Geometry raise {
  let n = "TYPEC0_RX1_N"
  let p = "TYPEC0_RX1_P"
  let f = "F.Cu"
  let b = "B.Cu"
  let jack = e_part(g, "J33")
  let esd = e_part(g, "DT218")
  guard jack.pads.iter().find_first(a => a.id == "E1") is Some(shell) &&
    jack.pads.iter().find_first(a => a.id == "B12") is Some(ground) &&
    esd.pads.iter().find_first(a => a.id == "4" && a.net == n) is Some(land) else {
    fail("Missing connector escape")
  }
  let ns = g_runs(g, n)
  let ps = g_runs(g, p)
  guard ns.length() == 3 &&
    ps.length() == 3 &&
    ns[0].length() >= 5 &&
    ns[1].length() >= 13 &&
    ps[1].length() >= 9 &&
    ns[0][2].layer == "via" &&
    ns[1][12].layer == f &&
    (ns[2][0].x, ns[2][0].y) == r_xy(r_cell(land.x, land.y, 0)) else {
    fail("Unrecognized N fanout")
  }
  let (gx, gy) = r_xy(r_cell(ground.x, ground.y, 0))
  let gy0 = shell.y + shell.h / 2
  let stitch_y = (gy0 + 310 + RS - 1) / RS * RS
  let lane = (gy0 + 170 + RS - 1) / RS * RS
  let (jx, jy) = (ps[0][0].x, ps[0][0].y)
  let (cx, cy) = (ns[2][0].x, ns[2][0].y)
  let (ex, ey) = (ps[2][0].x, ps[2][0].y)
  let (ax, ay) = (ns[1][12].x, ns[1][12].y)
  let (tx, ty) = (ns[0][4].u, ns[0][4].v)
  // Rehouse the single pad return which blocks the shared launch.
  guard @opt.nearest_ground(ns[0][2], g.parts, g.traces) is Some((ox, oy, _)) else {
    fail("No return")
  }
  let (free, ends) = k_release(g, ox, oy)
  guard ends is [lead] && (lead.x, lead.y) == (gx, gy) else {
    fail("Shared ground would be cut")
  }
  let fixed = {
    ..free,
    traces: free.traces.filter(t => t.net != p && t.net != n),
  }
  let near = f_local(fixed, ns.flatten() + ps.flatten())
  let earth = [
    o_via("GND", gx, stitch_y),
    e_track("GND", gx, stitch_y, gx, gy, 250, layer=f),
  ]
  guard earth.all(t => e_clear(near, t)) else {
    fail("Blocked ground transfer")
  }
  let gap = 4 * RS
  let path = ns[1][:12].to_owned()
  let (kx, ky) = (path[7].x, path[7].y)
  guard path[6].v == ky && path[7].u < kx && path[7].v < ky else {
    fail("No parallel approach")
  }
  path[6] = { ..path[6], width: 165, }
  path[7] = { ..path[7], width: 140, }
  let input = ns[0][:5].to_owned()
  input[1] = { ..input[1], width: 165, }
  input[3] = { ..input[3], width: 170, }
  let (sx, sy) = (ps[1][0].x, ps[1][0].y)
  let my = ky + 5 * RS
  let mx = kx + gap
  let corner_y = ps[1][8].y
  let corner_x = kx - (my - corner_y)
  let trunk = o_chain(p, b, [(sx, sy), (mx + my - sy, sy), (mx, my)], 120) +
    [
      o_via(p, mx, my),
      e_track(p, mx, my, kx, my, 165, layer=f),
      e_track(p, kx, my, corner_x, corner_y, 140, layer=f),
      e_track(p, corner_x, corner_y, ps[1][8].x, corner_y, 120, layer=f),
    ] +
    ps[1][8:].to_owned()
  let mut best = 2147483647
  let mut win = None
  for px in (ox / RS - 2)..<=(ox / RS + 3) {
    let vx = px * RS
    let vy = jy - 5 * RS
    let start = jx - gap
    let run = start - (jy - vy)
    if run - vx < gap {
      continue
    }
    let corner = ex - gap
    let pp = [
        e_track(p, jx, jy, start, jy, 170, layer=f),
        e_track(p, start, jy, run, vy, 165, layer=f),
        e_track(p, run, vy, vx, vy, 165, layer=f),
        o_via(p, vx, vy),
        e_track(p, vx, vy, jx - RS, vy, 165),
      ] +
      o_chain(
        p,
        b,
        [
          (jx - RS, vy),
          (jx - RS + vy - lane, lane),
          (corner, lane),
          (ex, lane + gap),
          (ex, ey),
        ],
        120,
      ) +
      ps[2] +
      trunk
    let region = { ..near, traces: near.traces + earth, }
    if !pp.all(t => e_clear(region, t)) {
      continue
    }
    let obstacles = { ..region, traces: region.traces + pp, }
    for i in 1..<=(land.w / 2 / RS) {
      let tap = cx - i * RS
      if i_land_gap(esd, land, tap, cy) > 0 {
        continue
      }
      let entry = tap - (ty - cy)
      let front = input +
        [
          e_track(n, tx, ty, entry, ty, 165),
          e_track(n, entry, ty, tap, cy, 120),
        ]
      for dx in 5..<=14 {
        let x = cx - dx * RS
        for dy in 7..<=14 {
          let y = cy - dy * RS
          let turn = cy - (tap - x)
          if turn - y < gap || tap <= x {
            continue
          }
          let via = o_via(n, x, y)
          if !e_clear(obstacles, via) {
            continue
          }
          for lead in 4..<=9 {
            let corner = x + lead * RS
            if corner >= ax {
              continue
            }
            let exit = o_chain(
                n,
                f,
                [(ax, ay), (ax, y - (ax - corner)), (corner, y), (x, y)],
                120,
              ) +
              [via] +
              o_chain(n, b, [(x, y), (x, turn), (tap, cy)], 120)
            let cost = o_nm(front) + o_nm(exit) + o_nm(pp)
            if cost >= best {
              continue
            }
            let nn = front +
              [e_track(n, tap, cy, cx, cy, 170)] +
              ns[2] +
              path +
              exit
            if !nn.all(t => e_clear(obstacles, t)) {
              continue
            }
            best = cost
            win = Some(nn + pp)
          }
        }
      }
    }
  }
  guard win is Some(pair) else { fail("No clear two-sided launch") }
  { ..fixed, traces: fixed.traces + earth + pair, }
}
