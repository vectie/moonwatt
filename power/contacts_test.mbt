///|
test "four-pin copper with a common feed and unequal contact resistance conserves power" {
  // 3 mΩ before the split, 1 mΩ private lead per pin.
  let z = Array::makei(4, i => {
    Array::makei(4, j => if i == j { 4.0 } else { 3.0 })
  })
  let equal = @power.split_contacts(z, [9, 9, 9, 9], 1, 1)
  assert_true(equal.amps.all(i => (i - 0.25).abs() < 1.0e-10))
  assert_true((equal.mv - 5.5).abs() < 1.0e-10 && equal.spread < 1.0e-10)
  let aged = @power.split_contacts(z, [9, 9, 9, 19], 1, 1.4)
  assert_true((aged.amps[3] - 0.2).abs() < 1.0e-10)
  assert_true((aged.amps[0] - 0.4).abs() < 1.0e-10)
  assert_true(
    (aged.heat.fold(init=aged.copper, (a, b) => a + b) - aged.mv * 1.4).abs() <
    1.0e-9,
  )
  assert_true(z[0] == [4, 3, 3, 3])
}

///|
test "a missing pin or malformed copper matrix cannot produce a sharing estimate" {
  let z = Array::make(4, [1.0, 1, 1, 1])
  for bad in [[0.0, 1, 1, 1], [-1.0, 1, 1, 1], [10.0, 10, 10]] {
    assert_true(
      (Some(@power.split_contacts(z, bad, 1, 1)) catch { _ => None }) is None,
    )
  }
  for partial in [[], [[1.0]], Array::make(4, [1.0, 1, 1])] {
    assert_true(
      (Some(@power.split_contacts(partial, [10, 10, 10, 10], 1, 1)) catch {
        _ => None
      })
      is None,
    )
  }
}
