///|
test "F keeps all 251 E identities, pad offsets, orientation, BOM fields and network assignments" {
  let e = @opt.rev_e()
  let f = @opt.rev_f()
  assert_eq(f.length(), 251)
  assert_eq(f.filter(p => @opt.rear(p)).length(), 100)
  for i, p in e {
    let now = f[i]
    assert_true(@opt.place(p, now.x, now.y) == now)
    if (p.id.has_prefix("J") && p.id != "J5") ||
      p.id.has_prefix("H") ||
      p.footprint == "ELF_100" ||
      p.group.has_prefix("Rear CAN") ||
      p.group == "Buck" ||
      ["U22", "U23", "U2", "U6"].contains(p.id) {
      assert_true(p == now)
    }
  }
  for
    (id, x, y) in [
      ("J5", 71200, 60400),
      ("U20", 47300, 72750),
      ("U21", 77300, 77150),
      ("U1", 81500, 47800),
      ("U3", 67000, 70500),
      ("U4", 67000, 77500),
    ] {
    assert_true(f.any(p => p.id == id && p.x == x && p.y == y))
  }
  assert_true(@opt.rev_e() == e)
}

///|
test "F all alternative controller cells fit both faces and keep clock, bypass and probe relationships" {
  let e = @opt.rev_e()
  let options = @opt.placements_f()
  assert_eq(options.length(), 16)
  for i, t in options {
    let ps = @opt.rev_f(index=i)
    assert_true(
      @opt.fits(ps.filter(p => !@opt.rear(p)), @opt.D_WIDTH, @opt.D_HEIGHT),
    )
    assert_true(
      @opt.fits(
        ps.filter(p => @opt.rear(p) || p.pads[0].drill > 0),
        @opt.D_WIDTH,
        @opt.D_HEIGHT,
      ),
    )
    for (tag, x, y, id) in [("A", t.ax, t.ay, "U20"), ("B", t.bx, t.by, "U21")] {
      assert_true(
        ps.any(p => p.id == id && @opt.rear(p) && p.x == x && p.y == y),
      )
      assert_true(
        ps.any(p => p.id == "Y" + tag && p.x == x - 1950 && p.y == y - 8900),
      )
      assert_true(
        ps.any(p => {
          p.id == "TP_" + tag + "_RST" &&
          @opt.rear(p) &&
          p.x == x + 1900 &&
          p.y == y - 9100
        }),
      )
      assert_eq(@opt.bypass_spans(ps, id), @opt.bypass_spans(e, id))
    }
  }
}

///|
test "F counts both translator sides, each IMU branch and peer wires once, never vias or CAN data" {
  let ts : Array[@t1.Track] = []
  let t : @t1.Track = {
    net: "",
    layer: "B.Cu",
    x: 0,
    y: 0,
    u: 3000,
    v: 4000,
    width: 120,
  }
  for
    net in [
      "A_TX", "RK_RX", "A_RX", "RK_TX", "IMU_CS", "IMU_CS", "IMU_MOSI", "IMU_MISO",
      "IMU_SCK", "AB", "BA", "RX0", "TX0", "OBS_CS",
    ] {
    ts.push({ ..t, net, })
    ts.push({ ..t, net, layer: "via", })
  }
  assert_eq(@opt.link_lengths(ts), [20.0, 10.0, 25.0, 0.0, 5.0])
  assert_eq(@opt.link_lengths([]), [0.0, 0.0, 0.0, 0.0, 0.0])
}
