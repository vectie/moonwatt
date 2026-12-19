///|
/// Keep the reviewed geometry of the CAN bus, including the one layer
/// change on CAN5_H. TX/RX must remain direct on the back.
fn f_eligible(
  base : Geometry,
  m : @opt.Metrics,
  ts : Array[@t1.Track],
  drills : @opt.DrillStats,
  links : Array[Double],
) -> Bool {
  let prior = @opt.measure(base.parts, base.traces, @opt.D_WIDTH, @opt.D_HEIGHT)
  let drilled = @opt.drill_stats(base.parts, base.traces)
  let groups = @opt.link_lengths(base.traces)
  if !e_eligible(m, ts) ||
    m.total >= prior.total ||
    m.can_io > prior.can_io ||
    m.largest_gap > prior.largest_gap ||
    m.transitions > prior.transitions ||
    m.vias >= prior.vias ||
    drills.through_smd >= drilled.through_smd ||
    drills.can_changes > drilled.can_changes ||
    drills.small != 0 {
    return false
  }
  for i in 0..<3 {
    if links[i] <= 0 || links[i] >= groups[i] {
      return false
    }
    for net in @opt.link_groups()[i].1 {
      if !ts.any(t => t.net == net && t.layer != "via") {
        return false
      }
    }
  }
  for n in ["CAN", "SSRX_", "SSTX_", "RX_", "TX_", "D_", "SW"] {
    if ts.filter(t => t.net.has_prefix(n)) !=
      base.traces.filter(t => t.net.has_prefix(n)) {
      return false
    }
  }
  for i in 0..<6 {
    for prefix in ["TX", "RX", "STB"] {
      let net = prefix + i.to_string()
      let records = ts.filter(t => t.net == net)
      if records.is_empty() ||
        (prefix != "STB" && records.any(t => t.layer != "B.Cu")) {
        return false
      }
    }
  }
  true
}

///|
/// Score in mm-equivalent weights. Charge each barrel once and apply
/// incremental penalties to signal changes and holes intersecting pads.
fn f_score(
  m : @opt.Metrics,
  d : @opt.DrillStats,
  links : Array[Double],
) -> Double {
  links[0] +
  links[1] +
  links[2] +
  0.2 * m.can_io +
  0.1 * m.total +
  (3 * m.vias + 2 * m.transitions + d.through_smd).to_double()
}

///|
fn search_f(dir : String) -> Unit raise {
  let base : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-e/T1-E.json")),
  )
  let w = @opt.D_WIDTH
  let h = @opt.D_HEIGHT
  let runs : Array[Json] = []
  let mut winner = -1
  let mut score = 1.0e9
  for i, t in @opt.placements_f() {
    let ps = @opt.rev_f(index=i)
    if !@opt.fits(ps.filter(p => !@opt.rear(p)), w, h) ||
      !@opt.fits(ps.filter(p => @opt.rear(p) || p.pads[0].drill > 0), w, h) {
      runs.push({ "index": i, "trial": t, "status": "overlap" })
      continue
    }
    let ts = route(ps, width=w, height=h, mode=5) catch {
      _ => {
        runs.push({ "index": i, "trial": t, "status": "unrouted" })
        continue
      }
    }
    let m = @opt.measure(ps, ts, w, h)
    let dr = @opt.drill_stats(ps, ts)
    let links = @opt.link_lengths(ts)
    let ok = f_eligible(base, m, ts, dr, links)
    let cost = f_score(m, dr, links)
    if ok && cost < score {
      winner = i
      score = cost
    }
    runs.push({
      "trial": t,
      "index": i,
      "status": "routed",
      "eligible": ok,
      "metrics": m,
      "drills": dr,
      "links_mm": links,
      "score": cost,
    })
    println("\{i} · \{m.total} mm · \{m.vias} vias · \{cost} · \{ok}")
  }
  guard winner >= 0 else { fail("No routed candidate meets the E constraints") }
  let report : Json = {
    "width": w,
    "height": h,
    "selected": winner,
    "runs": runs,
    "link_groups": @opt.link_groups().map(g => g.0),
  }
  @fs.write_string_to_file(
    dir + "/T1-F.search.json",
    report.stringify(indent=2) + "\n",
  )
  println("Selected \{winner}")
}
