///|
/// Keep the potentially long CSV in the worker. Remapping channels must
/// always use the source identified by the current panel.
fn wave_request(req : Json, bytes : Bytes) -> Json raise {
  let cmd = text(req, "command")
  if cmd == "wave-open" {
    let csv = @power.read_wave(@utf8.decode(bytes, ignore_bom=true))
    let hash = @crypto.bytes_to_hex_string(@crypto.sha256(bytes))
    session.wave = Some((hash, csv))
    return {
      "command": cmd,
      "sha256": hash,
      "name": text(req, "name"),
      "columns": csv.columns,
      "generated": csv.generated,
      "count": csv.data[0].length(),
    }
  }
  guard session.wave is Some((hash, csv)) && text(req, "sha256") == hash else {
    raise @power.Invalid("Capture changed. Reopen the original CSV.")
  }
  let mapping : @power.WaveMap = @json.from_json(field(req, "mapping"))
  let start : Double = @json.from_json(field(req, "start"))
  let w = csv.align(mapping, start)
  if cmd == "wave-fit" || cmd == "wave-drive" {
    let values : Map[String, Double] = @json.from_json(field(req, "values"))
    if cmd == "wave-drive" {
      return {
        "command": cmd,
        "sha256": hash,
        "capture": @json.to_json(@power.replay_current(values, w)),
      }
    }
    let replay = @power.fit_rail(values, w)
    return { "command": cmd, "sha256": hash, "replay": @json.to_json(replay) }
  }
  { "command": cmd, "sha256": hash, "window": @json.to_json(w) }
}
