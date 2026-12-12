///|
#derive(Eq)
struct PartLibrary {
  entries : Array[Json]
  removed : Json
  position : Int32
  draft : Map[String, String]
}

///|
fn PartLibrary::new() -> PartLibrary {
  { entries: [], removed: @json.null, position: -1, draft: Map([]), }
}

///|
fn PartLibrary::export_json(self : PartLibrary) -> Json {
  { "schema": "moonwatt.parts.v1", "entries": self.entries }
}

///|
let research_fields : Array[(String, String)] = [
  ("part-mpn", "Candidate manufacturer and order code"),
  ("part-evidence", "Datasheet or source evidence"),
  ("part-electrical", "Electrical limits and parameters"),
  ("part-package", "Package and pinout evidence"),
  ("part-model", "Simulation model and assumptions"),
  ("part-example", "Example circuit and test evidence"),
  ("part-supplier", "Supplier evidence and alternatives"),
]

///|
fn can_share_research(part : Json) -> Bool {
  ["specification", "footprint", "value"].all(field => {
    ps(part, field).trim() != ""
  })
}

///|
fn PartLibrary::lookup(
  self : PartLibrary,
  part : Json,
  report : String,
) -> Array[Json] {
  if ps(part, "populate") != "assemble" {
    return []
  }
  let signature = @investigation.research_signature(part)
  let complete = can_share_research(part)
  self.entries.filter(e => {
    pg(e, "signature") == signature &&
    (
      complete ||
      (ps(e, "report") == report && ps(e, "reference") == ps(part, "reference"))
    )
  })
}

///|
fn PcbInspector::remove_candidate(
  m : PcbInspector,
  index : Int32,
) -> PcbInspector {
  let lib = m.library
  guard !m.busy && index >= 0 && lib.entries.get(index) is Some(removed) else {
    return m
  }
  let entries = lib.entries.copy()
  ignore(entries.remove(index))
  {
    ..m,
    library: { ..lib, entries, removed, },
    notice: "Candidate removed from this browser. The assembly ledger is unchanged.",
    error: "",
  }
}

///|
fn PcbInspector::undo_candidate_removal(m : PcbInspector) -> PcbInspector {
  guard !m.busy && m.library.removed != @json.null else { return m }
  let next = m.merge_library({
    "schema": "moonwatt.parts.v1",
    "entries": [m.library.removed],
  })
  { ..next, library: { ..next.library, removed: @json.null, }, }
}

///|
fn PcbInspector::record_part(m : PcbInspector) -> PcbInspector {
  let parts = pa(pg(pg(m.fabrication, "assembly"), "parts"))
  guard m.matched() &&
    m.library.position >= 0 &&
    parts.get(m.library.position) is Some(part) &&
    ps(part, "populate") == "assemble" else {
    return { ..m, error: "Choose a fitted candidate on the matching board.", }
  }
  let data : Map[String, Json] = Map([])
  for key, v in m.library.draft {
    data[key] = Json::string(v)
  }
  let fields = Json::object(data)
  let entry : Json = {
    "signature": @investigation.research_signature(part),
    "design": pcb_digest(m.catalog),
    "report": m.journal.report_hash,
    "reference": ps(part, "reference"),
    "fields": fields,
    "state": "candidate",
  }
  if ps(fields, "part-evidence").trim() == "" ||
    ps(fields, "part-mpn").trim() == "" {
    return { ..m, error: "Enter a candidate order code and its evidence.", }
  }
  let result = m.merge_library({
    "schema": "moonwatt.parts.v1",
    "entries": [entry],
  })
  { ..result, library: { ..result.library, draft: Map([]), }, }
}

///|
fn PcbInspector::merge_library(m : PcbInspector, data : Json) -> PcbInspector {
  let invalid = {
    ..m,
    busy: false,
    error: "Expected a MoonWatt candidate research library. Existing records were kept.",
  }
  guard data is { "schema": "moonwatt.parts.v1", "entries": Array(rows), .. } else {
    return invalid
  }
  let entries = m.library.entries.copy()
  let seen : Map[String, Bool] = Map([])
  for entry in entries {
    seen[entry.stringify()] = true
  }
  for entry in rows {
    guard entry
      is {
        "signature": [String(_), String(_), String(_), String(_), String(_)],
        "design": String(hash),
        "report": String(report),
        "reference": String(reference),
        "fields": Object(fields),
        "state": "candidate",
        ..
      } &&
      hash.length() == 64 &&
      report.length() == 64 &&
      reference != "" &&
      ps(Json::object(fields), "part-mpn").trim() != "" &&
      ps(Json::object(fields), "part-evidence").trim() != "" else {
      return invalid
    }
    let key = entry.stringify()
    if !seen.contains(key) {
      entries.push(entry)
      seen[key] = true
    }
  }
  {
    ..m,
    busy: false,
    error: "",
    library: { ..m.library, entries, },
    notice: "Local research records · \{entries.length()}. Check each placement separately.",
  }
}

///|
fn PcbInspector::restore_library(m : PcbInspector) -> PcbInspector {
  let raw = read_parts()
  if raw == "" {
    return m
  }
  let restored = m.merge_library(pj(raw))
  { ..restored, notice: m.notice, }
}

///|
extern "js" fn read_parts() -> String =
  #| () => {try {return localStorage.getItem("moonwatt.parts.v1") || ""} catch {return ""}}

///|
extern "js" fn save_parts(raw : String) -> Bool =
  #| raw=>{try {localStorage.setItem("moonwatt.parts.v1",raw);return true} catch {return false}}
