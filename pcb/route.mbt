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
    "svg": self.detail_svg(marks, colors, frame_path=true),
  }
}

///|
/// Evaluate a reversible prediction on an isolated copy of a UART design.
/// The original board and its source-bound offsets stay unchanged.
pub fn Copper::uart_experiment(
  self : Copper,
  change : String,
) -> Json raise InvestigationError {
  let name = "UART6--UART9--TX"
  let source = self.board.text
  let baseline = self.continuity(name)
  let mut edit : Json = @json.null
  let modified = if change == "bridge" {
    let points : Array[Point] = []
    for (pin, net) in [("8", name), ("10", "UART6--UART9--RX")] {
      let matches = self.objects.by_offset
        .values()
        .filter(obj => {
          obj.parent.map(refdes) == Some("P26") &&
          obj.node.tag() == "pad" &&
          obj.node.word(1) == pin
        })
        .collect()
      guard matches is [obj] &&
        self.board.net_name(obj.node) == Some(net) &&
        obj.anchor() is Some(point) else {
        raise Invalid("Requires unique P26 TX and RX header lands")
      }
      points.push(point)
    }
    let a = points[0]
    let b = points[1]
    let segment = "(segment (start \{a.x} \{a.y}) (end \{b.x} \{b.y}) (width 0.2) (layer \"F.Cu\") (net \"UART6--UART9--TX\"))"
    edit = { "added": segment }
    let end = self.board.root.span.end - 1
    source[:end].to_owned() + segment + source[end:].to_owned()
  } else {
    if change != "segment" && change != "via" {
      raise Invalid("Choose segment, via or bridge")
    }
    let candidates = self.board.copper.filter(pair => {
      pair.0.tag() == change && self.board.net_name(pair.0) == Some(name)
    })
    if candidates.is_empty() {
      raise Invalid("No such source region on TX")
    }
    let span = candidates[candidates.length() / 2].0.span
    edit = { "removed": span.json() }
    source[:span.start].to_owned() + source[span.end:].to_owned()
  }
  let copy = Copper::new(Board::parse(modified, path="isolated lesson"))
  let check = copy.continuity(name)
  self.board.envelope({
    "kind": "experiment",
    "change": change,
    "edit": edit,
    "labels_unchanged": true,
    "before": property(property(baseline, "result"), "status"),
    "after": property(property(check, "result"), "status"),
    "copy": check,
  })
}
