///|
/// A bag of signed manufacturing primitives per X2 function. No exposure
/// boolean is assumed. Preserve sequence separately for overlapping artwork.
priv struct Plot {
  mut origin : (String, Node)?
  origins : Map[(String, String), Array[(String, Node)]]
  layers : Map[String, Map[String, Int32]]
  gaps : Map[String, Int32]
  order : Map[String, String]
  files : Array[Json]
}

///|
fn Plot::new() -> Plot {
  {
    origin: None,
    origins: Map([]),
    layers: Map([]),
    gaps: Map([]),
    order: Map([]),
    files: [],
  }
}

///|
fn Plot::gap(self : Plot, reason : String) -> Unit {
  self.gaps[reason] = self.gaps.get(reason).unwrap_or(0) + 1
}

///|
fn Plot::add(self : Plot, layer : String, event : String) -> Unit {
  if self.origin is Some(origin) {
    self.origins.get_or_init((layer, event), () => []).push(origin)
  }
  let bag = self.layers.get_or_init(layer, () => Map([]))
  bag[event] = bag.get(event).unwrap_or(0) + 1
}

///|
fn nm_key(v : Double) -> String {
  rounded_nm(v * 1000000.0).to_string()
}

///|
fn xy_key(x : Double, y : Double) -> String {
  "X\{nm_key(x)}Y\{nm_key(y)}"
}

///|
fn linear_key(tool : String, a : String, b : String) -> String {
  if a < b {
    "line \{tool} \{a} \{b}"
  } else {
    "line \{tool} \{b} \{a}"
  }
}

///|
fn contour_key(vertices : Array[String]) -> String {
  let n = vertices.length()
  let length = if n > 1 && vertices[0] == vertices[n - 1] { n - 1 } else { n }
  if length == 0 {
    return "empty"
  }
  let mut start = 0
  for i in 1..<length {
    if vertices[i] < vertices[start] {
      start = i
    }
  }
  let sign = if vertices[(start + 1) % length] <
    vertices[(start + length - 1) % length] {
    1
  } else {
    -1
  }
  let out = StringBuilder()
  for i in 0..<length {
    out.write_string(vertices[(start + length + sign * i) % length])
  }
  "fill \{vertices[start]} \{sha(@utf8.encode(out.to_string()))}"
}

///|
fn round_tool(s : String) -> String? {
  if !s.has_prefix("RoundRect,") {
    return None
  }
  let v = s[10:]
    .split("X")
    .to_array()
    .map(t => @string.parse_double(t) catch { _ => -1.0e50 })
  guard v is [r, x, y, _, _, _, _, _, _, 0] &&
    v.all(a => a.is_finite() && a.abs() < 10000) &&
    r > 0 else {
    return None
  }
  let corners : Map[(Int64, Int64), Bool] = Map([])
  for i in [1, 3, 5, 7] {
    if v[i].abs() != x.abs() || v[i + 1].abs() != y.abs() {
      return None
    }
    corners[(rounded_nm(v[i] * 1000000), rounded_nm(v[i + 1] * 1000000))] = true
  }
  if corners.length() != 4 {
    return None
  }
  Some("RR\{nm_key(x.abs()*2)}x\{nm_key(y.abs()*2)}r\{nm_key(r)}")
}

///|
fn tool_key(s : String) -> String raise InvestigationError {
  if round_tool(s) is Some(rr) {
    return rr
  }
  let pieces = s.split(",").to_array()
  guard pieces is [shape, params] && ["C", "R", "O"].contains(shape.to_owned()) else {
    return "unsupported \{s}"
  }
  let dimensions = params.split("X").to_array()
  if dimensions.length() != (if shape == "C" { 1 } else { 2 }) {
    return "unsupported \{s}"
  }
  let sizes = dimensions.map(v => {
    let x = @string.parse_double(v) catch {
      _ => raise Invalid("Bad Gerber aperture")
    }
    if !x.is_finite() || x < 0 || x > 10000 {
      raise Invalid("Invalid Gerber size")
    }
    nm_key(x)
  })
  shape.to_owned() + sizes.join("x")
}

///|
fn Plot::gerber(self : Plot, text : String) -> String raise InvestigationError {
  if !text.contains("%MOMM*%") ||
    !text.contains("%FSLAX46Y46*%") ||
    !text.trim().has_suffix("M02*") {
    raise Invalid("Expected metric Gerber 4.6, absolute XY and M02")
  }
  let mut layer = ""
  let mut tool = ""
  let tools : Map[String, String] = Map([])
  let mut last = ""
  let mut mode = "G01*"
  let mut clear = ""
  let mut region = false
  let mut in_macro = false
  let vertices : Array[String] = []
  let sequence = StringBuilder()
  fn emit_event(key : String) -> Unit {
    self.add(layer, clear + key)
    sequence.write_string(clear + key + "\n")
  }
  for raw in text.split("\n") {
    let row = raw.trim().to_owned()
    if row.has_prefix("%AM") || in_macro {
      self.gap("Macro definition · ordered bytes only")
      sequence.write_string(row + "\n")
      in_macro = !row.has_suffix("*%")
    } else if row.has_prefix("%TF.FileFunction,") && row.has_suffix("*%") {
      if layer != "" {
        raise Invalid("Repeated layer function")
      }
      layer = row[17:row.length() - 2].to_owned()
      if self.layers.contains(layer) {
        raise Invalid("Duplicate layer \{layer}")
      }
      self.layers[layer] = Map([])
    } else if row.has_prefix("%TF.FilePolarity,") {
      self.add(layer, "polarity " + row)
      sequence.write_string(row + "\n")
    } else if row.has_prefix("%ADD") && row.has_suffix("*%") {
      let mut i = 4
      while i < row.length() && row[i] >= '0' && row[i] <= '9' {
        i += 1
      }
      if i == 4 || i >= row.length() - 2 {
        raise Invalid("Invalid Gerber aperture")
      }
      let id = row[4:i].to_owned()
      if tools.contains(id) {
        raise Invalid("Repeated aperture code")
      }
      tools[id] = tool_key(row[i:row.length() - 2].to_owned())
    } else if row.has_prefix("D") && row.has_suffix("*") {
      tool = tools
        .get(row[1:row.length() - 1].to_owned())
        .unwrap_or_else(() => raise Invalid("Undeclared aperture"))
    } else if row == "%LPC*%" || row == "%LPD*%" {
      clear = if row == "%LPC*%" { "clear " } else { "" }
      if clear != "" {
        self.gap("Clear polarity · inspect exposure order")
      }
    } else if ["G01*", "G02*", "G03*"].contains(row) {
      mode = row
    } else if row == "G36*" {
      region = true
      vertices.clear()
    } else if row == "G37*" {
      if !region || vertices.length() < 3 {
        raise Invalid("Invalid Gerber region")
      }
      emit_event(contour_key(vertices))
      region = false
    } else if row.has_prefix("X") && row.has_suffix("*") && row.length() > 6 {
      if layer == "" {
        raise Invalid("Gerber drawing without file function")
      }
      let code = row[row.length() - 4:].to_owned()
      let coords = row[:row.length() - 4].to_owned()
      let xy = coords.split("I").to_array()[0].to_owned()
      if !xy.contains("Y") {
        raise Invalid("Expected explicit X/Y coordinates")
      }
      if region {
        if code == "D02*" && !vertices.is_empty() {
          self.gap("Multi-contour region")
        }
        if mode != "G01*" || coords != xy {
          self.gap("Curved region")
        }
        vertices.push(coords)
      } else if code != "D02*" {
        if tool == "" {
          raise Invalid("Drawing with no selected aperture")
        }
        if tool.has_prefix("unsupported") {
          self.gap("Nonstandard aperture · parameters retained")
        }
        if tool == "C0" {
          self.gap("Zero-width plotting tool")
        }
        if code == "D03*" {
          emit_event("flash \{tool} \{xy}")
        } else if code == "D01*" && last != "" {
          if mode == "G01*" && xy == coords {
            emit_event(linear_key(tool, last, xy))
          } else {
            emit_event("arc \{mode} \{tool} \{last} \{coords}")
          }
        } else {
          raise Invalid("Unsupported Gerber operation \{row}")
        }
      }
      last = xy
    } else if !row.is_empty() &&
      !row.has_prefix("G04") &&
      !row.has_prefix("%T") &&
      !["%MOMM*%", "%FSLAX46Y46*%", "M02*", "G75*"].contains(row) {
      self.gap("Unsupported Gerber command · ordered bytes only")
      sequence.write_string(row + "\n")
    }
  }
  if region || in_macro || layer == "" {
    raise Invalid("Incomplete Gerber layer")
  }
  self.order[layer] = sha(@utf8.encode(sequence.to_string()))
  layer
}

///|
fn Plot::drill(self : Plot, h : DrillHit) -> Unit {
  let (layer, event) = h.key()
  self.add(layer, event)
}

///|
fn DrillHit::key(h : DrillHit) -> (String, String) {
  let function = if h.plated { "Plated" } else { "NonPlated" }
  let a = xy_key(h.a.x, h.a.y)
  let b = xy_key(h.b.x, h.b.y)
  let d = nm_key(h.diameter)
  (
    function,
    if a == b {
      "hole \{d} \{a}"
    } else {
      "slot " + linear_key(d, a, b)
    },
  )
}

///|
fn read_plot(files : Array[(String, String)]) -> Plot raise InvestigationError {
  let plot = Plot::new()
  if files.is_empty() || files.length() > 100 {
    raise Invalid("Select 1–100 artwork or drill files")
  }
  for (name, text) in files {
    let function = if name.has_suffix(".drl") {
      let hits = read_drill(text, console=true)
      let plated = text.contains("TF.FileFunction,Plated,") ||
        text.contains(";TYPE=PLATED")
      let role = if plated { "Plated" } else { "NonPlated" }
      if plot.layers.contains(role) {
        raise Invalid("Repeated drill file \{role}")
      }
      plot.layers[role] = Map([])
      for h in hits {
        plot.drill(h)
      }
      role
    } else {
      plot.gerber(text)
    }
    plot.files.push({
      "name": name,
      "function": function,
      "sha256": sha(@utf8.encode(text)),
    })
  }
  plot
}
