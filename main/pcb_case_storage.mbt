///|
/// Only copper-dc/1 uses the baseline table. Keep the wire document intact
/// for the case digest. Editors and replay always see complete results.
fn pack_trials(items : Array[Json]) -> (Array[Json], Map[String, Json]) {
  let baselines : Map[String, Json] = Map([])
  let records = items.map(item => {
    guard ps(item, "solver") == "copper-dc/1" && item is Object(fields) else {
      return item
    }
    let before = pg(item, "before")
    let id = pcb_hash(before.stringify())
    baselines[id] = before
    let pointer : Json = { "baseline_sha256": id }
    let saved = fields.copy()
    saved["before"] = pointer
    if pg(item, "after") == before {
      saved["after"] = pointer
    }
    Json::object(saved)
  })
  (records, baselines)
}

///|
fn unpack_trials(record : Json) -> Array[Json]? {
  if ps(record, "schema") != "moonwatt.case.v2" {
    return Some([])
  }
  let table = pg(record, "baselines")
  let verified : Map[String, Json] = Map([])
  let trials : Array[Json] = []
  for item in pa(pg(record, "experiments")) {
    if ps(item, "solver") != "copper-dc/1" {
      trials.push(item)
      continue
    }
    guard item is Object(fields) &&
      pg(item, "before") is { "baseline_sha256": String(id), .. } else {
      return None
    }
    if !verified.contains(id) {
      let result = pg(table, id)
      guard result is Object(_) && pcb_hash(result.stringify()) == id else {
        return None
      }
      verified[id] = result
    }
    let full = fields.copy()
    full["before"] = verified[id]
    if pg(item, "after") is { "baseline_sha256": String(key), .. } {
      guard key == id else { return None }
      full["after"] = verified[id]
    }
    trials.push(Json::object(full))
  }
  Some(trials)
}
