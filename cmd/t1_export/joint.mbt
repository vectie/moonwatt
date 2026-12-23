///|
fn e_track(
  net : String,
  x : Int32,
  y : Int32,
  u : Int32,
  v : Int32,
  width : Int32,
  layer~ : String = "B.Cu",
) -> @t1.Track {
  {
    net,
    x,
    y,
    u,
    v,
    width,
    layer: if x == u && y == v {
      "via"
    } else {
      layer
    },
  }
}

///|
fn e_clear(g : Geometry, t : @t1.Track) -> Bool {
  !g.traces.any(s => foreign_touch(t, s)) &&
  !g.parts.any(p => copper_on_body(p, t, rounded=true))
}

///|
fn e_part(g : Geometry, id : String) -> @t1.Part {
  g.parts.filter(p => p.id == id)[0]
}

///|
fn e_box(g : Geometry, x : Int32, y : Int32, w : Int32, h : Int32) -> Geometry {
  {
    ..g,
    parts: g.parts.filter(p => {
      (p.x - x).abs() < w + p.w / 2 + 2000 &&
      (p.y - y).abs() < h + p.h / 2 + 2000
    }),
    traces: g.traces.filter(t => {
      t.x.max(t.u) >= x - w &&
      t.x.min(t.u) <= x + w &&
      t.y.max(t.v) >= y - h &&
      t.y.min(t.v) <= y + h
    }),
  }
}

///|
fn e_fits(g : Geometry, p : @t1.Part) -> Bool {
  let c : Cell = { name: p.id, parts: [p], tracks: [], dx: 0, dy: 0, turns: 0, }
  !cells_clash(c, { ..c, parts: g.parts, tracks: g.traces, })
}

///|
fn e_clock_old(t : @t1.Track) -> Bool {
  if t.net == "CAM1_MCLK" {
    return true
  }
  if t.net == "IO5" && t.x == 6800 && t.y == 91760 {
    return true
  }
  if t.net == "VCC1V8_CAM" && t.x <= 13920 && t.y <= 87440 {
    return true
  }
  t.net == "GND" &&
  (
    (t.layer != "via" && t.x == 11360 && t.y == 85200) ||
    (t.x == 10800 && t.y == 84640) ||
    (t.x == 9680 && t.y == 85920)
  )
}

///|
fn e_switch_old(t : @t1.Track) -> Bool {
  if t.net == "NetR30_2" {
    return true
  }
  if t.net == "NetL2_1" {
    return t.x != 33760
  }
  if t.net == "NetC8_1" {
    return (t.x == 20160 && t.v == 92000) || t.y == 92000
  }
  if t.net == "GND" {
    return t.x == 32400 && t.y == 103120
  }
  if t.net == "IO33" {
    return t.x == 23840 && t.y == 103280
  }
  if t.net == "IO5" {
    return (t.x == 22320 && t.y == 91200) ||
      ((t.x == 31520 || t.x == 31040) && t.y == 103120) ||
      (t.x == 32240 && t.y == 102400) ||
      (t.x == 19600 && t.y == 88480)
  }
  false
}

///|
fn e_install(
  g : Geometry,
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
) -> Geometry {
  {
    ..g,
    parts: g.parts.map(p => ps.iter().find_first(q => q.id == p.id).unwrap_or(p)),
    traces: ts,
  }
}

///|
fn e_clock(d : Geometry, gap : Int32) -> Geometry raise {
  let clock = e_part(d, "X202")
  let bypass = e_part(d, "C256")
  let fixed = d.traces.filter(t => !e_clock_old(t))
  let region = e_box(
    {
      ..d,
      traces: fixed,
      parts: d.parts.filter(p => p.id != "X202" && p.id != "C256"),
    },
    13600,
    83500,
    9500,
    13000,
  )
  let feed = "VCC1V8_CAM"
  let supply = (13920, 82240)
  let bulk = (8000, 87440)
  let fast = region.traces.filter(t => t.net.contains("MIPI_"))
  let options = []
  for x = 7600; x <= 10100; x = x + 200 {
    for y = 90800; y <= 93000; y = y + 200 {
      for turns in [0, 1, 2, 3] {
        let q = @opt.place(clock, x, y, turns~)
        if !e_fits(region, q) || fast.any(t => e_keepout(q, t, gap)) {
          continue
        }
        let v = q.pads[3]
        for
          (dx, dy, rot) in [
            (0, -1600, 0),
            (0, -1600, 2),
            (0, 1600, 2),
            (0, 1600, 0),
            (1600, 0, 1),
            (-1600, 0, 3),
          ] {
          let proto = @opt.place(bypass, 0, 0, turns=rot)
          let c = @opt.place(
            proto,
            v.x + dx - proto.pads[1].x,
            v.y + dy - proto.pads[1].y,
          )
          if !e_fits({ ..region, parts: region.parts + [q], }, c) {
            continue
          }
          let cost = @opt.distance(v.x, v.y, 8000, 87440) +
            @opt.distance(q.pads[2].x, q.pads[2].y, 21040, 74240)
          options.push((cost, q, c))
        }
      }
    }
  }
  options.sort_by((a, b) => a.0.compare(b.0))
  println("Clock sites \{options.length()}")
  let failures = Map([])
  let mut winner = None
  let mut best = 100000.0
  let mut passes = 0
  for (cost, q, c) in options {
    let tracks = region.traces.copy()
    let start = tracks.length()
    let h = { ..region, parts: region.parts + [q, c], traces: tracks, }
    let issue = if !e_ground(h, q.pads[1]) || !e_ground(h, c.pads[0]) {
      "ground"
    } else if !e_link(h, feed, e_pad(q, 3), e_pad(c, 1), 320) {
      "bypass"
    } else if !e_link(
        h,
        "IO5",
        (6800, 91760),
        (10960, 87840),
        120,
        step=100,
        jump=true,
      ) {
      "io"
    } else if !e_link(h, feed, bulk, e_pad(c, 1), 220, jump=true) {
      "feed"
    } else if !e_link(h, feed, supply, bulk, 180, jump=true) {
      "rail"
    } else if !e_link(
        h,
        "CAM1_MCLK",
        e_pad(q, 2),
        (21040, 74240),
        120,
        jump=true,
      ) {
      "mclk"
    } else {
      ""
    }
    if issue != "" {
      failures[issue] = failures.get(issue).unwrap_or(0) + 1
      continue
    }
    let added = tracks[start:].to_owned()
    let score = k_sum(added) +
      cost +
      added.filter(t => t.layer == "via").length().to_double() * 4.0
    if score < best {
      best = score
      winner = Some(e_install(d, [q, c], fixed + added))
    }
    passes += 1
    if passes >= 6 {
      break
    }
  }
  println("Clock routed \{passes}, \{@json.to_json(failures).stringify()}")
  guard winner is Some(g) else { fail("no clock") }
  g
}

///|
fn e_parts(ps : Array[@t1.Part]) -> Array[@t1.Part] {
  ps.map(p => {
    match p.id {
      "X202" => { ..p, mpn: "SiT8008BI-21-18N-24.000000", fit: "HOLD", }
      "LM1" => { ..p, mpn: "RC0402JR-070RL", value: "0R", fit: "FIT", }
      "J6" => { ..p, mpn: "U.FL-R-SMT-1(10)", }
      "C209" => { ..p, mpn: "GRM21BR61E226ME44L", height: 1600, fit: "HOLD", }
      _ => p
    }
  })
}

///|
fn e_power(d : Geometry) -> Geometry raise {
  let fixed = d.traces.filter(t => !e_switch_old(t))
  let region = e_box(
    {
      ..d,
      parts: d.parts.filter(p => !["L201", "L202", "C215"].contains(p.id)),
      traces: fixed,
    },
    26000,
    97500,
    15500,
    13500,
  )
  let first = @opt.place(e_part(d, "L201"), 20500, 90900, turns=3)
  let t = region.traces.copy()
  let n = t.length()
  let a = { ..region, parts: region.parts + [first], traces: t, }
  guard e_fits(region, first) && first.pads[0].y > first.y else {
    fail("first placement \{@json.to_json(first).stringify()}")
  }
  guard e_link(a, "NetC8_1", (20160, 96000), (20160, first.pads[0].y), 160) &&
    e_link(a, "IO5", (19600, 88480), e_pad(first, 1), 400) &&
    e_link(a, "IO5", (22000, first.pads[1].y), (22320, 96560), 200, step=100) else {
    fail("first routes \{t.length()-n}")
  }
  let failures = Map([])
  let mut winner = None
  let mut best = 100000.0
  let mut passes = 0
  for y = 103200; y <= 104600; y = y + 200 {
    for x in [32100, 32200] {
      let second = @opt.place(e_part(d, "L202"), x, y)
      if !e_fits(a, second) {
        continue
      }
      for cx in [23400, 24400, 25400] {
        let c = @opt.place(e_part(d, "C215"), cx, 101800)
        let b = { ..a, parts: a.parts + [second], }
        if !e_fits(b, c) {
          continue
        }
        let h = { ..b, parts: b.parts + [c], traces: t.copy(), }
        let issue = if !e_link(
            h,
            "NetL2_1",
            (31840, 98560),
            e_pad(second, 0),
            240,
            jump=true,
          ) {
          "SW"
        } else if !e_link(
            h,
            "NetR30_2",
            (32800, 100400),
            (28320, 104800),
            120,
            jump=true,
          ) {
          "R"
        } else if !e_link(
            h,
            "IO33",
            (26160, 100960),
            e_pad(second, 1),
            320,
            jump=true,
          ) {
          "IO33"
        } else if !e_ground(h, e_part(d, "R230").pads[0]) ||
          !e_ground(h, c.pads[0]) ||
          !e_ground(h, c.pads[1]) {
          "ground"
        } else {
          ""
        }
        if issue != "" {
          failures[issue] = failures.get(issue).unwrap_or(0) + 1
          continue
        }
        let added = h.traces[n:].to_owned()
        let sw = added.filter(t => t.net == "NetL2_1")
        let score = k_sum(sw) * 4.0 +
          k_sum(added) +
          added.filter(t => t.layer == "via").length().to_double() * 3.0
        if score < best {
          best = score
          winner = Some(e_install(d, [first, second, c], fixed + added))
        }
        passes += 1
        break
      }
    }
  }
  println("Power routed \{passes}, \{@json.to_json(failures).stringify()}")
  guard winner is Some(g) else { fail("no power") }
  g
}

///|
fn e_compile(profile : Json) -> (Geometry, Json) raise {
  let cfg : ESpec = @json.from_json(profile)
  let prefix = "public/t2-d/T2."
  let base = i_baseline(prefix)
  let build = @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
  guard build is Object(obj) && build is { "board": "T2-D", .. } else {
    fail("Expected T2-D")
  }
  let spec : @compiler.Spec = @json.from_json(obj["spec"])
  let mapping : Map[String, String] = @json.from_json(obj["aliases"])
  let mut g = e_clock(e_power(base), cfg.clock_keepout_um)
  let direct = Set::from_iter(mapping.keys())
  let keys = t_channels(base, direct~).keys().collect()
  keys.sort()
  let grid = RGrid::new(k_router({ ..g, traces: g.traces.copy(), }))
  for i in 0..<RC {
    grid.drill[i] = true
  }
  for key in keys {
    let inp = e_pair(base, key, direct)
    for _ in 0..<3 {
      let next = e_balance(g, key, direct, grid)
      if next.traces.length() == g.traces.length() && next.traces == g.traces {
        break
      }
      g = next
    }
    g = e_delay(g, key, direct)
    let end = e_pair(g, key, direct)
    if inp.gap() != end.gap() {
      println(
        "\{key} \{inp.gap()} → \{end.gap()} · \{inp.delay()} → \{end.delay()}",
      )
    }
  }
  g = e_impedance(g)
  for key in keys {
    g = e_slide(g, key, direct)
  }
  let audit = RAudit::new(g.parts, Set([]), aliases=mapping, removed=[])
  audit.pairs(g, reasons=true)
  let old = RAudit::new(base.parts, Set([]), aliases=mapping, removed=[])
  old.pairs(base, reasons=true)
  let revert = Set([])
  for name, z in audit.screens {
    let prev = old.screens[name]
    if z.worst > prev.worst + 0.001 ||
      (prev.coupled > 0 && z.coupled == 0) ||
      (prev.spacing == 0 && z.spacing > 0) ||
      z.spacing > prev.spacing + 1.5 {
      revert.insert(name + "_P")
      revert.insert(name + "_N")
    }
  }
  // Preserve both polarities at a failed section. Recheck the full
  // end-to-end channel after restoring each section.
  let result = {
    ..g,
    parts: e_parts(g.parts),
    traces: g.traces.filter(t => !revert.contains(t.net)) +
    base.traces.filter(t => revert.contains(t.net)),
  }
  e_gate(base, result, cfg, spec)
  guard keys.length() == 42 else { fail("Channel inventory") }
  for key in keys {
    let prev = e_pair(base, key, direct)
    let end = e_pair(result, key, direct)
    guard end.skew() <= cfg.max_skew_mm &&
      end.gap() <= prev.gap() &&
      end.delay() <= prev.delay() + cfg.max_delay_growth_ps else {
      fail("Regression " + key)
    }
  }
  let before = e_summary(base, keys, mapping)
  let after = e_summary(result, keys, mapping)
  guard before
    is {
      "sum_ps": Number(a, ..),
      "unequal": Number(u, ..),
      "impedance": Number(z, ..),
      ..
    } &&
    after
    is {
      "sum_ps": Number(b, ..),
      "unequal": Number(v, ..),
      "impedance": Number(w, ..),
      ..
    } &&
    b < a &&
    v < u &&
    w < z else {
    fail("No joint improvement")
  }
  let verify = RAudit::new(result.parts, Set([]), aliases=mapping, removed=[])
  verify.pairs(result, reasons=true)
  let spacing = verify.screens
    .values()
    .fold(init=0.0, fn(n, v) { n + v.spacing })
  let previous = old.screens.values().fold(init=0.0, fn(n, v) { n + v.spacing })
  println("3W \{previous} → \{spacing}")
  fn risks(r : RAudit) {
    r.rows
    .filter(row => row is { "section": "Pairs", "state": "Risk", .. })
    .length()
  }
  guard risks(verify) <= risks(old) &&
    spacing <= previous &&
    verify.screens
    .keys()
    .all(k => verify.screens[k].spacing == 0 || old.screens[k].spacing > 0) else {
    fail("Proximity regression")
  }
  println("Signals \{b} \{v} \{w}")
  let model = @compiler.index(result.parts, result.traces, result.planes)
  let changed = model.nets
    .keys()
    .filter(n => {
      result.traces.filter(t => t.net == n) !=
      base.traces.filter(t => t.net == n)
    })
    .collect()
  let reused = model.nets.keys().filter(n => !changed.contains(n)).collect()
  let parent = obj["compiled"]
  obj["board"] = "T2-E"
  obj["joint"] = {
    "profile": profile,
    "parent": parent,
    "source": review_hash(prefix + "json"),
    "copper": review_hash(prefix + "copper.json"),
    "rules": e_rules(),
    "before": before,
    "after": after,
  }
  obj["compiled"] = @json.to_json(@compiler.measure(model, spec))
  obj["rerouted"] = @json.to_json(changed)
  obj["reused"] = @json.to_json(reused)
  obj["rails"] = @json.to_json(@compiler.power(spec, model))
  obj["skew"] = @json.to_json(t2_skew(result, mapping))
  (result, build)
}

///|
fn compile_joint(design : String, dir : String) -> Unit raise {
  let (result, build) = e_compile(@json.parse(@fs.read_file_to_string(design)))
  @fs.write_string_to_file(dir + "/T2.compile.json", build.stringify(indent=2))
  t2_export(dir, result, global=true, robust=true, joint=true)
}
