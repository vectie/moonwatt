///|
/// Replay H, I or J from its immediate parent, including the drill schedule.
/// Compare both terminal paths of forks.
fn h_compile(
  profile : Json,
  layout~ : Bool = false,
  respace~ : Bool = false,
  fan~ : Bool = false,
) -> (Geometry, Json, Array[GBore]) raise {
  let dual = respace && profile is { "parent": "T2-S", .. }
  let switching = dual || (respace && profile is { "parent": "T2-R", .. })
  let balance = switching || (respace && profile is { "parent": "T2-Q", .. })
  let share = balance || (respace && profile is { "parent": "T2-P", .. })
  let socket = share || (respace && profile is { "parent": "T2-O", .. })
  let auto = socket || (respace && profile is { "parent": "T2-N", .. })
  let corridor = auto || (respace && profile is { "parent": "T2-M", .. })
  let usb = respace && profile is { "parent": "T2-L", .. }
  let islands = corridor ||
    usb ||
    (respace && profile is { "parent": "T2-K", .. })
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
  } else if layout {
    "public/t2-i/T2."
  } else if fan {
    "public/t2-h/T2."
  } else {
    "public/t2-g/T2."
  }
  let parent = if dual {
    "T2-S"
  } else if switching {
    "T2-R"
  } else if balance {
    "T2-Q"
  } else if share {
    "T2-P"
  } else if socket {
    "T2-O"
  } else if auto {
    "T2-N"
  } else if corridor {
    "T2-M"
  } else if usb {
    "T2-L"
  } else if islands {
    "T2-K"
  } else if respace {
    "T2-J"
  } else if layout {
    "T2-I"
  } else if fan {
    "T2-H"
  } else {
    "T2-G"
  }
  let base = i_baseline(prefix)
  let original = g_verified_bores(prefix, base)
  let build = @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
  guard build is Object(obj) &&
    obj["board"] is String(id) &&
    id == parent &&
    profile is { "steps": Array(steps), .. } else {
    fail("Expected parent and ordered branches")
  }
  let cfg : ESpec = @json.from_json(profile)
  let spec : @compiler.Spec = @json.from_json(obj["spec"])
  let mapping : Map[String, String] = @json.from_json(obj["aliases"])
  let direct = Set::from_iter(mapping.keys())
  let keys = t_channels(base, direct~).keys().collect()
  keys.sort()
  let all = f_groups(keys, direct)
  guard !auto || (steps.is_empty() && cfg.max_delay_growth_ps == 0) else {
    fail("O–T require automatic synthesis and no extra delay")
  }
  let mut h = if dual {
    tt_route(base)
  } else if switching {
    ss_route(base)
  } else if balance {
    rr_route(base)
  } else if share {
    q_power(q_rx(base))
  } else if socket {
    p_optimize(base)
  } else if auto {
    o_optimize(base)
  } else {
    base
  }
  for step in steps {
    if layout {
      h = j_action(h, step, all, direct)
      continue
    }
    if fan {
      h = fan_step(h, step, all, direct)
      continue
    }
    guard step is { "name": String(root), .. } &&
      all.iter().find_first(b => b.roots.contains(root)) is Some(b) else {
      fail("Unknown channel " + step.stringify())
    }
    h = h_change(h, step, b, direct)
    println(root + " " + h_show(h, b, direct))
  }
  if corridor {
    m_check_forks(h)
    h = fan_ground(h, base, radius=1.467106)
    if auto {
      h = if share {
        h
      } else if socket {
        guard h.traces
          .iter()
          .find_first(t => {
            t.net == "GND" && t.layer == "via" && !base.traces.contains(t)
          })
          is Some(site) else {
          fail("Missing J33 stitch")
        }
        o_spare(h, base, around=(site.x, site.y))
      } else {
        o_spare(h, base)
      }
    }
    h = h_drill_clearance(
      h,
      Set::from_iter(all.map(b => b.nets).flatten().iter()),
    )
  } else {
    if fan {
      if profile is { "shorten": Array(names), .. } {
        for id in names {
          guard id is String(n) && g_control(n) && !s_monitored(n) else {
            fail("Not an auxiliary line")
          }
          h = g_direct(h, n, saving=true)
        }
      }
      h = g_compact(h, matched=layout)
    } else {
      h = g_direct(h, "SARADC_VIN0_BOOT", saving=true)
    }
    let radius = if islands { 1.4674 } else if respace { 1.4686 } else { 1.47 }
    if respace {
      h = k_ground_trim(h)
    }
    h = if fan {
      fan_ground(g_slide(h), base, radius~)
    } else {
      g_stitch(g_slide(h))
    }
    h = h_compact(h, all, direct)
    let r = { ..k_router(h), width: 122000, }
    global_returns(r, spec, additional=high_repairs(h))
    h = g_retire({ ..h, traces: r.traces, }, base, radius~)
    if fan {
      h = fan_reduce(h, base)
    }
    h = h_drill_clearance(
      h,
      Set::from_iter(all.map(b => b.nets).flatten().iter()),
    )
    if layout {
      h = j_spacing(h, all, direct)
      if profile is { "refine": true, .. } {
        h = j_spacing(g_prune(h), all, direct, extended=true)
      }
    }
    if islands {
      h = l_land_clearance(h, base, all)
    }
    if usb {
      h = m_corridor(h, all, direct)
      h = m_corridor(h, all, direct)
      if profile is { "relief": moves, .. } {
        let moves : Array[(XY, XY)] = @json.from_json(moves)
        for (origin, goal) in moves {
          h = m_relief(h, origin, goal)
        }
      }
      for group in all {
        if group.nets.contains("TYPEC0_TX2_N") {
          h = m_tree(h, "TYPEC0_TX2_N", group, direct)
        }
      }
      let affected = fan_regressions(
        @json.parse(@fs.read_file_to_string(prefix + "compare.json")),
      )
      h = m_launch(h, all, direct, affected.to_array(), 1.467106)
      if profile is { "secondary": targets, .. } {
        h = m_launch(
          h,
          all,
          direct,
          @json.from_json(targets),
          1.467106,
          refit=true,
        )
      }
      h = m_trim(h, all, direct)
      if profile is { "splices": _, .. } {
        h = m_unfold(h, all, direct, profile)
      }
      h = fan_ground(h, base, radius=1.467106)
      let trim_widths = profile is { "trim_widths": true, .. }
      let spacing_cap = m_spacing(base) - 1.0
      for b in all {
        for root in b.roots {
          if !(root.has_prefix("USB") || root.has_prefix("TYPEC")) {
            continue
          }
          let tuned = g_match(h, root, b, direct, tune_width=true)
          if tuned.traces == h.traces {
            continue
          }
          let check = RAudit::new(h.parts, Set([]))
          check.pairs(h)
          let initial = check.screens[root]
          let before = check.screens
            .values()
            .fold(init=0.0, (s, v) => s + v.spacing)
          check.pairs(tuned)
          let next = check.screens[root]
          // One ohm of improvement per extra mm of exposure. Leave
          // at least a millimetre of board-wide headroom vs the parent.
          let spacing = check.screens
            .values()
            .fold(init=0.0, (s, v) => s + v.spacing)
          let cap = if trim_widths {
            (before + initial.worst - next.worst).min(spacing_cap)
          } else {
            before + 0.1
          }
          if next.worst < initial.worst &&
            next.coupled >= initial.coupled &&
            spacing <= cap {
            h = tuned
          }
        }
      }
      if trim_widths {
        h = m_widths(h)
      }
      m_check_forks(h)
    }
  }
  let bores = g_bores(h)
  let before = e_summary(base, keys, mapping, bores=original)
  let after = e_summary(h, keys, mapping, bores~)
  if fan && after is Object(data) {
    if (corridor || usb) && data["samples"] is Array(zz) {
      for z in zz {
        if z
          is {
            "target": Number(t, ..),
            "error": Number(e, ..),
            "coupled": Number(c, ..),
            ..
          } &&
          (e > t / 10 || c == 0) {
          println("sample " + z.stringify())
        }
      }
    }
    let summary = data.copy()
    summary.remove("samples")
    summary.remove("channels")
    println(@json.to_json(summary).stringify())
    println(fan_delta(base, h))
  }
  let log : Array[Json] = []
  let f = i_baseline("public/t2-f/T2.")
  let tx_baseline = if layout { i_baseline("public/t2-h/T2.") } else { base }
  for key in keys {
    let (p, n, side) = e_nets(key, direct)
    let a = h_seq(h, p, side)
    let b = h_seq(h, n, side)
    let prev = e_pair(base, key, direct)
    let pair = e_pair(h, key, direct)
    if corridor {
      // Restrict the delay trade to the receive corridor itself. The two
      // shared USB branches must also retain their prior endpoint timing.
      let limit = if !socket && key.has_prefix("USB3_OTG0_SSRX1") {
        0.02
      } else {
        prev.delay() + 0.000001
      }
      guard pair.delay() <= limit && pair.legs[0].vias <= prev.legs[0].vias else {
        fail("Receive corridor affected delay or via count on " + key)
      }
    }
    let hdmi = key.has_prefix("HDMI_TX_D2") || key == "HDMI_TX_SBD"
    guard a != "" &&
      a == b &&
      pair.gap() == 0 &&
      pair.skew() <= cfg.max_skew_mm &&
      pair.delay() <= prev.delay() + cfg.max_delay_growth_ps + 0.000001 &&
      (
        !layout ||
        !key.has_prefix("USB3_OTG0_SSTX1") ||
        pair.delay() <= e_pair(tx_baseline, key, direct).delay()
      ) &&
      (!hdmi || pair.delay() <= e_pair(f, key, direct).delay()) else {
      fail(
        "Channel \{key} \{a}/\{b} skew \{pair.skew()} delay \{prev.delay()} → \{pair.delay()}",
      )
    }
    log.push({
      "name": key,
      "old_p": h_seq(base, p, side),
      "old_n": h_seq(base, n, side),
      "p": a,
      "n": b,
    })
  }
  if fan {
    guard (layout || h.parts == base.parts) &&
      spec.rails.all(r => {
        let orig = base.traces.filter(t => t.net == r.0)
        let next = h.traces.filter(t => t.net == r.0)
        orig == next ||
        (
          socket &&
          ["IO33", "IO5"].contains(r.0) &&
          k_sum(next) <= k_sum(orig) + 0.000001 &&
          next.filter(t => t.layer == "via").length() ==
          orig.filter(t => t.layer == "via").length()
        ) ||
        (
          !corridor &&
          islands &&
          l_rail(r.0) &&
          k_sum(next) <= k_sum(orig) + 0.000001 &&
          orig.filter(t => t.layer == "via") ==
          next.filter(t => t.layer == "via")
        )
      }) &&
      profile is { "reference_gap_um": 110, .. } else {
      fail("Fanout changed board or pours")
    }
  }
  guard !layout || j_clock_error(h) <= j_clock_error(base) + 0.000001 else {
    fail("TX control timing regression")
  }
  guard cfg.parent == parent &&
    cfg.max_stubs == 0 &&
    keys.length() == 42 &&
    t_channels(h, direct~).length() == 42 &&
    (if corridor {
      bores.is_empty() && original.is_empty()
    } else {
      bores.length() < original.length()
    }) &&
    h.planes == base.planes &&
    h.parts.length() == base.parts.length() else {
    fail("Stack or interface regression")
  }
  e_gate(i_baseline("public/t2-d/T2."), h, { ..cfg, parent: "T2-D", }, spec)
  for i, q in h.parts {
    let p = base.parts[i]
    if dual {
      // All changes are replayed by tt_parts below. The only relocated
      // site is checked against both traces and neighbours in tt_enable.
      continue
    }
    if p == q {
      continue
    }
    guard (
        (
          layout &&
          [0, 1, 2, 3].any(turns => q == @opt.place(p, q.x, q.y, turns~))
        ) ||
        (!fan && p.id == "C286" && q == @opt.place(p, q.x, q.y, turns=3))
      ) &&
      (if respace {
        k_fits(h, q, bores)
      } else {
        e_fits({ ..h, parts: h.parts.filter(x => x.id != q.id), }, q)
      }) else {
      fail("Site regression " + q.id)
    }
  }
  let active = Set::from_iter(all.map(b => b.nets).flatten().iter())
  fn fixed(t : @t1.Track) {
    if switching && t.net == "NetR102_1" && t.layer == "B.Cu" {
      return false
    }
    if socket && ["IO5", "IO33"].contains(t.net) {
      return false
    }
    if islands && (l_local(t.net) || l_rail(t.net)) {
      return false
    }
    t.net != "GND" &&
    !(fan && g_control(t.net)) &&
    t.net != "SARADC_VIN0_BOOT" &&
    !active.contains(t.net)
  }
  guard base.traces.filter(fixed) == h.traces.filter(fixed) else {
    fail("Reserved copper changed")
  }
  let transfers = h.traces.filter(t => t.layer == "via" && s_monitored(t.net))
  let return_limit = if corridor || usb {
    cfg.max_return_mm.min(1.467107)
  } else if islands {
    cfg.max_return_mm.min(1.467413)
  } else if layout {
    cfg.max_return_mm.min(1.468605)
  } else if fan {
    cfg.max_return_mm.min(1.494524)
  } else {
    cfg.max_return_mm
  }
  if fan {
    for t in transfers {
      if @opt.reference_gap(t, h.parts, h.traces).unwrap_or(999) > return_limit {
        println("Distant return \{t.net} \{t.x} \{t.y}")
      }
    }
    println("transitions " + transfers.length().to_string())
  }
  guard transfers.length() <=
    (if corridor {
      331
    } else if usb {
      335
    } else if islands {
      346
    } else if respace {
      358
    } else if layout {
      360
    } else if fan {
      370
    } else {
      374
    }) &&
    transfers.all(t => {
      @opt.reference_gap(t, h.parts, h.traces).unwrap_or(999.0) <= return_limit
    }) else {
    fail("Reference gap or transition count")
  }
  guard before is Object(old) &&
    after is Object(next) &&
    after
    is {
      "stubs": 0,
      "impedance": 0,
      "via_delta": 0,
      "samples": Array(samples),
      ..
    } &&
    samples.length() == 54 &&
    samples.all(v => v is { "coupled": Number(mm, ..), .. } && mm > 0) else {
    fail("Unresolved impedance or via regression")
  }
  for metric in ["sum_ps", "worst_ps", "spacing_mm", "risk_records"] {
    guard old[metric] is Number(a, ..) &&
      next[metric] is Number(b, ..) &&
      b <= a + 0.000001 else {
      fail("Signal regression " + metric)
    }
  }
  if dual {
    guard h.parts == tt_parts(base.parts) else { fail("T terminal change") }
  } else if balance {
    guard h.parts == base.parts else { fail("R must preserve placement") }
    h = {
      ..h,
      parts: if switching {
        ss_parts(h.parts)
      } else {
        rr_parts(h.parts)
      },
    }
  }
  let model = @compiler.index(h.parts, h.traces, h.planes)
  let changed = model.nets
    .keys()
    .filter(n => {
      h.traces.filter(t => t.net == n) != base.traces.filter(t => t.net == n)
    })
    .collect()
  let moved : Array[Json] = []
  for i, p in h.parts {
    let prior = base.parts[i]
    if p.x != prior.x || p.y != prior.y || (p != prior && !balance) {
      moved.push({
        "id": p.id,
        "from_x": prior.x,
        "from_y": prior.y,
        "x": p.x,
        "y": p.y,
      })
    }
  }
  obj["board"] = if dual {
    "T2-T"
  } else if switching {
    "T2-S"
  } else if balance {
    "T2-R"
  } else if share {
    "T2-Q"
  } else if socket {
    "T2-P"
  } else if auto {
    "T2-O"
  } else if corridor {
    "T2-N"
  } else if usb {
    "T2-M"
  } else if islands {
    "T2-L"
  } else if respace {
    "T2-K"
  } else if layout {
    "T2-J"
  } else if fan {
    "T2-I"
  } else {
    "T2-H"
  }
  obj["joint"] = {
    "profile": profile,
    "source": review_hash(prefix + "json"),
    "copper": review_hash(prefix + "copper.json"),
    "parent": obj["compiled"],
    "before": before,
    "after": after,
    "rules": e_rules(),
    "sequence": log,
    "parent_blind": original.length(),
    "blind": bores.length(),
    "moves": moved,
    "parent_uncovered_mm": t_reference(base, prefix + "copper.json").uncovered_mm,
  }
  if corridor && obj["joint"] is Object(j) {
    let report = n_report(base, h)
    n_gate(report, retain=auto)
    if auto {
      if socket {
        p_sections(before, after)
        j["socket"] = p_report(base, h)
      }
      j["ground"] = [power_trace(base, "GND"), power_trace(h, "GND")]
    }
    j["corridor"] = report
  }
  obj["compiled"] = @json.to_json(@compiler.measure(model, spec))
  obj["rerouted"] = @json.to_json(changed)
  obj["reused"] = @json.to_json(
    model.nets.keys().filter(n => !changed.contains(n)).collect(),
  )
  obj["rails"] = @json.to_json(@compiler.power(spec, model))
  obj["skew"] = @json.to_json(t2_skew(h, mapping))
  let prev = @compiler.measure(
    @compiler.index(base.parts, base.traces, base.planes),
    spec,
  )
  let now = @compiler.measure(model, spec)
  println("rolling up " + @json.to_json(now).stringify())
  guard (
      now.supply_mm == prev.supply_mm ||
      (islands && now.supply_mm <= prev.supply_mm)
    ) &&
    now.can_mm == prev.can_mm &&
    now.return_risks <= prev.return_risks &&
    now.vias <= prev.vias &&
    now.segments <= prev.segments &&
    now.mm <= prev.mm &&
    @compiler.route_coverage(h.traces).unique_mm <=
    @compiler.route_coverage(base.traces).unique_mm else {
    fail("Board metric regression")
  }
  (h, build, bores)
}

///|
/// The impedance pass checks copper-to-copper spacing. Mechanical holes
/// also need 200 µm to the drill wall, including where a line is widened.
/// Reserve another 3 µm before rounding down to a 5 µm width increment.
/// Never move an endpoint or silently narrow below the routing minimum.
fn h_drill_clearance(g : Geometry, signals : Set[String]) -> Geometry raise {
  let holes = g.parts
    .map(p => p.pads.filter(a => a.drill > 0 && a.net == ""))
    .flatten()
  let tracks = g.traces.copy()
  for i, t in tracks {
    if t.layer == "via" || !signals.contains(t.net) {
      continue
    }
    let mut width = t.width
    for hole in holes {
      let span = 2.0 * to_segment(t, hole.x, hole.y) -
        hole.drill.to_double() -
        406
      if span < width.to_double() {
        width = span.to_int() / 5 * 5
      }
    }
    if width < t.width {
      guard width >= 120 else { fail("Reroute near mechanical hole " + t.net) }
      println(
        "hole clearance " +
        t.net +
        " " +
        pos(t.x, t.y) +
        " \{t.width} → \{width} µm",
      )
      tracks[i] = { ..t, width, }
    }
  }
  { ..g, traces: tracks, }
}
