///|
fn k_router(g : Geometry) -> Router {
  {
    parts: g.parts,
    traces: g.traces,
    width: @opt.D_WIDTH,
    height: @opt.D_HEIGHT,
    mode: 10,
    pads: Map([]),
  }
}

///|
fn k_sum(ts : Array[@t1.Track]) -> Double {
  ts.fold(init=0.0, fn(n, t) { n + @opt.length(t) })
}

///|
fn k_length(r : Router) -> Double {
  k_sum(r.traces.filter(t => t.net == "FP10" && t.layer != "via"))
}

///|
fn k_compare_power(r : Router) -> Json raise {
  let core = @opt.core_returns(r.parts, r.traces)
  let chip = k_chip(r)
  let balls = chip.pads.filter(a => a.net == "FP10")
  let rails = k_rails(r)
  let caps = k_caps(r)
  guard caps.length() == 7 && balls.length() == 9 else {
    fail("Incomplete core")
  }
  let pairs : Array[Json] = []
  let mut bypass = 0.0
  let mut ground = 0.0
  let mut spread = 0.0
  let mut centre = 0.0
  for p in caps {
    let a = k_leg(r, p, p.pads[0])
    let b = k_leg(r, p, p.pads[1])
    let d = @opt.length(a)
    let e = @opt.length(b)
    let spacing = k_pitch(a, b)
    let span = @opt.distance(p.pads[0].x, p.pads[0].y, a.u, a.v) +
      @opt.distance(p.pads[1].x, p.pads[1].y, b.u, b.v)
    guard rails.iter().find_first(t => (t.u, t.v) == (a.u, a.v)) is Some(t) &&
      r.traces.any(g => {
        g.net == "GND" && g.layer == "via" && (g.x, g.y) == (b.u, b.v)
      }) else {
      fail("Bypass without local vias")
    }
    pairs.push({
      "id": p.id,
      "ball": balls[rails.search(t).unwrap()].id,
      "power_mm": d,
      "ground_mm": e,
      "pitch_mm": spacing,
      "centres_mm": span,
      "power": a,
      "ground": b,
    })
    bypass += d
    ground += e
    spread += spacing
    centre += span
  }
  let leads = k_sum(rails)
  let all = k_length(r)
  {
    "fp10_mm": all,
    "escape_mm": leads,
    "bypass_mm": bypass,
    "ground_mm": ground,
    "pitch_mm": spread,
    "centres_mm": centre,
    "other_mm": all - leads - bypass,
    "worst_mm": @opt.core_max(core),
    "caps": pairs,
    "ball_mm": rails.map(t => @opt.length(t)),
  }
}

///|
fn k_better(j : Router, r : Router) -> Bool raise {
  let old = @opt.core_returns(j.parts, j.traces)
  let now = @opt.core_returns(r.parts, r.traces)
  let a = k_rails(j)
  let b = k_rails(r)
  if k_length(r) >= k_length(j) ||
    k_sum(b) >= k_sum(a) ||
    @opt.core_max(now) >= @opt.core_max(old) {
    return false
  }
  for i, entry in old {
    if entry.ball != now[i].ball ||
      entry.ground.mm < now[i].ground.mm - 0.00001 ||
      @opt.length(a[i]) < @opt.length(b[i]) - 0.00001 {
      return false
    }
  }
  let prior = k_caps(j)
  let after = k_caps(r)
  let mut delta = 0.0
  for i, p in after {
    for k, pad in p.pads {
      let extra = @opt.length(k_leg(r, p, pad)) -
        @opt.length(k_leg(j, prior[i], prior[i].pads[k]))
      if extra > 0.00001 {
        return false
      }
      delta += extra
    }
  }
  delta < 0.0
}

///|
fn search_k(dir : String) -> Unit raise {
  let j = i_baseline("public/t1-j/T1-J.")
  let runs : Array[Json] = []
  let mut best = 1.0e9
  let mut selection = -1
  for (step, weight) in [(50, 1.1), (25, 1.8), (20, 3.0), (10, 4.0), (5, 2.0)] {
    let r = k_trial(j, step, weight)
    let valid = j_valid(j, r.parts, r.traces) && k_better(k_router(j), r)
    let m = @opt.measure(r.parts, r.traces, r.width, r.height)
    let core = @opt.core_returns(r.parts, r.traces)
    let mean = core.fold(init=0.0, fn(s, c) { s + c.ground.mm }) / 9.0
    let score = k_length(r) + 2.0 * mean + @opt.core_max(core)
    if valid && score < best {
      best = score
      selection = runs.length()
    }
    runs.push({
      "step_um": step,
      "weight": weight,
      "eligible": valid,
      "score": score,
      "fp10_mm": k_length(r),
      "mean_mm": mean,
      "max_mm": @opt.core_max(core),
      "metrics": m,
    })
  }
  let report : Json = {
    "baseline": "J",
    "selected": selection,
    "runs": runs,
    "review": "Only the selected design has independent copper review.",
  }
  @fs.write_string_to_file(
    dir + "/T1-K.search.json",
    report.stringify(indent=2) + "\n",
  )
  guard selection == 3 else { fail("Recheck K optimum") }
}
