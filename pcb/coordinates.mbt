///|
/// Parse a decimal millimetre coordinate without going through floating point.
/// Values beyond KiCad's nanometre grid are rejected instead of silently rounded.
///
/// ```mbt check
/// test {
///   assert_eq(@pcb.millimetres_to_nm("-0.000001"), -1L)
/// }
/// ```
pub fn millimetres_to_nm(text : String) -> Int64 raise InvestigationError {
  if text.is_empty() {
    raise Invalid("Empty coordinate")
  }
  let negative = text[0] == '-'
  let start = if negative || text[0] == '+' { 1 } else { 0 }
  let mut magnitude = 0L
  let mut decimals = -1
  let mut digits = 0
  for i in start..<text.length() {
    let c = text[i]
    if c == '.' && decimals == -1 {
      decimals = 0
    } else if c >= '0' && c <= '9' {
      digits += 1
      if decimals >= 6 {
        if c != '0' {
          raise Invalid("Coordinate finer than 1 nm: \{text}")
        }
      } else {
        magnitude = magnitude * 10L + (c.to_int() - 48).to_int64()
        if magnitude > 1000000000000L {
          raise Invalid("Coordinate out of supported range: \{text}")
        }
      }
      if decimals >= 0 {
        decimals += 1
      }
    } else {
      raise Invalid("Invalid decimal millimetres: \{text}")
    }
  }
  if digits == 0 {
    raise Invalid("Invalid decimal millimetres: \{text}")
  }
  let fraction_digits = if decimals < 0 { 0 } else { decimals.min(6) }
  for _ in fraction_digits..<6 {
    magnitude *= 10L
  }
  if magnitude > 1000000000000L {
    raise Invalid("Coordinate out of supported range: \{text}")
  }
  if negative {
    -magnitude
  } else {
    magnitude
  }
}

///|
fn point(node : Node) -> (Int64, Int64) raise InvestigationError {
  if node.children.length() < 3 {
    raise Invalid("Missing coordinate pair at line \{node.span.line}")
  }
  (millimetres_to_nm(node.word(1)), millimetres_to_nm(node.word(2)))
}

///|
fn point_json(node : Node) -> Json raise InvestigationError {
  let (x, y) = point(node)
  {
    "x_nm": x.to_string(),
    "y_nm": y.to_string(),
    "raw_mm": [node.word(1), node.word(2)],
    "evidence": node.span.json(),
  }
}

///|
fn angle(node : Node) -> Double raise InvestigationError {
  let text = if node.children.length() > 3 { node.word(3) } else { "0" }
  let value = @string.parse_double(text) catch {
    _ => raise Invalid("Invalid angle \{text} at line \{node.span.line}")
  }
  if !value.is_finite() || value.abs() > 360000.0 {
    raise Invalid("Angle out of supported range at line \{node.span.line}")
  }
  value
}

///|
fn rounded_nm(value : Double) -> Int64 {
  if value < 0.0 {
    -@math.floor(-value + 0.5).to_int64()
  } else {
    @math.floor(value + 0.5).to_int64()
  }
}

///|
fn anchor_nm(
  footprint : Node,
  pad : Node,
) -> (Int64, Int64, Double) raise InvestigationError {
  let fp_at = footprint.required("at")
  let pad_at = pad.required("at")
  let (fx, fy) = point(fp_at)
  let (px, py) = point(pad_at)
  let degrees = angle(fp_at)
  let a = (degrees % 360.0 + 360.0) % 360.0
  let (x, y) = if a == 0.0 {
    (px, py)
  } else if a == 90.0 {
    (py, -px)
  } else if a == 180.0 {
    (-px, -py)
  } else if a == 270.0 {
    (-py, px)
  } else {
    let radians = a * @math.PI / 180.0
    (
      rounded_nm(
        px.to_double() * @math.cos(radians) +
        py.to_double() * @math.sin(radians),
      ),
      rounded_nm(
        py.to_double() * @math.cos(radians) -
        px.to_double() * @math.sin(radians),
      ),
    )
  }
  (fx + x, fy + y, if a % 90.0 == 0.0 { 0.0 } else { 0.5 })
}

///|
fn board_anchor(footprint : Node, pad : Node) -> Json raise InvestigationError {
  let fp_at = footprint.required("at")
  let pad_at = pad.required("at")
  let (x, y, rounding) = anchor_nm(footprint, pad)
  {
    "x_nm": x.to_string(),
    "y_nm": y.to_string(),
    "basis": "derived_from_source_coordinates",
    "rotation_rounding_nm_per_axis": rounding,
    "frame": "KiCad board XY; X right, Y down; no additional backside mirror",
    "footprint_at_evidence": fp_at.span.json(),
    "pad_at_evidence": pad_at.span.json(),
  }
}
