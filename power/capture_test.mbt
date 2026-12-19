///|
test "a malformed or incomplete capture never fabricates samples" {
  for
    p in [
      { "start": 100.0, "width": 100.0 },
      { "start": 4.0, "width": 0.0 },
      { "start": 4.0, "width": 30.0 },
    ] {
    assert_true(
      (Ok(@power.simulate("elf", p)) catch { e => Err(e) })
      is Err(@power.Invalid(_)),
    )
    assert_true(
      (Ok(@power.simulate("unknown", p)) catch { e => Err(e) })
      is Err(@power.Invalid(_)),
    )
  }
}

///|
test "capture JSON preserves all samples and both pulse edges" {
  let trace = @power.simulate("rlc", {
    "start": 10,
    "width": 25,
    "R": 5,
    "L": 10,
    "C": 10,
    "vin": 5,
    "gate": 5,
    "ron": 30,
    "dcr": 30,
    "vf": 0.5,
    "esr": 5,
    "esl": 1,
  })
  let y = trace.signals["Gate"]
  assert_eq(y.length(), 10801)
  assert_eq(y[599], 0.0)
  assert_eq(y[600], 5.0)
  assert_eq(y[2099], 5.0)
  assert_eq(y[2100], 0.0)
  let roundtrip : @power.Capture = @json.from_json(@json.to_json(trace))
  assert_true(trace == roundtrip)
}
