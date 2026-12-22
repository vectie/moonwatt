///|
fn stub(
  id : String,
  x : Int32,
  y : Int32,
  net : String,
  back~ : Bool = false,
) -> @t1.Part {
  {
    id,
    x,
    y,
    w: 900,
    h: 900,
    height: 1200,
    group: if back {
      "Rear cell"
    } else {
      "Cell"
    },
    fit: "FIT",
    footprint: "fixture",
    mpn: "",
    value: "",
    pads: [{ id: "1", name: "1", net, x, y, w: 600, h: 600, drill: 0, }],
  }
}

///|
test "cold placement does not depend on input ordering or movable coordinates" {
  let a = stub("P1", 4500, 7200, "A")
  let b = stub("U1", 8300, 2750, "A")
  let c = stub("U2", 11340, 6840, "A")
  let left = netplace([a, b, c], ["P1"], 22000, 15000, passes=2)
  let right = netplace(
    [@opt.place(c, 0, 0), @opt.place(b, 30000, 0), a],
    ["P1"],
    22000,
    15000,
    passes=2,
  )
  assert_true(left == right && left[0] == a)
  for i, p in left {
    assert_true(p.x > 0 && p.y > 0)
    for j, q in left {
      if j != i {
        assert_true((p.x - q.x).abs().max((p.y - q.y).abs()) >= 1200)
      }
    }
  }
}

///|
test "reserve a wider channel for traces without moving the fixed connector" {
  let a = stub("P1", 7300, 6100, "A")
  let b = stub("R1", 1500, 1450, "A")
  let narrow = netplace([a, b], ["P1"], 18000, 13200)
  let wide = netplace([a, b], ["P1"], 18000, 13200, space=1000)
  assert_true(narrow[0] == a && wide[0] == a)
  assert_true(spans(narrow)["A"] < spans(wide)["A"])
  assert_true(spans(wide)["A"] >= 1.9)
}

///|
test "backside stacking is allowed across SMDs but blocked by a through pin" {
  let a = stub("P1", 6200, 6700, "N")
  let b = stub("C1", 7500, 7200, "N", back=true)
  let drilled = { ..a, pads: [{ ..a.pads[0], drill: 300, }], }
  assert_true(fits_site(b, a.x, a.y, [a], 300))
  assert_false(fits_site(b, a.x, a.y, [drilled], 300))
}

///|
test "HPWL uses individual terminals and ignores pads without a network" {
  let a = stub("A", 1700, 2300, "M")
  let b = stub("B", 8700, 4600, "M")
  let c = stub("C", 10500, 1800, "")
  let result = spans([a, b, c])
  assert_eq(result.length(), 1)
  assert_eq(result["M"], 9.3)
}
