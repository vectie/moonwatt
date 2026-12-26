///|
/// Enumerate outer-foil assignments by increasing through-hole count.
/// Never skip an endpoint or silently convert an inner jumper to a stub.
fn fan_orders(first : Int32, last : Int32, count : Int32) -> Array[String] {
  if first < 0 || last < 0 || first > 1 || last > 1 {
    return []
  }
  let out = []
  let mut s = ""
  for i in 0..<=count {
    let side = (first + i) % 2
    s += side.to_string()
    if side == last {
      out.push(s)
    }
  }
  out
}

///|
fn fan_probe(g : Geometry, mode : String) -> Unit raise {
  let bores = g_bores(g)
  let roots = Set::from_iter(bores.map(b => b.net).iter())
  let cut = g.traces.filter(t => roots.contains(t.net))
  let frame = h_unstitch(g, cut)
  let free = frame.traces.filter(t => mode != "pair" && g_control(t.net))
  let mask = FixedArray::make(0, false)
  for n in t_pairs(g.parts) {
    let nets = [n + "_P", n + "_N"]
    if !nets.any(k => roots.contains(k)) {
      continue
    }
    let fixed = frame.traces.filter(t => {
      !nets.contains(t.net) &&
      (mode == "pair" || !g_control(t.net)) &&
      (mode != "region" || !roots.contains(t.net))
    })
    let grid = RGrid::new(
      { ..k_router(g), width: 122000, traces: fixed, },
      bores~,
    )
    for name in nets {
      for i, path in g_runs(g, name) {
        let prev = h_order(path)
        if !prev.contains("2") && !prev.contains("3") {
          continue
        }
        let a = path[0]
        let z = path.last().unwrap()
        let res = []
        for opt in fan_orders(t_layer(a.layer), t_layer(z.layer), 6) {
          let route = h_walk(grid, name, (a.x, a.y), (z.u, z.v), opt, 0, mask)
          if !route.is_empty() {
            let conflicts = Set([])
            for t in free {
              if route.any(q => foreign_touch(q, t, clearance=102)) {
                conflicts.insert(t.net)
              }
            }
            res.push(
              opt +
              "=" +
              r_fmt(k_sum(route)) +
              "[" +
              conflicts.to_array().join(",") +
              "]",
            )
          }
        }
        println(
          name +
          "#" +
          i.to_string() +
          " " +
          prev +
          " " +
          r_fmt(k_sum(path)) +
          " " +
          res.join(" "),
        )
      }
    }
  }
}

///|
fn fanout(design : String, dir : String) -> Unit raise {
  let g = i_baseline("public/t2-h/T2.")
  if design == "info" {
    h_inventory(g)
    return
  }
  if ["pair", "control", "region"].contains(design) {
    fan_probe(g, design)
    return
  }
  let profile = @json.parse(@fs.read_file_to_string(design))
  if profile is { "try": Array(options), "steps": Array(steps), .. } {
    guard @json.parse(@fs.read_file_to_string("public/t2-h/T2.compile.json"))
      is { "aliases": raw, .. } else {
      fail("Missing aliases")
    }
    let aliases : Map[String, String] = @json.from_json(raw)
    let direct = Set::from_iter(aliases.keys())
    let keys = t_channels(g, direct~).keys().collect()
    keys.sort()
    let all = f_groups(keys, direct)
    let mut h = g
    for step in steps {
      h = fan_step(h, step, all, direct)
    }
    for i, opt in options {
      let attempt = fan_step(h, opt, all, direct) catch {
        e => {
          println("NO \{i} \{e}")
          continue
        }
      }
      println("OK \{i} " + fan_delta(h, attempt))
    }
    return
  }
  let (board, build, bores) = h_compile(profile, fan=true)
  @fs.write_string_to_file(dir + "/T2.compile.json", build.stringify(indent=2))
  t2_export(
    dir,
    board,
    global=true,
    robust=true,
    joint=true,
    bundle=true,
    bores~,
    ordered=true,
    fan=true,
  )
  g_drill_check(board, bores, dir + "/T2.kicad_pcb")
}

///|
fn fan_delta(g : Geometry, h : Geometry) -> String raise {
  let vias = h.traces.filter(t => t.layer == "via").length() -
    g.traces.filter(t => t.layer == "via").length()
  "blind=\{g_bores(h).length()} vias=\{vias} seg=\{h.traces.length()-g.traces.length()} mm=" +
  r_fmt(k_sum(h.traces) - k_sum(g.traces))
}

///|
/// Reserve the P/N launch first. Only control nets in the specified
/// escape region may yield space. Restore every unimpeded branch and
/// solve the displaced controls together against the new through holes.
fn fan_step(
  g : Geometry,
  step : Json,
  all : Array[FGroup],
  direct : Set[String],
) -> Geometry raise {
  guard step is { "name": String(root), .. } &&
    all.iter().find_first(x => x.roots.contains(root)) is Some(b) else {
    fail("Missing pair")
  }
  let mut h = g
  if step is { "negotiate": config, .. } {
    guard config is { "laminate": false, "sites": [], "only": Array(names), .. } &&
      names.length() > 0 &&
      names.all(x => x is String(n) && b.nets.contains(n)) else {
      fail("Unknown fanout")
    }
    h = g_late(h, config, [b], direct)
  }
  let released : Array[String] = if step is { "free": a, .. } {
    @json.from_json(a)
  } else {
    []
  }
  let freed = g.traces.filter(t => released.any(r => t.net.has_prefix(r)))
  guard freed.all(t => g_control(t.net)) else { fail("Reserved route") }
  if !freed.is_empty() {
    guard step is { "together": _, .. } && !(step is { "negotiate": _, .. }) else {
      fail("Expected group")
    }
    h = {
      ..h,
      traces: g.traces.filter(t => !released.any(r => t.net.has_prefix(r))),
    }
  }
  if step is { "together": Array(batch), .. } {
    guard batch.all(x => {
      x is [String(n), _, String(z), ..] &&
      b.nets.contains(n) &&
      h_legal(z) &&
      !z.contains("2") &&
      !z.contains("3")
    }) else {
      fail("Non-through assignment")
    }
    h = h_group(h, b, batch, step)
  }
  if step is { "cross": [String(n), Number(pitch, ..)], .. } {
    h = k_cross(h, b, n, direct, pitch.to_int())
  }
  if !freed.is_empty() {
    let live = h.traces.filter(t => b.nets.contains(t.net))
    let missing = Set([])
    for q in freed {
      if live.any(t => foreign_touch(q, t, clearance=104)) {
        missing.insert(q.net)
      }
    }
    if step is { "bank": _, .. } {
      for t in freed {
        if h.parts.any(p => {
            !g.parts.contains(p) &&
            (
              p.pads.any(a => a.net == t.net) ||
              copper_on_body(p, t, rounded=true, clearance=104)
            )
          }) {
          missing.insert(t.net)
        }
      }
    }
    if step is { "force": true, .. } {
      for t in freed {
        missing.insert(t.net)
      }
    }
    h = { ..h, traces: h.traces + freed.filter(t => !missing.contains(t.net)), }
    if !missing.is_empty() {
      let names = missing.to_array()
      names.sort()
      println("displaced " + names.join("/"))
      h = fan_restore(
        h,
        names,
        if step is { "seed": Number(i, ..), .. } {
          i.to_int()
        } else {
          0
        },
      )
    }
  }
  if step is { "tune": t, .. } {
    h = h_change(h, t, b, direct)
  }
  if step is { "polish": true, .. } {
    h = h_compact(h, [b], direct)
  }
  println(root + " " + h_show(h, b, direct))
  h
}

///|
fn fan_restore(
  g : Geometry,
  names : Array[String],
  seed : Int32,
) -> Geometry raise {
  let fixed = g.traces.copy()
  let grid = RGrid::new(
    { ..k_router(g), traces: fixed, width: 122000, },
    bores=g_bores(g),
  )
  let jobs = s_forest(grid, 0).filter(x => names.contains(x.name))
  guard jobs.length() == names.length() && jobs.all(n => !n.tree.is_empty()) else {
    fail("Missing control endpoint")
  }
  let s = SRoute::new(grid, returns=h_mask(g))
  guard g_negotiate(s, jobs, Set([]), seed, 24, false) else {
    fail("Cannot restore controls")
  }
  let start = fixed.length()
  for job in jobs {
    for b in job.tree {
      s.emit(job, b)
    }
  }
  { ..g, traces: g.traces + f_canonical(fixed[start:].to_owned()), }
}
