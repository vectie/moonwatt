///|
/// Evaluate a reversible prediction on an isolated copy of a UART design.
/// The original board and its source-bound offsets stay unchanged.
pub fn Copper::uart_experiment(
  self : Copper,
  change : String,
) -> Json raise InvestigationError {
  let name = "UART6--UART9--TX"
  // Compatibility for old lesson and CLI calls without an explicit step.
  if change == "bridge" {
    return self.experiment(name, change, -1)
  }
  let candidates = self.board.copper.filter(pair => {
    pair.0.tag() == change && self.board.net_name(pair.0) == Some(name)
  })
  guard !candidates.is_empty() else {
    raise Invalid("No such source region on TX")
  }
  self.experiment(
    name,
    change,
    candidates[candidates.length() / 2].0.span.start,
  )
}

///|
/// Remove one exact track or via on the named net from a disposable source
/// copy. For the legacy P26 bridge the offset is -1. No supplied source text
/// or historical edit is executed.
pub fn Copper::experiment(
  self : Copper,
  name : String,
  change : String,
  offset : Int32,
) -> Json raise InvestigationError {
  self.run_edit(name, change, offset, None)
}

///|
/// Recompute a selected pair and the whole net separately. The workspace
/// retains the original contact graph and never adopts the edited copy.
pub fn NetWorkspace::experiment(
  self : NetWorkspace,
  name : String,
  change : String,
  offset : Int32,
  start : Int32,
  finish : Int32,
) -> Json raise InvestigationError {
  let p = self.ready(name)
  let before = self.copper.walk(p.paths, p.sketch, start, finish, draw=false)
  guard start >= 0 &&
    finish >= 0 &&
    before is { "steps": Array(steps), .. } &&
    (
      change == "bridge" ||
      steps.any(s => {
        s
        is {
          "region": { "evidence": { "start_utf16": Number(n, ..), .. }, .. },
          ..
        } &&
        n == offset.to_double()
      })
    ) else {
    raise Invalid("Choose a witnessed route and an edit on that path.")
  }
  self.copper.run_edit(name, change, offset, Some((p, before, start, finish)))
}

///|
fn Copper::run_edit(
  self : Copper,
  name : String,
  change : String,
  offset : Int32,
  selection : (PreparedNet, Json, Int32, Int32)?,
) -> Json raise InvestigationError {
  let source = self.board.text
  let mut edit : Json = @json.null
  let modified = if change == "bridge" {
    guard name == "UART6--UART9--TX" && offset == -1 else {
      raise Invalid("The bridge lesson requires the ELF UART TX route")
    }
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
    guard self.objects.by_offset.get(offset) is Some(obj) &&
      obj.parent is None &&
      obj.node.tag() == change &&
      self.board.net_name(obj.node) == Some(name) else {
      raise Invalid("Choose a matching track or via at the exact source offset")
    }
    let span = obj.node.span
    edit = { "removed": span.json() }
    // Preserve the UTF-16 offsets and lines of every surviving object.
    // The v2 whole-net solver keeps its original byte deletion and digest.
    let gap = StringBuilder()
    if selection is Some(_) {
      for i in span.start..<span.end {
        gap.write_char(
          match source[i] {
            '\n' => '\n'
            '\r' => '\r'
            _ => ' '
          },
        )
      }
    }
    source[:span.start].to_owned() +
    gap.to_string() +
    source[span.end:].to_owned()
  }
  let copy = Copper::new(Board::parse(modified, path="isolated lesson"))
  let (baseline, check, pair, route) = match selection {
    None =>
      (self.continuity(name), copy.continuity(name), @json.null, @json.null)
    Some((p, before, start, finish)) => {
      let next = copy.prepare(name)
      let after = copy.walk(next.paths, next.sketch, start, finish)
      (
        p.report,
        next.report,
        p.pair_result(before, after, next.report, start, finish),
        after,
      )
    }
  }
  self.board.envelope({
    "kind": "experiment",
    "net": name,
    "offset": offset,
    "change": change,
    "edit": edit,
    "labels_unchanged": true,
    "before": property(property(baseline, "result"), "status"),
    "after": property(property(check, "result"), "status"),
    "pair": pair,
    "route": route,
    "copy": check,
  })
}

///|
fn PreparedNet::pair_result(
  p : PreparedNet,
  before : Json,
  after : Json,
  check : Json,
  start : Int32,
  finish : Int32,
) -> Json raise InvestigationError {
  let whole = string_field(property(check, "result"), "status")
  let status = if after is { "steps": Array(_), .. } {
    "connected"
  } else if whole == "disconnected" && after is { "endpoints": _, .. } {
    "disconnected"
  } else {
    "indeterminate"
  }
  let reached = match after {
    { "reachable": Array(a), .. } => a
    _ => []
  }
  let previous = property(before, "reachable")
  guard previous is Array(old) &&
    p.sketch is { "result": { "nodes": Array(nodes), .. }, .. } else {
    raise Invalid("Route has no land index")
  }
  let lost : Array[Json] = []
  let ends : Array[Json] = []
  for node in nodes {
    let id = property(node, "offset")
    if id == Json::number(start.to_double()) ||
      id == Json::number(finish.to_double()) {
      ends.push(node)
    }
    if old.contains(id) && !reached.contains(id) {
      lost.push(node)
    }
  }
  {
    "before": "connected",
    "after": status,
    "ends": ends,
    "no_longer_reached": lost,
    "reached": reached.length(),
    "previously_reached": old.length(),
  }
}
