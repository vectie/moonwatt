///|
/// The display and downloadable copper must have identical source bounds.
/// Only geometry parsed from the source can extend the view beyond the pads.
fn Copper::drawing_frame(self : Copper) -> (Bounds, String) {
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
  let d = StringBuilder()
  for n in self.board.root.children {
    if n.atom is Some(_) ||
      !n.tag().has_prefix("gr_") ||
      n.value("layer") != "Edge.Cuts" {
      continue
    }
    // Unreadable artwork is never closed by inventing a straight edge.
    let shape = outline_path(n, bounds) catch { _ => "" }
    d.write_string(shape)
  }
  (bounds, d.to_string())
}

///|
fn outline_path(n : Node, bounds : Bounds) -> String raise InvestigationError {
  fn at(key : String) -> Point raise InvestigationError {
    let p = node_point(n.required(key))
    bounds.add(p.x, p.y)
    p
  }
  if n.tag() == "gr_poly" {
    let d = StringBuilder()
    for i, p in points_of(n) {
      bounds.add(p.x, p.y)
      d.write_string("\{if i==0 {"M"}else{"L"}}\{p.x} \{p.y}")
    }
    return d.to_string() + "Z"
  }
  if n.tag() == "gr_circle" {
    let c = at("center")
    let b = at("end")
    let r = distance(c.x - b.x, c.y - b.y)
    bounds.add(c.x - r, c.y - r)
    bounds.add(c.x + r, c.y + r)
    return "M\{c.x-r} \{c.y}a\{r} \{r} 0 1 0 \{2.0*r} 0a\{r} \{r} 0 1 0 \{-2.0*r} 0"
  }
  let a = at("start")
  let b = at("end")
  let first = "M\{a.x} \{a.y}"
  match n.tag() {
    "gr_line" => first + "L\{b.x} \{b.y}"
    "gr_rect" => first + "H\{b.x}V\{b.y}H\{a.x}Z"
    "gr_arc" => {
      let mid = at("mid")
      let center = arc_center(a, mid, b)
      let r = distance(center.x - a.x, center.y - a.y)
      let sweep = cross(a, mid, b) > 0
      let major = (cross(a, b, center) > 0) != sweep
      first +
      "A\{r} \{r} 0 \{if major {1}else{0}} \{if sweep{1}else{0}} \{b.x} \{b.y}"
    }
    _ => ""
  }
}

///|
/// Muted display-only artwork in integer micrometres. Exports and contact
/// detection always use the original, unrounded regions. One path per
/// polygon keeps drill voids local even where multiple regions overlap.
pub fn Copper::backdrop(
  self : Copper,
  layer : String,
) -> String raise InvestigationError {
  if layer != "All" && !self.layers.contains(layer) {
    raise Invalid("Unknown copper layer")
  }
  if self.regions.is_empty() {
    return ""
  }
  let (b, edge) = self.drawing_frame()
  let result = StringBuilder()
  result.write_string(
    "<svg class=\"mw-context\" aria-hidden=\"true\" viewBox=\"\{b.left-3} \{b.top-3} \{b.right-b.left+6} \{b.bottom-b.top+6}\"><path fill=\"none\" stroke=\"#6287aa\" stroke-width=\"0.18\" d=\"\{edge}\"/><g transform=\"scale(.001)\" fill-rule=\"evenodd\" fill=\"#38556f\">",
  )
  let seen : Map[Int32, Bool] = Map([])
  // Render poured planes below fine tracks on the combined stack.
  for fills in [true, false] {
    for r in self.regions {
      if (r.kind == "filled_polygon") != fills {
        continue
      }
      if layer != "All" && layer != r.layer {
        continue
      }
      if r.kind == "via" {
        if seen.contains(r.span.start) {
          continue
        }
        seen[r.span.start] = true
      }
      result.write_string(
        if r.kind == "filled_polygon" {
          "<path fill=\"#1e354d\" d=\""
        } else {
          "<path d=\""
        },
      )
      for contour in [r.polygon] + r.holes {
        result.write_string("M")
        for p in contour {
          result.write_string(
            "\{(p.x*1000).round().to_int()} \{(p.y*1000).round().to_int()} ",
          )
        }
        result.write_string("Z")
      }
      result.write_string("\"/>")
    }
  }
  result.write_string("</g></svg>")
  result.to_string()
}
