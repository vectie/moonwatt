///|
/// Draw the analyzed copper polygons, including drill holes and stored fills.
/// A single-layer view never shows an implicit connection to another layer.
pub fn Copper::view_svg(
  self : Copper,
  name : String,
  layer : String,
) -> String raise InvestigationError {
  self.copper_drawing(name, layer, false)
}

///|
/// The overview uses exact pad anchors with enlarged selection markers.
/// Full export retains every saved polygon, drill void and original label.
fn Copper::copper_drawing(
  self : Copper,
  name : String,
  layer : String,
  overview : Bool,
) -> String raise InvestigationError {
  if !self.board.all_nets().contains(name) {
    raise Invalid("Unknown net")
  }
  if layer != "All" && !self.layers.contains(layer) {
    raise Invalid("Unknown copper layer")
  }
  if self.regions.is_empty() {
    return "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 600 200\" role=\"img\" aria-label=\"No modeled copper\"><text x=\"20\" y=\"80\" fill=\"#ffffff\" font-size=\"18\">No modeled copper. Inspect geometry coverage.</text></svg>"
  }
  let bounds = Bounds::{
    left: 1.0e15,
    right: -1.0e15,
    top: 1.0e15,
    bottom: -1.0e15,
  }
  for r in self.regions {
    bounds.add(r.bounds.left, r.bounds.top)
    bounds.add(r.bounds.right, r.bounds.bottom)
  }
  let background = StringBuilder()
  let selected = StringBuilder()
  let labels = StringBuilder()
  let seen : Map[String, Bool] = Map([])
  for r in self.regions {
    if layer != "All" && r.layer != layer {
      continue
    }
    if overview &&
      (r.net != Some(name) || r.kind != "pad" || seen.contains(r.owner)) {
      continue
    }
    if r.net != Some(name) {
      if r.kind == "pad" && !seen.contains(r.owner) {
        seen[r.owner] = true
        let p = r.polygon[0]
        background.write_string(
          "<circle cx=\"\{p.x}\" cy=\"\{p.y}\" r=\"0.1\" fill=\"#698c7c\"/>",
        )
      }
      continue
    }
    let color = if r.layer == "F.Cu" {
      "#ffb35c"
    } else if r.layer == "B.Cu" {
      "#62cfff"
    } else {
      "#d8a5ff"
    }
    if overview {
      guard self.objects.by_offset.get(r.span.start) is Some(obj) &&
        obj.anchor() is Some(p) else {
        continue
      }
      seen[r.owner] = true
      selected.write_string(
        "<circle cx=\"\{p.x}\" cy=\"\{p.y}\" r=\"0.56\" fill=\"\{color}\" data-pcb-offset=\"\{r.span.start}\" data-pcb-layer=\"\{xml(r.layer)}\"><title>\{xml(r.reference)}:\{xml(r.pin)} · L\{r.span.line}</title></circle>",
      )
      continue
    }
    selected.write_string(r.path(color))
    if !r.reference.is_empty() && !seen.contains(r.owner) {
      seen[r.owner] = true
      labels.write_string(
        "<text x=\"\{r.bounds.left}\" y=\"\{r.bounds.top-0.35}\" font-size=\"0.85\" fill=\"#fff2b1\" stroke=\"#10241e\" stroke-width=\"0.14\" paint-order=\"stroke\">\{xml(r.reference)}:\{xml(r.pin)}</text>",
      )
    }
  }
  let w = bounds.right - bounds.left + 6.0
  let h = bounds.bottom - bounds.top + 6.0
  let title = if overview { "land centers" } else { "copper" }
  "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"\{bounds.left-3.0} \{bounds.top-3.0} \{w} \{h}\" role=\"img\" aria-label=\"\{xml(name)} \{title} on \{xml(layer)}\"><desc>Source SHA-256 \{self.board.sha256}; conservative saved-copper geometry, not a measurement of manufactured hardware.</desc><rect x=\"\{bounds.left-3.0}\" y=\"\{bounds.top-3.0}\" width=\"\{w}\" height=\"\{h}\" fill=\"#10241e\"/>\{background.to_string()}\{selected.to_string()}<g font-family=\"ui-monospace,monospace\">\{labels.to_string()}</g></svg>"
}
