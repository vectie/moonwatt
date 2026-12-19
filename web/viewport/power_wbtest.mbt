///|
test "every ELF power probe has the same millimetre position in the scene and copper bundle" {
  let pads = p(p(node_module("./public/elf-power.json"), "copper"), "pads")
  let keys = items(c(g("Object"), "keys", [pads]))
  let parts : Map[String, V] = Map([])
  for part in items(node_module("./web/elf-placements.json")) {
    parts[s(part, "ref")] = part
  }
  assert_eq(keys.length(), 353)
  for k in keys {
    let key = k.to_string()
    guard key.split(":").to_array() is [id, num] &&
      parts.get(id.to_owned()) is Some(part) &&
      pin_at(part, num.to_owned()) is Some(pad) else {
      fail("Unknown " + key)
    }
    let record = p(pads, key)
    let (x, y) = pad_xy(part, pad)
    guard (n(record, "x") - x).abs() < 0.001 &&
      (n(record, "y") - y).abs() < 0.001 else {
      fail(
        "\{key} · expected \{n(record,"x")},\{n(record,"y")}, scene \{x},\{y}",
      )
    }
    assert_eq(s(record, "net"), s(pad, "net"))
  }
}
