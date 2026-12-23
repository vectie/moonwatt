///|
/// Compare the same paths including both insertions. Keep the complete
/// production assembly, supply routing and every unrelated signal unchanged.
fn f_gate(
  parent : Geometry,
  g : Geometry,
  cfg : ESpec,
  spec : @compiler.Spec,
  keys : Array[String],
  direct : Set[String],
  before : Json,
  after : Json,
) -> Unit raise {
  guard cfg.parent == "T2-E" &&
    cfg.max_stubs < 63 &&
    g.parts == parent.parts &&
    g.planes == parent.planes &&
    keys.length() == 42 &&
    t_channels(g, direct~).length() == keys.length() else {
    fail("Rev F profile, placement or channels")
  }
  e_gate(i_baseline("public/t2-d/T2."), g, { ..cfg, parent: "T2-D", }, spec)
  let groups = f_groups(keys, direct)
  let allowed = Set::from_iter(groups.map(b => b.nets).flatten().iter())
  guard f_ground_fanout(parent).traces.filter(t => !allowed.contains(t.net)) ==
    g.traces.filter(t => !allowed.contains(t.net)) else {
    fail("Changed non-channel copper")
  }
  for key in keys {
    let a = e_pair(parent, key, direct)
    let b = e_pair(g, key, direct)
    guard b.skew() <= cfg.max_skew_mm &&
      b.gap() <= a.gap() &&
      b.delay() <= a.delay() + cfg.max_delay_growth_ps + 0.000001 else {
      fail("Channel regression " + key)
    }
  }
  for b in groups {
    fn holes(h : Geometry) {
      h.traces.filter(t => t.layer == "via" && b.nets.contains(t.net)).length()
    }
    guard holes(g) <= holes(parent) else { fail("Extra barrels " + b.keys[0]) }
  }
  fn stats(h : Geometry) -> @compiler.Metrics raise {
    @compiler.measure(@compiler.index(h.parts, h.traces, h.planes), spec)
  }
  let a = stats(parent)
  let b = stats(g)
  guard a.vias > b.vias &&
    a.segments > b.segments &&
    a.mm > b.mm &&
    @compiler.route_coverage(parent.traces).unique_mm >
    @compiler.route_coverage(g.traces).unique_mm &&
    a.supply_mm == b.supply_mm &&
    a.can_mm == b.can_mm &&
    b.return_risks <= a.return_risks else {
    fail("Copper or supply regression")
  }
  guard before is Object(old) &&
    after is Object(next) &&
    after is { "stubs": Number(n, ..), .. } &&
    n <= cfg.max_stubs.to_double() else {
    fail("Missing stub reduction")
  }
  for
    metric in [
      "unequal", "via_delta", "sum_ps", "worst_ps", "stubs", "impedance", "spacing_mm",
      "risk_records",
    ] {
    guard old[metric] is Number(x, ..) &&
      next[metric] is Number(y, ..) &&
      (y < x || ((metric == "worst_ps" || metric == "risk_records") && y <= x)) else {
      fail("Signal screen " + metric)
    }
  }
}

///|
/// Use final trace indices for direct links to the studio's via section.
/// The report counts barrels, independently of how many endpoint paths
/// traverse them. Unused barrel lengths below use the channel model.
fn f_barrels(
  g : Geometry,
  expected : Int32,
  prefix : String,
  bores~ : Array[GBore] = [],
) -> Json raise {
  let pairs = t_pairs(g.parts)
  let tracks : Map[String, Array[@t1.Track]] = Map([])
  for root in pairs {
    for suffix in ["_P", "_N"] {
      tracks[root + suffix] = []
    }
  }
  for t in g.traces {
    if tracks.get(t.net) is Some(leg) {
      leg.push(t)
    }
  }
  let entries : Array[Json] = []
  let csv = StringBuilder()
  csv.write_string(
    row([
      "Net", "Trace index", "X um", "Y um", "First foil", "Last foil", "Top stub um (model)",
      "Bottom stub um (model)", "GND transfer mm",
    ]),
  )
  fn depth(layer : Int32) -> Int32 raise {
    match layer {
      1 => 0
      3 => 730
      4 => 870
      6 => 1600
      _ => fail("Non-routing layer")
    }
  }
  for i, t in g.traces {
    guard t.layer == "via" && tracks.get(t.net) is Some(ts) else { continue }
    let (a, b) = t_stub_layers(t, ts)
    guard a < b && @opt.reference_gap(t, g.parts, g.traces) is Some(mm) else {
      fail("Unresolved transfer " + t.net)
    }
    if g_landed(t, bores, (a, b)) {
      continue
    }
    let first = depth(a)
    let last = 1600 - depth(b)
    entries.push({
      "index": i,
      "first": a,
      "last": b,
      "top_um": first,
      "bottom_um": last,
      "ground_mm": mm,
    })
    csv.write_string(
      row([
        t.net,
        i.to_string(),
        t.x.to_string(),
        t.y.to_string(),
        "L" + a.to_string(),
        "L" + b.to_string(),
        first.to_string(),
        last.to_string(),
        mm.to_string(),
      ]),
    )
  }
  guard entries.length() == expected else {
    fail("Inconsistent stub inventory")
  }
  @fs.write_string_to_file(prefix + "stubs.csv", csv.to_string())
  @json.to_json(entries)
}
