///|
test "CCITT check vector and invalid octets" {
  let mut r = 65535
  for byte in 49..<=57 {
    r = @rt.crc_step(r, byte)
  }
  assert_eq(r, 0x29b1)
  assert_eq(@rt.crc_step(-1, 0), -1)
  assert_eq(@rt.crc_step(0, 256), -1)
  assert_eq(@rt.crc_step(65536, 0), -1)
}

///|
test "corrupt every byte, including header, payload, high and low CRC" {
  for k in 0..<4 {
    assert_true(@rt.complete(@rt.loop_frame(k, 12, 73, -1), k))
    for j in 0..<@rt.size(k) {
      assert_eq(@rt.loop_frame(k, 12, 73, j), -1)
    }
  }
}

///|
test "wrong session, kind, stale tick, missing byte and trailing garbage" {
  for (kind, session, tick) in [(1, 2, 3), (0, 4, 3), (0, 2, 4), (0, 2, 3)] {
    let mut crc = 65535
    let mut state = 65535
    for i in 0..<240 {
      assert_false(@rt.complete(state, kind))
      let x = @rt.octet(0, 2, 3, i, 0, crc)
      if i < 238 {
        crc = @rt.crc_step(crc, x)
      }
      state = @rt.feed(state, kind, session, tick, x)
    }
    assert_eq(@rt.complete(state, kind), kind == 0 && session == 2 && tick == 3)
    assert_eq(@rt.feed(state, kind, session, tick, 0), -1)
  }
  assert_eq(@rt.feed(65535, 0, 0, 0, 84), -1)
  assert_eq(@rt.feed(65535, 4, 1, 0, 84), -1)
  assert_eq(@rt.feed(65535, 0, 1, -1, 84), -1)
  assert_false(@rt.complete(-1, 4))
}

///|
test "strict slot release and unique scheduled replies" {
  assert_eq(@rt.dispatch(0, 0, 0, 20, 0), 1)
  assert_eq(@rt.dispatch(1, 0, 0, 20, 0), -1)
  assert_eq(@rt.dispatch(0, 0, 0, 21, 0), -1)
  assert_eq(@rt.dispatch(0, 0, 0, 0, 1), -1)
  assert_eq(@rt.dispatch(7, 5, 3, 1080, 0), 15)
  assert_eq(@rt.dispatch(15, 5, 4, 1440, 0), -1)
  assert_eq(@rt.reply(0, 0, 0, 13, 359), 8192)
  assert_eq(@rt.reply(8192, 0, 0, 13, 359), -1)
  assert_eq(@rt.reply(0, 0, 0, 13, 360), -1)
  assert_eq(@rt.reply(0, 0, 0, 14, 250), -1)
  assert_eq(@rt.reply(0, 0, 1, 0, 330), -1)
  assert_eq(@rt.reply(0, 1, 0, 13, 200), -1)
  assert_eq(@rt.reply(0, 6, 0, 0, 0), -1)
}

///|
test "fault remains latched even with all healthy inputs until explicit reset" {
  let h = @rt.loop_frame(0, 1, 0, -1)
  let p = @rt.loop_frame(1, 1, 0, -1)
  let a = @rt.loop_frame(2, 1, 0, -1)
  fn check(prev, tick, us, skew) {
    @rt.boundary(prev, tick, h, p, a, 16383, 16383, us, skew, 0)
  }
  assert_eq(check(-1, 0, 2499, -50), 0)
  assert_eq(check(-1, 0, 2499, 50), 0)
  assert_eq(check(-1, 0, 2500, 0), -6)
  assert_eq(check(-1, 0, 100, -51), -6)
  assert_eq(check(-1, 0, 100, 51), -6)
  assert_eq(check(2147483647, 0, 100, 0), -3)
  for err in -6..<=-2 {
    assert_eq(check(err, 0, 100, 0), err)
  }
}

///|
test "cross-target deterministic self test includes feedback loss and corruption" {
  assert_eq(@rt.self_test(400), 400)
  assert_eq(@rt.self_test(0), -1)
}
