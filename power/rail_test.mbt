///|
fn example_rail() -> Map[String, Double] {
  {
    "start": 40,
    "width": 80,
    "edge": 1,
    "base": 0.1,
    "pulse": 0.6,
    "drive": 3.3,
    "rf": 40,
    "lf": 12,
    "rr": 20,
    "lr": 6,
    "esr": 8,
    "esl": 0.6,
  }
}

///|
test "two-terminal RL step agrees with both path drops and resistive dissipation" {
  let x = @power.simulate("rail", example_rail()).signals
  for
    (k, i, di) in [
      (0, 0.1, 0.0),
      (2430, 0.35, 0.5),
      (3600, 0.6, 0.0),
      (7230, 0.35, -0.5),
      (10800, 0.1, 0.0),
    ] {
    let feed = i * 0.04 + di * 0.012
    let back = i * 0.02 + di * 0.006
    assert_true((x["Supply drop"][k] - feed).abs() < 1.0e-9)
    assert_true((x["Ground rise"][k] - back).abs() < 1.0e-9)
    assert_true((x["Rail"][k] - (3.3 - feed - back)).abs() < 1.0e-9)
    assert_true((x["Path loss"][k] - i * i * 0.06).abs() < 1.0e-9)
    assert_eq(x["Cap"][k], 0.0)
  }
}

///|
test "remote capacitor charges against the source reference without crossing the return filter" {
  let values = example_rail()
  values["remote/C97"] = 0.47
  let x = @power.simulate("rail", values).signals
  values["shunt/C98"] = 0.01
  values["shunt/C99"] = 0.1
  let split = @power.simulate("rail", values).signals
  assert_true((x["Source"][2420] - x["Return"][2420]).abs() > 1.0e-4)
  assert_true((x["Return"][2420] - x["Load"][2420]).abs() < 1.0e-8)
  assert_true((split["Return"][2420] - split["Load"][2420]).abs() > 1.0e-5)
  for i in 0..<10801 {
    assert_true(
      (split["Source"][i] - split["Load"][i] - split["Cap"][i]).abs() < 1.0e-8,
    )
    assert_true(
      (split["Rail"][i] + split["Ground rise"][i] - split["Pad"][i]).abs() <
      1.0e-8,
    )
    assert_true(
      (split["Pad"][i] + split["Supply drop"][i] - 3.3).abs() < 1.0e-8,
    )
  }
}

///|
test "convergence, initial condition, extra capacitance and removal" {
  let values = example_rail()
  values["shunt/test"] = 10
  let x = @power.simulate("rail", values).signals
  let y = @power.simulate("rail", values, rate=120).signals
  assert_true((x["Rail"][0] - 3.294).abs() < 1.0e-10)
  assert_true((x["Rail"][5000] - 3.264).abs() < 1.0e-9)
  for i in 0..<10801 {
    assert_true((x["Rail"][i] - y["Rail"][2 * i]).abs() < 0.001)
  }
  values["shunt/test"] = 0
  let open = @power.simulate("rail", values).signals
  assert_eq(open, @power.simulate("rail", example_rail()).signals)
  assert_true(x["Rail"][2430] > open["Rail"][2430])
}

///|
test "no fictitious negative steady-state operating point or incomplete pulse" {
  for
    (key, value) in [
      ("rf", 0.0),
      ("rr", 0.0),
      ("pulse", 100.0),
      ("drive", 0.0),
      ("drive", 0.01),
      ("edge", 61.0),
      ("edge", 0.0),
      ("shunt/C", -1.0),
      ("remote/C", -1.0),
    ] {
    let values = example_rail()
    values[key] = value
    let result = Ok(@power.simulate("rail", values)) catch { e => Err(e) }
    assert_true(result is Err(@power.Invalid(_)))
  }
}
