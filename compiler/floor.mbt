///|
/// Each row is a movable cell. The front end has already eliminated sites
/// conflicting with fixed copper, outlines, courtyard and access constraints.
pub(all) struct FloorPlan {
  picks : Array[Int32]
  cost : Double
}

///|
/// Joint, deterministic bounded search. A missing entry is a forbidden
/// combination. Pair costs couple placement on opposite faces and across
/// power-domain boundaries. Compute the interaction tables once per outline.
pub fn floorplan(
  sites : Array[Array[Double]],
  beam : Int32,
  interact : (Int32, Int32, Int32, Int32) -> Double?,
) -> Array[FloorPlan] {
  if beam <= 0 || sites.any(r => r.is_empty()) {
    return []
  }
  let mut states = [FloorPlan::{ picks: [], cost: 0.0, }]
  let pairs = sites.mapi((i, row) => {
    row.mapi((a, _) => {
      Array::makei(i, j => sites[j].mapi((b, _) => interact(i, a, j, b)))
    })
  })
  // Propagate edge pitch and other constraints through chains before
  // spending beam slots on combinations with no legal completion.
  let live = sites.map(row => row.map(_ => true))
  let mut changed = true
  while changed {
    changed = false
    for i, row in sites {
      for a, _ in row {
        if !live[i][a] {
          continue
        }
        for j, other in sites {
          if i == j {
            continue
          }
          let mut ok = false
          for b, _ in other {
            if live[j][b] &&
              (if i > j { pairs[i][a][j][b] } else { pairs[j][b][i][a] })
              is Some(_) {
              ok = true
              break
            }
          }
          if !ok {
            live[i][a] = false
            changed = true
            break
          }
        }
      }
    }
  }
  for i, row in sites {
    let table = pairs[i]
    let next = []
    for state in states {
      for a, self_cost in row {
        if !live[i][a] {
          continue
        }
        let mut cost = state.cost + self_cost
        let mut legal = true
        for j, b in state.picks {
          guard table[a][j][b] is Some(extra) else {
            legal = false
            break
          }
          cost += extra
        }
        if legal {
          for k in (i + 1)..<sites.length() {
            let mut feasible = false
            for idx, option in pairs[k] {
              if !live[k][idx] || option[i][a] is None {
                continue
              }
              let mut fits = true
              for j, b in state.picks {
                if option[j][b] is None {
                  fits = false
                  break
                }
              }
              if fits {
                feasible = true
                break
              }
            }
            if !feasible {
              legal = false
              break
            }
          }
          if legal {
            next.push((cost, state.picks, a))
          }
        }
      }
    }
    if next.is_empty() {
      return []
    }
    next.sort_by((l, r) => l.compare(r))
    states = Array::makei(beam.min(next.length()), k => {
      let (cost, prev, a) = next[k]
      FloorPlan::{ picks: prev + [a], cost, }
    })
  }
  states
}
