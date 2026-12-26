///|
/// Candidate sites and the set of traces surrendered to each escape are
/// evaluated together. Never permit a component-only edit on a live net.
fn j_action(
  g : Geometry,
  step : Json,
  all : Array[FGroup],
  direct : Set[String],
) -> Geometry raise {
  if step is { "align_usb": true, .. } {
    guard all.iter().find_first(b => b.roots.contains("TYPEC0_OTG"))
      is Some(group) else {
      fail("Missing USB pair")
    }
    return n_crossover(g, group, direct)
  }
  if step is { "stitch": shift, .. } {
    let (from, to) : (XY, XY) = @json.from_json(shift)
    return n_stitch(g, from, to)
  }
  if step is { "corridors": selected, .. } {
    let nets : Array[String] = @json.from_json(selected)
    return m_corridor(
      g,
      all.filter(b => b.roots.any(r => nets.contains(r))),
      direct,
    )
  }
  if step is { "recover": targets, .. } {
    return m_launch(
      g,
      all,
      direct,
      @json.from_json(targets),
      1.467106,
      recover=true,
    )
  }
  if step is { "bends": raw, .. } {
    let splices : Array[(String, String, Array[XY], Array[XY], Int32)] = @json.from_json(
      raw,
    )
    let mut h = g
    for (n, layer, a, b, w) in splices {
      guard s_monitored(n) else { fail("Expected a signal") }
      h = m_splice(h, n, layer, a, b, w)
    }
    return h
  }
  if step is { "finish": roots, .. } {
    let mut h = g
    let list : Array[String] = @json.from_json(roots)
    for root in list {
      guard all.iter().find_first(b => b.roots.contains(root)) is Some(group) else {
        fail("Unknown section")
      }
      h = g_match(h, root, group, direct, fine=true)
      h = g_match(h, root, group, direct, tune_width=true)
    }
    if step is { "retime": true, .. } {
      for group in all {
        if group.roots.any(r => list.contains(r)) {
          h = g_window(h, group, direct, surface=true, fine=true)
        }
      }
    }
    return h
  }
  if step is { "blank": raw, .. } {
    return l_blank(g, @json.from_json(raw), all, direct)
  }
  if step is { "shortcuts": Array(names), .. } {
    let mut h = g
    for id in names {
      guard id is String(n) && g_control(n) && !s_monitored(n) else {
        fail("Control only")
      }
      let q = g_direct(h, n, saving=true)
      if q.traces.length() < h.traces.length() {
        h = q
      }
    }
    return h
  }
  if step is { "open_ground": Array(sites), "escape": next, .. } {
    let mut h = g
    let ends = []
    for site in sites {
      guard site is [Number(x, ..), Number(y, ..)] else {
        fail("Invalid return location")
      }
      let (board, leads) = k_release(h, x.to_int(), y.to_int())
      h = board
      ends.append(leads)
    }
    return k_close(j_action(h, next, all, direct), ends)
  }
  if step is { "sequence": Array(steps), .. } {
    let mut h = g
    for stage in steps {
      h = j_action(h, stage, all, direct)
    }
    return h
  }
  if step is { "deskew": String(root), .. } {
    guard all.iter().find_first(b => b.roots.contains(root)) is Some(group) &&
      group.keys.length() == 1 else {
      fail("Expected a single differential channel")
    }
    return g_window(g, group, direct, phase=true, surface=true, fine=true)
  }
  if step is { "port": String(root), .. } {
    return j_port(g, root, step, all, direct)
  }
  if step is { "prune": String(root), .. } {
    return j_tree(g, root, direct)
  }
  if step is { "balance": true, .. } {
    return j_clock(g, i_baseline("public/t2-i/T2."))
  }
  if step is { "aux": raw, .. } {
    let names : Array[String] = @json.from_json(raw)
    return g_mac(g, names)
  }
  if step is { "slide": String(id), "radius": Number(radius, ..), .. } {
    return j_slide(g, id, radius.to_int(), all, direct)
  }
  if step is { "place": config, .. } {
    let scope : GRegion = @json.from_json(config)
    guard config is { "only": selection, .. } && !scope.laminate else {
      fail("Expected through-hole region")
    }
    let names : Array[String] = @json.from_json(selection)
    let groups = g_group_pick(all, scope)
    let signals = groups.map(b => b.nets).flatten()
    guard names.all(n => signals.contains(n)) &&
      scope.sites.all(s => {
        guard g.parts.iter().find_first(x => x.id == s.id) is Some(p) else {
          return false
        }
        if s.id.has_prefix("J") &&
          (
            s.rotate != 0 ||
            s.range != 0 ||
            !((p.x == s.x && p.x < 11000 && (p.y - s.y).abs() <= 2000) ||
            (p.y == s.y && p.y < 11000 && (p.x - s.x).abs() <= 2000))
          ) {
          return false
        }
        p.pads.all(a => {
          a.net == "" ||
          a.net == "GND" ||
          names.contains(a.net) ||
          scope.release.any(prefix => a.net.has_prefix(prefix)) ||
          s.id.has_prefix("J")
        })
      }) else {
      fail("Unrouted pad or moved mating edge")
    }
    return g_late(g, config, all, direct, experiment=true)
  }
  fan_step(g, step, all, direct)
}

///|
fn j_compile(
  design : String,
  dir : String,
  respace~ : Bool,
  islands~ : Bool,
  usb~ : Bool = false,
  dual~ : Bool = false,
  switching~ : Bool = false,
  balance~ : Bool = false,
  share~ : Bool = false,
  socket~ : Bool = false,
  auto~ : Bool = false,
  corridor~ : Bool = false,
) -> Unit raise {
  let prefix = if dual {
    "public/t2-s/T2."
  } else if switching {
    "public/t2-r/T2."
  } else if balance {
    "public/t2-q/T2."
  } else if share {
    "public/t2-p/T2."
  } else if socket {
    "public/t2-o/T2."
  } else if auto {
    "public/t2-n/T2."
  } else if corridor {
    "public/t2-m/T2."
  } else if usb {
    "public/t2-l/T2."
  } else if islands {
    "public/t2-k/T2."
  } else if respace {
    "public/t2-j/T2."
  } else {
    "public/t2-i/T2."
  }
  let g = i_baseline(prefix)
  if islands && ["region", "control", "pair"].contains(design) {
    fan_probe(g, design)
    return
  }
  if design == "gaps" {
    let board = i_baseline(dir + "/T2.")
    let file = dir + "/T2.copper.json"
    let names = fan_regressions(
      @json.parse(@fs.read_file_to_string(prefix + "compare.json")),
    )
    if corridor {
      for
        n in fan_regressions(
          @json.parse(@fs.read_file_to_string("public/t2-l/T2.compare.json")),
        ) {
        names.insert(n)
      }
      for
        (label, p) in [
          ("K", "public/t2-k/T2."),
          ("L", "public/t2-l/T2."),
          ("M", prefix),
          ("trial", dir + "/T2."),
        ] {
        let model = i_baseline(p)
        let target = t_reference(
          model,
          p + "copper.json",
          clip=true,
          focus=names,
        )
        println(
          "Clipped " + label + " " + @json.to_json(target.by_net).stringify(),
        )
      }
    }
    // Include newly exposed gaps for sensitivity checks after refill.
    let current = dir + "/T2.compare.json"
    if @fs.path_exists(current) {
      let extra = fan_regressions(@json.parse(@fs.read_file_to_string(current)))
      for n in extra {
        names.insert(n)
      }
    }
    let targets = names.to_array()
    targets.sort()
    j_gaps(board, file, targets)
    for pitch in [200, 10, 20] {
      let sampled = t_reference(board, file, pitch_um=pitch)
      let ref0 = t_reference(g, prefix + "copper.json", pitch_um=pitch)
      println("pitch \{pitch} \{ref0.uncovered_mm} → \{sampled.uncovered_mm}")
      for n in targets {
        println(
          n +
          " " +
          ref0.by_net[n].to_string() +
          " → " +
          sampled.by_net[n].to_string(),
        )
      }
    }
    return
  }
  if design == "info" {
    h_inventory(g)
    return
  }
  if ["pair", "control", "region"].contains(design) {
    fan_probe(g, design)
    return
  }
  let profile = @json.parse(@fs.read_file_to_string(design))
  guard islands || !(profile is { "parent": "T2-K", .. }) else {
    fail("Use --resynth for T2-L")
  }
  guard dual == (profile is { "parent": "T2-S", .. }) &&
    switching == (profile is { "parent": "T2-R", .. }) &&
    balance == (profile is { "parent": "T2-Q", .. }) &&
    share == (profile is { "parent": "T2-P", .. }) &&
    socket == (profile is { "parent": "T2-O", .. }) &&
    auto == (profile is { "parent": "T2-N", .. }) &&
    corridor == (profile is { "parent": "T2-M", .. }) &&
    usb == (profile is { "parent": "T2-L", .. }) else {
    fail(
      "Use --usb for M from L, --corridor for N from M, --optimize for O from N, --j33 for P from O, --vbus for Q from P, --j33-loop for R from Q, --j33-switch for S from R, --j33-dual for T from S",
    )
  }
  guard !islands ||
    usb ||
    dual ||
    switching ||
    balance ||
    share ||
    socket ||
    auto ||
    corridor ||
    profile is { "parent": "T2-K", .. } ||
    profile is { "try": _, .. } else {
    fail("Rev L requires Rev K")
  }
  if profile is { "try": Array(options), "steps": Array(steps), .. } {
    guard @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
      is { "aliases": raw, .. } else {
      fail("Missing aliases")
    }
    let aliases : Map[String, String] = @json.from_json(raw)
    let direct = Set::from_iter(aliases.keys())
    if respace &&
      profile is { "sectors": regions, "radius": Number(radius, ..), .. } {
      k_sectors(g, @json.from_json(regions), direct, radius.to_int())
    }
    let keys = t_channels(g, direct~).keys().collect()
    keys.sort()
    let all = f_groups(keys, direct)
    let mut h = g
    for step in steps {
      h = j_action(h, step, all, direct)
    }
    for i, opt in options {
      let attempt = j_action(h, opt, all, direct) catch {
        e => {
          println("NO \{i} \{e}")
          continue
        }
      }
      let desc = []
      for b in all {
        if attempt.traces.filter(t => b.nets.contains(t.net)) !=
          h.traces.filter(t => b.nets.contains(t.net)) {
          desc.push(
            b.roots[0] +
            " " +
            (h_show(attempt, b, direct) catch { _ => "Invalid" }),
          )
        }
      }
      let diff = fan_delta(h, attempt) catch { _ => "invalid bore" }
      if corridor && profile is { "save": true, .. } {
        println("Corridor " + n_report(g, attempt).stringify())
        n_preview(g, attempt)
        let data : Json = {
          "traces": attempt.traces,
          "parts": attempt.parts,
          "planes": attempt.planes,
        }
        @fs.write_string_to_file(dir + "/trial-\{i}.json", data.stringify())
      }
      let missing = if islands {
        let earth = attempt.traces.filter(t => {
          t.net == "GND" && t.layer == "via"
        })
        attempt.traces
        .filter(t => {
          t.layer == "via" &&
          s_monitored(t.net) &&
          @opt.reference_gap(t, attempt.parts, earth).unwrap_or(99) > 1.467413
        })
        .map(t => t.net + "@" + pos(t.x, t.y))
        .join(";")
      } else {
        ""
      }
      println(
        "OK \{i} " +
        diff +
        " " +
        desc.join("|") +
        (if missing == "" { "" } else { " remote=" + missing }),
      )
    }
    return
  }
  let (board, build, bores) = h_compile(
    profile,
    fan=true,
    layout=true,
    respace~,
  )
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
    layout=true,
    respace~,
    islands~,
    usb~,
    dual~,
    switching~,
    balance~,
    share~,
    socket~,
    auto~,
    corridor~,
  )
  g_drill_check(board, bores, dir + "/T2.kicad_pcb")
}
