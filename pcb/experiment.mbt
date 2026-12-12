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
    source[:span.start].to_owned() + source[span.end:].to_owned()
  }
  let baseline = self.continuity(name)
  let copy = Copper::new(Board::parse(modified, path="isolated lesson"))
  let check = copy.continuity(name)
  self.board.envelope({
    "kind": "experiment",
    "net": name,
    "offset": offset,
    "change": change,
    "edit": edit,
    "labels_unchanged": true,
    "before": property(property(baseline, "result"), "status"),
    "after": property(property(check, "result"), "status"),
    "copy": check,
  })
}
