///|
test "joint placement can prefer a worse local site for a much shorter shared bus" {
  let costs = [[0.0, 2.0], [3.0, 0.0]]
  let plans = floorplan(costs, 4, (_, a, _, b) => {
    Some(if a == b { 0.0 } else { 10.0 })
  })
  assert_eq(plans[0].picks, [1, 1])
  assert_eq(plans[0].cost, 2.0)
  assert_eq(plans.length(), 4)
}

///|
test "propagate connector pitch across a chain before truncating to a single beam slot" {
  let sites = [[0.0, 3.0], [0.0, 2.0], [0.0]]
  let r = floorplan(sites, 1, (i, a, j, b) => {
    if (i == 1 && j == 0 && a != b) || (i == 2 && j == 1 && b == 0) {
      None
    } else {
      Some(0.0)
    }
  })
  assert_eq(r.length(), 1)
  assert_eq(r[0].picks, [1, 1, 0])
}

///|
test "unroutable or conflicting sites never yield partial assignments" {
  for costs in [[[1.0], []], [[0.0], [0.0]]] {
    assert_true(floorplan(costs, 10, (_, _, _, _) => None).is_empty())
  }
  assert_true(floorplan([[1.0]], 0, (_, _, _, _) => None).is_empty())
  let impossible = floorplan([[0.0, 0.0], [0.0, 0.0], [0.0, 0.0]], 4, (
    _,
    a,
    _,
    b,
  ) => if a == b { None } else { Some(0.0) })
  assert_true(impossible.is_empty())
}

///|
test "bounded search matches exhaustive search on small arbitrary interaction tables" {
  for seed in 1..<=12 {
    let sites = Array::makei(3, i => {
      Array::makei(3, j => ((seed * i + 7 * j) % 11).to_double())
    })
    fn pair(i : Int32, a : Int32, j : Int32, b : Int32) -> Double? {
      let k = (seed + i * a + j * b + 3 * a + 5 * b) % 9
      if k == 0 {
        None
      } else {
        Some(k.to_double())
      }
    }
    let mut exact = 1.0e9
    for a in 0..<3 {
      for b in 0..<3 {
        for c in 0..<3 {
          if pair(1, b, 0, a) is Some(x) &&
            pair(2, c, 0, a) is Some(y) &&
            pair(2, c, 1, b) is Some(z) {
            exact = exact.min(
              sites[0][a] + sites[1][b] + sites[2][c] + x + y + z,
            )
          }
        }
      }
    }
    let result = floorplan(sites, 27, pair)
    assert_eq(if result.is_empty() { 1.0e9 } else { result[0].cost }, exact)
  }
}
