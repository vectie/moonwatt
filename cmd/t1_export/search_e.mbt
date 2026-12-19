///|
/// Rank only completed copper routes. Keep GND and supply geometry as
/// constraints instead of rewarding fewer barrels on a power bank.
fn search_e(dir : String) -> Unit raise {
  let w = @opt.D_WIDTH
  let h = @opt.D_HEIGHT
  let runs : Array[Json] = []
  let mut winner = -1
  let mut score = 1.0e9
  for i, t in @opt.placements_e() {
    let ps = @opt.rev_e(index=i)
    if !@opt.fits(ps.filter(p => !@opt.rear(p)), w, h) ||
      !@opt.fits(ps.filter(p => @opt.rear(p) || p.pads[0].drill > 0), w, h) {
      runs.push({ "trial": t, "index": i, "status": "overlap" })
      continue
    }
    let tracks = route(ps, width=w, height=h, mode=4) catch {
      e => {
        println("Unrouted \{i} \{e}")
        runs.push({ "trial": t, "index": i, "status": "unrouted" })
        continue
      }
    }
    let met = @opt.measure(ps, tracks, w, h)
    let drills = @opt.drill_stats(ps, tracks)
    let cost = e_score(met, drills)
    let ok = e_eligible(met, tracks)
    if ok && cost < score {
      score = cost
      winner = i
    }
    runs.push({
      "trial": t,
      "index": i,
      "status": "routed",
      "metrics": met,
      "score": cost,
      "eligible": ok,
      "drills": drills,
    })
    println(
      "\{i} · \{met.total} mm · \{met.can_io} CAN · \{met.vias} vias · \{cost} · \{ok} · \{@json.to_json(drills).stringify()}",
    )
  }
  guard winner >= 0 else { fail("No solution") }
  let data : Json = {
    "runs": runs,
    "selected": winner,
    "width": w,
    "height": h,
  }
  @fs.write_string_to_file(
    dir + "/T1-E.search.json",
    data.stringify(indent=2) + "\n",
  )
  println("Selected \{winner}")
}

///|
fn e_score(m : @opt.Metrics, drills : @opt.DrillStats) -> Double {
  m.can_io +
  3.0 * m.vias.to_double() +
  drills.through_smd.to_double() +
  m.total * 0.20 +
  drills.can_changes.to_double() * 3.0
}

///|
fn e_eligible(m : @opt.Metrics, ts : Array[@t1.Track]) -> Bool {
  if m.largest_gap > 2.0 ||
    m.remote != 0 ||
    m.can_io >= 986.05 ||
    m.vias >= 619 ||
    m.decoupling > 23.12 {
    return false
  }
  if ts.any(t => {
      t.layer == "via" && @opt.can_control(t.net) && !t.net.has_prefix("STB")
    }) {
    return false
  }
  for
    n in [
      "SW0", "SW1", "SW2", "SW3", "FB0", "FB1", "FB2", "FB3", "A_HSE", "B_HSE", "FP_CLK",
      "XP", "XN", "RF_IN", "RF_OUT",
    ] {
    let lines = ts.filter(t => t.net == n)
    if lines.is_empty() || lines.any(t => t.layer == "via") {
      return false
    }
    let len = lines.fold(init=0.0, fn(v, t) { v + @opt.length(t) })
    if (n.has_prefix("SW") && len > 2.0) ||
      (n.has_prefix("FB") && len > 3.5) ||
      (n.has_suffix("_HSE") && len > 3.0) {
      return false
    }
  }
  true
}
