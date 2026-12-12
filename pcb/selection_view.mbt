///|
fn Region::path(r : Region, color : String) -> String {
  let d = StringBuilder()
  for contour in [r.polygon] + r.holes {
    for i, p in contour {
      d.write_string("\{if i==0 {"M"} else {"L"}} \{p.x} \{p.y} ")
    }
    d.write_string("Z ")
  }
  let pick = if r.kind == "pad" {
    " data-pcb-reference=\"\{xml(r.reference)}\" data-pcb-pin=\"\{xml(r.pin)}\" data-pcb-offset=\"\{r.span.start}\" data-pcb-layer=\"\{xml(r.layer)}\" data-pcb-net=\"\{xml(r.net.unwrap_or(""))}\""
  } else {
    " data-pcb-offset=\"\{r.span.start}\" data-pcb-layer=\"\{xml(r.layer)}\""
  }
  let label = if r.reference == "" { r.kind } else { "\{r.reference}:\{r.pin}" }
  "<path d=\"\{d.to_string()}\" fill=\"\{color}\" fill-rule=\"evenodd\"\{pick}><title>\{xml(label)} · \{xml(r.layer)} · source line \{r.span.line}</title></path>"
}

///|
fn Copper::detail_svg(
  self : Copper,
  marks : Array[Point?],
  colors : Map[Int32, String],
  frame_path~ : Bool = false,
  markers~ : Bool = true,
  context_fills~ : Bool = false,
  visible_layers~ : Array[String] = [],
  masks~ : Array[Array[Point]] = [],
) -> String {
  let points = marks.filter_map(p => p)
  for mask in masks {
    points.append(mask)
  }
  if frame_path {
    for id in colors.keys() {
      let b = self.regions[id].bounds
      points.push({ x: b.left, y: b.top, })
      points.push({ x: b.right, y: b.bottom, })
    }
  }
  if points.is_empty() {
    return ""
  }
  let rect = box(points)
  let w = (rect.right - rect.left + 4)
    .max((rect.bottom - rect.top + 4) * 1.65)
    .max(7.5)
  let h = w / 1.65
  let x = (rect.left + rect.right - w) / 2
  let y = (rect.top + rect.bottom - h) / 2
  let window : Box = { left: x, top: y, right: x + w, bottom: y + h, }
  let result = StringBuilder()
  result.write_string(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"\{x} \{y} \{w} \{h}\" role=\"img\" aria-label=\"Selected source objects and nearby copper\"><rect x=\"\{x}\" y=\"\{y}\" width=\"\{w}\" height=\"\{h}\" fill=\"#10241e\"/>",
  )
  // Draw only local context. Large planes would hide the features beneath.
  let mut budget = 24000
  for i, r in self.regions {
    if colors.contains(i) ||
      !overlaps(window, r.bounds, 0) ||
      (!visible_layers.is_empty() && !visible_layers.contains(r.layer)) ||
      (r.kind == "filled_polygon" && !context_fills) ||
      r.polygon.length() > budget {
      continue
    }
    budget -= r.polygon.length()
    result.write_string(r.path("#315348"))
  }
  for i, color in colors {
    let r = self.regions[i]
    if overlaps(window, r.bounds, 0) {
      result.write_string("<g opacity=\"0.78\">\{r.path(color)}</g>")
    }
  }
  for mask in masks {
    let vertices = mask.map(p => "\{p.x},\{p.y}").join(" ")
    result.write_string(
      "<polygon points=\"\{vertices}\" fill=\"#f592dc\" fill-opacity=\"0.4\" stroke=\"#ffb4ed\" stroke-width=\"0.025\" pointer-events=\"none\"><title>Source mask polygon</title></polygon>",
    )
  }
  let u = w / 100.0
  for i, p in marks {
    if !markers {
      break
    }
    guard p is Some(p) else { continue }
    let color = if i == 0 { "#ffc166" } else { "#67deff" }
    let dx = if i == 0 { -7.0 * u } else { 7.0 * u }
    result.write_string(
      "<g pointer-events=\"none\" stroke=\"\{color}\" stroke-width=\"\{u*0.33}\"><circle cx=\"\{p.x}\" cy=\"\{p.y}\" r=\"\{u*1.3}\" fill=\"#10241e\"/><path d=\"M \{p.x} \{p.y} l \{dx} \{-u*7}\"/><circle cx=\"\{p.x+dx}\" cy=\"\{p.y-u*7}\" r=\"\{u*2.4}\" fill=\"#10241e\"/><text x=\"\{p.x+dx}\" y=\"\{p.y-u*6.1}\" font-family=\"monospace\" text-anchor=\"middle\" stroke=\"none\" fill=\"\{color}\" font-size=\"\{u*3}\">\{i+1}</text></g>",
    )
  }
  result.write_string("</svg>")
  result.to_string()
}
