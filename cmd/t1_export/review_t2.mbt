///|
/// Independent KiCad copy with refilled zones. Never accept a report
/// about a different design or infer connectivity from the route count.
fn t2_review(review : String, dir : String) -> Unit raise {
  let prefix = dir + "/T2."
  let file = review + "/T2."
  guard @json.parse(@fs.read_file_to_string(review + "/erc.json"))
    is { "source": "T2.kicad_sch", "sheets": [{ "violations": [], .. }], .. } &&
    @json.parse(@fs.read_file_to_string(review + "/drc.json"))
    is {
      "source": "T2.kicad_pcb",
      "violations": [],
      "schematic_parity": [],
      "unconnected_items": [],
      ..
    } else {
    fail("Resolve ERC, DRC and parity first")
  }
  for ext in ["json", "compile.json", "kicad_sch"] {
    guard @fs.read_file(prefix + ext) == @fs.read_file(file + ext) else {
      fail("Stale review " + ext)
    }
  }
  let build = @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
  guard build
    is {
      "aliases": raw,
      "removed": removed,
      "spec": source,
      "slots": slots,
      "compiled": stats,
      ..
    } else {
    fail("Missing build record")
  }
  let aliases : Map[String, String] = @json.from_json(raw)
  let spec : @compiler.Spec = @json.from_json(source)
  let g = i_baseline(prefix)
  let model = @compiler.index(g.parts, g.traces, g.planes)
  let parent = elaborate_t2(spec)
  let dual = build is { "board": "T2-T", .. }
  let switching = dual || build is { "board": "T2-S", .. }
  let balance = switching || build is { "board": "T2-R", .. }
  let share = balance || build is { "board": "T2-Q", .. }
  let socket = share || build is { "board": "T2-P", .. }
  let auto = socket || build is { "board": "T2-O", .. }
  let corridor = auto || build is { "board": "T2-N", .. }
  let usb = build is { "board": "T2-M", .. }
  let islands = corridor || usb || build is { "board": "T2-L", .. }
  let respace = islands || build is { "board": "T2-K", .. }
  let layout = respace || build is { "board": "T2-J", .. }
  let fan = layout || build is { "board": "T2-I", .. }
  let prior_file = if dual {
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
  let ordered = fan || build is { "board": "T2-H", .. }
  let regions = ordered || build is { "board": "T2-G", .. }
  let bores = if regions {
    let b = g_verified_bores(prefix, g)
    g_drill_check(g, b, file + "kicad_pcb")
    b
  } else {
    []
  }
  let bundle = regions || build is { "board": "T2-F", .. }
  let joint = bundle || build is { "board": "T2-E", .. }
  let robust = joint || build is { "board": "T2-D", .. }
  let base = if joint {
    guard build is { "joint": { "profile": profile, .. }, .. } else {
      fail("Missing E profile")
    }
    let (expected, report) = if regions {
      let (h, log, _) = if ordered {
        h_compile(profile, fan~, layout~, respace~)
      } else {
        g_compile(profile)
      }
      (h, log)
    } else if bundle {
      f_compile(profile)
    } else {
      e_compile(profile)
    }
    guard expected.parts == g.parts &&
      expected.traces == g.traces &&
      expected.planes == g.planes &&
      build == report else {
      fail("Joint replay differs")
    }
    @compiler.index(
      if dual {
        tt_logical(ss_logical(rr_dividers(e_parts(robust_parts(parent.parts)))))
      } else if switching {
        ss_logical(rr_dividers(e_parts(robust_parts(parent.parts))))
      } else if balance {
        rr_dividers(e_parts(robust_parts(parent.parts)))
      } else {
        e_parts(robust_parts(parent.parts))
      },
      parent.traces,
      parent.planes,
    )
  } else if robust {
    guard build
      is {
        "robust": { "profile": raw_profile, "search": search, .. },
        "winner": String(name),
        ..
      } &&
      search
      is { "source": String(digest), "copper": String(copper_digest), .. } &&
      digest == review_hash("public/t2-c/T2.json") &&
      copper_digest == review_hash("public/t2-c/T2.copper.json") else {
      fail("No D evidence")
    }
    let cfg : RobustSpec = @json.from_json(raw_profile)
    let (expected, _) = width_tradeoff(i_baseline("public/t2-c/T2."), cfg)
    guard robust_bank(search, cfg) == name &&
      expected.parts == g.parts &&
      expected.traces == g.traces &&
      expected.planes == g.planes else {
      fail("D replay differs")
    }
    @compiler.index(robust_parts(parent.parts), parent.traces, parent.planes)
  } else {
    parent
  }
  let ids : Array[String] = @json.from_json(removed)
  // Replay the original library decisions before applying D's population
  // change. CA6 borrows the parent's 10 uF CFB0, not D's 47 uF part.
  let list = @compiler.synthesize(
    { ..spec, links: spec.links.filter(pair => ids.contains(pair[0])), },
    parent,
    true,
  )
  guard aliases == list.aliases &&
    ids == list.removed &&
    @compiler.measure(model, spec) == @json.from_json(stats) else {
    fail("Stale circuit transformation")
  }
  @compiler.equivalent(base, model, list, @json.from_json(slots))
  let copper = prefix + "copper.json"
  readback(file + "kicad_pcb", copper, "U")
  guard @json.parse(@fs.read_file_to_string(copper))
    is {
      "connections": Number(paths, ..),
      "attempted": Number(attempted, ..),
      "refilled_sha256": String(sha),
      ..
    } &&
    paths == attempted else {
    fail("Unproved endpoints")
  }
  let old = i_baseline("public/t1-u/T1-U.")
  let before = t_reference(old, "public/t1-u/T1-U.copper.json")
  let after = t_reference(g, copper)
  let r = RAudit::new(g.parts, Set([]), aliases~, removed=ids)
  let synthesis = build is { "board": "T2-B" | "T2-C", .. }
  if synthesis {
    review_floor(g, r, build, spec)
  }
  if build is { "board": "T2-C", .. } {
    review_tree(g, r, build, spec)
  }
  for name, pads in model.nets {
    r.add(
      "Copper",
      name,
      "\{pads.length()} pads · refilled copper checked",
      "Connected",
      pads[0],
      name,
    )
  }
  r.resources(i_baseline("public/t1-q/T1-Q.").parts)
  r.interfaces()
  r.pairs(g, reasons=true, bores~)
  r.rails(g)
  r.rgmii(g)
  let sites : Array[RSite] = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-u/T1-U.sites.json")),
  )
  r.mechanics(
    if synthesis || robust {
      sites.map(s => { ..s, tested: 0, sites: 0, })
    } else {
      sites
    },
  )
  for row in r.rows {
    guard !(row is { "state": "Missing", .. } ||
      row is { "section": "Fit", "state": "Risk", .. }) else {
      fail(row.stringify())
    }
  }
  let direct = Set::from_iter(aliases.keys())
  let channels = t_channels(g, direct~)
  let previous = t_channels(old)
  for name, legs in channels {
    for i, l in legs {
      let a = previous[name][i]
      guard (l.first == a.first && l.last == a.last) ||
        (l.first == a.last && l.last == a.first) else {
        fail("Endpoint swap " + name)
      }
    }
    let skew = (legs[0].length - legs[1].length).abs()
    guard skew <= spec.max_skew_mm else { fail("Skew " + name) }
    r.add(
      "Channels",
      name,
      "Δ " + r_fmt(skew) + " mm",
      "Review",
      legs[0].first,
      r.pins[legs[0].first],
    )
  }
  let mut worst = 0.0
  let mut transitions = 0
  for t in g.traces {
    if t.layer == "via" && s_monitored(t.net) {
      worst = worst.max(
        @opt.reference_gap(t, g.parts, g.traces).unwrap_or(999.0),
      )
      transitions += 1
    }
  }
  guard worst <= 1.5 &&
    r.faults.is_empty() &&
    after.uncovered_mm <= before.uncovered_mm + 0.001 else {
    fail(
      "Reference or terminal regression \{worst} · \{before.uncovered_mm} → \{after.uncovered_mm}",
    )
  }
  let mut stubs = 0
  for n in t_pairs(g.parts) {
    stubs += t_pair(g, n, bores~).stubs
  }
  let (old_margin, prior) = t2_pi("public/t1-u/T1-U.")
  let (margin, pi) = t2_pi(prefix, dense_bank=robust)
  if robust {
    guard build is { "robust": { "profile": profile, .. }, .. } else {
      fail("Missing D limits")
    }
    let cfg : RobustSpec = @json.from_json(profile)
    let router = k_router(g)
    let model = q_model(router, l_sheet(router, prefix, 100), dense_bank=true)
    for retain in [0.5, 0.4, 0.35] {
      guard power_corner(model, retain)
        is {
          "margin_mv": Number(v, ..),
          "phase_deg": Number(pm, ..),
          "voltage_masks_outside": 0,
          "loop_masks_outside": 0,
          ..
        } &&
        v >= cfg.floor_mv &&
        pm >= cfg.floor_deg else {
        fail("D stress regression")
      }
    }
    guard r.screens.values().filter(v => v.outside()).count() <= 15 &&
      stubs <= 63 &&
      transitions <= 378 else {
      fail("Signal regression vs C")
    }
  }
  if joint {
    guard build is { "joint": { "profile": profile, .. }, .. } else {
      fail("Missing E limits")
    }
    let cfg : ESpec = @json.from_json(profile)
    if ordered {
      let prior = t_reference(
        i_baseline(prior_file),
        prior_file + "copper.json",
      )
      guard after.uncovered_mm <= prior.uncovered_mm + 0.001 &&
        transitions <= (if layout { 360 } else if fan { 370 } else { 374 }) &&
        stubs == 0 &&
        r.screens.values().all(v => v.coupled > 0 && !v.outside()) else {
        fail(
          "Ordered reference or signal regression \{after.uncovered_mm} mm / \{transitions} transfers / \{stubs} stubs",
        )
      }
    } else if regions {
      let parent = i_baseline("public/t2-f/T2.")
      let prior = t_reference(parent, "public/t2-f/T2.copper.json")
      guard after.uncovered_mm <= prior.uncovered_mm + 0.001 &&
        transitions <= 374 &&
        stubs < 59 &&
        r.screens.values().filter(v => v.outside()).count() < 10 else {
        fail(
          "Rev G reference or signal regression \{after.uncovered_mm} mm / \{transitions} transfers",
        )
      }
    } else if bundle {
      let parent = i_baseline("public/t2-e/T2.")
      let projected = t_reference(parent, "public/t2-e/T2.copper.json")
      guard after.uncovered_mm <= projected.uncovered_mm + 0.001 &&
        transitions < 377 &&
        r.screens.values().filter(v => v.outside()).count() < 13 else {
        fail(
          "Rev F refill or signal regression \{after.uncovered_mm} mm, \{transitions} transfers",
        )
      }
    }
    guard worst <= cfg.max_return_mm &&
      stubs <= cfg.max_stubs &&
      r.screens.values().filter(v => v.outside()).count() < 15 else {
      fail("E signal regression")
    }
  }
  guard margin >= 0 && margin + 0.001 >= old_margin else {
    fail("FP10 regression")
  }
  let packet : Json = {
    "rows": r.rows,
    "channels": u_witnesses(g, direct~),
    "gaps": 0,
    "unwired": 0,
    "violations": 0,
    "parity": 0,
    "faults": r.faults.length(),
    "nets": 0,
    "isolated": 0,
    "total": model.nets.length(),
    "connected": paths,
    "attempted": attempted,
    "refilled_sha256": sha,
    "build": build,
    "review": {
      "before_mm": before.uncovered_mm,
      "after_mm": after.uncovered_mm,
      "pi": pi,
      "prior": prior,
      "worst_gap": worst,
      "transitions": transitions,
      "stubs": stubs,
      "impedance": r.screens.values().filter(v => v.outside()).count(),
    },
  }
  if bundle && packet is { "review": Object(review_fields), .. } {
    review_fields["barrels"] = f_barrels(g, stubs, prefix, bores~)
    if ordered {
      let old = i_baseline(prior_file)
      let prior = t_reference(old, prior_file + "copper.json")
      if fan {
        review_fields["fanout"] = fan_evidence(
          old, g, prior_file, prefix, bores,
        )
      }
      if share {
        review_fields["sharing"] = q_report(old, g)
        if dual {
          review_fields["electrothermal"] = tt_report(
            old, g, prior_file, prefix,
          )
        } else if balance {
          review_fields["electrothermal"] = rr_report(
            old,
            g,
            prior_file,
            prefix,
            switching~,
          )
        }
      }
      let old_drills = g_bores(old)
      let rows : Array[Json] = []
      let nets = model.nets.keys().collect()
      nets.sort()
      for n in nets {
        if !s_monitored(n) {
          continue
        }
        let x = prior.by_net.get(n).unwrap_or(0)
        let y = after.by_net.get(n).unwrap_or(0)
        let a = old_drills.filter(v => v.net == n).length()
        let b = bores.filter(v => v.net == n).length()
        if (x - y).abs() >= 0.001 || a != b {
          rows.push({
            "net": n,
            "prior_mm": x,
            "now_mm": y,
            "prior_blind": a,
            "now_blind": b,
          })
        }
      }
      review_fields["returns"] = @json.to_json(rows)
    }
  }
  @fs.write_string_to_file(prefix + "compare.json", packet.stringify())
  @fs.write_string_to_file(prefix + "som.csv", som_csv(model))
  println(
    "T2 reviewed · \{channels.length()} channels · \{transitions} returns · \{stubs} stubs",
  )
}

///|
/// Re-extract the FPGA sheet on both refilled boards. Require equivalent
/// or better voltage headroom and a single stable crossing in this model.
fn t2_pi(prefix : String, dense_bank~ : Bool = false) -> (Double, Json) raise {
  let r = k_router(i_baseline(prefix))
  let model = q_model(r, l_sheet(r, prefix, 100), dense_bank~)
  let mut margin = 1000.0
  let mut phase = 180.0
  let mut low = 2.0
  let mut high = 0.0
  for mask in 0..<16 {
    let drive = q_mixed(mask)
    let band = model.band(drive, cff_pf=680, regulator=Some(q_limit(0)))
    guard band.crossings == 1 && band.margin_deg >= 45 else {
      fail("FP10 loop corner \{mask}")
    }
    phase = phase.min(band.margin_deg)
    let a = o_envelope(model, drive, 680, Some(q_limit(-1)), 4)
    let b = o_envelope(model, drive, 680, Some(q_limit(1)), 4)
    low = low.min(a.minimum_v).min(b.minimum_v)
    high = high.max(a.maximum_v).max(b.maximum_v)
    margin = margin.min(p_margin(a, b))
  }
  println("FP10 \{prefix} \{low} … \{high} V, minimum phase \{phase}°")
  (margin, { "low": low, "high": high, "phase": phase, "margin_mv": margin })
}
