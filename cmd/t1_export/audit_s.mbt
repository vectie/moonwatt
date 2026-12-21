///|
/// Match against R's actual endpoints, not against the number of ratsnest
/// lines KiCad happens to draw between isolated pieces of copper.
fn RAudit::resolved(r : RAudit, old : Json) -> Unit raise {
  guard old is { "rows": Array(rows), .. } else { fail("No R history") }
  for row in rows {
    guard row
      is {
        "section": String(section),
        "at": String(at),
        "net": String(net),
        "name": String(name),
        "info": String(info),
        "state": String(state),
        ..
      } else {
      fail("Invalid R row")
    }
    if section == "Opens" {
      guard info.split(" → ").collect() is [from, to] else {
        fail("R endpoints")
      }
      let resolved = from.to_owned() == at &&
        r.pins.get(at) == Some(net) &&
        r.pins.get(to.to_owned()) == Some(net) &&
        !r.opens.contains(net)
      r.add(
        "R → S",
        "R open · " + name,
        info +
        (if resolved {
          " · same copper island in S"
        } else {
          " · inspect topology"
        }),
        if resolved {
          "Connected"
        } else {
          "Open"
        },
        at,
        net,
      )
    } else if section == "Fit" && state == "Risk" {
      let ok = r.rows.any(x => {
        x is { "section": "Fit", "name": String(id), "state": "Review", .. } &&
        id == name
      })
      r.add(
        "R → S",
        "R fit · " + name,
        info +
        " · " +
        (if ok { "S clears modeled margin" } else { "Recheck S" }),
        if ok {
          "Clear"
        } else {
          "Risk"
        },
        at,
        net,
      )
    }
  }
}

///|
/// Sum of individual segment resistances with common temperature and
/// copper assumption. Deliberately not a series equivalent of a tree.
fn RAudit::rails(r : RAudit, g : Geometry) -> Unit {
  let names = r.hits.keys().collect()
  names.sort()
  for n in names {
    if !s_supply(n) && !g.planes.any(z => z.net == n) {
      continue
    }
    let mut base = 0.0
    let mut improved = 0.0
    let mut length = 0.0
    let mut min_w = 9999
    let mut max_w = 0
    let mut vias = 0
    let mut narrow = 0.0
    for t in g.traces {
      if t.net != n {
        continue
      }
      if t.layer == "via" {
        vias += 1
        continue
      }
      let mm = @opt.length(t)
      let thickness = if t.layer.has_prefix("In") { 15.2 } else { 35.0 }
      // 0.01724 ohm mm²/m, dimensions in mm and µm, result in mΩ.
      let scale = 17240.0 * mm / thickness
      length += mm
      min_w = min_w.min(t.width)
      max_w = max_w.max(t.width)
      if t.width < 200 {
        narrow += mm
      }
      base += scale / 120.0
      improved += scale / t.width.to_double()
    }
    let fills = g.planes.filter(z => z.net == n).map(z => z.layer).join(" + ")
    let summary = if length > 0 {
      "\{r_fmt(length)} mm · \{min_w}–\{max_w} µm · \{r_fmt(narrow)} mm below 200 µm · ΣR \{r_fmt(improved)} mΩ vs \{r_fmt(base)} mΩ at 120 µm"
    } else {
      "No discrete tracks"
    }
    r.add(
      "Rails",
      n,
      summary +
      " · \{vias} vias" +
      (if fills == "" { "" } else { " · pour " + fills }),
      if r.opens.contains(n) {
        "Open"
      } else if narrow > 0 && fills == "" {
        "Risk"
      } else {
        "Review"
      },
      r.first(n),
      n,
    )
  }
}

///|
fn s_transfers(g : Geometry) -> (Int32, Int32, Double) {
  let mut count = 0
  let mut remote = 0
  let mut max_gap = 0.0
  for t in g.traces {
    if t.layer != "via" || !s_monitored(t.net) {
      continue
    }
    count += 1
    let gap = @opt.reference_gap(t, g.parts, g.traces).unwrap_or(999.0)
    max_gap = max_gap.max(gap)
    if gap > 1.5 {
      remote += 1
    }
  }
  (count, remote, max_gap)
}

///|
fn RAudit::updates(
  r : RAudit,
  g : Geometry,
  base : String,
  tag~ : String,
) -> Unit raise {
  let prev = i_baseline(
    if tag == "U" {
      "public/t1-t/T1-T."
    } else if tag == "T" {
      "public/t1-s/T1-S."
    } else {
      "public/t1-r/T1-R."
    },
  )
  let archive = @json.parse(
    @fs.read_file_to_string("public/t1-r/T1-R.compare.json"),
  )
  if tag == "S" {
    r.resolved(archive)
  }
  r.rails(g)
  let watched = r.hits.keys().filter(n => s_monitored(n)).collect()
  watched.sort()
  for n in watched {
    for i, t in @opt.transfers(g.parts, g.traces, n) {
      r.add(
        "Returns",
        n + " · " + (i + 1).to_string(),
        "Via (" +
        mm(t.x) +
        ", " +
        mm(t.y) +
        ") → GND (" +
        mm(t.gx) +
        ", " +
        mm(t.gy) +
        ") · " +
        r_fmt(t.mm) +
        " mm",
        if t.mm > 1.5 {
          "Risk"
        } else {
          "Review"
        },
        r.first(n),
        n,
      )
    }
  }
  for i, row in r.rows {
    if row
      is {
        "section": "Layout",
        "name": String(name),
        "at": String(at),
        "net": String(n),
        ..
      } {
      let id = at.split(":").collect()[0].to_owned()
      let p = r.parts[id]
      let q = prev.parts.iter().find_first(t => t.id == id).unwrap()
      let moved = q.x != p.x || q.y != p.y
      let face = if @opt.rear(p) { "Back" } else { "Front" }
      let info = face +
        " · " +
        pos(q.x, q.y) +
        " → " +
        pos(p.x, p.y) +
        " mm · Δ " +
        r_fmt(@opt.distance(p.x, p.y, q.x, q.y)) +
        " mm"
      r.rows[i] = {
        "section": "Layout",
        "name": name,
        "at": at,
        "info": info,
        "net": n,
        "state": if moved {
          "Moved"
        } else {
          "Retained"
        },
      }
    }
  }
  let (vr, old_max, gr) = s_transfers(prev)
  let (vs, new_max, gs) = s_transfers(g)
  let source = match tag {
    "U" => "T"
    "T" => "S"
    _ => "R"
  }
  r.add(
    "History",
    "Return path screening",
    "Signal vias beyond 1.5 mm from ground · " +
    source +
    " " +
    old_max.to_string() +
    "/" +
    vr.to_string() +
    " → " +
    tag +
    " " +
    new_max.to_string() +
    "/" +
    vs.to_string() +
    " · maximum " +
    r_fmt(gr) +
    " → " +
    r_fmt(gs) +
    " mm",
    if new_max > 0 {
      "Risk"
    } else {
      "Review"
    },
    "",
    "",
  )
  if tag == "U" {
    guard new_max == 0 && gs <= gr else {
      fail("Rev T return distance regressed")
    }
    r.u_results(base, prev, g)
    return
  }
  guard @json.parse(@fs.read_file_to_string(base + "search.json"))
    is Array(steps) &&
    steps.last() is Some({ "dirty": 0, "missing": 0, "cost": 0, .. }) else {
    fail("Incomplete routing pass")
  }
  guard @json.parse(@fs.read_file_to_string(base + "finish.json"))
    is {
      "polished": Number(edits, ..),
      "stitches": Number(stitches, ..),
      "trimmed": Array(trims),
      ..
    } else {
    fail("Missing adjustments")
  }
  r.add(
    "History",
    tag + " routing",
    "\{steps.length()} passes · \{edits.to_int()} improved branches · \{trims.length()} differential path adjustments · \{stitches.to_int()} ground stitches added" +
    (if tag == "T" { " after routing" } else { "" }),
    "Review",
    "",
    "",
  )
}
