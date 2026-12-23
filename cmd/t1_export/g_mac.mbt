///|
/// Additional single-ended Ethernet nets allowed only in the late
/// branch search. Never include a supply, the bus clock or an MDI leg.
fn g_auxiliary(n : String) -> Bool {
  [
    "GMAC0_MDC_M0", "GMAC0_MDIO_M0", "GMAC1_MDC", "GMAC1_MDIO", "GMAC1_RXCTL", "GMAC1_RXD2",
    "GMAC1_RXD3", "NetR55_2",
  ].contains(n)
}

///|
/// Reopen a complete branch or a span between original barrels. Other
/// branches keep their contact points and every move uses the original
/// length envelope, including when a branch is visited a second time.
fn g_mac(g : Geometry, names : Array[String]) -> Geometry raise {
  let mut h = g
  fn holes(ts : Array[@t1.Track]) -> Int32 {
    ts.filter(t => t.layer == "via").length()
  }
  let mask = FixedArray::make(RC, false)
  for t in g.traces {
    if t.net == "GND" && t.layer == "via" {
      t_cover(mask, t.x, t.y, radius=1470)
    }
  }
  for n in names {
    guard g_auxiliary(n) || g_control(n) else {
      fail("Unexpected auxiliary net " + n)
    }
    let start_mm = k_sum(g.traces.filter(t => t.net == n))
    let budget = if ["GMAC0_MDC_M0", "GMAC1_INT", "GMAC0_RESET"].contains(n) {
      10.0
    } else if ["GMAC1_RXD2", "NetR55_2"].contains(n) {
      2.0
    } else {
      0.0
    }
    let paths = g_runs(h, n)
    let old = h.traces.filter(t => t.net == n)
    guard !paths.is_empty() && old.all(t => t.layer == "via" || t.width == 120) else {
      fail("Unsupported branch geometry " + n)
    }
    let mut best = old
    for i, path in paths {
      let first = path[0]
      let last = path.last().unwrap()
      if holes(path) < 1 || first.layer == "via" || last.layer == "via" {
        continue
      }
      let fixed = h.traces.filter(t => t.net != n)
      let rest = paths.copy()
      ignore(rest.remove(i))
      let keep = rest.flatten()
      fixed.append(keep)
      let r = { ..k_router(h), traces: fixed, width: 122000, }
      let grid = RGrid::new(r, split=true, bores=g_bores(h))
      let engine = SRoute::new(grid, returns=mask)
      let b = u_branch(
        {
          address: n,
          cell: r_cell(first.x, first.y, t_layer(first.layer)),
          hole: false,
        },
        {
          address: n,
          cell: r_cell(last.u, last.v, t_layer(last.layer)),
          hole: false,
        },
      )
      let options : Array[(SBranch, Array[@t1.Track])] = [(b, keep)]
      let points = [0]
      for j, t in path {
        if t.layer == "via" {
          points.push(j + 1)
        }
      }
      points.push(path.length() + 1)
      for start in points {
        for end in points {
          if end <= start + 1 || (start == 0 && end == path.length() + 1) {
            continue
          }
          let seg = path[start:end - 1].to_owned()
          if holes(seg) < 2 || k_sum(seg) > 110.0 {
            continue
          }
          let a = seg[0]
          let z = seg.last().unwrap()
          let part = u_branch(
            {
              address: n,
              cell: r_cell(a.x, a.y, t_layer(a.layer)),
              hole: false,
            },
            {
              address: n,
              cell: r_cell(z.u, z.v, t_layer(z.layer)),
              hole: false,
            },
          )
          options.push(
            (part, keep + path[:start].to_owned() + path[end - 1:].to_owned()),
          )
        }
      }
      for (branch, stay) in options {
        let net : SNet = { id: grid.owners[n], name: n, tree: [branch], }
        let head = fixed.length()
        for fee in (if stay == keep { [-3, -1, -2] } else { [-3, -1] }) {
          engine.fee = fee
          for
            extra in (if stay == keep { [1300, 600, 200, 0] } else { [600, 0] }) {
            for wide in (if stay == keep { [true, false] } else { [false] }) {
              engine.bundle = wide
              for reverse in [true, false] {
                branch.path = engine.search(
                  net,
                  branch,
                  reverse,
                  transfer=extra,
                  limit=if start_mm > 100.0 { 900000 } else { 300000 },
                )
                if branch.path.is_empty() {
                  continue
                }
                engine.emit(net, branch)
                let fresh = fixed[head:].to_owned()
                let result = stay + fresh
                while fixed.length() > head {
                  ignore(fixed.pop())
                }
                if fresh.is_empty() ||
                  fresh.any(a => {
                    a.layer == "via" &&
                    stay.any(t => {
                      t.layer == "via" &&
                      @opt.distance(a.x, a.y, t.x, t.y) < 0.55
                    })
                  }) {
                  continue
                }
                if result.any(f_rt5) || holes(result) > holes(old) {
                  continue
                }
                if k_sum(result) > start_mm + budget {
                  continue
                }
                if n == "GMAC1_TXCTL" {
                  let target = k_sum(
                      g.traces.filter(t => {
                        t.net == "GMAC1_TXCLK" || t.net == "B_NetR57_2"
                      }),
                    ) -
                    k_sum(g.traces.filter(t => t.net == "B_NetR55_2"))
                  if (k_sum(result) - target).abs() > (start_mm - target).abs() {
                    continue
                  }
                }
                if holes(result) < holes(best) ||
                  (holes(result) == holes(best) && k_sum(result) < k_sum(best)) {
                  best = result
                }
              }
            }
          }
        }
      }
    }
    println(
      "MAC " +
      n +
      " " +
      holes(old).to_string() +
      "→" +
      holes(best).to_string() +
      " " +
      r_fmt(k_sum(old)) +
      "→" +
      r_fmt(k_sum(best)),
    )
    if best != old {
      h = { ..h, traces: h.traces.filter(t => t.net != n) + best, }
    }
  }
  h
}
