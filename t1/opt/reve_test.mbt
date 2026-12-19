///|
test "E preserves every D component, pad identity, net and fixed mechanical feature" {
  let d = @opt.rev_d()
  let e = @opt.rev_e()
  assert_eq(e.length(), 251)
  assert_eq(e.length(), d.length())
  assert_eq(e.filter(p => @opt.rear(p)).length(), 100)
  assert_true(
    @opt.fits(e.filter(p => !@opt.rear(p)), @opt.D_WIDTH, @opt.D_HEIGHT),
  )
  assert_true(
    @opt.fits(
      e.filter(p => @opt.rear(p) || p.pads[0].drill > 0),
      @opt.D_WIDTH,
      @opt.D_HEIGHT,
    ),
  )
  for i, p in d {
    let q = e[i]
    assert_eq([p.id, p.mpn, p.footprint, p.value, p.fit], [
      q.id,
      q.mpn,
      q.footprint,
      q.value,
      q.fit,
    ])
    assert_eq(p.height, q.height)
    assert_eq(p.w * p.h, q.w * q.h)
    assert_eq(p.pads.length(), q.pads.length())
    for j, a in p.pads {
      let b = q.pads[j]
      assert_eq([a.id, a.name, a.net], [b.id, b.name, b.net])
      assert_eq([a.drill, a.w * a.h], [b.drill, b.w * b.h])
    }
    if p == q {
      continue
    }
    assert_true(@opt.rear(q))
    assert_true(
      ["U20", "U21", "YA", "YB", "CYA", "CYB", "RA", "RB"].contains(p.id) ||
      ["TP_A_", "TP_B_", "CA", "CB"].any(s => p.id.has_prefix(s)),
    )
  }
}

///|
test "E mirrors both G474 pin rows exactly once and moves bypass lands with each chip" {
  let d = @opt.rev_d()
  let e = @opt.rev_e()
  for (id, x, y) in [("U20", 39300, 77550), ("U21", 95100, 65050)] {
    let a = d.iter().find_first(p => p.id == id).unwrap()
    let b = e.iter().find_first(p => p.id == id).unwrap()
    assert_false(@opt.rear(a))
    assert_true(@opt.rear(b))
    assert_eq([b.x, b.y], [x, y])
    assert_eq(b.pads.length(), 64)
    for i, pad in b.pads {
      let old = a.pads[i]
      assert_eq([pad.x - x, pad.y - y, pad.w, pad.h], [
        old.y - a.y,
        old.x - a.x,
        old.h,
        old.w,
      ])
    }
    let spans = @opt.bypass_spans(e, id)
    assert_true(spans.length() >= 6 && spans.all(s => s.2 <= 1.45))
  }
  for id in ["U22", "U23"] {
    assert_eq(@opt.bypass_spans(d, id), @opt.bypass_spans(e, id))
  }
}

///|
test "E drill exposure counts the hole disc once and respects circle, corner and through lands" {
  let p = @opt.rev_e()[0]
  let a : @t1.Pad = { ..p.pads[0], x: 0, y: 0, w: 400, h: 400, drill: 0, }
  let v : @t1.Track = {
    net: "RX1",
    layer: "via",
    x: 270,
    y: 270,
    u: 270,
    v: 270,
    width: 400,
  }
  let rect = { ..p, footprint: "0402", pads: [a], }
  let round = { ..rect, footprint: "FTG256", }
  assert_eq(@opt.via_drill(350), 150)
  assert_eq(@opt.via_drill(400), 200)
  assert_eq(@opt.drill_stats([rect, rect], [v]).through_smd, 1)
  assert_eq(@opt.drill_stats([rect], [{ ..v, width: 350, }]).through_smd, 0)
  assert_eq(@opt.drill_stats([round], [v]).through_smd, 0)
  assert_eq(@opt.drill_stats([round], [{ ..v, x: 299, y: 0, }]).through_smd, 1)
  assert_eq(@opt.drill_stats([round], [{ ..v, x: 300, y: 0, }]).through_smd, 0)
  assert_eq(
    @opt.drill_stats([{ ..rect, pads: [{ ..a, drill: 100, }], }], [v]).through_smd,
    0,
  )
  assert_eq(@opt.drill_stats([rect], [{ ..v, layer: "B.Cu", }]).through_smd, 0)
}

///|
test "E control accounting excludes bus pairs, UARTs, nonexistent channels and absent evidence" {
  for net in ["CAN1_H", "CAN1_L", "A_RX", "TX6", "RX10", "STB", "RX00"] {
    assert_false(@opt.can_control(net))
  }
  let trace : @t1.Track = {
    net: "",
    layer: "B.Cu",
    x: 0,
    y: 0,
    u: 3000,
    v: 4000,
    width: 120,
  }
  let tracks = []
  let cov : @opt.Coverage = {
    signal_mm: 90.0,
    uncovered_mm: 0.0,
    by_net: Map([]),
  }
  for i in 0..<6 {
    for prefix in ["TX", "RX", "STB"] {
      let net = prefix + i.to_string()
      assert_true(@opt.can_control(net))
      tracks.push({ ..trace, net, })
      cov.by_net[net] = 0.0
    }
  }
  tracks.push({ ..trace, net: "STB0", layer: "via", })
  let runs = @opt.controls(tracks, cov)
  assert_eq(runs.length(), 18)
  assert_true(runs.all(row => row.mm == 5.0))
  assert_eq(runs[2].vias, 1)
  for drop in [true, false] {
    if !drop {
      cov.by_net.remove("STB0")
    }
    let ok = try {
      ignore(
        @opt.controls(
          tracks.filter(t => !drop || t.net != "STB0" || t.layer == "via"),
          cov,
        ),
      )
      true
    } catch {
      _ => false
    }
    assert_false(ok)
  }
}
