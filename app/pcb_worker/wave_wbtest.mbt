///|
test "worker retains the exact CSV for remapping and rejects stale fingerprints" {
  let bytes = b"Time,CH1,CH2\n0,5.01,0.01\n1,5,0.05\n2,4.99,0.05"
  let header = run(
    "{\"command\":\"wave-open\",\"name\":\"scope.csv\"}", bytes, b"",
  )
  let hash = text(header, "sha256")
  assert_eq(hash, @crypto.bytes_to_hex_string(@crypto.sha256(bytes)))
  let m : @power.WaveMap = {
    time: 0,
    voltage: 1,
    current: 2,
    us_per_unit: 1,
    volts_per_unit: 1,
    amps_per_unit: 2,
    trigger_us: 0,
  }
  fn align(mapping : @power.WaveMap) -> Json raise {
    let packet : Json = {
      "command": "wave-align",
      "mapping": @json.to_json(mapping),
      "start": 40,
      "sha256": hash,
    }
    run(packet.stringify(), b"", b"")
  }
  let w : @power.WaveWindow = @json.from_json(field(align(m), "window"))
  assert_eq(w.current[60], 0.1)
  assert_eq(text(align({ ..m, current: 1, }), "command"), "wave-error")
  assert_eq(
    text(run("{\"command\":\"wave-open\"}", b"broken", b""), "command"),
    "wave-error",
  )
  assert_eq(text(align(m), "command"), "wave-align")
  ignore(
    run(
      "{\"command\":\"wave-open\",\"name\":\"scope.csv\"}", b"0,1\n1,1\n2,1", b"",
    ),
  )
  assert_eq(text(align(m), "command"), "wave-error")
}
