///|
priv struct Contact {
  a : Int32
  b : Int32
  witness : Point?
}

///|
fn Contact::describe(self : Contact, regions : Array[Region]) -> Json {
  let a = regions[self.a]
  {
    "a": region_json(a, self.a),
    "b": region_json(regions[self.b], self.b),
    "basis": if self.witness is None {
      "plated_barrel"
    } else {
      "copper_geometry_overlap"
    },
    "witness_mm": nullable(self.witness.map(p => [p.x, p.y])),
    "barrel_id": a.barrel,
  }
}

///|
priv struct ContactGraph {
  links : Map[Int32, Array[Contact]]
}

///|
fn ContactGraph::new() -> ContactGraph {
  { links: Map([]), }
}

///|
fn ContactGraph::add(self : ContactGraph, edge : Contact) -> Unit {
  self.links.get_or_init(edge.a, () => []).push(edge)
  self.links.get_or_init(edge.b, () => []).push(edge)
}

///|
/// Multi-source BFS. A land may have several disjoint fragments. Seed all
/// starting fragments but never join fragments via a shared pad label.
fn Copper::walk(
  self : Copper,
  graph : ContactGraph,
  diagram : Json,
  start : Int32,
  finish : Int32,
  draw~ : Bool = true,
) -> Json raise InvestigationError {
  guard diagram is { "result": { "nodes": Array(nodes), .. }, .. } else {
    raise Invalid("Missing modeled lands")
  }
  let candidates = nodes.map(n => number_property(n, "offset").to_int())
  if candidates.length() < 2 {
    return { "reason": "Need two modeled lands." }
  }
  let first = if start >= 0 { start } else { candidates[0] }
  let last = if finish >= 0 {
    finish
  } else {
    candidates.iter().filter(x => x != first).next().unwrap_or(-1)
  }
  if !candidates.contains(first) || !candidates.contains(last) || first == last {
    return { "reason": "Choose two different lands on this net." }
  }
  let endpoints : Json = { "start": first, "end": last }
  let queue = self.objects.regions.get(first).unwrap_or([]).copy()
  let parent : Map[Int32, (Int32, Contact?)] = Map([])
  for id in queue {
    parent[id] = (-1, None)
  }
  let mut cursor = 0
  let mut end_id = -1
  let reached : Map[Int32, Bool] = Map([])
  while cursor < queue.length() {
    let current = queue[cursor]
    cursor += 1
    let offset = self.regions[current].span.start
    reached[offset] = true
    if end_id < 0 && offset == last {
      end_id = current
    }
    for edge in graph.links.get(current).unwrap_or([]) {
      let other = if edge.a == current { edge.b } else { edge.a }
      if !parent.contains(other) {
        parent[other] = (current, Some(edge))
        queue.push(other)
      }
    }
  }
  let reachable = candidates.filter(n => reached.contains(n))
  if end_id < 0 {
    return {
      "endpoints": endpoints,
      "reachable": reachable,
      "reason": "No witnessed path. Check disconnected islands or omitted geometry.",
    }
  }
  let steps : Array[Json] = []
  let marks : Array[Point?] = []
  let colors : Map[Int32, String] = Map([])
  let mut i = end_id
  while i >= 0 {
    let (prev, edge) = parent[i]
    let r = self.regions[i]
    steps.push({
      "region": region_json(r, i),
      "contact": edge.map(e => e.describe(self.regions)).unwrap_or(@json.null),
    })
    colors[i] = if r.layer == "F.Cu" {
      "#ffc166"
    } else if r.layer == "B.Cu" {
      "#67deff"
    } else {
      "#d8a5ff"
    }
    if prev < 0 || i == end_id {
      marks.push(self.objects.by_offset[r.span.start].anchor())
    }
    i = prev
  }
  steps.rev_in_place()
  marks.rev_in_place()
  {
    "endpoints": endpoints,
    "reachable": reachable,
    "steps": steps,
    "svg": if draw {
      self.detail_svg(marks, colors, frame_path=true)
    } else {
      ""
    },
  }
}
