///|
test "Wolong cues are unique within the chapter and cannot spill to neighbours" {
  let lines = [
    "1\n00:00:01,000 --> 00:00:02,000\n过孔", "2\n00:00:03,330 --> 00:00:05,000\n过孔",
    "3\n00:00:05,000 --> 00:00:07,000\n参考面",
  ]
  let (cue, time) = wl_anchor(lines, 2, 3, "过孔")
  assert_eq(cue, 2)
  assert_eq(time, "00:00:03,330")
  for
    (a, b, term) in [
      (1, 2, "过孔"),
      (1, 2, "参考面"),
      (0, 3, "过孔"),
      (3, 4, "参考面"),
    ] {
    assert_true(
      (Some(wl_anchor(lines, a, b, term)) catch { _ => None }) is None,
    )
  }
}

///|
test "Wolong guidance requires compatible board metrics and stays at L1" {
  let topics : Array[Json] = []
  let checks : Array[Json] = []
  for (n, term, topic, advice, action, d, k) in wl_rules() {
    topics.push({
      "origin": wl_origin(term),
      "clip": n,
      "volume": (n - 1) / 15 + 1,
      "chapter": (n - 1) % 15 + 1,
      "topic": topic,
      "verify": action,
      "decision": advice,
      "domain": d,
      "key": k,
      "cue": 1,
      "time": "00:00:00,000",
    })
    checks.push({ "domain": d, "key": k, "state": "unknown", "level": 0 })
  }
  let hashes = Array::make(
    6,
    Json::string(
      "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
    ),
  )
  let catalog : Json = {
    "contract": "moonwatt.wolong.v1",
    "level": 1,
    "clips": 86,
    "captions_sha256": hashes,
    "topics": topics,
  }
  let packet : Json = { "checks": checks }
  let before = packet.stringify()
  wl_validate(catalog, [packet])
  if topics[0] is Object(row) {
    let before_origin = row["origin"]
    row["origin"] = Json::string("画面观察")
    assert_true(
      (Some(wl_validate(catalog, [packet])) catch { _ => None }) is None,
    )
    row["origin"] = before_origin
  }
  assert_eq(packet.stringify(), before)
  assert_true((Some(wl_validate(catalog, [])) catch { _ => None }) is None)
  if catalog is Object(fields) {
    fields["level"] = Json::number(5)
  }
  assert_true(
    (Some(wl_validate(catalog, [packet])) catch { _ => None }) is None,
  )
}
