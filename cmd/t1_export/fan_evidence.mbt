///|
/// Fix the cohort to the archived G→H regressions before inspecting I.
/// Use both a finer pitch and a second pitch for sampling sensitivity.
fn fan_evidence(
  old : Geometry,
  g : Geometry,
  previous : String,
  prefix : String,
  holes : Array[GBore],
) -> Json raise {
  let names = Set([])
  guard @json.parse(@fs.read_file_to_string(previous + "compare.json"))
    is { "review": { "returns": Array(rows), .. }, .. } else {
    fail("Missing parent returns")
  }
  for row in rows {
    guard row
      is {
        "net": String(n),
        "prior_mm": Number(a, ..),
        "now_mm": Number(b, ..),
        ..
      } else {
      fail("Return data")
    }
    if b > a {
      names.insert(n)
    }
  }
  guard names.length() == 19 else {
    fail("Expected the published 19 reference regressions")
  }
  fn sample(b : Geometry, p : String, pitch : Int32) -> @opt.Coverage raise {
    t_reference(b, p + "copper.json", pitch_um=pitch, focus=names)
  }
  fn distance(b : Geometry, n : String) -> Double {
    b.traces
    .filter(t => t.net == n && t.layer == "via")
    .fold(init=0.0, (m, t) => {
      m.max(@opt.reference_gap(t, b.parts, b.traces).unwrap_or(99))
    })
  }
  let x = sample(old, previous, 10)
  let y = sample(g, prefix, 10)
  let a = sample(old, previous, 20)
  let b = sample(g, prefix, 20)
  let nets = names.to_array()
  nets.sort()
  let measured : Array[Json] = []
  for n in nets {
    let before = x.by_net[n]
    let after = y.by_net[n]
    let check = a.by_net[n] - b.by_net[n]
    let delta = before - after
    measured.push({
      "net": n,
      "prior_mm": before,
      "now_mm": after,
      "prior_gap": distance(old, n),
      "now_gap": distance(g, n),
      "delta20": check,
      "trend": if delta > 0.01 && check > 0.01 {
        "shorter"
      } else if delta < -0.01 && check < -0.01 {
        "longer"
      } else {
        "check"
      },
    })
  }
  let raw = t_pairs(g.parts).fold(init=0, (v, n) => v + t_pair(g, n).stubs)
  guard raw == holes.length() &&
    y.uncovered_mm < x.uncovered_mm &&
    b.uncovered_mm < a.uncovered_mm else {
    fail("Reference or bore regression")
  }
  {
    "prior_mm": x.uncovered_mm,
    "now_mm": y.uncovered_mm,
    "prior20": a.uncovered_mm,
    "now20": b.uncovered_mm,
    "nets": measured,
    "upper": holes.filter(t => t.first == 1).length(),
    "lower": holes.filter(t => t.first == 4).length(),
    "unrerouted_stubs": raw,
    "conflicts": fan_conflicts(g, holes),
  }
}

///|
/// Counterfactual only. Extend the existing annulus vertically without
/// rerouting. Check the previously absent signal layers and opposite SMD
/// lands. Plane refills and same-net topology are outside this screen.
fn fan_conflicts(g : Geometry, holes : Array[GBore]) -> Array[Json] {
  let rows : Array[Json] = []
  for b in holes {
    let v = g.traces[b.index]
    let rear = b.first == 1
    let conflicts = Set([])
    for t in g.traces {
      if t.layer != "via" &&
        (t_layer(t.layer) % 2 == 1) == rear &&
        foreign_touch(v, t, clearance=100) {
        conflicts.insert(t.layer + " · " + t.net)
      }
    }
    for p in g.parts {
      if @opt.rear(p) != rear {
        continue
      }
      for a in p.pads {
        if a.net != v.net &&
          a.drill == 0 &&
          i_land_gap(p, a, v.x, v.y) < (v.width / 2 + 100).to_double() {
          conflicts.insert(p.id + "." + a.id)
        }
      }
    }
    if !conflicts.is_empty() {
      let names = conflicts.to_array()
      names.sort()
      rows.push({
        "net": b.net,
        "via": b.index,
        "x": v.x,
        "y": v.y,
        "other": names.join(", "),
      })
    }
  }
  rows
}
