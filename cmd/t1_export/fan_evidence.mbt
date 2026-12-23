///|
/// Freeze the previous comparison’s regressions before examining a new board.
/// Use both a finer pitch and a second pitch for sampling sensitivity.
fn fan_evidence(
  old : Geometry,
  g : Geometry,
  previous : String,
  prefix : String,
  holes : Array[GBore],
) -> Json raise {
  let names = Set([])
  let comparison = @json.parse(
    @fs.read_file_to_string(previous + "compare.json"),
  )
  guard comparison is { "review": { "returns": Array(rows), .. }, .. } else {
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
  let placement = @json.parse(
      @fs.read_file_to_string(previous + "compile.json"),
    )
    is { "board": "T2-I", .. }
  let count = if placement { 4 } else { 19 }
  guard names.length() == count else {
    fail("Unexpected set of parent reference regressions")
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
  let result : Json = {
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
  if placement && result is Object(out) {
    guard comparison
      is { "review": { "fanout": { "nets": Array(older), .. }, .. }, .. } &&
      older.length() == 19 else {
      fail("Missing previous 19-net review")
    }
    let saved = Set([])
    for item in older {
      guard item is { "net": String(n), .. } else {
        fail("Expected a reference net")
      }
      saved.insert(n)
    }
    guard saved.length() == 19 else { fail("Duplicate previous reference net") }
    let board = t_reference(g, prefix + "copper.json", pitch_um=10)
    let prior = t_reference(old, previous + "copper.json", pitch_um=10)
    let group = saved.to_array()
    group.sort()
    out["previous_nets"] = @json.to_json(
      group.map(n => FanResult::{
        net: n,
        prior_mm: prior.by_net[n],
        now_mm: board.by_net[n],
      }),
    )
    out["clock_match_mm"] = @json.to_json([j_clock_error(old), j_clock_error(g)])
    out["whole_mm"] = @json.to_json([prior.uncovered_mm, board.uncovered_mm])
    guard measured.all(row => row is { "trend": "shorter", .. }) &&
      board.uncovered_mm < prior.uncovered_mm else {
      fail("J lost a target or total ground projection at fine pitch")
    }
  }
  result
}

///|
#derive(ToJson)
priv struct FanResult {
  net : String
  prior_mm : Double
  now_mm : Double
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
