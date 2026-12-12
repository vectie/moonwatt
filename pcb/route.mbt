///|
/// BFS over retained contact witnesses. Neither pad numbers nor net names
/// supply edges. A missing witness cannot prove an open circuit.
fn Copper::walk(
  self : Copper,
  analysis : Json,
  diagram : Json,
  start : Int32,
  finish : Int32,
) -> Json raise InvestigationError {
  let result = property(analysis, "result")
  let nodes = array_property(property(diagram, "result"), "nodes")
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
  let graph : Map[Int32, Array[(Int32, Json)]] = Map([])
  for edge in array_property(result, "edges") {
    let a = number_property(property(edge, "a"), "id").to_int()
    let b = number_property(property(edge, "b"), "id").to_int()
    graph.get_or_init(a, () => []).push((b, edge))
    graph.get_or_init(b, () => []).push((a, edge))
  }
  let queue = self.objects.regions.get(first).unwrap_or([]).copy()
  let parent : Map[Int32, (Int32, Json)] = Map([])
  for id in queue {
    parent[id] = (-1, @json.null)
  }
  let mut cursor = 0
  while cursor < queue.length() {
    let current = queue[cursor]
    cursor += 1
    if self.regions[current].span.start == last {
      let steps : Array[Json] = []
      let marks : Array[Point?] = []
      let colors : Map[Int32, String] = Map([])
      let mut i = current
      while i >= 0 {
        let (prev, edge) = parent[i]
        let r = self.regions[i]
        steps.push({ "region": region_json(r, i), "contact": edge })
        colors[i] = if r.layer == "F.Cu" {
          "#ffc166"
        } else if r.layer == "B.Cu" {
          "#67deff"
        } else {
          "#d8a5ff"
        }
        if prev < 0 || i == current {
          marks.push(self.objects.by_offset[r.span.start].anchor())
        }
        i = prev
      }
      steps.rev_in_place()
      marks.rev_in_place()
      return {
        "endpoints": endpoints,
        "steps": steps,
        "svg": self.detail_svg(marks, colors, frame_path=true),
      }
    }
    for (other, edge) in graph.get(current).unwrap_or([]) {
      if !parent.contains(other) {
        parent[other] = (current, edge)
        queue.push(other)
      }
    }
  }
  {
    "endpoints": endpoints,
    "reason": if property(result, "edge_records_truncated") ==
      Json::boolean(true) {
      "Contact report limit reached. No path in retained witnesses."
    } else {
      "No witnessed path. Check disconnected islands or omitted geometry."
    },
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
