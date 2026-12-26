///|
/// Freeze the previous comparison’s regressions before examining a new board.
fn fan_regressions(comparison : Json) -> Set[String] raise {
  let names = Set([])
  // L exposes two fine-pitch measurements. Its 200 µm list is a different
  // population and cannot serve as the baseline for M's four repairs.
  if comparison
    is {
      "build": { "board": "T2-L", .. },
      "review": { "fanout": { "local_growth": Array(growth), .. }, .. },
      ..
    } {
    for row in growth {
      guard row
        is {
          "net": String(n),
          "prior_mm": Number(p, ..),
          "now_mm": Number(q, ..),
          "prior20": Number(a, ..),
          "now20": Number(b, ..),
          ..
        } &&
        q > p + 0.01 &&
        b > a + 0.01 &&
        !names.contains(n) else {
        fail("Invalid fine-pitch baseline")
      }
      names.insert(n)
    }
    return names
  }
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
  names
}

///|
/// Use both a finer pitch and a second pitch for sampling sensitivity.
fn fan_evidence(
  old : Geometry,
  g : Geometry,
  previous : String,
  prefix : String,
  holes : Array[GBore],
) -> Json raise {
  let comparison = @json.parse(
    @fs.read_file_to_string(previous + "compare.json"),
  )
  let names = fan_regressions(comparison)
  let placement = comparison is { "build": { "board": "T2-I", .. }, .. }
  let usb = comparison is { "build": { "board": "T2-L", .. }, .. }
  let islands = usb || comparison is { "build": { "board": "T2-K", .. }, .. }
  let respace = islands ||
    comparison is { "build": { "board": "T2-J", .. }, .. }
  let count = if islands {
    4
  } else if respace {
    8
  } else if placement {
    4
  } else {
    19
  }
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
  // The four coarse K flags are outside the rerouted paths. An unchanged
  // net can differ by less than a single sample. Check both resolutions
  // and require strict improvement for the full board below.
  let held = if usb {
    measured.all(row => row is { "trend": "shorter", .. })
  } else if islands {
    y.uncovered_mm <= x.uncovered_mm + 0.01 &&
    b.uncovered_mm <= a.uncovered_mm + 0.02 &&
    measured.all(v => !(v is { "trend": "longer", .. }))
  } else {
    y.uncovered_mm < x.uncovered_mm && b.uncovered_mm < a.uncovered_mm
  }
  guard raw == holes.length() && held else {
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
  if (placement || respace) && result is Object(out) {
    if usb &&
      comparison
      is { "review": { "fanout": { "local_growth": rows, .. }, .. }, .. } {
      // Keep the absolute K baseline visible even when L → M improves.
      out["prior_growth"] = rows
    }
    let earlier = if usb {
      4
    } else if islands {
      8
    } else if respace {
      4
    } else {
      19
    }
    guard comparison
      is { "review": { "fanout": { "nets": Array(older), .. }, .. }, .. } &&
      older.length() == earlier else {
      fail("Missing previous reference review")
    }
    let saved = Set([])
    for item in older {
      guard item is { "net": String(n), .. } else {
        fail("Expected a reference net")
      }
      saved.insert(n)
    }
    guard saved.length() == earlier else {
      fail("Duplicate previous reference net")
    }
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
    if islands {
      let current = t_reference(g, prefix + "copper.json", pitch_um=20)
      let previous20 = t_reference(old, previous + "copper.json", pitch_um=20)
      guard current.uncovered_mm < previous20.uncovered_mm else {
        fail("No whole-board improvement at 20 µm")
      }
      out["whole20_mm"] = @json.to_json([
        previous20.uncovered_mm,
        current.uncovered_mm,
      ])
      let growth : Array[Json] = []
      let signals = board.by_net.keys().filter(s_monitored).collect()
      signals.sort()
      for n in signals {
        let old10 = prior.by_net.get(n).unwrap_or(0)
        let new10 = board.by_net[n]
        let old20 = previous20.by_net.get(n).unwrap_or(0)
        let new20 = current.by_net.get(n).unwrap_or(0)
        if new10 > old10 + 0.01 && new20 > old20 + 0.01 {
          growth.push({
            "net": n,
            "prior_mm": old10,
            "now_mm": new10,
            "prior20": old20,
            "now20": new20,
          })
        }
      }
      out["local_growth"] = @json.to_json(growth)
    }
    guard (respace || measured.all(row => row is { "trend": "shorter", .. })) &&
      board.uncovered_mm < prior.uncovered_mm else {
      fail("Target or total ground projection lost at fine pitch")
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
