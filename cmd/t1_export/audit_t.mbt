///|
struct TScreen {
  spacing : Double
  coupled : Double
  worst : Double
  target : Int32
}

///|
fn TScreen::impedance(m : TScreen) -> String {
  if m.coupled > 0 {
    r_fmt(m.worst)
  } else {
    "unknown"
  }
}

///|
fn TScreen::outside(m : TScreen) -> Bool {
  m.coupled > 0 && m.worst > m.target.to_double() * 0.10
}

///|
/// Total centreline length, through holes and unused barrel ends per pair.
/// Use the same endpoint convention as S for direct comparisons.
struct TPair {
  p : Double
  n : Double
  vias : Int32
  stubs : Int32
  inner : Double
}

///|
fn t_stub_layers(
  t : @t1.Track,
  legs : Array[@t1.Track],
) -> (Int32, Int32) raise {
  let mut first = 7
  let mut last = 0
  for u in legs {
    if u.net != t.net ||
      u.layer == "via" ||
      ((t.x, t.y) != (u.x, u.y) && (t.x, t.y) != (u.u, u.v)) {
      continue
    }
    let layer = match u.layer {
      "F.Cu" => 1
      "In2.Cu" => 3
      "In3.Cu" => 4
      "B.Cu" => 6
      _ => fail("Unsupported signal layer " + u.layer)
    }
    first = first.min(layer)
    last = last.max(layer)
  }
  guard first <= last else { fail("No trace at " + pos(t.x, t.y)) }
  (first, last)
}

///|
fn t_pair(
  g : Geometry,
  root : String,
  bores~ : Array[GBore] = [],
) -> TPair raise {
  let p = root + "_P"
  let n = root + "_N"
  let legs = g.traces.filter(t => t.net == p || t.net == n)
  let mut vias = 0
  let mut stubs = 0
  let mut inner = 0.0
  for t in legs {
    if t.layer == "via" {
      vias += 1
      if !g_landed(t, bores, t_stub_layers(t, legs)) {
        stubs += 1
      }
    } else if t.layer.has_prefix("In") {
      inner += @opt.length(t)
    }
  }
  {
    p: k_sum(legs.filter(t => t.net == p)),
    n: k_sum(legs.filter(t => t.net == n)),
    vias,
    stubs,
    inner,
  }
}

///|
/// Project L1/L3 to L2 and L4/L6 to L5. L3/L4 may also couple to the
/// neighboring power fill. This is a geometry screen, not a field solution.
fn t_reference(
  g : Geometry,
  file : String,
  pitch_um~ : Int32 = 200,
  focus? : Set[String],
  clip~ : Bool = false,
) -> @opt.Coverage raise {
  guard @json.parse(@fs.read_file_to_string(file))
    is { "contours": Array(fills), .. } else {
    fail("No reference fills")
  }
  let planes : Map[String, String] = Map([])
  for z in fills {
    if z is { "layer": String(l), "net": "GND", "d": String(d), .. } {
      guard !planes.contains(l) else { fail("Split ground outline on " + l) }
      planes[l] = d
    }
  }
  guard planes.contains("In1.Cu") && planes.contains("In4.Cu") else {
    fail("Missing ground plane")
  }
  let watched = g.traces.filter(t => {
    s_monitored(t.net) &&
    t.layer != "via" &&
    (match focus {
      Some(ns) => ns.contains(t.net)
      None => true
    })
  })
  if clip {
    let top = @opt.FillIndex::new(planes["In1.Cu"])
    let rear = @opt.FillIndex::new(planes["In4.Cu"])
    let mut signal_mm = 0.0
    let mut uncovered_mm = 0.0
    let by_net : Map[String, Double] = Map([])
    for t in watched {
      if !@opt.is_signal(t.net) {
        continue
      }
      let fill = if t.layer == "F.Cu" || t.layer == "In2.Cu" {
        top
      } else {
        rear
      }
      let mm = fill.uncovered(t)
      signal_mm += @opt.length(t)
      uncovered_mm += mm
      by_net[t.net] = by_net.get(t.net).unwrap_or(0) + mm
    }
    return { signal_mm, uncovered_mm, by_net, }
  }
  @opt.coverage(
    watched.map(t => {
      ..t,
      layer: if t.layer == "F.Cu" || t.layer == "In2.Cu" {
        "F.Cu"
      } else {
        "B.Cu"
      },
    }),
    planes["In1.Cu"],
    planes["In4.Cu"],
    pitch_um~,
  )
}

///|
fn RAudit::integrity(
  r : RAudit,
  g : Geometry,
  base : String,
  tag~ : String,
) -> Unit raise {
  let from = if tag == "U" { "T" } else { "S" }
  let prefix = "public/t1-" + from.to_lower() + "/T1-" + from + "."
  let s = i_baseline(prefix)
  r.channels(s, g, tag~)
  let old = t_reference(s, prefix + "copper.json")
  let now = t_reference(g, base + "copper.json")
  let list = t_pairs(g.parts)
  let prior = RAudit::new(s.parts, Set([]))
  prior.pairs(s)
  let mut prior_z = 0
  let mut final_z = 0
  let mut prior_close = 0.0
  let mut final_close = 0.0
  let mut unknown = 0
  let csv = StringBuilder()
  csv.write_string(
    row([
      "Net", "X mm", "Y mm", "First connected layer", "Last connected layer", "Top stub mm",
      "Bottom stub mm", "Status",
    ]),
  )
  let mut total_s = 0.0
  let mut total_t = 0.0
  let mut off = 0
  let mut old_stubs = 0
  let mut new_stubs = 0
  for root in list {
    let a = t_pair(s, root)
    let b = t_pair(g, root)
    let p = root + "_P"
    let n = root + "_N"
    let da = (a.p - a.n).abs()
    let db = (b.p - b.n).abs()
    old_stubs += a.stubs
    new_stubs += b.stubs
    total_s += da
    total_t += db
    if db > 0.25 {
      off += 1
    }
    let state = if r.opens.contains(p) || r.opens.contains(n) {
      "Open"
    } else if db > 0.25 {
      "Risk"
    } else {
      "Review"
    }
    let change = if db > da + 0.005 {
      "Longer skew"
    } else if db + 0.005 < da {
      "Reduced skew"
    } else {
      "Similar skew"
    }
    let was_screen = prior.screens[root]
    let screen = r.screens[root]
    if was_screen.outside() {
      prior_z += 1
    }
    if screen.outside() {
      final_z += 1
    }
    if screen.coupled == 0 {
      unknown += 1
    }
    prior_close += was_screen.spacing
    final_close += screen.spacing
    r.add(
      from + " → " + tag,
      root,
      change +
      " · Δ " +
      r_fmt(da) +
      " → " +
      r_fmt(db) +
      " mm · vias " +
      a.vias.to_string() +
      " → " +
      b.vias.to_string() +
      " · stubbed " +
      a.stubs.to_string() +
      " → " +
      b.stubs.to_string() +
      " · inner " +
      r_fmt(a.inner) +
      " → " +
      r_fmt(b.inner) +
      " mm · max ΔZ ~" +
      was_screen.impedance() +
      " → " +
      screen.impedance() +
      " Ω · 3W exposure " +
      r_fmt(was_screen.spacing) +
      " → " +
      r_fmt(screen.spacing) +
      " mm",
      state,
      r.first(p),
      p,
    )
    let gaps = now.by_net[p] + now.by_net[n]
    let was = old.by_net[p] + old.by_net[n]
    r.add(
      "Reference",
      root,
      "No GND under projection · " +
      from +
      " " +
      r_fmt(was) +
      " → " +
      tag +
      " " +
      r_fmt(gaps) +
      " mm · " +
      r_fmt(100 * gaps / (b.p + b.n)) +
      "% of " +
      tag +
      " · includes antipads",
      if gaps > was + 0.01 {
        "Risk"
      } else {
        "Review"
      },
      r.first(p),
      p,
    )
    for t in g.traces {
      if t.layer != "via" || (t.net != p && t.net != n) {
        continue
      }
      let (first, last) = t_stub_layers(t, g.traces)
      if (first, last) == (1, 6) {
        continue
      }
      let depth = [0.0, 0.0, 0.14, 0.73, 0.87, 1.46, 1.6]
      let top = r_fmt(depth[first])
      let bottom = r_fmt(1.6 - depth[last])
      csv.write_string(
        row([
          t.net,
          mm(t.x),
          mm(t.y),
          first.to_string(),
          last.to_string(),
          top,
          bottom,
          "Through via / HOLD / no backdrill",
        ]),
      )
      r.add(
        "Stubs",
        t.net,
        "(" +
        mm(t.x) +
        ", " +
        mm(t.y) +
        ") mm · L" +
        first.to_string() +
        " to L" +
        last.to_string() +
        " · top " +
        top +
        " / bottom " +
        bottom +
        " mm unused · through via",
        "Risk",
        r.first(t.net),
        t.net,
      )
    }
  }
  @fs.write_string_to_file(base + "stubs.csv", csv.to_string())
  r.add(
    "History",
    "Impedance and clearance",
    "Outer ΔZ over 10% · \{prior_z} → \{final_z} groups · \{tag} unknown \{unknown} · 3W exposure " +
    r_fmt(prior_close) +
    " → " +
    r_fmt(final_close) +
    " mm",
    "Risk",
    "",
    "",
  )
  let origin = @json.parse(
    @fs.read_file_to_string("public/t1-s/T1-S.compare.json"),
  )
  guard origin is { "rows": Array(rows), .. } else { fail("Missing S returns") }
  for x in rows {
    if x
      is {
        "section": "Returns",
        "net": String(net),
        "info": String(info),
        "state": "Risk",
        "name": String(name),
        ..
      } {
      let hits = @opt.transfers(g.parts, g.traces, net)
      let worst = hits.fold(init=0.0, fn(d, v) { d.max(v.mm) })
      let status = if r.opens.contains(net) {
        "Open"
      } else if worst > 1.5 {
        "Risk"
      } else {
        "Clear"
      }
      r.add(
        "S risks",
        name,
        "S " +
        info +
        " · " +
        tag +
        " " +
        (if hits.is_empty() {
          "no via"
        } else {
          "worst on net " +
          r_fmt(worst) +
          " mm over " +
          hits.length().to_string() +
          " vias"
        }),
        status,
        r.first(net),
        net,
      )
    }
  }
  r.add(
    "History",
    "Differential routing",
    "Total |P − N| " +
    r_fmt(total_s) +
    " → " +
    r_fmt(total_t) +
    " mm · " +
    off.to_string() +
    " above 0.25 mm · stubbed vias " +
    old_stubs.to_string() +
    " → " +
    new_stubs.to_string(),
    "Review",
    "",
    "",
  )
  r.add(
    "History",
    "GND projection",
    "Monitored tracks over reference gaps · " +
    r_fmt(old.uncovered_mm) +
    " / " +
    r_fmt(old.signal_mm) +
    " → " +
    r_fmt(now.uncovered_mm) +
    " / " +
    r_fmt(now.signal_mm) +
    " mm",
    "Review",
    "",
    "",
  )
}
