///|
priv struct Datum {
  id : String
  u : Double
  v : Double
  x : Double
  y : Double
  check : Bool
}

///|
fn property(value : Json, key : String) -> Json raise InvestigationError {
  guard value is Object(fields) else { raise Invalid("Expected JSON object") }
  fields
  .get(key)
  .unwrap_or_else(() => raise Invalid("Missing photo field: \{key}"))
}

///|
fn text_property(value : Json, key : String) -> String raise InvestigationError {
  guard property(value, key) is String(text) && !text.is_empty() else {
    raise Invalid("Expected nonempty photo string: \{key}")
  }
  text
}

///|
fn number_property(
  value : Json,
  key : String,
) -> Double raise InvestigationError {
  guard property(value, key) is Number(number, ..) && number.is_finite() else {
    raise Invalid("Expected finite photo number: \{key}")
  }
  number
}

///|
fn array_property(
  value : Json,
  key : String,
) -> Array[Json] raise InvestigationError {
  guard property(value, key) is Array(items) else {
    raise Invalid("Expected photo array: \{key}")
  }
  if items.length() > 1000 {
    raise Invalid("Photo array \{key} exceeds 1000 items")
  }
  items
}

///|
/// Identity of the exact original image, independent of landmark claims.
pub fn photo_identity(
  image : Bytes,
  path~ : String,
) -> Json raise InvestigationError {
  let (width, height) = image_size(image)
  {
    "path": path,
    "sha256": @crypto.bytes_to_hex_string(@crypto.sha256(image)),
    "width": width,
    "height": height,
  }
}

///|
fn be16(bytes : Bytes, offset : Int32) -> Int32 {
  bytes[offset].to_int() * 256 + bytes[offset + 1].to_int()
}

///|
fn be32(bytes : Bytes, offset : Int32) -> Int64 {
  be16(bytes, offset).to_int64() * 65536L + be16(bytes, offset + 2).to_int64()
}

///|
fn image_size(bytes : Bytes) -> (Int32, Int32) raise InvestigationError {
  if bytes.length() >= 24 &&
    bytes[0:8] == b"\x89PNG\r\n\x1a\n" &&
    bytes[12:16] == b"IHDR" {
    let w = be32(bytes, 16)
    let h = be32(bytes, 20)
    if w < 1L || h < 1L || w > 100000L || h > 100000L {
      raise Invalid("Invalid PNG dimensions")
    }
    return (w.to_int(), h.to_int())
  }
  if bytes.length() >= 4 && bytes[0] == 0xff && bytes[1] == 0xd8 {
    let mut p = 2
    while p < bytes.length() {
      if bytes[p] != 0xff {
        raise Invalid("Invalid JPEG marker")
      }
      while p < bytes.length() && bytes[p] == 0xff {
        p += 1
      }
      if p >= bytes.length() {
        break
      }
      let marker = bytes[p].to_int()
      p += 1
      if marker == 0xd9 || marker == 0xda {
        break
      }
      if marker == 0x01 || (marker >= 0xd0 && marker <= 0xd7) {
        continue
      }
      if p + 2 > bytes.length() {
        break
      }
      let size = be16(bytes, p)
      if size < 2 || p + size > bytes.length() {
        raise Invalid("Truncated JPEG segment")
      }
      if marker >= 0xc0 &&
        marker <= 0xcf &&
        marker != 0xc4 &&
        marker != 0xc8 &&
        marker != 0xcc {
        if size < 8 {
          raise Invalid("Invalid JPEG frame")
        }
        let h = be16(bytes, p + 3)
        let w = be16(bytes, p + 5)
        if h <= 0 || w <= 0 {
          raise Invalid("Invalid JPEG dimensions")
        }
        return (w, h)
      }
      p += size
    }
  }
  raise Invalid(
    "Photo needs a PNG IHDR or JPEG SOF header; no image decoder is installed",
  )
}

///|
// Solve normalized 8-variable least squares using elimination with pivoting.
// Resource bounds are independent of image size. Degenerate fits fail closed.
fn solve_homography(
  rows : Array[Array[Double]],
  targets : Array[Double],
) -> Array[Double] raise InvestigationError {
  let normal = Array::makei(8, _ => Array::make(9, 0.0))
  for i in 0..<rows.length() {
    for j in 0..<8 {
      for k in 0..<8 {
        normal[j][k] += rows[i][j] * rows[i][k]
      }
      normal[j][8] += rows[i][j] * targets[i]
    }
  }
  let mut largest = 0.0
  for row in normal {
    for j in 0..<8 {
      largest = largest.max(row[j].abs())
    }
  }
  for col in 0..<8 {
    let mut pivot = col
    for r in (col + 1)..<8 {
      if normal[r][col].abs() > normal[pivot][col].abs() {
        pivot = r
      }
    }
    if normal[pivot][col].abs() < largest * 1.0e-10 {
      raise Invalid(
        "Degenerate or ill-conditioned photo landmarks; distribute datums across the board",
      )
    }
    let swap = normal[col]
    normal[col] = normal[pivot]
    normal[pivot] = swap
    let divisor = normal[col][col]
    for j in col..<9 {
      normal[col][j] /= divisor
    }
    for r in 0..<8 {
      if r == col {
        continue
      }
      let factor = normal[r][col]
      for j in col..<9 {
        normal[r][j] -= factor * normal[col][j]
      }
    }
  }
  Array::makei(8, i => normal[i][8])
}

///|
priv struct Registration {
  h : Array[Double]
  pixel_scale : Double
  board_scale : Double
  cx : Double
  cy : Double
}

///|
fn Registration::map(
  self : Registration,
  u : Double,
  v : Double,
) -> (Double, Double) raise InvestigationError {
  let u = u / self.pixel_scale
  let v = v / self.pixel_scale
  let h = self.h
  let denominator = h[6] * u + h[7] * v + 1.0
  if denominator.abs() < 1.0e-8 {
    raise Invalid("Point lies near projective horizon")
  }
  let x = (h[0] * u + h[1] * v + h[2]) / denominator * self.board_scale +
    self.cx
  let y = (h[3] * u + h[4] * v + h[5]) / denominator * self.board_scale +
    self.cy
  if !x.is_finite() || !y.is_finite() {
    raise Invalid("Nonfinite photo transform")
  }
  (x, y)
}

///|
fn distance(x : Double, y : Double) -> Double {
  (x * x + y * y).sqrt()
}

///|
/// Register manually identified photo landmarks to board millimetres using a
/// projective transform. At least four fitting datums and one independent
/// check datum are mandatory. The result reports annotations, not a netlist.
/// Image headers supply the pixel frame; EXIF rotation must already be applied.
/// The caller supplies original image bytes for an independently computed hash.
pub fn photo_report(
  manifest : Json,
  image : Bytes,
  image_path~ : String,
) -> Json raise InvestigationError {
  let (width, height) = image_size(image)
  let datum_source = text_property(manifest, "datum_source")
  let side = text_property(manifest, "side")
  if side != "front" && side != "back" {
    raise Invalid("Photo side must be front or back")
  }
  let pixel_error = number_property(manifest, "pixel_uncertainty")
  let datum_error = number_property(manifest, "datum_uncertainty_mm")
  let max_error = number_property(manifest, "max_check_error_mm")
  if pixel_error <= 0.0 ||
    pixel_error > 1000.0 ||
    datum_error < 0.0 ||
    max_error <= 0.0 {
    raise Invalid("Invalid photo uncertainty or check tolerance")
  }
  let datums = []
  let ids : Map[String, Bool] = Map([])
  for d in array_property(manifest, "landmarks") {
    let id = text_property(d, "id")
    if ids.contains(id) {
      raise Invalid("Duplicate photo landmark: \{id}")
    }
    ids[id] = true
    let u = number_property(d, "pixel_x")
    let v = number_property(d, "pixel_y")
    if u < 0.0 || u >= width.to_double() || v < 0.0 || v >= height.to_double() {
      raise Invalid("Photo landmark \{id} outside raw image dimensions")
    }
    guard property(d, "check") is True || property(d, "check") is False else {
      raise Invalid("check must be boolean")
    }
    datums.push(Datum::{
      id,
      u,
      v,
      x: number_property(d, "board_x_mm"),
      y: number_property(d, "board_y_mm"),
      check: property(d, "check") is True,
    })
  }
  let fitting = datums.filter(d => !d.check)
  for i in 0..<datums.length() {
    for j in 0..<i {
      if distance(datums[i].u - datums[j].u, datums[i].v - datums[j].v) < 0.1 {
        raise Invalid(
          "Repeated photo landmark position; an independent check must use a separate feature",
        )
      }
    }
  }
  if fitting.length() < 4 || fitting.length() == datums.length() {
    raise Invalid(
      "Need at least four fitting landmarks and one independent check landmark",
    )
  }
  let cx = fitting.fold(init=0.0, (sum, d) => sum + d.x) /
    fitting.length().to_double()
  let cy = fitting.fold(init=0.0, (sum, d) => sum + d.y) /
    fitting.length().to_double()
  let board_scale = (fitting.fold(init=0.0, (sum, d) => {
    sum + (d.x - cx) * (d.x - cx) + (d.y - cy) * (d.y - cy)
  }) /
  fitting.length().to_double()).sqrt()
  if !board_scale.is_finite() || board_scale < 1.0e-6 {
    raise Invalid("Board landmarks have no usable extent")
  }
  let pixel_scale = width.max(height).to_double()
  let rows = []
  let targets = []
  for d in fitting {
    let u = d.u / pixel_scale
    let v = d.v / pixel_scale
    let x = (d.x - cx) / board_scale
    let y = (d.y - cy) / board_scale
    rows.push([u, v, 1.0, 0.0, 0.0, 0.0, -x * u, -x * v])
    targets.push(x)
    rows.push([0.0, 0.0, 0.0, u, v, 1.0, -y * u, -y * v])
    targets.push(y)
  }
  let transform = Registration::{
    h: solve_homography(rows, targets),
    pixel_scale,
    board_scale,
    cx,
    cy,
  }
  let residuals : Array[Json] = []
  let mut check_max = 0.0
  let mut fit_max = 0.0
  for d in datums {
    let (x, y) = transform.map(d.u, d.v)
    let error = distance(x - d.x, y - d.y)
    if d.check {
      check_max = check_max.max(error)
    } else {
      fit_max = fit_max.max(error)
    }
    residuals.push({
      "id": d.id,
      "independent_check": d.check,
      "error_mm": error,
    })
  }
  if check_max > max_error || fit_max > max_error {
    raise Invalid(
      "Photo registration rejected: fitting max \{fit_max} mm, independent check max \{check_max} mm exceed \{max_error} mm. Datum residuals: \{Json::array(residuals).stringify()}",
    )
  }
  let observations : Array[Json] = []
  for observation in array_property(manifest, "observations") {
    let basis = text_property(observation, "basis")
    if basis != "observed_surface_feature" && basis != "inferred_hypothesis" {
      raise Invalid(
        "Photo basis must be observed_surface_feature or inferred_hypothesis",
      )
    }
    let u = number_property(observation, "pixel_x")
    let v = number_property(observation, "pixel_y")
    if u < 0.0 || u >= width.to_double() || v < 0.0 || v >= height.to_double() {
      raise Invalid("Photo observation outside image")
    }
    let (x, y) = transform.map(u, v)
    let mut propagated = 0.0
    for du in [-pixel_error, pixel_error] {
      for dv in [-pixel_error, pixel_error] {
        let (a, b) = transform.map(u + du, v + dv)
        propagated = propagated.max(distance(a - x, b - y))
      }
    }
    observations.push({
      "id": text_property(observation, "id"),
      "claim": text_property(observation, "claim"),
      "basis": basis,
      "pixel_x": u,
      "pixel_y": v,
      "board_x_mm": x,
      "board_y_mm": y,
      "estimated_error_mm": propagated + fit_max.max(check_max) + datum_error,
      "error_scope": "local pixel perturbation plus datum uncertainty and observed residual; not a certified bound",
      "electrical_status": "unverified; annotation does not establish a net",
    })
  }
  {
    "schema": "moonwatt.pcb-photo.v1",
    "image": {
      "path": image_path,
      "sha256": @crypto.bytes_to_hex_string(@crypto.sha256(image)),
      "width": width,
      "height": height,
      "side": side,
      "pixel_frame": "raw encoded pixels, X right Y down; EXIF rotation not applied",
    },
    "manifest_sha256": @crypto.bytes_to_hex_string(
      @crypto.sha256(@utf8.encode(manifest.stringify())),
    ),
    "datum_source": datum_source,
    "landmarks": property(manifest, "landmarks"),
    "registration": {
      "model": "normalized planar homography",
      "coefficients": transform.h,
      "pixel_scale": pixel_scale,
      "board_scale_mm": board_scale,
      "board_center_mm": [cx, cy],
      "fit_max_error_mm": fit_max,
      "check_max_error_mm": check_max,
      "max_check_error_mm": max_error,
      "residuals": residuals,
      "pixel_uncertainty": pixel_error,
      "datum_uncertainty_mm": datum_error,
    },
    "observations": observations,
    "limitations": [
      "Manual landmark and identity claims are unverified", "Planar transform does not correct lens distortion or component height parallax",
      "Independent checks validate only their sampled locations; extrapolation is unqualified",
      "No hidden layers, BGA wiring, component internals or electrical connectivity recovered",
    ],
  }
}
