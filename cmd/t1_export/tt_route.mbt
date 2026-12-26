///|
/// The only netlist change relative to S is R301.1 from IO33 to GND.
/// Apply the same explicit ECO to the logical reference before comparing
/// each terminal, independently of placement, rotation and copper.
fn tt_logical(parts : Array[@t1.Part]) -> Array[@t1.Part] raise {
  guard parts.any(p => {
      p.id == "R301" &&
      p.value == "100K" &&
      p.pads.map(a => a.net) == ["IO33", "NetR101_2"]
    }) &&
    parts.any(p => p.id == "U215" && p.value == "TPS2069E") &&
    parts.any(p => p.id == "J33" && p.value == "USB_TYPEC") &&
    parts.any(p => p.id == "R315" && p.value == "15k 0.1%") &&
    parts.any(p => p.id == "R601" && p.value == "10k 0.1%") &&
    parts.any(p => p.id == "C601" && p.value == "100nF") &&
    parts
    .filter(p => (p.id == "C279" || p.id == "C280") && p.value == "22uF")
    .length() ==
    2 else {
    fail("Rev S power tree required")
  }
  parts.map(p => {
    match p.id {
      "U215" =>
        { ..p, height: 1450, value: "SGM2594B", mpn: "SGM2594BXN5G/TR", }
      "J33" => { ..p, mpn: "10163749-00022LF", }
      "R301" =>
        {
          ..p,
          value: "2.2k",
          mpn: "RC0402FR-072K2L",
          pads: p.pads.map(a => {
            if a.id == "1" {
              { ..a, net: "GND", name: "GND", }
            } else {
              a
            }
          }),
        }
      "R315" => { ..p, value: "54k 0.1%", mpn: "54k 0.1% · review", }
      "R601" => { ..p, value: "36k 0.1%", mpn: "36k 0.1% · review", }
      "C601" => { ..p, value: "22nF", mpn: "22nF 10% · review", }
      "C279" | "C280" =>
        { ..p, value: "1uF", mpn: "1uF 16V X7R 10% low profile · review", }
      _ => p
    }
  })
}

///|
fn tt_parts(parts : Array[@t1.Part]) -> Array[@t1.Part] raise {
  guard parts.any(p => {
      p.id == "U215" &&
      p.mpn == "TPS2069EDBVR" &&
      p.pads.map(a => a.net) ==
      ["VBUS_TYPEC0", "GND", "NetR102_1", "NetR101_2", "IO5"]
    }) &&
    parts.any(p => {
      p.id == "R301" && p.x == 14437 && p.y == 63487 && p.pads[0].x == 13929
    }) else {
    fail("Unexpected EN polarity or location")
  }
  tt_logical(parts).map(p => {
    if p.id == "R301" {
      @opt.place(p, 15328, 63520, turns=2)
    } else {
      p
    }
  })
}

///|
fn tt_enable(base : Geometry) -> Geometry raise {
  let parts = tt_parts(base.parts)
  let feed = "IO33"
  let old = [
    e_track(feed, 13920, 63520, 13600, 63200, 500),
    e_track(feed, 13600, 63200, 13600, 61360, 160),
    e_track(feed, 13280, 63360, 13440, 63520, 400),
    e_track(feed, 13440, 63520, 13920, 63520, 400),
  ]
  // Deduplicate the identical rear record, retaining all actual copper.
  let overlap = e_track("GND", 19120, 22080, 18400, 22800, 250)
  let link = e_track("GND", 15820, 63520, 15900, 63600, 300)
  guard old.all(t => base.traces.contains(t)) &&
    base.traces.filter(t => t == overlap).length() == 2 &&
    base.traces.contains(o_via("GND", 16480, 63600)) &&
    base.traces.contains(o_via(feed, 13280, 63360)) else {
    fail("EN escape changed")
  }
  let mut retained = false
  let free = {
    ..base,
    parts,
    traces: base.traces.filter(t => {
      if t == overlap {
        if retained {
          return false
        }
        retained = true
      }
      !old.contains(t)
    }),
  }
  let leads = [
    link,
    e_track("GND", 15900, 63600, 16480, 63600, 300),
    e_track(feed, 13280, 63360, 13600, 63040, 250),
    e_track(feed, 13600, 63040, 13600, 61360, 160),
  ]
  for t in leads {
    guard e_clear(free, t) else {
      fail("EN clearance " + @json.to_json(t).stringify())
    }
  }
  let g = { ..free, traces: free.traces + leads, }
  guard k_fits(g, e_part(g, "R301"), []) else { fail("R301 placement") }
  g
}

///|
/// Size the two bridges independently from the via feeds. The previous
/// search applied one width from B4 to the A9 dogleg, even where the
/// B4 approach had less room than the inter-row neck.
fn tt_route(base : Geometry) -> Geometry raise {
  let board = tt_enable(base)
  let net = "VBUS_TYPEC0"
  let g = e_box(base, 6500, 69000, 4000, 4500)
  let front = { ..g, parts: [e_part(g, "J33")], }
  let old = base.traces.filter(t => t.net == net && t.layer == "F.Cu")
  let a = old.filter(t => t.y < 69000)
  let b = old.filter(t => t.y > 69000)
  guard a.length() == 5 && b.length() == 5 else { fail("Missing S feeds") }
  let (da, db, prior) = ss_feeds(base, front, a, b, 25)
  let (ca, cb, coarse) = ss_feeds(base, front, a, b, 40)
  let fit = rr_width(g, old, net)
  fn choices(top : Bool) -> Array[(SArm, SArm)] raise {
    let arms = []
    let previous = if top { a } else { b }
    let v0 = ss_arm(front, previous, top)
    let w0 = ss_arm(front, previous, top, pitch=40)
    arms.push(
      (
        { ..v0, feed: v0.feed + (if top { da } else { db }), },
        { ..w0, feed: w0.feed + (if top { ca } else { cb }), },
      ),
    )

    for
      x in (if top {
        [0]
      } else {
        [4480, 4490, 4510, 4530, 4550, 4570, 4590, 4610]
      }) {
      for
        y in (if top {
          [
            67550, 67560, 67565, 67570, 67575, 67580, 67585, 67590, 67595, 67600,
            67605, 67610, 67615,
          ]
        } else {
          [70175, 70190, 70200, 70205, 70210]
        }) {
        for bend in [6010, 6030, 6050, 6070, 6090, 6110, 6130, 6150, 6170] {
          for
            end in (if top {
              [67820, 67840, 67860, 67880, 67900]
            } else {
              [70350, 70370, 70390, 70410]
            }) {
            for
              width in (if top {
                [280, 290, 300, 310, 320, 330, 340, 350, 360]
              } else {
                [320, 460]
              }) {
              let pts = if top {
                [(4320, 67040), (y - 62720, y), (5520, y)]
              } else {
                [(4240, 69440), (4240, y - x + 4240), (x, y), (5520, y)]
              }
              let lead = o_chain(net, "F.Cu", pts, 250).map(t => {
                fit(
                  t,
                  if top {
                    if t.x == 4320 {
                      width.min(300)
                    } else {
                      width
                    }
                  } else if t.y != t.v {
                    width
                  } else {
                    480
                  },
                )
              })
              let bridge = o_chain(
                net,
                "F.Cu",
                [(5520, y), (bend, y), (bend + end - y, end), (6380, end)],
                250,
              ).map(t => fit(t, 480))
              let ts = lead + bridge
              if ts.any(t => t.width < 180 || t.u < t.x) ||
                (top && lead[1].width != width) ||
                bridge.any(t => t.width < 190) {
                continue
              }
              let v = ss_arm(front, ts, top)
              let w = ss_arm(front, ts, top, pitch=40)
              arms.push(
                (
                  { ..v, feed: v.feed + (if top { da } else { db }), },
                  { ..w, feed: w.feed + (if top { ca } else { cb }), },
                ),
              )
            }
          }
        }
      }
    }
    arms
  }
  let upper = choices(true)
  let lower = choices(false)
  println(
    "Rev T contact candidates \{upper.length()} / \{lower.length()} " +
    @json.to_json([prior, coarse]).stringify(),
  )

  let mut best = 1.0e6
  let mut result : Array[@t1.Track] = []
  for (x, cx) in upper {
    for (y, cy) in lower {
      let z = ss_cost(x, y)
      let c = ss_cost(cx, cy)
      if z[3] >= prior[3] ||
        z[5] >= prior[5] ||
        z[4] >= prior[4] ||
        z[1] >= prior[1] ||
        z[0] > prior[0] ||
        z[2] > prior[2] ||
        c[3] + 0.18 >= coarse[3] ||
        z[3] + 0.15 >= prior[3] ||
        c[5] >= coarse[5] ||
        c[4] >= coarse[4] {
        continue
      }
      let score = z[3] + c[3] + (z[5] + c[5]) * 0.25
      if score >= best {
        continue
      }
      let ts = x.ts + y.ts
      if k_sum(ts) > k_sum(old) {
        continue
      }
      best = score
      result = ts
      println("T pick " + @json.to_json([z, c]).stringify())
    }
  }
  guard !result.is_empty() else { fail("J33 bridge tradeoff") }

  { ..board, traces: board.traces.filter(t => !old.contains(t)) + result, }
}
