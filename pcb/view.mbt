///|
fn xml(text : String) -> String {
  text
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
  .replace_all(old="\"", new="&quot;")
}

///|
fn mm(nm : Int64) -> Double {
  nm.to_double() / 1000000.0
}

///|
priv struct Bounds {
  mut left : Double
  mut right : Double
  mut top : Double
  mut bottom : Double
}

///|
fn Bounds::add(self : Bounds, x : Double, y : Double) -> Unit {
  self.left = self.left.min(x)
  self.right = self.right.max(x)
  self.top = self.top.min(y)
  self.bottom = self.bottom.max(y)
}

///|
/// Draw source track segments, vias, Edge.Cuts lines and pad anchors. The view
/// superimposes copper layers; it does not manufacture routes between net members.
/// Curved tracks, zone fills, copper graphics and actual pad shapes are explicitly
/// omitted. Use `net` and `evidence` to inspect those declarations.
pub fn Board::net_svg(
  self : Board,
  name : String,
) -> String raise InvestigationError {
  if name.is_empty() || !self.all_nets().contains(name) {
    raise Invalid("Unknown named net: \{name}")
  }
  let bounds = Bounds::{
    left: 1.0e15,
    right: -1.0e15,
    top: 1.0e15,
    bottom: -1.0e15,
  }
  let background = StringBuilder()
  let selected = StringBuilder()
  let anchors = StringBuilder()
  let mut selected_segments = 0
  let mut selected_vias = 0
  let mut selected_pads = 0
  let mut omitted_copper = 0
  for (n, parent) in self.copper {
    let active = self.net_name(n) == Some(name)
    let out = if active { selected } else { background }
    let color = if active {
      match n.value("layer") {
        "F.Cu" => "#ffb35c"
        "B.Cu" => "#62cfff"
        _ => "#db9cff"
      }
    } else {
      "#748e85"
    }
    if parent is Some(_) {
      omitted_copper += 1
      continue
    }
    match n.tag() {
      "segment" => {
        let (x1, y1) = point(n.required("start"))
        let (x2, y2) = point(n.required("end"))
        let width = millimetres_to_nm(n.value("width"))
        if width <= 0L {
          raise Invalid("Nonpositive track width at line \{n.span.line}")
        }
        bounds.add(mm(x1), mm(y1))
        bounds.add(mm(x2), mm(y2))
        if active {
          selected_segments += 1
        }
        out.write_string(
          "<line x1=\"\{mm(x1)}\" y1=\"\{mm(y1)}\" x2=\"\{mm(x2)}\" y2=\"\{mm(y2)}\" stroke=\"\{color}\" stroke-width=\"\{mm(width)}\" stroke-linecap=\"round\"><title>\{xml(n.value("layer"))} · \{xml(self.net_name(n).unwrap_or("unassigned"))} · source line \{n.span.line}</title></line>",
        )
      }
      "via" => {
        let (x, y) = point(n.required("at"))
        let size = millimetres_to_nm(n.value("size"))
        let drill = millimetres_to_nm(n.value("drill"))
        if size <= 0L || drill <= 0L {
          raise Invalid("Invalid via size at line \{n.span.line}")
        }
        bounds.add(mm(x), mm(y))
        if active {
          selected_vias += 1
        }
        out.write_string(
          "<circle cx=\"\{mm(x)}\" cy=\"\{mm(y)}\" r=\"\{mm(size)/2.0}\" fill=\"\{color}\"><title>via · \{xml(self.net_name(n).unwrap_or("unassigned"))} · source line \{n.span.line}</title></circle><circle cx=\"\{mm(x)}\" cy=\"\{mm(y)}\" r=\"\{mm(drill)/2.0}\" fill=\"#10241e\"/>",
        )
      }
      _ => omitted_copper += 1
    }
  }
  for fp in self.footprints {
    for p in fp.fields("pad") {
      let (x, y, _) = anchor_nm(fp, p)
      bounds.add(mm(x), mm(y))
      let active = self.net_name(p) == Some(name)
      let out = if active { anchors } else { background }
      let color = if active { "#fff3ac" } else { "#748e85" }
      let radius = if active { 0.35 } else { 0.12 }
      out.write_string(
        "<circle cx=\"\{mm(x)}\" cy=\"\{mm(y)}\" r=\"\{radius}\" fill=\"\{color}\"><title>\{xml(refdes(fp))}:\{xml(p.word(1))} pad ANCHOR · source line \{p.span.line}</title></circle>",
      )
      if active {
        selected_pads += 1
        anchors.write_string(
          "<text x=\"\{mm(x)+0.5}\" y=\"\{mm(y)-0.5}\" font-size=\"0.8\" fill=\"#fff3ac\" paint-order=\"stroke\" stroke=\"#10241e\" stroke-width=\"0.18\">\{xml(refdes(fp))}:\{xml(p.word(1))}</text>",
        )
      }
    }
  }
  let edges = StringBuilder()
  for n in self.root.fields("gr_line") {
    if n.value("layer") != "Edge.Cuts" {
      continue
    }
    let (x1, y1) = point(n.required("start"))
    let (x2, y2) = point(n.required("end"))
    bounds.add(mm(x1), mm(y1))
    bounds.add(mm(x2), mm(y2))
    edges.write_string(
      "<line x1=\"\{mm(x1)}\" y1=\"\{mm(y1)}\" x2=\"\{mm(x2)}\" y2=\"\{mm(y2)}\" stroke=\"#abc0b5\" stroke-width=\"0.12\"/>",
    )
  }
  if bounds.left > bounds.right {
    raise Invalid("No drawable geometry in supplied source")
  }
  let w = (bounds.right - bounds.left).max(110.0) + 8.0
  let h = (bounds.bottom - bounds.top).max(30.0) + 25.0
  let left = bounds.left - 4.0
  let top = bounds.top - 12.0
  let title = xml("\{name} · source copper evidence")
  let outline_omitted = self.root
    .fields("gr_arc")
    .filter(n => n.value("layer") == "Edge.Cuts")
    .length() +
    self.root
    .fields("gr_poly")
    .filter(n => n.value("layer") == "Edge.Cuts")
    .length() +
    self.root
    .fields("gr_rect")
    .filter(n => n.value("layer") == "Edge.Cuts")
    .length() +
    self.root
    .fields("gr_circle")
    .filter(n => n.value("layer") == "Edge.Cuts")
    .length()
  "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1600\" height=\"\{(1600.0*h/w).to_int()}\" viewBox=\"\{left} \{top} \{w} \{h}\" role=\"img\" aria-label=\"\{title}\"><title>\{title}</title><desc>Declared source net, not a continuity proof. Pad dots mark anchors, not copper shapes. All layers overlaid. Original source SHA-256 \{self.sha256}.</desc><rect x=\"\{left}\" y=\"\{top}\" width=\"\{w}\" height=\"\{h}\" fill=\"#10241e\"/><g font-family=\"ui-monospace,monospace\"><text x=\"\{left+2.0}\" y=\"\{top+3.0}\" font-size=\"2\" fill=\"#f1f8f3\">\{title}</text><text x=\"\{left+2.0}\" y=\"\{top+5.5}\" font-size=\"1.1\" fill=\"#b6ccc0\">\{selected_segments} segments · \{selected_vias} vias · \{selected_pads} pad anchors · mm · all layers overlaid</text><text x=\"\{left+2.0}\" y=\"\{top+7.5}\" font-size=\"0.85\" fill=\"#b6ccc0\">SHA-256 \{self.sha256}</text><g opacity=\"0.2\">\{background.to_string()}</g>\{edges.to_string()}\{selected.to_string()}\{anchors.to_string()}<text x=\"\{left+2.0}\" y=\"\{top+h-7.0}\" font-size=\"1\" fill=\"#b6ccc0\">Orange F.Cu · blue B.Cu · violet inner/vias · yellow anchors</text><text x=\"\{left+2.0}\" y=\"\{top+h-4.5}\" font-size=\"0.9\" fill=\"#b6ccc0\">\{omitted_copper} copper items and \{outline_omitted} non-line outline items omitted. No zone fill or pad shape evaluation.</text><text x=\"\{left+2.0}\" y=\"\{top+h-2.0}\" font-size=\"0.9\" fill=\"#b6ccc0\">Net membership is declared in the file; physical continuity remains unverified.</text></g></svg>"
}
