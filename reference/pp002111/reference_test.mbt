///|
test "opposite faces use the same physical mounting coordinates" {
  for (front, back) in @pp002111.mounts {
    let (x, y) = @pp002111.board_point(false, front.0, front.1)
    let (u, v) = @pp002111.board_point(true, back.0, back.1)
    assert_true((x - u).abs() < 0.000001 && (y - v).abs() < 0.000001)
    assert_true((y.abs() - 440).abs() < 0.000001)
    assert_eq(@pp002111.opposite(false, front.0, front.1), back)
    assert_eq(@pp002111.opposite(true, back.0, back.1), front)
  }
  // Secondary round opening under the staggered corner. It did not
  // participate in the four-point fit on either side.
  let (fx, fy) = @pp002111.opening(false)
  let (bx, by) = @pp002111.opening(true)
  let (a, b) = @pp002111.board_point(false, fx, fy)
  let (c, d) = @pp002111.board_point(true, bx, by)
  let (x, y) = @pp002111.opposite(false, fx, fy)
  assert_true((x - bx).abs() <= 2 && (y - by).abs() <= 2)
  assert_true((a - c).abs() < 6 && (b - d).abs() < 6)
  let (x, _) = @pp002111.board_point(true, 100, 812)
  let (y, _) = @pp002111.board_point(true, 350, 812)
  assert_true(x > y)
}

///|
test "each photo feature and its local contacts are unique and within the screenshots" {
  let ids : Map[String, Bool] = Map([])
  let mut count = 0
  for p in @pp002111.parts {
    assert_true(!ids.contains(p.id))
    ids[p.id] = true
    assert_true(@pp002111.part(p.id) == Some(p))
    assert_true(p.w > 0 && p.h > 0 && p.rise > 0)
    let (x, y) = @pp002111.opposite(p.back, p.x, p.y)
    let (u, v) = @pp002111.opposite(!p.back, x, y)
    assert_true((u - p.x).abs() <= 1 && (v - p.y).abs() <= 1)
    assert_true(p.x - p.w / 2 >= 0 && p.x + p.w / 2 <= 1080)
    assert_true(p.y - p.h / 2 >= 480 && p.y + p.h / 2 <= 1920)
    for pin in @pp002111.pads(p) {
      let id = p.id + ":" + pin.id
      assert_true(!ids.contains(id))
      ids[id] = true
      count += 1
      assert_true(
        (pin.x - p.x).abs() * 2 <= p.w && (pin.y - p.y).abs() * 2 <= p.h,
      )
    }
  }
  assert_eq(@pp002111.parts.length(), 834)
  assert_eq(count, 201)
  assert_true(
    ids.contains("F1:P8") && ids.contains("F3:S3") && ids.contains("J2:B15"),
  )
  assert_true(!ids.contains("J1:1") && !ids.contains("U1:A1"))
}

///|
test "visible mask evidence remains distinct from block proposals and electrical nets" {
  let mut linked = 0
  for trace in @pp002111.fragments {
    let part = @pp002111.part(trace.near).unwrap()
    assert_true(trace.points.length() >= 2 && trace.stop != "")
    if trace.contact != "" {
      let pin = @pp002111.pads(part).filter(p => p.id == trace.contact)[0]
      let (x, y) = trace.points[0]
      assert_true(
        (x - pin.x).abs() <= pin.w / 2 + 3 && (y - pin.y).abs() <= pin.h / 2 + 3,
      )
      linked += 1
    }
  }
  assert_eq(linked, 15)
  assert_eq(@pp002111.fragments.length(), 33)
  for link in @pp002111.proposals {
    assert_true(
      @pp002111.part(link.a) is Some(_) && @pp002111.part(link.b) is Some(_),
    )
    assert_true(link.a != link.b && link.basis != "" && link.check != "")
  }
  assert_eq(@pp002111.proposals.length(), 12)
  assert_true(
    @pp002111.manifest()
    is {
      "board": "PP002111.02",
      "verified_nets": [],
      "unverified_block_links": [_, ..],
      ..
    },
  )
}
