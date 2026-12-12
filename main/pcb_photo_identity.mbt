///|
/// Freeze old endpoint keys before relabeling so existing trace records
/// cannot drift to a different pad with the same observed text.
fn PcbInspector::identify_mark(
  m : PcbInspector,
  index : Int32,
  candidate : Bool,
) -> PcbInspector {
  guard !m.busy && index >= 0 && pj(m.project) is Object(fields) else {
    return m
  }
  let pads = pa(pg(Json::object(fields), "pads"))
  let ids = @investigation.photo_mark_ids(pads)
  guard index < pads.length() && pads[index] is Object(old) else { return m }
  let (reference, pin, value, owner) = if candidate {
    let report = pj(m.photo_report)
    guard m.loaded &&
      pg(report, "project") == Json::object(fields) &&
      ps(Json::object(fields), "source_sha256") == pcb_digest(m.catalog) &&
      pa(pg(report, "nodes")).get(index) is Some(node) &&
      ps(node, "id") == ids[index] else {
      return {
        ..m,
        error: "Reconstruct the marks on the matching board first.",
      }
    }
    let found = pg(node, "source_match")
    let c = if ps(found, "owner") != "" {
      found
    } else if ps(found, "status").has_prefix("candidate") &&
      pa(pg(found, "candidates")) is [one] {
      one
    } else {
      return {
        ..m,
        error: "This observation needs a unique source candidate.",
      }
    }
    (ps(c, "reference"), ps(c, "pin"), ps(c, "value"), ps(c, "owner"))
  } else {
    (m.photo_ref, m.pin, m.value, "")
  }
  guard reference != "" && pin != "" else {
    return { ..m, error: "Provide the observed reference and pin.", }
  }
  let changed = old.copy()
  changed["reference"] = Json::string(reference)
  changed["pin"] = Json::string(pin)
  changed["value"] = Json::string(
    if value == "" {
      "Unspecified"
    } else {
      value
    },
  )
  changed["source_owner"] = Json::string(owner)
  changed["identity_confirmed"] = Json::boolean(true)
  fields["pads"] = Json::array(
    pads.mapi((i, p) => {
      guard p is Object(obj) else { return p }
      let mark = if i == index { changed } else { obj.copy() }
      mark["mark_id"] = Json::string(ids[i])
      Json::object(mark)
    }),
  )
  {
    ..m,
    project: Json::object(fields).stringify(indent=2),
    photo_report: "{}",
    tab: "photo",
    error: "",
    notice: "Label recorded for \{ids[index]}. Reconstruct to recheck the evidence.",
  }
}
