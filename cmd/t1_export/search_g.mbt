///|
/// Only the IMU and peer links may change on the signal side.
/// Preserve every other track and the four switching nodes verbatim.
fn g_eligible(
  f : Geometry,
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
  m : @opt.Metrics,
  dr : @opt.DrillStats,
) -> Bool raise {
  let orig = @opt.measure(f.parts, f.traces, @opt.D_WIDTH, @opt.D_HEIGHT)
  let old = @opt.drill_stats(f.parts, f.traces)
  if m.power >= orig.power ||
    m.vias >= orig.vias ||
    dr.through_smd >= old.through_smd ||
    m.total >= orig.total ||
    m.can_io > orig.can_io ||
    dr.can_changes > old.can_changes ||
    m.transitions > orig.transitions ||
    m.largest_gap > orig.largest_gap ||
    !e_eligible(m, ts) ||
    m.decoupling > orig.decoupling ||
    ts.any(t => t.layer == "via" && t.width != 400) {
    return false
  }
  let names = @opt.local_returns()
  fn frozen(t : @t1.Track) -> Bool {
    (@opt.is_signal(t.net) && !names.contains(t.net)) ||
    t.net.has_prefix("SW") ||
    t.net == "SOM12"
  }
  if ts.filter(frozen) != f.traces.filter(frozen) {
    return false
  }
  for net in names {
    fn mm(traces : Array[@t1.Track]) -> Double {
      traces
      .filter(t => t.net == net)
      .fold(init=0.0, fn(n, t) { n + @opt.length(t) })
    }
    let points = @opt.transfers(ps, ts, net)
    if mm(ts) <= 0 ||
      mm(ts) > mm(f.traces) ||
      points.length() != (if net.has_prefix("IMU") { 1 } else { 2 }) ||
      points.any(t => t.mm > 0.8) {
      return false
    }
  }
  true
}

///|
fn g_score(m : @opt.Metrics, dr : @opt.DrillStats) -> Double {
  m.power + m.total * 0.2 + (dr.through_smd + 2 * m.vias).to_double()
}

///|
fn search_g(dir : String) -> Unit raise {
  let w = @opt.D_WIDTH
  let h = @opt.D_HEIGHT
  let seed = route(@opt.rev_f(), width=w, height=h, mode=5)
  let f : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-f/T1-F.json")),
  )
  guard f.parts == @opt.rev_f() &&
    f.traces == seed &&
    f.planes == @opt.d_planes() else {
    fail("Rev F baseline mismatch")
  }
  let runs : Array[Json] = []
  let mut winner = -1
  let mut cost = 1.0e9
  for i, cell in @opt.placements_g() {
    let ps = @opt.rev_g(index=i)
    if !@opt.fits(ps.filter(p => !@opt.rear(p)), w, h) ||
      !@opt.fits(ps.filter(p => @opt.rear(p) || p.pads[0].drill > 0), w, h) {
      runs.push({
        "index": i,
        "cell": cell,
        "eligible": false,
        "status": "overlap",
      })
      continue
    }
    let ts = refine_g(ps, seed, i) catch {
      _ => {
        runs.push({
          "index": i,
          "cell": cell,
          "eligible": false,
          "status": "no return",
        })
        continue
      }
    }
    let m = @opt.measure(ps, ts, w, h)
    let dr = @opt.drill_stats(ps, ts)
    let score = g_score(m, dr)
    let ok = g_eligible(f, ps, ts, m, dr)
    if ok && score < cost {
      cost = score
      winner = i
    }
    runs.push({
      "index": i,
      "cell": cell,
      "status": "routed",
      "metrics": m,
      "drills": dr,
      "eligible": ok,
      "score": score,
    })
  }
  guard winner >= 0 else { fail("No supply cell preserves Rev F") }
  let data : Json = {
    "width": w,
    "height": h,
    "runs": runs,
    "selected": winner,
  }
  @fs.write_string_to_file(
    dir + "/T1-G.search.json",
    data.stringify(indent=2) + "\n",
  )
  println("Selected \{winner}")
}
