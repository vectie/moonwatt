///|
/// Regional compaction can exchange vias between bundles. Require
/// strict board-wide improvements and never trade away a matched pair,
/// an impedance observation, a rail, or a functional endpoint.
fn g_gate(
  parent : Geometry,
  g : Geometry,
  cfg : ESpec,
  spec : @compiler.Spec,
  keys : Array[String],
  direct : Set[String],
  before : Json,
  after : Json,
  regions : Array[GRegion],
) -> Unit raise {
  guard cfg.parent == "T2-F" &&
    keys.length() == 42 &&
    t_channels(g, direct~).length() == keys.length() &&
    g.parts.length() == parent.parts.length() &&
    g.planes == parent.planes else {
    fail("Rev G interface regression")
  }
  e_gate(i_baseline("public/t2-d/T2."), g, { ..cfg, parent: "T2-D", }, spec)
  let zones = regions.map(r => r.sites).flatten()
  for i, p in parent.parts {
    let q = g.parts[i]
    if p == q {
      continue
    }
    guard zones.any(z => {
        z.id == p.id &&
        (q.x - z.x).abs() <= z.range &&
        (q.y - z.y).abs() <= z.range &&
        @opt.place(p, q.x, q.y, turns=z.rotate) == q
      }) &&
      (
        p.id.has_prefix("J") ||
        p.id.has_prefix("DT") ||
        p.id.has_prefix("C") ||
        p.id.has_prefix("R") ||
        ["U208", "U209", "U408", "U409", "U213", "U214"].contains(p.id)
      ) &&
      e_fits(
        { ..g, parts: g.parts.filter(other => other.id != p.id), traces: [], },
        q,
      ) else {
      fail("Illegal site " + p.id)
    }
  }
  let high = Set::from_iter(
    f_groups(keys, direct).map(b => b.nets).flatten().iter(),
  )
  fn locked(t : @t1.Track) -> Bool {
    t.net != "GND" &&
    !high.contains(t.net) &&
    !g_control(t.net) &&
    !g_auxiliary(t.net)
  }
  guard parent.traces.filter(locked) == g.traces.filter(locked) else {
    fail("Unexpected copper modification")
  }
  let moves = g.traces.filter(t => t.layer == "via" && s_monitored(t.net))
  guard moves.length() <=
    parent.traces.filter(t => t.layer == "via" && s_monitored(t.net)).length() &&
    moves.all(t => {
      @opt.reference_gap(t, g.parts, g.traces).unwrap_or(999.0) <=
      cfg.max_return_mm
    }) else {
    fail(
      "Rev G monitored transfers or ground proximity regressed: " +
      moves.length().to_string(),
    )
  }
  for key in keys {
    let a = e_pair(parent, key, direct)
    let b = e_pair(g, key, direct)
    if b.delay() > a.delay() + cfg.max_delay_growth_ps + 0.000001 {
      println(
        "HOLD · delay mismatch " +
        key +
        " " +
        r_fmt(a.delay()) +
        " → " +
        r_fmt(b.delay()) +
        " ps",
      )
    }
    guard b.skew() <= cfg.max_skew_mm && b.gap() == 0 else {
      fail("Endpoint regression " + key)
    }
  }
  let a = @compiler.measure(
    @compiler.index(parent.parts, parent.traces, parent.planes),
    spec,
  )
  let b = @compiler.measure(@compiler.index(g.parts, g.traces, g.planes), spec)
  let ua = @compiler.route_coverage(parent.traces).unique_mm
  let ub = @compiler.route_coverage(g.traces).unique_mm
  guard a.vias > b.vias &&
    a.segments > b.segments &&
    a.mm > b.mm &&
    ua > ub &&
    a.supply_mm == b.supply_mm &&
    a.can_mm == b.can_mm &&
    b.return_risks <= a.return_risks else {
    fail(
      "Board regression \{a.mm} → \{b.mm} · \{ua} → \{ub} mm · \{a.vias} → \{b.vias} vias · \{b.return_risks} return risks",
    )
  }
  guard before is Object(old) &&
    after is Object(next) &&
    after is { "stubs": Number(count, ..), "impedance": 0, .. } &&
    count == 0 &&
    cfg.max_stubs == 0 else {
    fail("Incomplete SI comparison")
  }
  for
    key in [
      "unequal", "via_delta", "stubs", "impedance", "sum_ps", "worst_ps", "spacing_mm",
      "risk_records",
    ] {
    guard old[key] is Number(x, ..) &&
      next[key] is Number(y, ..) &&
      (y < x || (key == "risk_records" && y == x)) else {
      fail("Signal regression " + key)
    }
  }
  guard old["samples"] is Array(prev) &&
    next["samples"] is Array(now) &&
    now.length() == prev.length() else {
    fail("Missing impedance sections")
  }
  for row in prev {
    guard row
      is {
        "root": String(n),
        "coupled": Number(mm, ..),
        "target": Number(goal, ..),
        "error": Number(err, ..),
        ..
      } &&
      now.any(v => {
        v
        is {
          "root": String(name),
          "coupled": Number(amount, ..),
          "error": Number(d, ..),
          ..
        } &&
        name == n &&
        (amount > 0 || mm == 0) &&
        (d <= goal * 0.10 || (mm > 0 && d <= err + 0.000001))
      }) else {
      fail("Lost impedance sample or new limit violation " + row.stringify())
    }
  }
}

///|
fn g_export(design : String, dir : String) -> Unit raise {
  let (g, build, bores) = g_compile(
    @json.parse(@fs.read_file_to_string(design)),
  )
  @fs.write_string_to_file(dir + "/T2.compile.json", build.stringify(indent=2))
  t2_export(dir, g, global=true, robust=true, joint=true, bundle=true, bores~)
  g_drill_check(g, bores, dir + "/T2.kicad_pcb")
}
