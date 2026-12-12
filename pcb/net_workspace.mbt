///|
/// A workspace is bound to one immutable board. Keep only the current
/// contact graph. Changing layer or endpoints does not change connectivity.
pub struct NetWorkspace {
  priv copper : Copper
  priv islands : IslandMap
  priv mut current : PreparedNet?
  priv mut scans : Int32
}

///|
priv struct PreparedNet {
  net : String
  paths : ContactGraph
  report : Json
  sketch : Json
}

///|
/// Start an independent, single-net cache. Use a new one for an edited copy.
pub fn Copper::workspace(self : Copper) -> NetWorkspace {
  { copper: self, islands: IslandMap::new(), current: None, scans: 0, }
}

///|
fn Copper::prepare(
  self : Copper,
  net : String,
) -> PreparedNet raise InvestigationError {
  let paths = ContactGraph::new()
  let report = self.scan_contacts(net, Some(paths))
  {
    net,
    paths,
    report,
    sketch: self.schematic_from(net, report, defer_large=true),
  }
}

///|
fn NetWorkspace::ready(
  self : NetWorkspace,
  net : String,
) -> PreparedNet raise InvestigationError {
  if self.current is Some(p) && p.net == net {
    return p
  }
  let p = self.copper.prepare(net)
  self.islands.index(net, p.report)
  self.scans += 1
  self.current = Some(p)
  p
}

///|
/// Return a fresh route. Omit the drawing and report only when the caller
/// already displays those results from this same board, net and layer.
/// For large nets the caller can request just the path witnesses, then
/// request the full route context from the same graph when needed.
pub fn NetWorkspace::select(
  self : NetWorkspace,
  net : String,
  layer : String,
  start~ : Int32 = -1,
  finish~ : Int32 = -1,
  retain_report~ : Bool = false,
  retain_drawing~ : Bool = false,
  defer_large~ : Bool = true,
  defer_route~ : Bool = false,
  defer_board~ : Bool = false,
) -> Json raise InvestigationError {
  let p = self.ready(net)
  let deferred = p.sketch is { "result": { "svg": "", .. }, .. }
  let route = self.copper.walk(
    p.paths,
    p.sketch,
    start,
    finish,
    draw=!(defer_route && deferred),
  )
  let sketch = if retain_report {
    @json.null
  } else if defer_large {
    p.sketch
  } else {
    self.diagram(net)
  }
  let overview = defer_board && deferred && !retain_drawing
  let response : Json = {
    "source_sha256": self.copper.board.sha256,
    "scans": self.scans,
    "report": if retain_report {
      @json.null
    } else {
      p.report
    },
    "schematic": sketch,
    "svg": if retain_drawing || overview {
      @json.null
    } else {
      self.copper.view_svg(net, layer)
    },
    "route": route,
  }
  if overview && response is Object(fields) {
    fields["overview"] = Json::string(
      self.copper.copper_drawing(net, layer, true),
    )
  }
  response
}

///|
/// Materialize a deferred external-pin diagram without another copper scan.
pub fn NetWorkspace::diagram(
  self : NetWorkspace,
  net : String,
) -> Json raise InvestigationError {
  let p = self.ready(net)
  if string_field(property(p.sketch, "result"), "svg") != "" {
    return p.sketch
  }
  self.copper.schematic_from(net, p.report)
}
