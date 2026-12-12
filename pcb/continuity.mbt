///|
fn root(parents : Array[Int32], i : Int32) -> Int32 {
  let mut p = i
  while parents[p] != p {
    parents[p] = parents[parents[p]]
    p = parents[p]
  }
  p
}

///|
fn join(parents : Array[Int32], a : Int32, b : Int32) -> Bool {
  let a = root(parents, a)
  let b = root(parents, b)
  if a != b {
    parents[b] = a
  }
  a != b
}

///|
fn region_json(r : Region, id : Int32) -> Json {
  {
    "id": id,
    "owner": r.owner,
    "kind": r.kind,
    "layer": r.layer,
    "net": nullable(r.net),
    "reference": r.reference,
    "pin": r.pin,
    "evidence": r.span.json(),
  }
}

///|
fn Copper::candidates(self : Copper, r : Region) -> Array[Int32] {
  let found : Map[Int32, Bool] = Map([])
  for
    x in ((r.bounds.left - 0.003) / 2.0).floor().to_int()..<=((
      r.bounds.right + 0.003
    ) /
    2.0)
    .floor()
    .to_int() {
    for
      y in ((r.bounds.top - 0.003) / 2.0).floor().to_int()..<=((
        r.bounds.bottom + 0.003
      ) /
      2.0)
      .floor()
      .to_int() {
      for id in self.cells.get("\{r.layer}:\{x}:\{y}").unwrap_or([]) {
        found[id] = true
      }
    }
  }
  let result = found.keys().collect()
  result.sort()
  result
}

///|
fn point_segment_distance(p : Point, a : Point, b : Point) -> Double {
  let d = squared(a, b)
  let t = if d < 1.0e-20 {
    0.0
  } else {
    (((p.x - a.x) * (b.x - a.x) + (p.y - a.y) * (b.y - a.y)) / d).clamp(
      min=0.0,
      max=1.0,
    )
  }
  squared(p, { x: a.x + t * (b.x - a.x), y: a.y + t * (b.y - a.y), }).sqrt()
}

///|
fn near(a : Region, b : Region, work : Work) -> Bool raise InvestigationError {
  let threshold = a.error + b.error + 0.000002
  if !overlaps(a.bounds, b.bounds, threshold) {
    return false
  }
  let (small, large) = if a.edges.length() <= b.edges.length() {
    (a, b)
  } else {
    (b, a)
  }
  for (a, b) in small.edges {
    for j in large.near_edges(a, b, threshold) {
      let (c, d) = large.edges[j]
      if !edge_boxes(a, b, c, d, threshold) {
        continue
      }
      work.tick()
      if point_segment_distance(a, c, d)
        .min(point_segment_distance(b, c, d))
        .min(point_segment_distance(c, a, b))
        .min(point_segment_distance(d, a, b)) <=
        threshold {
        return true
      }
    }
  }
  false
}

///|
/// Analyze actual saved copper overlap. Labels select the investigation but do
/// not create edges. Different layers join only through modeled plated barrels.
/// Unsupported geometry or sub-resolution contacts prevent a definitive open.
pub fn Copper::continuity(
  self : Copper,
  name : String,
) -> Json raise InvestigationError {
  self.scan_contacts(name, None)
}

///|
fn Copper::scan_contacts(
  self : Copper,
  name : String,
  paths : ContactGraph?,
  report_limit~ : Int32 = 1000,
) -> Json raise InvestigationError {
  if !self.board.all_nets().contains(name) {
    raise Invalid("Unknown named net: \{name}")
  }
  let regions = self.regions
  let parents = Array::makei(regions.length(), i => i)
  let active : Map[Int32, Bool] = Map([])
  let selected = []
  let queue = []
  let barrels : Map[String, Array[Int32]] = Map([])
  for i in 0..<regions.length() {
    let r = regions[i]
    if r.net == Some(name) {
      selected.push(i)
      queue.push(i)
      active[i] = true
    }
    if !r.barrel.is_empty() {
      if !barrels.contains(r.barrel) {
        barrels[r.barrel] = []
      }
      barrels[r.barrel].push(i)
    }
  }
  let work = Work::{ operations: 0, }
  let tested : Map[(Int32, Int32), Bool] = Map([])
  let edges : Array[Json] = []
  let mut contacts = 0
  let ambiguous : Array[(Int32, Int32, Json)] = []
  let mut near_overflow = false
  let shorts : Array[Json] = []
  let mut position = 0
  while position < queue.length() {
    let i = queue[position]
    position += 1
    let a = regions[i]
    let candidates = self.candidates(a)
    if !a.barrel.is_empty() {
      candidates.append(barrels[a.barrel])
    }
    for j in candidates {
      if i == j {
        continue
      }
      let key = (i.min(j), i.max(j))
      if tested.contains(key) {
        continue
      }
      tested[key] = true
      let b = regions[j]
      let vertical = !a.barrel.is_empty() &&
        a.barrel == b.barrel &&
        a.layer != b.layer
      if !vertical &&
        (
          a.layer != b.layer ||
          !overlaps(a.bounds, b.bounds, a.error + b.error + 0.000002)
        ) {
        continue
      }
      let witness = if vertical {
        Some(a.polygon[0])
      } else {
        contact(a, b, work)
      }
      if witness is Some(w) {
        let joining = join(parents, i, j)
        let link : Contact = {
          a: i,
          b: j,
          witness: if vertical {
            None
          } else {
            Some(w)
          },
        }
        // Keep each real joining edge, plus bounded shortcuts. A compressed
        // union-find parent is not necessarily a physical neighbor.
        if paths is Some(g) && (joining || contacts < 1000) {
          g.add(link)
        }
        contacts += 1
        if !active.contains(j) {
          active[j] = true
          queue.push(j)
        }
        if edges.length() < report_limit {
          edges.push(link.describe(regions))
        }
        if a.net is Some(an) &&
          b.net is Some(bn) &&
          an != bn &&
          shorts.length() < 100 {
          shorts.push({
            "a": region_json(a, i),
            "b": region_json(b, j),
            "witness_mm": [w.x, w.y],
          })
        }
      } else if near(a, b, work) {
        if ambiguous.length() < 1000 {
          ambiguous.push(
            (
              i,
              j,
              {
                "a": region_json(a, i),
                "b": region_json(b, j),
                "reason": "separation within conservative curve/drill approximation envelope",
              },
            ),
          )
        } else {
          near_overflow = true
        }
      }
    }
  }
  let groups : Map[Int32, Array[Int32]] = Map([])
  for i in selected {
    let r = root(parents, i)
    if !groups.contains(r) {
      groups[r] = []
    }
    groups[r].push(i)
  }
  let islands : Array[Json] = []
  let roots = groups.keys().collect()
  roots.sort()
  for r in roots {
    let ids = groups[r]
    let members : Map[String, Bool] = Map([])
    let owners : Map[String, Bool] = Map([])
    for i in ids {
      if !regions[i].reference.is_empty() {
        members["\{regions[i].reference}:\{regions[i].pin}"] = true
      }
    }
    for i in ids {
      if !regions[i].reference.is_empty() {
        owners[regions[i].owner] = true
      }
    }
    let names = members.keys().collect()
    names.sort()
    islands.push({
      "island": r,
      "regions": ids.length(),
      "pads": names,
      "pad_owners": owners.keys().collect(),
    })
  }
  let relevant_issues = self.issues.filter(i => {
    i.net == Some(name) || i.net is None
  })
  let unresolved_near = ambiguous
    .filter(pair => root(parents, pair.0) != root(parents, pair.1))
    .map(pair => pair.2)
  let status = if !shorts.is_empty() {
    "short_detected"
  } else if !relevant_issues.is_empty() ||
    !unresolved_near.is_empty() ||
    near_overflow {
    "indeterminate"
  } else if groups.length() == 1 {
    "connected"
  } else if groups.is_empty() {
    "no_copper"
  } else {
    "disconnected"
  }
  self.board.envelope({
    "kind": "continuity",
    "net": name,
    "status": status,
    "scope": "saved source copper geometry; not a measurement of the manufactured board",
    "islands": islands,
    "island_count": islands.length(),
    "selected_regions": selected.length(),
    "visited_regions": queue.length(),
    "tested_pairs": tested.length(),
    "geometry_comparisons": work.operations,
    "edges": edges,
    "edge_records_truncated": contacts > edges.length(),
    "contact_count": contacts,
    "shorts": shorts,
    "ambiguous_contacts": unresolved_near,
    "near_pairs_already_connected": ambiguous.length() -
    unresolved_near.length(),
    "near_records_overflow": near_overflow,
    "unsupported": relevant_issues.map(GeometryIssue::json),
    "total_geometry_issues": self.issues.length(),
    "curve_chord_error_mm": 0.0005,
    "gap_envelope_mm": 0.002002,
    "method": "conservative polygon intersection; holes and saved fills; spatial broad phase; plated barrels; union-find",
    "qualifications": [
      "No label-only edges", "Stored zone fills may be stale; no refill is performed",
      "Source CAD import fidelity and manufacturing tolerances unverified", "No conduction through components or internal SOM assumed",
    ],
  })
}
