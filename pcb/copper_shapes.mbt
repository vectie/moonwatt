///|
fn pad_polygons(pad : Node) -> Array[Array[Point]] raise InvestigationError {
  let size = node_point(pad.required("size"))
  let w = size.x
  let h = size.y
  if w <= 0.0 || h <= 0.0 {
    raise Invalid("Nonpositive pad size")
  }
  let origin = Point::{ x: 0.0, y: 0.0, }
  match pad.word(3) {
    "circle" => {
      if (w - h).abs() > 1.0e-8 {
        raise Invalid("Noncircular circle pad")
      }
      [circle(origin, w / 2.0)]
    }
    "rect" => [rectangle(w, h)]
    "roundrect" => {
      let chamfers = match pad.field("chamfer") {
        Some(c) =>
          c.children.filter_map(c => c.atom).filter(s => s != "chamfer")
        None => []
      }
      let rr = decimal(pad, "roundrect_rratio", 0.25)
      let cr = decimal(pad, "chamfer_ratio", 0.0)
      if rr < 0.0 || rr > 0.5 || cr < 0.0 || cr > 0.5 {
        raise Invalid("Invalid rounded/chamfered pad ratio")
      }
      [round_rectangle(w, h, w.min(h) * rr, chamfers~, chamfer=w.min(h) * cr)]
    }
    "oval" =>
      if w >= h {
        [
          capsule(
            { x: -(w - h) / 2.0, y: 0.0, },
            { x: (w - h) / 2.0, y: 0.0, },
            h / 2.0,
          ),
        ]
      } else {
        [
          capsule(
            { x: 0.0, y: -(h - w) / 2.0, },
            { x: 0.0, y: (h - w) / 2.0, },
            w / 2.0,
          ),
        ]
      }
    "custom" => {
      let result = if pad.field("options").map(n => n.value("anchor")) ==
        Some("rect") {
        [rectangle(w, h)]
      } else {
        [circle(origin, w / 2.0)]
      }
      for primitive in pad.required("primitives").children {
        if primitive.atom is Some(_) {
          continue
        }
        for polygon in graphic_polygons(primitive) {
          result.push(polygon)
        }
      }
      result
    }
    _ => raise Invalid("Unsupported pad shape \{pad.word(3)}")
  }
}

///|
fn graphic_polygons(n : Node) -> Array[Array[Point]] raise InvestigationError {
  let width = if n.field("width") is Some(_) {
    length_field(n, "width")
  } else {
    match n.field("stroke") {
      Some(s) => length_field(s, "width")
      None => 0.0
    }
  }
  match n.tag() {
    "segment" | "gr_line" | "fp_line" => {
      if width <= 0.0 {
        raise Invalid("Nonpositive copper line width")
      }
      [
        capsule(
          node_point(n.required("start")),
          node_point(n.required("end")),
          width / 2.0,
        ),
      ]
    }
    "gr_rect" | "fp_rect" => {
      let a = node_point(n.required("start"))
      let b = node_point(n.required("end"))
      let vertices = [
        { x: a.x, y: a.y, },
        { x: b.x, y: a.y, },
        { x: b.x, y: b.y, },
        { x: a.x, y: b.y, },
      ]
      if n.value("fill") == "yes" || n.value("fill") == "solid" {
        if width > 0.0 {
          raise Invalid(
            "Filled graphic with nonzero outline width is not yet normalized",
          )
        }
        [vertices]
      } else {
        if width <= 0.0 {
          raise Invalid("Unfilled rectangle has no copper stroke")
        }
        Array::makei(4, i => {
          capsule(vertices[i], vertices[(i + 1) % 4], width / 2.0)
        })
      }
    }
    "gr_poly" | "fp_poly" => {
      let points = points_of(n)
      if n.value("fill") == "yes" || n.value("fill") == "solid" {
        if width > 0.0 {
          raise Invalid(
            "Filled polygon with nonzero outline width is not yet normalized",
          )
        }
        [points]
      } else {
        if width <= 0.0 {
          raise Invalid("Unfilled polygon has no copper stroke")
        }
        Array::makei(points.length(), i => {
          capsule(points[i], points[(i + 1) % points.length()], width / 2.0)
        })
      }
    }
    "gr_circle" | "fp_circle" => {
      let center = node_point(n.required("center"))
      let r = squared(center, node_point(n.required("end"))).sqrt()
      if n.value("fill") == "yes" || n.value("fill") == "solid" {
        [circle(center, r + width / 2.0)]
      } else {
        raise Invalid("Unfilled copper circle requires annular normalization")
      }
    }
    "arc" | "gr_arc" | "fp_arc" => arc_polygons(n, width)
    _ => raise Invalid("Unsupported copper primitive \{n.tag()}")
  }
}

///|
fn arc_polygons(
  n : Node,
  width : Double,
) -> Array[Array[Point]] raise InvestigationError {
  let a = node_point(n.required("start"))
  let b = node_point(n.required("mid"))
  let c = node_point(n.required("end"))
  let center = arc_center(a, b, c)
  if width <= 0.002 {
    raise Invalid("Degenerate or sub-resolution copper arc")
  }
  let r = squared(a, center).sqrt()
  let start = @math.atan2(a.y - center.y, a.x - center.x)
  let middle = @math.atan2(b.y - center.y, b.x - center.x)
  let end = @math.atan2(c.y - center.y, c.x - center.x)
  let tau = 2.0 * @math.PI
  let positive = (end - start + tau) % tau
  let sweep = if (middle - start + tau) % tau <= positive {
    positive
  } else {
    positive - tau
  }
  let count = (sweep.abs() / (2.0 * @math.acos((1.0 - 0.0005 / r).max(-1.0))))
    .ceil()
    .to_int()
    .clamp(min=2, max=4096)
  let points = Array::makei(count + 1, i => {
    let t = start + sweep * i.to_double() / count.to_double()
    Point::{ x: center.x + r * @math.cos(t), y: center.y + r * @math.sin(t), }
  })
  Array::makei(count, i => {
    capsule(points[i], points[i + 1], width / 2.0 - 0.0005)
  })
}

///|
fn arc_center(
  a : Point,
  b : Point,
  c : Point,
) -> Point raise InvestigationError {
  let d = 2.0 * cross(a, b, c)
  if d.abs() < 1.0e-14 {
    raise Invalid("Degenerate copper arc")
  }
  let aa = a.x * a.x + a.y * a.y
  let bb = b.x * b.x + b.y * b.y
  let cc = c.x * c.x + c.y * c.y
  {
    x: (aa * (b.y - c.y) + bb * (c.y - a.y) + cc * (a.y - b.y)) / d,
    y: (aa * (c.x - b.x) + bb * (a.x - c.x) + cc * (b.x - a.x)) / d,
  }
}
