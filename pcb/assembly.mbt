///|
fn csv_cell(s : String) -> String {
  "\"" + s.replace_all(old="\"", new="\"\"") + "\""
}

///|
/// Source-derived assembly ledger. In-house stock codes and display values are
/// never promoted to verified purchasing MPNs. Explicit DNP is preserved.
pub fn Board::assembly(
  self : Board,
  sheets : Array[Json],
) -> Json raise InvestigationError {
  let fields_by_ref : Map[String, Json] = Map([])
  let conflicts : Array[Json] = []
  for sheet in sheets {
    for component in array_property(sheet, "components") {
      let fields = property(component, "fields")
      guard fields is Object(f) &&
        f.get("Designator") is Some(String(reference)) else {
        continue
      }
      if fields_by_ref.get(reference) is Some(Object(previous)) {
        if previous.get("Value") != f.get("Value") ||
          previous.get("规格型号") != f.get("规格型号") {
          conflicts.push({
            "reference": reference,
            "issue": "schematic value/specification conflict",
          })
        }
      } else {
        fields_by_ref[reference] = fields
      }
    }
  }
  let parts : Array[Json] = []
  let bom = StringBuilder()
  let cpl = StringBuilder()
  bom.write_string(
    "Comment,Designator,Footprint,Manufacturer Part Number,Source specification,Procurement status,Populate\n",
  )
  cpl.write_string("Designator,Mid X,Mid Y,Layer,Rotation\n")
  let mut populated = 0
  let mut dnp = 0
  let mut mechanical = 0
  let mut no_schematic = 0
  let mut mpn_missing = 0
  for fp in self.footprints {
    let reference = refdes(fp)
    let f = match fields_by_ref.get(reference) {
      Some(Object(f)) => f
      _ => Map([])
    }
    fn read(key : String) -> String {
      match f.get(key) {
        Some(String(s)) => s
        _ => ""
      }
    }
    let v = value(fp)
    let specification = read("规格型号")
    fn explicit_dnp(s : String) -> Bool {
      s == "DNP" || s.has_suffix("_DNP") || s.has_suffix(" DNP")
    }
    let omit = explicit_dnp(v) ||
      explicit_dnp(read("Value")) ||
      explicit_dnp(read("Comment")) ||
      fp.children.any(n => {
        n.tag() == "attr" && n.children.any(c => c.atom == Some("dnp"))
      })
    let is_mechanical = fp.fields("pad").all(p => p.word(1).is_empty()) ||
      fp.word(1).contains(":Mark Point_") ||
      (reference.has_prefix("M") && fp.word(1).contains("HOLE"))
    let populate = if is_mechanical {
      "mechanical"
    } else if omit {
      "DNP"
    } else {
      "assemble"
    }
    if is_mechanical {
      mechanical += 1
    } else if omit {
      dnp += 1
    } else {
      populated += 1
    }
    let explicit = read("Manufacturer Part Number")
    let mpn = if explicit.is_empty() { read("MPN") } else { explicit }
    if !is_mechanical && !omit && f.is_empty() {
      no_schematic += 1
    }
    if !is_mechanical && !omit && mpn.is_empty() {
      mpn_missing += 1
    }
    let (x, y) = point(fp.required("at"))
    let side = if fp.value("layer") == "F.Cu" { "top" } else { "bottom" }
    let status = if is_mechanical || omit {
      "not purchased for assembly"
    } else if mpn.is_empty() {
      "source specification; purchasing MPN not verified"
    } else {
      "MPN from source; supplier/availability not verified"
    }
    let part : Json = {
      "reference": reference,
      "value": v,
      "footprint": fp.word(1),
      "specification": specification,
      "source_fields": f,
      "populate": populate,
      "mpn": mpn,
      "procurement_status": status,
      "x_mm": x.to_double() / 1000000.0,
      "y_mm": -y.to_double() / 1000000.0,
      "rotation_degrees": angle(fp.required("at")),
      "side": side,
      "evidence": fp.span.json(),
    }
    parts.push(part)
    bom.write_string(
      [v, reference, fp.word(1), mpn, specification, status, populate]
      .map(csv_cell)
      .join(",") +
      "\n",
    )
    if populate == "assemble" {
      cpl.write_string(
        [
          reference,
          (x.to_double() / 1000000.0).to_string(),
          (-y.to_double() / 1000000.0).to_string(),
          side,
          angle(fp.required("at")).to_string(),
        ]
        .map(csv_cell)
        .join(",") +
        "\n",
      )
    }
  }
  self.envelope({
    "kind": "assembly_ledger",
    "parts": parts,
    "source_sheets": sheets,
    "assemble": populated,
    "dnp": dnp,
    "mechanical": mechanical,
    "missing_schematic": no_schematic,
    "missing_verified_mpn": mpn_missing,
    "conflicts": conflicts,
    "bom_csv": bom.to_string(),
    "cpl_csv": cpl.to_string(),
    "placement_frame": "Absolute board X, negated board Y, mm; bottom X not mirrored; footprint origin/rotation, not verified JLC part-library centroid/rotation",
    "release_status": "engineering_review_required",
  })
}
