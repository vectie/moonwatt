///|
fn sha(bytes : Bytes) -> String {
  @crypto.bytes_to_hex_string(@crypto.sha256(bytes))
}

///|
/// Extract component-owned purchasing parameters from a schematic, preserving
/// record indices, original values and the exact source hash. Library stock IDs
/// are evidence, not substituted manufacturer part numbers.
pub fn Altium::schematic_bom(
  self : Altium,
  path~ : String,
) -> Json raise InvestigationError {
  let records = self.records("FileHeader")
  let parts : Map[Int32, Map[String, String]] = Map([])
  for i, r in records {
    if i > 0 && r.get("RECORD") == Some("1") {
      // OwnerIndex excludes the initial FileHeader record; binary records still
      // occupy an index. IndexInSheet is unrelated to this ownership index.
      parts[i - 1] = {
        "symbol": r.get("LibReference").unwrap_or(""),
        "unique_id": r.get("UniqueID").unwrap_or(""),
      }
    }
  }
  for r in records {
    if r.get("RECORD") != Some("41") && r.get("RECORD") != Some("34") {
      continue
    }
    let owner = @string.parse_int(r.get("OwnerIndex").unwrap_or("-1")) catch {
      _ => -1
    }
    if parts.get(owner) is Some(fields) &&
      r.get("Name") is Some(name) &&
      r.get("Text") is Some(text) {
      if name == "Designator" ||
        name == "Comment" ||
        !name.has_prefix("PinUnique") {
        fields[name] = text
      }
    }
  }
  let components : Array[Json] = []
  for owner, fields in parts {
    components.push({ "owner_record": owner, "fields": fields })
  }
  {
    "path": path,
    "sha256": sha(self.bytes),
    "records": records.length(),
    "components": components,
  }
}

///|
fn altium_mm(s : String) -> Double raise InvestigationError {
  let text = s.trim().to_owned()
  let (n, scale) = if text.has_suffix("mil") {
    (text[:text.length() - 3].to_owned(), 0.0254)
  } else if text.has_suffix("mm") {
    (text[:text.length() - 2].to_owned(), 1.0)
  } else {
    raise Invalid("Altium dimension has no recognized unit: " + s)
  }
  let value = @string.parse_double(n) catch {
    _ => raise Invalid("Invalid Altium dimension")
  }
  if !value.is_finite() || value.abs() > 100000.0 {
    raise Invalid("Altium dimension out of range")
  }
  value * scale
}

///|
fn altium_layer(s : String) -> String {
  match s {
    "TOP" => "F.Cu"
    "MID1" => "In1.Cu"
    "MID4" => "In2.Cu"
    "BOTTOM" => "B.Cu"
    _ => s
  }
}

///|
/// Independent source comparison of every footprint origin, rotation, layer and
/// pattern, plus original stackup parameters. Does not certify omitted geometry.
pub fn Board::compare_altium(
  self : Board,
  original : Bytes,
) -> Json raise InvestigationError {
  let archive = Altium::parse(original)
  let components = archive.records("Components6/Data")
  let by_ref : Map[String, Node] = Map([])
  for fp in self.footprints {
    by_ref[refdes(fp)] = fp
  }
  let mismatches : Array[Json] = []
  let mut dx : Double? = None
  let mut dy : Double? = None
  let mut max_position_error = 0.0
  for r in components {
    let reference = r.get("SOURCEDESIGNATOR").unwrap_or("")
    guard by_ref.get(reference) is Some(fp) else {
      mismatches.push({
        "reference": reference,
        "issue": "missing imported footprint",
      })
      continue
    }
    let x = altium_mm(r.get("X").unwrap_or(""))
    let y = -altium_mm(r.get("Y").unwrap_or(""))
    let (fx, fy) = point(fp.required("at"))
    let fx = fx.to_double() / 1000000.0
    let fy = fy.to_double() / 1000000.0
    if dx is None {
      dx = Some(fx - x)
      dy = Some(fy - y)
    }
    let error = distance(fx - x - dx.unwrap(), fy - y - dy.unwrap())
    max_position_error = max_position_error.max(error)
    let rot = @string.parse_double(r.get("ROTATION").unwrap_or("0").trim()) catch {
      _ => raise Invalid("Invalid original rotation")
    }
    let rotation_error = (angle(fp.required("at")) - rot).abs() % 360.0
    let pattern = r.get("PATTERN").unwrap_or("")
    let normalized_pattern = pattern
      .split("/")
      .last()
      .unwrap_or(pattern[:])
      .to_owned()
    if error > 0.00001 ||
      (rotation_error > 0.00001 && rotation_error < 359.99999) ||
      altium_layer(r.get("LAYER").unwrap_or("")) != fp.value("layer") ||
      !fp.word(1).has_suffix(":" + normalized_pattern) {
      mismatches.push({
        "reference": reference,
        "position_error_mm": error,
        "rotation_error_degrees": rotation_error,
        "original_pattern": pattern,
        "imported_footprint": fp.word(1),
        "original_layer": r.get("LAYER").unwrap_or(""),
      })
    }
  }
  let board = archive.records("Board6/Data")
  if board.length() != 1 {
    raise Invalid("Expected one Altium board parameter record")
  }
  let stack : Array[Json] = []
  let mut thickness = 0.0
  for i in 0..<100 {
    let prefix = "V9_STACK_LAYER\{i}_"
    guard board[0].get(prefix + "NAME") is Some(name) else { break }
    let copper = board[0].get(prefix + "COPTHICK")
    let dielectric = board[0].get(prefix + "DIELHEIGHT")
    let t = match (copper, dielectric) {
      (Some(s), _) | (_, Some(s)) => altium_mm(s)
      _ => 0.0
    }
    thickness += t
    stack.push({
      "name": name,
      "thickness_mm": t,
      "material": board[0].get(prefix + "DIELMATERIAL").unwrap_or(""),
      "epsilon_r": board[0].get(prefix + "DIELCONST").unwrap_or(""),
      "loss_tangent": board[0].get(prefix + "DIELLOSSTANGENT").unwrap_or(""),
    })
  }
  self.envelope({
    "kind": "altium_comparison",
    "original_sha256": sha(original),
    "original_components": components.length(),
    "imported_components": self.footprints.length(),
    "translation_mm": [dx.unwrap_or(0.0), dy.unwrap_or(0.0)],
    "max_position_error_mm": max_position_error,
    "footprint_mismatches": mismatches,
    "original_stackup": stack,
    "original_total_thickness_mm": thickness,
    "primitive_comparison": self.compare_primitives(
      archive,
      dx.unwrap_or(0.0),
      dy.unwrap_or(0.0),
    ),
    "imported_total_thickness_mm": self.root
    .required("general")
    .value("thickness"),
    "scope": "Independent CFB component/stackup extraction; all primitive, rule, mask and library transformations require separate validation",
  })
}
