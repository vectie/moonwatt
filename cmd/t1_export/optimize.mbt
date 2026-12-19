///|
/// Reference transfers are added last so they cannot displace a routed
/// signal. Keep both faces and all drill keepouts clear.
fn Router::stitch(r : Router) -> Unit {
  let moves = r.traces.filter(t => t.layer == "via" && @opt.is_signal(t.net))
  for t in moves {
    if @opt.reference_gap(t, r.parts, r.traces).unwrap_or(1000.0) <=
      (if r.mode == 5 { 1.85 } else if r.mode >= 4 { 2.0 } else { 2.5 }) {
      continue
    }
    let block = r.block("GND", 220, stitch=r.mode >= 4)
    let mut best = 157
    let mut point = None
    for dx in -12..<=12 {
      for dy in -12..<=12 {
        let x = near(t.x) + dx
        let y = near(t.y) + dy
        let d = dx * dx + dy * dy
        if x < 5 ||
          y < 5 ||
          x >= r.width / STEP - 5 ||
          y >= r.height / STEP - 5 ||
          d >= best ||
          block.drill[index(x, y, 0)] {
          continue
        }
        best = d
        point = Some((x * STEP, y * STEP))
      }
    }
    if point is Some(p) {
      r.via("GND", p)
    }
  }
}

///|
struct Routed {
  ps : Array[@t1.Part]
  traces : Array[@t1.Track]
  t : @opt.Trial
  mode : Int32
  metrics : @opt.Metrics
  score : Double
}

///|
fn optimized() -> (Routed, Json) raise {
  let (ranked, tried, legal) = @opt.search()
  println("placements: \{legal}/\{tried}, outlines: \{ranked.length()}")
  let mut winner : Routed? = None
  let runs : Array[Json] = []
  for t in ranked {
    let ps = @opt.candidate(t)
    for mode in [1, 2] {
      let traces = route(ps, width=t.width, height=t.height, mode~) catch {
        e => {
          println("skipped \{t.width} x \{t.height} / \{mode}: \{e}")
          runs.push({ "trial": t, "mode": mode, "error": e.to_string() })
          continue
        }
      }
      let metrics = @opt.measure(ps, traces, t.width, t.height)
      let score = @opt.rank(metrics, "balanced")
      println(
        "\{t.width} x \{t.height} / \{mode}: \{score} · \{@json.to_json(metrics).stringify()}",
      )
      runs.push({ "trial": t, "mode": mode, "metrics": metrics, "score": score })
      if winner is Some(w) && w.score <= score {
        continue
      }
      winner = Some({ ps, traces, t, mode, metrics, score, })
    }
  }
  guard winner is Some(w) else { fail("No routable placement") }
  let report : Json = {
    "tried": tried,
    "legal": legal,
    "runs": runs,
    "selected": w.t,
    "mode": w.mode,
    "score": w.score,
  }
  (w, report)
}
