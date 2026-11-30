///|
fn csv_rows(text : String) -> Array[Array[String]] raise InvestigationError {
  let rows = []
  let row = []
  let mut cell = StringBuilder()
  let mut quoted = false
  let mut p = 0
  let mut start = 0
  while p < text.length() {
    let c = text[p]
    if c == '"' {
      cell.write_string(text[start:p].to_owned())
      if quoted && p + 1 < text.length() && text[p + 1] == '"' {
        cell.write_char('"')
        p += 1
      } else {
        quoted = !quoted
      }
      start = p + 1
    } else if !quoted && (c == ',' || c == '\n') {
      cell.write_string(text[start:p].to_owned())
      row.push(cell.to_string())
      cell = StringBuilder()
      start = p + 1
      if c == '\n' {
        rows.push(row.copy())
        row.clear()
      }
    } else if !quoted && c == '\r' {
      cell.write_string(text[start:p].to_owned())
      start = p + 1
    }
    p += 1
  }
  if quoted {
    raise Invalid("Unclosed placement CSV quote")
  }
  cell.write_string(text[start:].to_owned())
  if !cell.to_string().is_empty() || !row.is_empty() {
    row.push(cell.to_string())
    rows.push(row)
  }
  rows
}

///|
/// Cross-check KiCad's independently exported placement table against every
/// footprint origin, side and rotation. Library centroid/rotation remains a
/// separate component-specific assembly check.
pub fn Board::check_placements(
  self : Board,
  text : String,
) -> Json raise InvestigationError {
  let rows = csv_rows(text)
  if rows.is_empty() ||
    rows[0] != ["Ref", "Val", "Package", "PosX", "PosY", "Rot", "Side"] {
    raise Invalid("Expected KiCad CSV placement header")
  }
  let by_ref : Map[String, Node] = Map([])
  for fp in self.footprints {
    by_ref[refdes(fp)] = fp
  }
  let seen : Map[String, Bool] = Map([])
  let errors : Array[Json] = []
  for row in rows[1:] {
    if row.length() != 7 {
      raise Invalid("Malformed placement row")
    }
    if seen.contains(row[0]) {
      raise Invalid("Duplicate placement reference")
    }
    seen[row[0]] = true
    guard by_ref.get(row[0]) is Some(fp) else {
      errors.push({ "reference": row[0], "issue": "unknown footprint" })
      continue
    }
    let (x, y) = point(fp.required("at"))
    let px = @string.parse_double(row[3]) catch {
      _ => raise Invalid("Invalid placement X")
    }
    let py = @string.parse_double(row[4]) catch {
      _ => raise Invalid("Invalid placement Y")
    }
    let rotation = @string.parse_double(row[5]) catch {
      _ => raise Invalid("Invalid placement rotation")
    }
    if !px.is_finite() || !py.is_finite() || !rotation.is_finite() {
      raise Invalid("Nonfinite placement value")
    }
    let delta = (rotation - angle(fp.required("at"))).abs() % 360.0
    let side = if fp.value("layer") == "F.Cu" { "top" } else { "bottom" }
    if (px - x.to_double() / 1000000.0).abs() > 0.000002 ||
      (py + y.to_double() / 1000000.0).abs() > 0.000002 ||
      (delta > 0.00001 && delta < 359.99999) ||
      row[6] != side {
      errors.push({
        "reference": row[0],
        "issue": "placement transform mismatch",
      })
    }
  }
  for reference, _ in by_ref {
    if !seen.contains(reference) {
      errors.push({ "reference": reference, "issue": "missing placement row" })
    }
  }
  self.envelope({
    "kind": "placement_check",
    "exported_rows": seen.length(),
    "footprints": self.footprints.length(),
    "mismatches": errors,
    "source_transform_check_passed": errors.is_empty(),
    "scope": "Every footprint must occur exactly once in this unfiltered export; footprint origin and source rotation only. JLC part-library pin-1 orientation, centroid and fitted/DNP policy require the assembly ledger and package drawings.",
  })
}
