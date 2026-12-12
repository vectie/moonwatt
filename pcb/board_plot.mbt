///|
fn cam_xy(p : Point) -> String {
  xy_key(p.x, -p.y)
}

///|
fn Plot::stroke(
  self : Plot,
  layer : String,
  n : Node,
  width : Double,
) -> Unit raise InvestigationError {
  let a = node_point(n.required("start"))
  let b = node_point(n.required("end"))
  let tool = "C" + nm_key(width)
  if n.tag().has_suffix("arc") {
    let mid = node_point(n.required("mid"))
    let center = arc_center(a, mid, b)
    let mode = if cross(a, mid, b) > 0 { "G02*" } else { "G03*" }
    self.add(
      layer,
      "arc \{mode} \{tool} \{cam_xy(a)} \{cam_xy(b)}I\{nm_key(center.x-a.x)}J\{nm_key(a.y-center.y)}",
    )
  } else {
    self.add(layer, linear_key(tool, cam_xy(a), cam_xy(b)))
  }
}

///|
fn Plot::pad(
  self : Plot,
  fp : Node,
  pad : Node,
  layers : Array[String],
  roles : Map[String, String],
) -> Unit raise InvestigationError {
  let (x, y, _) = anchor_nm(fp, pad)
  let pos = "X\{x}Y\{-y}"
  let shape = match pad.word(3) {
    "rect" => "R"
    "oval" => "O"
    "circle" => "C"
    _ => {
      self.gap("Custom or rounded source pad")
      return
    }
  }
  let degrees = angle(pad.required("at"))
  if degrees % 90.0 != 0 && shape != "C" {
    self.gap("Rotated non-axis aligned pad")
    return
  }
  let size = node_point(pad.required("size"))
  let (w, h) = if degrees % 180.0 == 0 {
    (size.x, size.y)
  } else {
    (size.y, size.x)
  }
  fn flash(role : String, margin : Double) -> Unit {
    let tool = if role.has_prefix("Soldermask") && shape == "R" && margin > 0 {
      "RR\{nm_key(w)}x\{nm_key(h)}r\{nm_key(margin)}"
    } else {
      shape +
      nm_key(w + 2 * margin) +
      (if shape == "C" { "" } else { "x" + nm_key(h + 2 * margin) })
    }
    self.add(role, "flash \{tool} \{pos}")
  }
  if pad.word(2) != "np_thru_hole" {
    for layer in layers_of(pad, layers) {
      flash(roles[layer], 0)
    }
  }
  let declared = pad.required("layers").children.map(c => c.atom.unwrap_or(""))
  for (prefix, side) in [("F.", "Top"), ("B.", "Bot")] {
    if declared.contains(prefix + "Mask") || declared.contains("*.Mask") {
      flash(
        "Soldermask," + side,
        decimal(pad, "solder_mask_margin", decimal(fp, "solder_mask_margin", 0)),
      )
    }
    if declared.contains(prefix + "Paste") || declared.contains("*.Paste") {
      if pad.field("solder_paste_margin_ratio") is Some(_) ||
        fp.field("solder_paste_margin_ratio") is Some(_) {
        self.gap("Paste expansion ratio")
      } else {
        flash(
          "Paste," + side,
          decimal(
            pad,
            "solder_paste_margin",
            decimal(fp, "solder_paste_margin", 0),
          ),
        )
      }
    }
  }
}

///|
fn Board::project_artwork(
  self : Board,
  drill_resolution~ : Bool = false,
  track~ : Bool = false,
) -> Plot raise InvestigationError {
  let plot = Plot::new()
  let roles : Map[String, String] = Map([])
  let layers = copper_layers(self)
  for i, l in layers {
    roles[l] = "Copper,L\{i+1},\{if l=="F.Cu" {"Top"}else if l=="B.Cu" {"Bot"}else{"Inr"}}"
    plot.add(roles[l], "polarity %TF.FilePolarity,Positive*%")
  }
  for
    l in [
      "Soldermask,Top", "Soldermask,Bot", "Paste,Top", "Paste,Bot", "Profile,NP",
      "Legend,Top", "Legend,Bot",
    ] {
    if l == "Profile,NP" {
      plot.layers[l] = Map([])
      continue
    }
    plot.add(
      l,
      "polarity %TF.FilePolarity,\{if l.has_prefix("Soldermask") {"Negative"}else{"Positive"}}*%",
    )
  }
  plot.gap(
    "Legend, graphic text and non-pad mask/paste artwork require plot review",
  )
  for fp in self.footprints {
    for p in fp.fields("pad") {
      if track {
        plot.origin = Some((self.net_name(p).unwrap_or(""), p))
      }
      plot.pad(fp, p, layers, roles)
    }
  }
  for (n, fp) in self.copper {
    if fp is Some(_) {
      plot.gap("Footprint-local copper graphic")
      continue
    }
    let net = if track { self.net_name(n).unwrap_or("") } else { "" }
    if track {
      plot.origin = Some((net, n))
    }
    match n.tag() {
      "segment" | "arc" =>
        if roles.get(n.value("layer")) is Some(role) {
          plot.stroke(role, n, decimal(n, "width", 0))
        }
      "via" => {
        let pos = cam_xy(node_point(n.required("at")))
        let size = nm_key(decimal(n, "size", 0))
        for layer in layers_of(n, layers, via=true) {
          plot.add(roles[layer], "flash C\{size} \{pos}")
        }
      }
      "zone" => {
        let fills = n.fields("filled_polygon")
        if fills.is_empty() && n.field("keepout") is None {
          plot.gap("No saved fill")
        }
        for fill in fills {
          if track {
            plot.origin = Some((net, fill))
          }
          if roles.get(fill.value("layer")) is Some(role) {
            plot.add(role, contour_key(points_of(fill).map(cam_xy)))
          } else {
            plot.gap("Unmapped zone layer")
          }
        }
      }
      _ => plot.gap("Additional source copper graphics")
    }
  }
  plot.origin = None
  for n in self.root.children {
    if n.value("layer") != "Edge.Cuts" {
      continue
    }
    if n.tag() == "gr_line" || n.tag() == "gr_arc" {
      plot.stroke("Profile,NP", n, 0.05)
    } else {
      plot.gap("Non-line or arc profile")
    }
  }
  fn drill_grid(p : Point) -> Point {
    { x: (p.x * 1000).round() / 1000, y: (p.y * 1000).round() / 1000, }
  }
  for
    h in self.expected_drills(
      origins=if track { Some(plot.origins) } else { None },
    ) {
    plot.drill(
      if drill_resolution {
        {
          ..h,
          a: drill_grid(h.a),
          b: drill_grid(h.b),
          diameter: (h.diameter * 1000).round() / 1000,
        }
      } else {
        h
      },
    )
  }
  plot
}

///|
/// Compare source geometry with actual files in KiCad's unshifted metric frame.
/// Keep the legacy rounded drill match separate from the exact vector delta.
pub fn Board::artwork(
  self : Board,
  files : Array[(String, String)],
) -> Json raise InvestigationError {
  let projection = self.project_artwork(drill_resolution=true)
  let actual = read_plot(files)
  self.envelope({
    "kind": "artwork",
    "layers": copper_layers(self),
    "comparison": plot_delta(projection, actual),
    "drill_and_structure": property(self.check_cam(files), "result"),
    "assumptions": "Unshifted KiCad XY with inverted Y, 0.05 mm profile pen, projected drill events rounded to 0.001 mm. RoundRect compares radius and four corners only. Check the independent drill tolerance match.",
  })
}
