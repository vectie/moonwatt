///|
#derive(FromJson)
struct ESpec {
  parent : String
  assembly : String
  width_um : Int32
  height_um : Int32
  layers : Int32
  oscillator_mv : Int32
  clock_keepout_um : Int32
  min_reserve_um : Int32
  max_skew_mm : Double
  max_return_mm : Double
  max_switch_area_mm2 : Double
  max_delay_growth_ps : Double
  max_stubs : Int32
}

///|
/// Case IDs refer to the stable Wolong topic order, not clip numbers.
/// Evidence-only checks stay separate from the geometry objectives.
fn e_rules() -> Array[Json] raise {
  let groups = [
    ("gate", "assembly", [10, 51]),
    ("search", "clock", [24, 29]),
    ("search", "switch", [15]),
    ("search", "path", [7, 12, 27, 44, 48]),
    ("gate", "refill", [6, 8, 35, 46]),
    ("gate", "power", [4]),
    ("screen", "planes", [1, 5, 18, 19, 21, 32, 40, 49, 50]),
    ("screen", "transition", [11, 13, 26, 28, 30, 36, 39, 41, 42, 47]),
    ("bench", "assembly", [2, 16, 23, 37]),
    ("bench", "EMC", [3, 9, 14, 17, 22, 25]),
    ("quote", "stack", [20, 33]),
    ("offboard", "DDR", [31, 43, 45, 52, 53]),
    ("offboard", "analog", [34, 38]),
  ]
  let out = []
  let rules = wl_rules()
  guard rules.length() == 53 &&
    groups.fold(init=0, fn(n, g) { n + g.2.length() }) == 53 else {
    fail("Wolong scope changed")
  }
  guard @json.parse(@fs.read_file_to_string("knowledge/wolong.json"))
    is { "topics": Array(topics), .. } &&
    topics.length() == 53 else {
    fail("Missing Wolong index")
  }
  for i, rule in rules {
    let id = i + 1
    guard groups.filter(g => g.2.contains(id)) is [(mode, object, _)] &&
      topics[i] is { "topic": String(title), "key": String(metric), .. } &&
      rule.2 == title &&
      rule.6 == metric else {
      fail("Wolong binding \{id}")
    }
    let row : Json = {
      "id": id,
      "topic": title,
      "mode": mode,
      "object": object,
      "metric": metric,
      "next": rule.4,
    }
    out.push(row)
  }
  out
}

///|
fn e_area(g : Geometry) -> Double {
  g.traces
  .filter(t => t.net == "NetC8_1" || t.net == "NetL2_1")
  .fold(init=0.0, fn(a, t) { a + @opt.length(t) * t.width.to_double() / 1000.0 })
}

///|
fn e_spans(g : Geometry) -> Array[Double] {
  let out = []
  for (u, l) in [("U203", "L201"), ("U204", "L202"), ("X202", "C256")] {
    let b = e_part(g, l).pads[if l == "C256" { 1 } else { 0 }]
    let mut best = 10000.0
    for a in e_part(g, u).pads {
      if a.net == b.net {
        best = best.min(@opt.distance(a.x, a.y, b.x, b.y))
      }
    }
    out.push(best)
  }
  out
}

///|
fn e_keepout(p : @t1.Part, t : @t1.Track, gap : Int32) -> Bool {
  let r = gap + t.width / 2
  t.net.contains("MIPI_") &&
  t.x.max(t.u) >= p.x - p.w / 2 - r &&
  t.x.min(t.u) <= p.x + p.w / 2 + r &&
  t.y.max(t.v) >= p.y - p.h / 2 - r &&
  t.y.min(t.v) <= p.y + p.h / 2 + r
}

///|
fn e_gate(
  base : Geometry,
  g : Geometry,
  cfg : ESpec,
  s : @compiler.Spec,
) -> Unit raise {
  let x = e_part(g, "X202")
  let c = e_part(g, "C209")
  let now = e_spans(g)
  let before = e_spans(base)
  guard cfg.parent == "T2-D" &&
    cfg.assembly == "HOLD" &&
    cfg.width_um == 122000 &&
    cfg.width_um == g.planes[0].polygon[2].0 + 500 &&
    cfg.height_um == g.planes[0].polygon[2].1 + 500 &&
    cfg.layers == 6 &&
    cfg.layers == s.layers &&
    cfg.max_skew_mm <= s.max_skew_mm &&
    cfg.max_stubs <= 63 &&
    cfg.max_return_mm <= 1.5 &&
    cfg.max_delay_growth_ps <= 1 &&
    cfg.min_reserve_um >= 150 &&
    cfg.clock_keepout_um >= 300 &&
    cfg.oscillator_mv == 1800 &&
    s.rails.any(r => {
      r.0 == "VCC1V8_CAM" && r.2 != "" && r.3 == cfg.oscillator_mv
    }) &&
    x.pads.map(a => a.net) == ["", "GND", "CAM1_MCLK", "VCC1V8_CAM"] &&
    x.value == "24MHZ" &&
    x.mpn == "SiT8008BI-21-18N-24.000000" &&
    x.fit == "HOLD" &&
    !g.traces.any(t => e_keepout(x, t, cfg.clock_keepout_um)) &&
    e_part(g, "C256").value == "100nF" &&
    now[2] <= 1.601 &&
    c.height >= 1450 + cfg.min_reserve_um &&
    c.mpn == "GRM21BR61E226ME44L" &&
    c.fit == "HOLD" &&
    e_part(g, "LM1").value == "0R" &&
    @compiler.assembly_review(g.parts).rf == "Populated" &&
    now[0] < before[0] &&
    now[1] < before[1] &&
    e_area(g) < e_area(base) &&
    e_area(g) <= cfg.max_switch_area_mm2 &&
    g.parts.length() == base.parts.length() &&
    g.planes == base.planes &&
    ["C211", "C222", "U203", "U204"].all(id => e_part(g, id) == e_part(base, id)) &&
    g.traces.filter(t => t.net == "FP10") ==
    base.traces.filter(t => t.net == "FP10") else {
    fail(
      "Joint assembly / switch / profile regression \{@json.to_json(now).stringify()} RF=\{@compiler.assembly_review(g.parts).rf}",
    )
  }
}

///|
fn e_summary(
  g : Geometry,
  keys : Array[String],
  mapping : Map[String, String],
  bores~ : Array[GBore] = [],
) -> Json raise {
  let direct = Set::from_iter(mapping.keys())
  let pairs = keys.map(k => e_pair(g, k, direct))
  let audit = RAudit::new(g.parts, Set([]), aliases=mapping, removed=[])
  audit.pairs(g, reasons=true, bores~)
  let z = []
  let mut stubs = 0
  for key in t_pairs(g.parts) {
    stubs += t_pair(g, key, bores~).stubs
    if audit.screens.get(key) is Some(v) {
      let row : Json = {
        "root": key,
        "target": v.target,
        "coupled": v.coupled,
        "error": v.worst,
        "spacing": v.spacing,
      }
      z.push(row)
    }
  }
  let clock = e_part(g, "X202")
  {
    "spans": e_spans(g),
    "switch_mm2": e_area(g),
    "spacing_mm": audit.screens
    .values()
    .fold(init=0.0, fn(n, v) { n + v.spacing }),
    "risk_records": audit.rows
    .filter(row => row is { "section": "Pairs", "state": "Risk", .. })
    .length(),
    "clock_hits": g.traces.filter(t => e_keepout(clock, t, 0)).length(),
    "channels": pairs,
    "unequal": pairs.filter(p => p.gap() > 0).length(),
    "via_delta": pairs.fold(init=0, fn(n, p) { n + p.gap() }),
    "sum_ps": pairs.fold(init=0.0, fn(n, p) { n + p.delay() }),
    "worst_ps": pairs.fold(init=0.0, fn(n, p) { n.max(p.delay()) }),
    "stubs": stubs,
    "impedance": audit.screens.values().filter(v => v.outside()).count(),
    "samples": z,
  }
}
