///|
/// Rev S keeps the 3.3 V enable and open-drain fault pulls. Move the
/// new DBV pattern along the pad rows. Population stays on hold.
fn ss_parts(parts : Array[@t1.Part]) -> Array[@t1.Part] raise {
  guard parts.filter(p => p.id == "U215") is [u] &&
    u.mpn == "SGM2588CYN5G/TR" &&
    u.value == "SGM2588C" &&
    u.fit == "HOLD" &&
    u.footprint == "R_U215" &&
    u.height >= 1250 &&
    u.pads.map(a => a.id) == ["1", "2", "3", "4", "5"] &&
    u.pads.map(a => a.net) ==
    ["VBUS_TYPEC0", "GND", "NetR102_1", "NetR101_2", "IO5"] &&
    u.pads.all(a => a.w == 1000 && a.h == 600) &&
    u.pads.map(a => (a.x - u.x, a.y - u.y)) ==
    [(-1250, 950), (-1250, 0), (-1250, -950), (1250, -950), (1250, 950)] &&
    parts.any(p => {
      p.id == "P4" && p.pads.any(a => a.id == "4" && a.net == "TYPEC0_PWREN")
    }) &&
    parts.any(p => {
      p.id == "R301" &&
      p.value == "100K" &&
      p.pads.map(a => a.net) == ["IO33", "NetR101_2"]
    }) &&
    parts.any(p => {
      p.id == "R302" &&
      p.value == "4.7K" &&
      p.pads.map(a => a.net) == ["NetR102_1", "IO33"]
    }) &&
    parts.any(p => {
      p.id == "R303" &&
      p.value == "1K_1%" &&
      p.pads.map(a => a.net) == ["TYPEC0_PWREN", "NetR101_2"]
    }) &&
    parts.any(p => {
      p.id == "C277" &&
      p.value == "100nF" &&
      p.pads.map(a => a.net) == ["IO5", "GND"]
    }) else {
    fail("U215 pin, bypass or enable mismatch")
  }
  // TI DBV0005A-C02 example. Extend toes outward, keeping inner edges.
  ss_logical(parts).map(p => {
    if p.id == "U215" {
      {
        ..p,
        height: 1250,
        w: 3700,
        y: p.y + 100,
        pads: p.pads.map(a => {
          ..a,
          w: 1100,
          y: a.y + 100,
          x: a.x + (if a.x < p.x { -50 } else { 50 }),
        }),
      }
    } else {
      p
    }
  })
}

///|
fn ss_logical(parts : Array[@t1.Part]) -> Array[@t1.Part] raise {
  guard parts.filter(p => p.id == "U215") is [u] &&
    u.value == "SGM2588C" &&
    u.footprint == "R_U215" else {
    fail("Missing original switch")
  }
  parts.map(p => {
    if p.id == "U215" {
      { ..p, value: "TPS2069E", mpn: "TPS2069EDBVR", }
    } else {
      p
    }
  })
}

///|
priv struct SArm {
  ts : Array[@t1.Track]
  feed : Double
  bridge : Double
}

///|
/// The two front branches meet the rest of VBUS only at their respective
/// barrels. The upper diagonal crosses TWO via rings. Cut at the
/// downstream ring and retain the identical upstream stub. Inject 1 A at the outer A pad and sink it at the barrel. The
/// B pad is an equipotential cut in this sheet model.
fn ss_arm(
  g : Geometry,
  ts : Array[@t1.Track],
  top : Bool,
  pitch~ : Int32 = 25,
) -> SArm raise {
  let a = if top { 1 } else { 2 }
  let b = if top { 4 } else { 3 }
  let via = if top { (4720, 67440) } else { (4240, 69440) }
  let branch = ts.map(t => {
    if top && ((t.x, t.y) == (4320, 67040) || (t.u, t.v) == (4320, 67040)) {
      if t.x == 4320 {
        { ..t, x: via.0, y: via.1, }
      } else {
        { ..t, u: via.0, v: via.1, }
      }
    } else {
      t
    }
  })
  let mesh = q_mesh(
    {
      ..g,
      traces: branch + [e_track("VBUS_TYPEC0", via.0, via.1, via.0, via.1, 400)],
    },
    pitch,
    surface=true,
  )
  let sink = Array::makei(mesh.cells.length(), i => {
    if i == 6 || mesh.cells[i] == 0 {
      1.0
    } else {
      0.0
    }
  })
  let source = Array::make(mesh.cells.length(), 0.0)
  source[a] = 1
  // The idle pair is stamped but has no path in this subproblem.
  for i in 1..<=4 {
    if i != a && i != b {
      sink[i] = 1
    }
  }
  let (v, _) = q_solve(mesh.edges, sink, source)
  guard v[a] > v[b] && v[b] > v[6] && (v[6] - 1).abs() < 0.00001 else {
    fail("Broken J33 branch")
  }
  { ts, feed: v[b] - v[6], bridge: v[a] - v[b], }
}

///|
/// Common impedance cancels from current sharing. The differential
/// injection at B9 and B4 recovers both unequal feed resistances.
fn ss_cost(a : SArm, b : SArm) -> Array[Double] {
  Array::makei(6, i => {
    let r = 10.0 + a.bridge + (if i == 0 { 10.0 } else { 0.0 })
    let s = 10.0 + b.bridge + (if i == 1 { 10.0 } else { 0.0 })
    let t = if i == 2 { 20.0 } else { 10.0 }
    let u = if i == 3 { 20.0 } else { 10.0 }
    let x = a.feed + r * u / (r + u)
    let y = b.feed + s * t / (s + t)
    if i == 4 {
      return x * y / (x + y)
    }
    let upper = y / (x + y)
    let lower = x / (x + y)
    let values = [
      upper * u / (r + u),
      lower * t / (s + t),
      lower * s / (s + t),
      upper * r / (r + u),
    ]
    1000.0 *
    (
      values.fold(init=0.0, (z, v) => z.max(v)) -
      values.fold(init=1.0, (z, v) => z.min(v))
    )
  })
}

///|
fn ss_feeds(
  base : Geometry,
  front : Geometry,
  a : Array[@t1.Track],
  b : Array[@t1.Track],
  pitch : Int32,
) -> (Double, Double, Array[Double]) raise {
  let mesh = q_mesh(base, pitch)
  let shunt = Array::make(mesh.cells.length(), 0.0)
  shunt[0] = 1
  shunt[5] = 1
  let source = Array::make(mesh.cells.length(), 0.0)
  source[4] = 1
  source[3] = -1
  let (v, _) = q_solve(mesh.edges, shunt, source)
  guard mesh.cells[0] > 0 else { fail("No U215 source") }
  let prior_a = ss_arm(front, a, true, pitch~)
  let prior_b = ss_arm(front, b, false, pitch~)
  let da = v[4] - v[0] - prior_a.feed
  let db = v[0] - v[3] - prior_b.feed
  let prior = ss_cost({ ..prior_a, feed: prior_a.feed + da, }, {
    ..prior_b,
    feed: prior_b.feed + db,
  })
  (da, db, prior)
}

///|
fn ss_route(base : Geometry) -> Geometry raise {
  let rail = "VBUS_TYPEC0"
  let g = e_box(base, 6500, 69000, 4000, 4500)
  let j = e_part(g, "J33")
  let front = { ..g, parts: [j], }
  let old = base.traces.filter(t => t.net == rail && t.layer == "F.Cu")
  guard [(4320, 67040), (4720, 67440), (4240, 69440)].all(xy => {
    g.traces.any(t => {
      t.net == rail && t.layer == "via" && t.width == 400 && (t.x, t.y) == xy
    })
  }) else {
    fail("Changed J33 feed vias")
  }
  let a = old.filter(t => t.y < 69000)
  let b = old.filter(t => t.y > 69000)
  guard a.length() == 5 && b.length() == 4 else { fail("Rev R VBUS fanout") }
  let (da, db, prior) = ss_feeds(base, front, a, b, 25)
  let (ca, cb, coarse) = ss_feeds(base, front, a, b, 40)
  let fit = rr_width(g, old, rail)
  fn widest(t : @t1.Track) {
    fit(t, 450)
  }
  let first = []
  let second = []
  for height in [67550, 67560, 67570, 67580, 67590, 67600] {
    for w in [280, 290, 300, 310, 320, 330, 340, 350] {
      for limit in [260, 270, 280, 290, 300, 310, 320] {
        // Split at B9 so the load-balancing neck starts inside the pad.
        let path = o_chain(
            rail,
            "F.Cu",
            [(4320, 67040), (4320 + height - 67040, height), (5520, height)],
            w,
          ).map(t => fit(t, if t.x == 4320 { 280 } else { w })) +
          o_chain(
            rail,
            "F.Cu",
            [
              (5520, height),
              (6060, height),
              (6060 + 67840 - height, 67840),
              (6450, 67840),
            ],
            limit,
          )
        if path.all(t => t.width >= 200 && fit(t, t.width) == t) {
          let arm = ss_arm(front, path, true)
          first.push({ ..arm, feed: arm.feed + da, })
        }
      }
    }
  }
  for y in [70200, 70205, 70210, 70215, 70220] {
    for x in [4550, 4570, 4580, 4590, 4600, 4610, 4620, 4630, 4640] {
      for bend in [6110, 6130, 6150, 6170] {
        for end in [70340, 70360, 70380] {
          for limit in [180, 190, 200] {
            let ts = o_chain(
              rail,
              "F.Cu",
              [
                (4240, 69440),
                (4240, y - x + 4240),
                (x, y),
                (bend, y),
                (bend + end - y, end),
                (6450, end),
              ],
              120,
            ).map(widest)
            if ts[1].width < limit || ts.any(t => t.width < 180) {
              continue
            }
            ts[1] = { ..ts[1], width: limit, }
            let arm = ss_arm(front, ts, false)
            second.push({ ..arm, feed: arm.feed + db, })
          }
        }
      }
    }
  }
  println("J33 legal branches \{first.length()} / \{second.length()}")
  let cache_a : Map[Int32, SArm] = Map([])
  let cache_b : Map[Int32, SArm] = Map([])
  // Each fine-grid stress case must improve by at least 0.06 mA and
  // nominal differential loss by 0.01 mΩ. Check B9 and nominal sharing
  // on the second grid before ranking. Recheck the full sheet on export.
  let mut winner : Array[@t1.Track] = []
  let mut best = 1.0e9
  for i, x in first {
    for j, y in second {
      let z = ss_cost(x, y)
      if z[5] > 36 ||
        z[4] >= prior[4] - 0.01 ||
        z[1] >= prior[1] - 0.06 ||
        z[0] >= prior[0] - 0.06 ||
        z[2] >= prior[2] - 0.06 ||
        z[3] >= prior[3] - 1 {
        continue
      }
      if !cache_a.contains(i) {
        let v = ss_arm(front, x.ts, true, pitch=40)
        cache_a[i] = { ..v, feed: v.feed + ca, }
      }
      if !cache_b.contains(j) {
        let v = ss_arm(front, y.ts, false, pitch=40)
        cache_b[j] = { ..v, feed: v.feed + cb, }
      }
      let d = ss_cost(cache_a[i], cache_b[j])
      if d[3] >= coarse[3] || d[4] >= coarse[4] - 0.01 || d[5] >= coarse[5] - 1 {
        continue
      }
      let score = z[3] + z[4] * 0.25 + d[3] * 0.05
      if score < best {
        best = score
        winner = x.ts + y.ts
        println(
          "candidate " +
          @json.to_json(z).stringify() +
          " coarse " +
          @json.to_json(d).stringify(),
        )
      }
    }
  }
  guard !winner.is_empty() else { fail("No J33 improvement") }
  println(
    "R single-contact spreads, differential resistance and nominal spread " +
    @json.to_json(prior).stringify(),
  )
  let ground = p_branch(
    g.traces.filter(t => t.net == "GND"),
    "F.Cu",
    (8560, 66560),
    (6800, 66400),
  )
  let mut escape = ground
  fn squares(ts : Array[@t1.Track]) {
    ts.fold(init=0.0, (s, t) => s + @opt.length(t) / t.width.to_double())
  }
  for y in [66410, 66420, 66430, 66440, 66450, 66460, 66470, 66480] {
    let ts = o_chain(
      "GND",
      "F.Cu",
      [(8560, 66560), (8560 - 66560 + y, y), (6800, y)],
      120,
    ).map(widest)
    if ts.all(t => t.width >= 200) && squares(ts) < squares(escape) {
      escape = ts
    }
  }
  // The short GND record is fully covered by the longer DT218 trace.
  let redundant = e_track("GND", 8080, 67040, 7920, 67040, 250)
  guard g.traces.contains(redundant) &&
    g.traces.contains(e_track("GND", 8080, 67040, 7120, 67040, 250)) else {
    fail("DT218 return geometry")
  }
  let traces = base.traces.filter(t => {
    !old.contains(t) && !ground.contains(t) && t != redundant
  })
  // Preserve R's low-loss 800 µm diagonal. New toes are 100 µm longer.
  // A 100 µm shift parallel to the pad rows restores FLT clearance.
  let updated = ss_parts(base.parts)
  let footprint = updated.filter(p => p.id == "U215")[0]
  let region = e_box({ ..base, parts: updated, }, 11500, 73000, 3400, 2700)
  let fault = "NetR102_1"
  let original = p_branch(
    traces.filter(t => t.net == fault),
    "B.Cu",
    (13200, 73440),
    (10000, 72080),
  )
  guard original.length() == 7 else { fail("Changed fault topology") }
  // The EN pad moves toward FLT. Slide the bend until it also clears
  // the wide IO5 feed. End inside pad 3 without extending the circuit.
  for step in 0..<=16 {
    let delta = step * 5
    let path = o_chain(
      fault,
      "B.Cu",
      [
        (13200, 73440),
        (12800 - delta, 73440),
        (11760, 72400 + delta),
        (11760, 72000),
        (11440, 71680),
        (10720, 71680),
        (10320, 72080),
        (10100, 72080),
      ],
      120,
    )
    if !path.all(t => e_clear(region, t)) || k_sum(path) > k_sum(original) {
      continue
    }
    let routed = traces.filter(t => !original.contains(t)) +
      path +
      winner +
      escape
    guard !routed.any(t => {
      t.layer == "B.Cu" && copper_on_body(footprint, t, rounded=true)
    }) else {
      fail("DBV pad clearance")
    }
    println("FLT shift " + delta.to_string())
    return { ..base, traces: routed, }
  }
  fail("No FLT corridor between EN and IO5")
}
