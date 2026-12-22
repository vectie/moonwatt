///|
/// Check the result against the released T2, independently of the score
/// that selected it. The parent profile is also needed to reconstruct U.
fn review_floor(
  g : Geometry,
  r : RAudit,
  build : Json,
  spec : @compiler.Spec,
) -> Unit raise {
  guard build
    is {
      "global": {
        "parent": stats,
        "width": Number(w, ..),
        "height": Number(h, ..),
        "moves": raw,
        ..
      },
      ..
    } else {
    fail("Missing global floorplan")
  }
  let a = i_baseline("public/t2/T2.")
  let d = @compiler.index(a.parts, a.traces, a.planes)
  let b = @compiler.index(g.parts, g.traces, g.planes)
  let baseline = @compiler.measure(d, spec)
  let result = @compiler.measure(b, spec)
  @compiler.equivalent(
    d,
    b,
    { parts: a.parts, removed: [], aliases: Map([]), bridges: [], },
    [0, 1, 2, 3, 4, 5],
  )
  let moves = g.parts
    .filter(p => p != d.by_ref[p.id])
    .map(p => (p.id, p.x, p.y))
  let dx = b.by_ref["U2"].x - d.by_ref["U2"].x
  guard baseline == @json.from_json(stats) &&
    moves == @json.from_json(raw) &&
    w.to_int() == spec.width &&
    h.to_int() <= spec.height &&
    spec.layers == 6 &&
    @compiler.improve(baseline, result, spec.weights) &&
    result.segments <= baseline.segments &&
    g.planes == global_planes(a, h.to_int(), dx) &&
    a.traces.filter(t => s_monitored(t.net)) ==
    g.traces.filter(t => s_monitored(t.net)) else {
    fail("Global result differs from the reviewed T2 contract")
  }
  for t in g.traces {
    guard t.y.max(t.v) + t.width / 2 <= h.to_int() - 400 else {
      fail("Bottom clearance " + t.net)
    }
    if t.layer == "via" &&
      (spec.signals.contains(t.net) || @opt.can_control(t.net)) {
      let gap = @opt.reference_gap(t, g.parts, g.traces).unwrap_or(999.0)
      if gap > 1.5 {
        r.add(
          "Return",
          t.net,
          "Signal via at \{pos(t.x,t.y)} mm · nearest ground \{r_fmt(gap)} mm",
          "Risk",
          r.first(t.net),
          t.net,
        )
      }
    }
  }
  for net, _ in b.nets {
    let before = a.traces.filter(t => t.net == net)
    let after = g.traces.filter(t => t.net == net)
    if before == after {
      continue
    }
    fn span(ts : Array[@t1.Track]) -> Double {
      ts.fold(init=0.0, (v, t) => v + @opt.length(t))
    }
    let diff = span(after) - span(before)
    let holes = after.filter(t => t.layer == "via").length() -
      before.filter(t => t.layer == "via").length()
    if diff > 0.001 || holes > 0 {
      r.add(
        "Trade-off",
        net,
        "Δ \{r_fmt(diff)} mm · Δ \{holes} vias",
        "Review",
        r.first(net),
        net,
      )
    }
  }
}
