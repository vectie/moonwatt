///|
/// Freeze the previous comparison’s regressions before examining a new board.
fn fan_regressions(comparison : Json) -> Set[String] raise {
  let names = Set([])
  if comparison
    is {
      "build": { "board": "T2-P" | "T2-Q" | "T2-R" | "T2-S", .. },
      "review": {
        "fanout": { "nets": [{ "net": "TYPEC0_RX1_N", .. }], .. },
        ..
      },
      ..
    } {
    names.insert("TYPEC0_RX1_N")
    return names
  }
  if comparison
    is {
      "build": { "board": "T2-O", .. },
      "review": {
        "fanout": { "polygon_growth": [{ "net": "TYPEC0_RX1_N", .. }], .. },
        ..
      },
      ..
    } {
    names.insert("TYPEC0_RX1_N")
    return names
  }
  if comparison
    is {
      "build": { "board": "T2-N", .. },
      "review": { "fanout": { "recovery": Array(rows), .. }, .. },
      ..
    } {
    for row in rows {
      if row is { "met": false, "net": String(n), .. } {
        names.insert(n)
      }
    }
    return names
  }
  // L exposes two fine-pitch measurements. Its 200 µm list is a different
  // population and cannot serve as the baseline for M's four repairs.
  if comparison
    is {
      "build": { "board": "T2-L" | "T2-M", .. },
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
  let balance = comparison is { "build": { "board": "T2-R" | "T2-S", .. }, .. } ||
    comparison is { "build": { "board": "T2-Q", .. }, .. }
  let share = balance || comparison is { "build": { "board": "T2-P", .. }, .. }
  let socket = share || comparison is { "build": { "board": "T2-O", .. }, .. }
  let auto = socket || comparison is { "build": { "board": "T2-N", .. }, .. }
  let corridor = auto || comparison is { "build": { "board": "T2-M", .. }, .. }
  let usb = corridor || comparison is { "build": { "board": "T2-L", .. }, .. }
  let islands = usb || comparison is { "build": { "board": "T2-K", .. }, .. }
  let respace = islands ||
    comparison is { "build": { "board": "T2-J", .. }, .. }
  let count = if socket {
    1
  } else if auto {
    3
  } else if islands {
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
  if corridor {
    println("New targets " + @json.to_json(measured).stringify())
  }
  let held = if auto {
    holes.is_empty()
  } else if corridor {
    // Keep M's >10 µm classification unchanged. Require every new target
    // to have strictly less missing copper at both pitches, and check
    // the continuous polygon intersection independently below.
    nets.all(n => y.by_net[n] < x.by_net[n] && b.by_net[n] < a.by_net[n])
  } else if usb {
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
    let earlier = if share {
      1
    } else if socket {
      3
    } else if usb {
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
      if auto {
        println(
          "sample10 \{prior.uncovered_mm} → \{board.uncovered_mm}, sample20 \{previous20.uncovered_mm} → \{current.uncovered_mm}",
        )
      }
      guard (if balance {
        (current.uncovered_mm - previous20.uncovered_mm).abs() < 1.0e-8
      } else {
        current.uncovered_mm < previous20.uncovered_mm
      }) else {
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
      if corridor {
        guard auto || names.to_array().all(n => !saved.contains(n)) else {
          fail("Overlapping cohorts")
        }
        // Compare every monitored net, including neighbours whose
        // tracks did not move but now cross a different antipad.
        let parent = t_reference(old, previous + "copper.json", clip=true)
        let actual = t_reference(g, prefix + "copper.json", clip=true)
        if balance {
          let rx = "TYPEC0_RX1_N"
          guard q_launch(old) == q_launch(g) &&
            a.by_net[rx] == b.by_net[rx] &&
            x.by_net[rx] == y.by_net[rx] &&
            signals.all(n => {
              (actual.by_net[n] - parent.by_net[n]).abs() < 1.0e-8 &&
              board.by_net[n] == prior.by_net[n] &&
              current.by_net[n] == previous20.by_net[n]
            }) else {
            fail("R changed signal returns")
          }
        } else if share {
          let rx = "TYPEC0_RX1_N"
          let oo = "public/t2-o/T2."
          let model = i_baseline(oo)
          let rows = [
            [q_launch(model), q_launch(old), q_launch(g)],
            [sample(model, oo, 10).by_net[rx], x.by_net[rx], y.by_net[rx]],
            [sample(model, oo, 20).by_net[rx], a.by_net[rx], b.by_net[rx]],
            [
              t_reference(model, oo + "copper.json", clip=true, focus=names).by_net[rx],
              parent.by_net[rx],
              actual.by_net[rx],
            ],
          ]
          println("R309 O/P/Q " + @json.to_json(rows).stringify())
          guard rows[0][2] <= rows[0][0] + 1.0e-8 &&
            rows[0][2] < rows[0][1] &&
            rows[1:3].to_owned().all(row => row[2] < row[0].min(row[1])) &&
            rows[3][2] <= rows[3][1] + 1.0e-8 else {
            fail("R309 launch or RX1_N projection regression")
          }
          out["rx_samples"] = @json.to_json(rows)
        } else if socket {
          let refn = "public/t2-n/T2."
          let goal = t_reference(
            i_baseline(refn),
            refn + "copper.json",
            clip=true,
            focus=names,
          )
          let rx = "TYPEC0_RX1_N"
          let value = actual.by_net[rx]
          guard value <= goal.by_net[rx] + 0.0000001 &&
            value < parent.by_net[rx] else {
            fail("J33 RX1 plane gap " + value.to_string())
          }
          out["rx_clipped_mm"] = @json.to_json([
            goal.by_net[rx],
            parent.by_net[rx],
            value,
          ])
        }
        let clipped : Array[Json] = []
        for n in signals {
          let a = parent.by_net.get(n).unwrap_or(0)
          let b = actual.by_net[n]
          if b > a + 0.001 {
            clipped.push({ "net": n, "prior_mm": a, "now_mm": b })
          }
        }
        out["polygon_growth"] = @json.to_json(clipped)
        out["polygon_mm"] = @json.to_json([
          parent.uncovered_mm,
          actual.uncovered_mm,
        ])
        println("Polygon growth " + out["polygon_growth"].stringify())
        if auto {
          println(
            "Clipped " +
            out["polygon_mm"].stringify() +
            " growth " +
            out["local_growth"].stringify(),
          )
        }
        let retained = if share {
          clipped.is_empty() &&
          actual.uncovered_mm <= parent.uncovered_mm + 1.0e-8
        } else {
          actual.uncovered_mm < parent.uncovered_mm
        }
        guard retained && growth.is_empty() else {
          fail("Whole board or local reference loss")
        }
        let rows : Array[Json] = []
        let m_gaps : Map[String, Json] = Map([])
        let cohorts = [("K", group.copy()), ("L", nets.copy())]
        if auto {
          guard comparison
            is {
              "review": { "fanout": { "recovery": Array(anchor_rows), .. }, .. },
              ..
            } else {
            fail("Missing K/L history")
          }
          let distinct = Set([])
          for (label, items) in cohorts {
            items.clear()
            for row in anchor_rows {
              if row
                is {
                  "net": String(n),
                  "baseline": String(anchor),
                  "polygon_m": polygon_m,
                  ..
                } &&
                anchor == label {
                items.push(n)
                m_gaps[n] = polygon_m
                distinct.insert(n)
              }
            }
            guard items.length() == 4 else {
              fail("Expected four historical nets")
            }
          }
          guard distinct.length() == 8 else { fail("Duplicate K/L history") }
        }
        for (s, cohort) in cohorts {
          let anchor = if s == "K" {
            "public/t2-k/T2."
          } else {
            "public/t2-l/T2."
          }
          let model = i_baseline(anchor)
          let known = Set::from_iter(cohort.iter())
          let fine = t_reference(
            model,
            anchor + "copper.json",
            pitch_um=10,
            focus=known,
          )
          let coarse = t_reference(
            model,
            anchor + "copper.json",
            pitch_um=20,
            focus=known,
          )
          let target = t_reference(
            model,
            anchor + "copper.json",
            clip=true,
            focus=known,
          )
          for n in cohort {
            let a = fine.by_net[n]
            let b = coarse.by_net[n]
            let x = board.by_net[n]
            let y = current.by_net[n]
            guard (if auto {
                x <= a + 0.000001 && y <= b + 0.000001
              } else {
                actual.by_net[n] < parent.by_net[n]
              }) &&
              actual.by_net[n] <= target.by_net[n] + 0.001000001 else {
              fail("No polygon improvement on " + n)
            }
            rows.push({
              "net": n,
              "baseline": s,
              "polygon_m": m_gaps
              .get(n)
              .unwrap_or(@json.to_json(parent.by_net[n])),
              "target10": a,
              "target20": b,
              "now10": x,
              "now20": y,
              "polygon_base": target.by_net[n],
              "polygon_now": actual.by_net[n],
              "met": x <= a + 0.000001 && y <= b + 0.000001,
            })
          }
        }
        out["recovery"] = @json.to_json(rows)
        println("Recovery " + out["recovery"].stringify())
        println("Growth " + out["local_growth"].stringify())
      }
    }
    guard (respace || measured.all(row => row is { "trend": "shorter", .. })) &&
      (if balance {
        (board.uncovered_mm - prior.uncovered_mm).abs() < 1.0e-8
      } else {
        board.uncovered_mm < prior.uncovered_mm
      }) else {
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
