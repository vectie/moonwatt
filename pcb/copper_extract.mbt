///|
/// Prepared source geometry shared by continuity, schematic and board views.
pub struct Copper {
  priv board : Board
  priv regions : Array[Region]
  priv issues : Array[GeometryIssue]
  priv layers : Array[String]
  priv cells : Map[String, Array[Int32]]
  priv objects : ObjectIndex
}

///|
priv struct GeometryIssue {
  message : String
  net : String?
  span : Span
}

///|
fn GeometryIssue::json(self : GeometryIssue) -> Json {
  {
    "message": self.message,
    "net": nullable(self.net),
    "evidence": self.span.json(),
  }
}

///|
fn copper_layers(board : Board) -> Array[String] {
  match board.root.field("layers") {
    Some(n) =>
      n.children.filter(n => n.word(1).has_suffix(".Cu")).map(n => n.word(1))
    None => ["F.Cu", "B.Cu"]
  }
}

///|
fn layers_of(
  n : Node,
  available : Array[String],
  via~ : Bool = false,
) -> Array[String] {
  let declared = match n.field("layers") {
    Some(n) => n.children.filter_map(n => n.atom).filter(s => s != "layers")
    None => [n.value("layer")]
  }
  if declared.contains("*.Cu") {
    return available.copy()
  }
  if via && declared.length() == 2 {
    let mut a = -1
    let mut b = -1
    for i in 0..<available.length() {
      if available[i] == declared[0] {
        a = i
      }
      if available[i] == declared[1] {
        b = i
      }
    }
    if a >= 0 && b >= 0 {
      return available[a.min(b):a.max(b) + 1].to_owned()
    }
  }
  available.filter(l => {
    declared.contains(l) ||
    (declared.contains("F&B.Cu") && (l == "F.Cu" || l == "B.Cu")) ||
    (declared.contains("*In.Cu") && l.has_prefix("In"))
  })
}

///|
fn issue(n : Node, message : String, net : String?) -> GeometryIssue {
  { message, net, span: n.span, }
}

///|
fn add_region(
  regions : Array[Region],
  node : Node,
  polygon : Array[Point],
  holes : Array[Array[Point]],
  layers : Array[String],
  net : String?,
  reference : String,
  pin : String,
  barrel : String,
  error : Double,
) -> Unit raise InvestigationError {
  if polygon.length() < 3 {
    raise Invalid("Copper contour has fewer than three vertices")
  }
  if layers.is_empty() {
    raise Invalid("Copper item has no recognized copper layer")
  }
  let extent = box(polygon)
  if extent.right - extent.left > 1000.0 ||
    extent.bottom - extent.top > 1000.0 ||
    (extent.right - extent.left) * (extent.bottom - extent.top) > 200000.0 {
    raise Invalid("Copper item exceeds bounded geometry extent")
  }
  let (edges, outer_rows, edge_cells) = prepare_edges(polygon, holes)
  for layer in layers {
    regions.push({
      owner: node.span.start.to_string(),
      kind: node.tag(),
      layer,
      net,
      reference,
      pin,
      polygon,
      holes,
      bounds: box(polygon),
      span: node.span,
      barrel,
      error,
      edges,
      outer_rows,
      edge_cells,
    })
  }
}

///|
fn points_of(n : Node) -> Array[Point] raise InvestigationError {
  let result = []
  for item in n.required("pts").children {
    if item.atom is Some(_) {
      continue
    }
    if item.tag() != "xy" {
      raise Invalid(
        "Unsupported polygon point \{item.tag()} at line \{item.span.line}",
      )
    }
    result.push(node_point(item))
  }
  result
}

///|
fn decimal(
  n : Node,
  key : String,
  default : Double,
) -> Double raise InvestigationError {
  if n.value(key).is_empty() {
    return default
  }
  let result = @string.parse_double(n.value(key)) catch {
    _ => raise Invalid("Invalid \{key} at line \{n.span.line}")
  }
  if !result.is_finite() {
    raise Invalid("Nonfinite \{key}")
  }
  result
}

///|
/// Normalize saved copper fills and pads. Geometry gaps remain explicit issues;
/// zone boundaries/keepouts are never substituted for fabricated copper.
pub fn Copper::new(board : Board) -> Copper raise InvestigationError {
  let regions = []
  let issues = []
  let layers = copper_layers(board)
  for fp in board.footprints {
    for pad in fp.fields("pad") {
      let net = board.net_name(pad)
      try {
        if !["smd", "connect", "thru_hole", "np_thru_hole"].contains(
            pad.word(2),
          ) {
          raise Invalid("Unsupported pad attribute")
        }
        if (pad.word(2) == "thru_hole" || pad.word(2) == "np_thru_hole") &&
          pad.field("drill") is None {
          raise Invalid("Through-hole pad has no drill declaration")
        }
        if pad.value("remove_unused_layers") == "yes" ||
          pad.field("padstack") is Some(_) {
          raise Invalid(
            "Conditional or per-layer padstack needs explicit flashing data",
          )
        }
        let (x, y, _) = anchor_nm(fp, pad)
        let anchor = Point::{ x: mm(x), y: mm(y), }
        let degrees = angle(pad.required("at"))
        let polygons = pad_polygons(pad)
        let mut offset = Point::{ x: 0.0, y: 0.0, }
        let holes = []
        let mut barrel = ""
        if pad.field("drill") is Some(drill) {
          if drill.field("offset") is Some(o) {
            offset = node_point(o)
          }
          let dimensions = drill.children
            .filter_map(n => n.atom)
            .filter(v => v != "drill" && v != "oval")
          if dimensions.length() > 0 {
            let w = mm(millimetres_to_nm(dimensions[0]))
            let h = if dimensions.length() > 1 {
              mm(millimetres_to_nm(dimensions[1]))
            } else {
              w
            }
            if w <= 0.0 || h <= 0.0 {
              raise Invalid("Nonpositive pad drill size")
            }
            let hole = if (w - h).abs() < 1.0e-9 {
              circle({ x: 0.0, y: 0.0, }, w / 2.0, outer=true)
            } else {
              capsule(
                { x: -(w - h).max(0.0) / 2.0, y: -(h - w).max(0.0) / 2.0, },
                { x: (w - h).max(0.0) / 2.0, y: (h - w).max(0.0) / 2.0, },
                w.min(h) / 2.0 + 0.001,
              )
            }
            holes.push(hole.map(p => rotate_point(p, anchor, degrees)))
            if pad.word(2) == "thru_hole" && pad.word(3) != "custom" {
              let shape = polygons[0].map(p => {
                rotate_point(
                  { x: p.x + offset.x, y: p.y + offset.y, },
                  anchor,
                  degrees,
                )
              })
              if holes[0].all(p => inside(p, shape)) {
                barrel = "pad-\{pad.span.start}"
              } else {
                raise Invalid("Plated slot/pad has incomplete annular coverage")
              }
            }
          }
        }
        for polygon in polygons {
          let polygon = polygon.map(p => {
            rotate_point(
              { x: p.x + offset.x, y: p.y + offset.y, },
              anchor,
              degrees,
            )
          })
          add_region(
            regions,
            pad,
            polygon,
            holes,
            layers_of(pad, layers),
            net,
            refdes(fp),
            pad.word(1),
            barrel,
            if pad.word(3) == "rect" {
              0.000002
            } else {
              0.001
            },
          )
        }
      } catch {
        Invalid(message) => issues.push(issue(pad, message, net))
      }
    }
  }
  for (n, parent) in board.copper {
    let net = board.net_name(n)
    try {
      if n.tag() == "zone" {
        if n.field("keepout") is Some(_) {
          continue
        }
        let fills = n.fields("filled_polygon")
        if fills.is_empty() {
          raise Invalid("Zone has no stored filled polygons; refill required")
        }
        for fill in fills {
          let mut polygon = points_of(fill)
          if parent is Some(fp) {
            let origin = node_point(fp.required("at"))
            let a = angle(fp.required("at"))
            polygon = polygon.map(p => rotate_point(p, origin, a))
          }
          add_region(
            regions,
            fill,
            polygon,
            [],
            layers_of(fill, layers),
            net,
            "",
            "",
            "",
            0.000002,
          )
        }
      } else if n.tag() == "via" {
        if n.value("remove_unused_layers") == "yes" {
          raise Invalid("Conditional via flashing needs layer data")
        }
        let center = node_point(n.required("at"))
        let r = length_field(n, "size") / 2.0
        let d = length_field(n, "drill") / 2.0
        if r <= d || d <= 0.0 {
          raise Invalid("Invalid via annulus")
        }
        add_region(
          regions,
          n,
          circle(center, r),
          [circle(center, d, outer=true)],
          layers_of(n, layers, via=true),
          net,
          "",
          "",
          "via-\{n.span.start}",
          0.001,
        )
      } else {
        for poly in graphic_polygons(n) {
          let polygon = match parent {
            Some(fp) => {
              let origin = node_point(fp.required("at"))
              let a = angle(fp.required("at"))
              poly.map(p => rotate_point(p, origin, a))
            }
            None => poly
          }
          add_region(
            regions,
            n,
            polygon,
            [],
            layers_of(n, layers),
            net,
            "",
            "",
            "",
            0.001,
          )
        }
      }
    } catch {
      Invalid(message) => issues.push(issue(n, message, net))
    }
  }
  let cells : Map[String, Array[Int32]] = Map([])
  let mut cell_members = 0
  let mut vertices = 0
  for r in regions {
    vertices += r.polygon.length()
  }
  if regions.length() > 50000 || vertices > 2000000 {
    raise Invalid(
      "Copper geometry exceeds 50,000 regions or 2,000,000 vertices",
    )
  }
  for i in 0..<regions.length() {
    let r = regions[i]
    if (r.bounds.right - r.bounds.left) * (r.bounds.bottom - r.bounds.top) >
      200000.0 {
      raise Invalid("Copper extent exceeds spatial index limit")
    }
    for
      x in (r.bounds.left / 2.0).floor().to_int()..<=(r.bounds.right / 2.0)
      .floor()
      .to_int() {
      for
        y in (r.bounds.top / 2.0).floor().to_int()..<=(r.bounds.bottom / 2.0)
        .floor()
        .to_int() {
        let key = "\{r.layer}:\{x}:\{y}"
        cell_members += 1
        if cell_members > 2000000 {
          raise Invalid("Copper spatial index exceeds two million entries")
        }
        if !cells.contains(key) {
          cells[key] = []
        }
        cells[key].push(i)
      }
    }
  }
  {
    board,
    regions,
    issues,
    layers,
    cells,
    objects: ObjectIndex::new(board, regions),
  }
}
