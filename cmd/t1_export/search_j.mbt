///|
/// Distance to the union of the sixteen convex windows. Accept points
/// inside a window as zero distance (closed polygon, positive winding).
fn j_ep_distance(x : Int32, y : Int32, paste : Bool) -> Double {
  let mut distance = 1.0e9
  for poly in @opt.ep_windows(paste) {
    let mut inside = true
    for i, a in poly {
      let b = poly[(i + 1) % poly.length()]
      if (b.0 - a.0) * (y - a.1) < (b.1 - a.1) * (x - a.0) {
        inside = false
      }
      let edge : @t1.Track = {
        x: a.0,
        y: a.1,
        u: b.0,
        v: b.1,
        net: "",
        layer: "",
        width: 0,
      }
      distance = distance.min(to_segment(edge, x, y))
    }
    if inside {
      return 0.0
    }
  }
  distance
}

///|
/// Review all drill locations against both faces. Report raw SMD hits
/// separately, including thermal vias, even if solder mask covers them.
fn j_openings(ps : Array[@t1.Part], ts : Array[@t1.Track], grid : Bool) -> Json {
  let mut min_mask = 1000000
  let mut min_paste = 1000000
  let mut min_land = 1000000
  let mut exposed = 0
  let mut annulus = 0
  let sites : Array[Json] = []
  for t in ts {
    if t.layer != "via" {
      continue
    }
    let mut mask = 1000000
    let mut paste = 1000000
    let mut land = 1000000
    let pins = []
    let drill = @opt.via_drill(t.width) / 2
    for (p, a) in j_lands(ps, t, 3000) {
      let copper = i_land_gap(p, a, t.x, t.y)
      if copper < drill.to_double() {
        pins.push(p.id + ":" + a.id)
      }
      if p.id == "U23" && a.id == "57" && grid {
        mask = mask.min(
          j_ep_distance(t.x - a.x, t.y - a.y, false).floor().to_int() - drill,
        )
        paste = paste.min(
          j_ep_distance(t.x - a.x, t.y - a.y, true).floor().to_int() - drill,
        )
      } else {
        let d = copper.floor().to_int()
        mask = mask.min(d - 30 - drill)
        if p.fit != "BARE" && p.fit != "DNP" {
          paste = paste.min(d - drill)
        }
        land = land.min(d - t.width / 2)
      }
    }
    if !pins.is_empty() {
      sites.push({
        "x": t.x,
        "y": t.y,
        "net": t.net,
        "pins": pins,
        "mask_um": mask,
        "paste_um": paste,
      })
    }
    if mask <= 0 {
      exposed += 1
    }
    if land <= 0 {
      annulus += 1
    }
    min_land = min_land.min(land)
    min_paste = min_paste.min(paste)
    min_mask = min_mask.min(mask)
  }
  {
    "hits": sites,
    "exposed": exposed,
    "land_touches": annulus,
    "mask_um": min_mask,
    "paste_um": min_paste,
    "land_um": min_land,
  }
}

///|
fn j_valid(
  i : Geometry,
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
  new_branch_mm~ : Double = 0,
) -> Bool raise {
  let m = @opt.measure(ps, ts, @opt.D_WIDTH, @opt.D_HEIGHT)
  let a = @opt.measure(i.parts, i.traces, @opt.D_WIDTH, @opt.D_HEIGHT)
  let original = @opt.link_lengths(i.traces)
  for k, v in @opt.link_lengths(ts) {
    if v > original[k] + 0.00001 {
      return false
    }
  }
  for net in @opt.local_returns() {
    let pairs = @opt.transfers(ps, ts, net)
    if pairs.length() != @opt.transfers(i.parts, i.traces, net).length() ||
      pairs.any(p => p.mm > (if net.has_prefix("IMU") { 0.641 } else { 0.8 })) {
      return false
    }
  }
  let thermal = ts.filter(v => {
    v.layer == "via" &&
    v.net == "GND" &&
    (v.x - 109000).abs() <= 1200 &&
    (v.y - 21600).abs() <= 1200
  })
  if thermal.length() != 9 || !thermal.all(v => i.traces.contains(v)) {
    return false
  }
  for p in ps {
    if p.id.has_prefix("LP") {
      let a = p.pads[1]
      if ts
        .filter(t => {
          t.layer == "via" &&
          t.net == a.net &&
          (t.x - a.x).abs() <= 1400 &&
          (t.y - a.y).abs() <= 1450
        })
        .length() <
        3 {
        return false
      }
    }
  }
  let stats = @opt.drill_stats(ps, ts)
  let core = @opt.core_returns(ps, ts)
  m.total <= a.total + new_branch_mm &&
  m.power <= a.power + new_branch_mm &&
  m.can_io <= a.can_io &&
  m.vias <= a.vias &&
  m.transitions <= a.transitions &&
  m.largest_gap <= a.largest_gap &&
  stats.through_smd == 9 &&
  stats.can_changes <= 4 &&
  ts.all(t => t.layer != "via" || t.width == 450) &&
  i_conflicts(ps, ts).is_empty() &&
  @opt.core_max(core) <= @opt.core_max(@opt.core_returns(i.parts, i.traces)) &&
  j_openings(ps, ts, true)
  is {
    "exposed": 0,
    "mask_um": Number(mask, ..),
    "paste_um": Number(paste, ..),
    "land_touches": 0,
    "land_um": Number(land, ..),
    ..
  } &&
  land > 30.0 &&
  mask >= 100.0 &&
  paste >= 100.0
}

///|
fn search_j(dir : String) -> Unit raise {
  let i = i_baseline("public/t1-i/T1-I.")
  let ps = j_parts()
  let r : Router = {
    parts: i.parts.filter(p => !j_bypass(p.id)),
    width: @opt.D_WIDTH,
    height: @opt.D_HEIGHT,
    mode: 9,
    pads: Map([]),
    traces: i.traces.copy(),
  }
  r.core_j()
  r.pair_caps(
    j_pairs().map(entry => {
      let p = i.parts.iter().find_first(p => p.id == entry.0).unwrap()
      match p.id {
        "CF12" => @opt.place(p, 85400, 18900)
        "CF10" => @opt.place(p, 84500, 17600)
        _ => p
      }
    }),
  )
  guard ps.filter(p => j_bypass(p.id)).all(p => r.parts.contains(p)) else {
    fail("Rear bypass search drift")
  }
  let runs : Array[Json] = []
  let mut selected = -1
  let mut best = 1.0e9
  for step in [50, 100] {
    for reverse in [false, true] {
      let ts = j_trial(ps, i.traces, step, reverse)
      let eligible = j_valid(i, ps, ts)
      let metrics = @opt.measure(ps, ts, @opt.D_WIDTH, @opt.D_HEIGHT)
      let drills = @opt.drill_stats(ps, ts)
      if eligible && metrics.total < best {
        best = metrics.total
        selected = runs.length()
      }
      runs.push({
        "step_um": step,
        "reverse": reverse,
        "eligible": eligible,
        "metrics": metrics,
        "drills": drills,
      })
    }
  }
  let report : Json = {
    "baseline": "I",
    "layers": 6,
    "selected": selected,
    "runs": runs,
    "review": "Only the selected geometry has independent copper review.",
  }
  @fs.write_string_to_file(
    dir + "/T1-J.search.json",
    report.stringify(indent=2) + "\n",
  )
  guard selected == 0 else { fail("Review the selected J escape") }
}

///|
/// Narrow readback for KiCad's mm / 4.6 top mask and stencil plots.
/// Check every closed edge, independent of vertex order and winding.
/// Reject a flashed EP or thermal via in addition to the polygons.
fn check_j_windows(plot : String, paste : Bool) -> Unit raise {
  guard plot.contains("%MOMM*%") &&
    plot.contains("%FSLAX46Y46*%") &&
    plot.contains(if paste { "Paste,Top" } else { "Soldermask,Top" }) else {
    fail("Unexpected KiCad mask or stencil plot")
  }
  fn point(x : Int32, y : Int32) -> String {
    "X\{(109000+x)*1000}Y-\{(21600+y)*1000}"
  }
  let expected : Set[String] = Set([])
  fn key(a : String, b : String) -> String {
    if a < b {
      a + "/" + b
    } else {
      b + "/" + a
    }
  }
  for p in @opt.ep_windows(paste) {
    for i, a in p {
      let b = p[(i + 1) % p.length()]
      expected.insert(key(point(a.0, a.1), point(b.0, b.1)))
    }
  }
  for x in [-1200, 0, 1200] {
    for y in [-1200, 0, 1200] {
      guard !plot.contains(point(x, y) + "D03*") else { fail("Thermal flash") }
    }
  }
  let mut count = 0
  let mut start = ""
  let mut last = ""
  let mut region = false
  for row in plot.split("\n") {
    match row {
      "G36*" => {
        region = true
        start = ""
        count += 1
      }
      "G37*" => {
        guard region && start != "" && last == start else {
          fail("Open mask window")
        }
        region = false
      }
      "G01*" => ()
      _ if region => {
        guard row.has_prefix("X") &&
          row.has_suffix(if start == "" { "D02*" } else { "D01*" }) else {
          fail("Unexpected region command")
        }
        let pt = row[:row.length() - 4].to_owned()
        if start == "" {
          start = pt
        } else {
          let edge = key(last, pt)
          guard expected.contains(edge) else {
            fail("Unexpected mask or paste edge " + edge)
          }
          expected.remove(edge)
        }
        last = pt
      }
      _ => ()
    }
  }
  guard count == 16 && !region && expected.is_empty() else {
    fail("Missing U23 window")
  }
}
