///|
fn string_field(value : Json, key : String) -> String {
  if value is Object(m) && m.get(key) is Some(String(s)) {
    s
  } else {
    ""
  }
}

///|
/// Exact research identity, including library prefix and original stock code.
/// Use only for fitted candidates. A match never approves a substitution.
pub fn research_signature(part : Json) -> Json {
  let fields = match part {
    { "source_fields": f, .. } => f
    _ => @json.null
  }
  [
    string_field(part, "value"),
    string_field(part, "footprint"),
    string_field(part, "specification"),
    string_field(fields, "存货编码"),
    string_field(fields, "symbol"),
  ]
}

///|
/// Group only the lookup work. Each index points back to one unmodified
/// ledger row, retaining its own placement, source and purchasing evidence.
pub fn research_groups(parts : Array[Json]) -> Json {
  let keys : Map[String, Array[Int32]] = Map([])
  let stocks : Map[String, Int32] = Map([])
  let missing : Array[Int32] = []
  let mut count = 0
  for i, p in parts {
    if string_field(p, "populate") != "assemble" {
      continue
    }
    count += 1
    let fields = match p {
      { "source_fields": f, .. } => f
      _ => @json.null
    }
    let stock = string_field(fields, "存货编码")
    let spec = string_field(p, "specification")
    if spec.is_empty() {
      missing.push(i)
    }
    let key = research_signature(p)
    let rows = keys.get_or_init(key.stringify(), () => [])
    if rows.is_empty() && stock != "" && stock != "0" {
      stocks[stock] = stocks.get(stock).unwrap_or(0) + 1
    }
    rows.push(i)
  }
  let groups : Array[Json] = []
  for rows in keys.values() {
    let p = parts[rows[0]]
    let fields = match p {
      { "source_fields": f, .. } => f
      _ => @json.null
    }
    let stock = string_field(fields, "存货编码")
    groups.push({
      "indices": rows,
      "stock": stock,
      "symbol": string_field(fields, "symbol"),
      "split": stocks.get(stock).unwrap_or(0) > 1,
    })
  }
  {
    "groups": groups,
    "placements": count,
    "missing": missing,
    "split_codes": stocks.values().filter(n => n > 1).count(),
  }
}

///|
/// Resolve each distinct report UUID once without generating graphics.
/// Report row numbers and repeated references remain intact in the input.
pub fn Copper::review_index(
  self : Copper,
  report : Json,
) -> Json raise InvestigationError {
  let digest = text_property(property(report, "source"), "sha256")
  if self.board.sha256 != digest {
    raise Invalid("Historical review belongs to a different PCB")
  }
  let drc = property(report, "drc")
  guard property(drc, "violations") is Array(rows) else {
    raise Invalid("Expected DRC rows")
  }
  let objects : Map[String, Json] = Map([])
  let mut references = 0
  let mut unresolved = 0
  for row in rows {
    if string_field(row, "severity") != "error" {
      continue
    }
    for item in array_property(row, "items") {
      references += 1
      let id = string_field(item, "uuid")
      if !objects.contains(id) {
        let result = property(
          self.locate(digest, [{ "uuid": id }], draw=false),
          "result",
        )
        objects[id] = array_property(result, "objects")[0]
      }
      if objects[id] is { "resolved": false, .. } {
        unresolved += 1
      }
    }
  }
  guard property(property(report, "assembly"), "parts") is Array(parts) else {
    raise Invalid("Expected assembly records")
  }
  self.board.envelope({
    "kind": "review_index",
    "references": references,
    "unresolved": unresolved,
    "objects": Json::object(objects),
    "features": review_features(rows, objects),
    "research": research_groups(parts),
  })
}
