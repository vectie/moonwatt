///|
fn trace(
  net : String,
  layer : String,
  x : Int32,
  y : Int32,
  u : Int32,
  v : Int32,
) -> @t1.Track {
  { net, layer, x, y, u, v, width: 160, }
}

///|
test "rotation preserves pin identity and swaps land dimensions, clockwise and back" {
  let p = @t1.carrier()[0]
  let a = @opt.place(p, 50000, 50000, turns=1)
  assert_eq(a.w, p.h)
  assert_eq(a.pads[0].x, 50000 + p.y - p.pads[0].y)
  assert_eq(a.pads[0].w, p.pads[0].h)
  assert_true(@opt.place(a, p.x, p.y, turns=-1) == p)
  assert_true(@opt.place(p, p.x, p.y, turns=4) == p)
}

///|
test "legalizer rejects overlaps and out-of-bounds parts even with disjoint pad centres" {
  let ps = @t1.carrier()
  assert_true(@opt.fits(ps, @t1.WIDTH, @t1.HEIGHT))
  let p = ps[0]
  assert_false(
    @opt.fits([p, @opt.place(ps[1], p.x + 3100, p.y)], 172000, 126000),
  )
  assert_false(@opt.fits([@opt.place(p, 0, p.y)], 172000, 126000))
  assert_false(@opt.fits([p], 172000, 46000))
}

///|
test "all shared plane contacts together contribute no wire penalty" {
  let ps = @t1.carrier()
  let p = ps[0]
  let a = { ..p.pads[0], net: "test", x: 1000, y: 3000, }
  let b = { ..a, x: 5000, y: 6000, }
  let block = { ..p, pads: [a, b], }
  assert_eq(@opt.wire_cost([block], ["test"]), 0)
  assert_eq(@opt.wire_cost([block], []), 21000)
  assert_true(@opt.wire_cost(ps, []) > @opt.wire_cost(ps, ["GND"]))
}

///|
test "each outline winner respects connector identity, mechanical keepouts and domain splits" {
  let (ranked, tried, legal) = @opt.search()
  assert_eq(tried, 5184)
  assert_eq(legal, 1152)
  assert_eq(ranked.length(), 6)
  let base = @t1.carrier()
  for t in ranked {
    let ps = @opt.candidate(t)
    assert_true(@opt.fits(ps, t.width, t.height))
    let slots = t.slots.copy()
    slots.sort()
    assert_eq(slots, [0, 1, 2, 3, 4, 5])
    assert_true(t.slots[2] >= 4 && t.slots[5] >= 4)
    assert_eq(ps.length(), 123)
    for i, p in ps {
      let old = base[i]
      assert_eq((p.id, p.mpn, p.fit), (old.id, old.mpn, old.fit))
      assert_eq(
        p.pads.map(a => (a.id, a.net, a.drill)),
        old.pads.map(a => (a.id, a.net, a.drill)),
      )
      if p.footprint == "ELF_100" ||
        p.group == "Vision" ||
        (p.footprint == "NPTH" && p.value == "M2") {
        assert_true(p == old)
      } else if p.height > 0 {
        assert_true(
          p.x + p.w / 2 <= 11500 ||
          p.x - p.w / 2 >= 61500 ||
          p.y + p.h / 2 <= 29000 ||
          p.y - p.h / 2 >= 97000,
        )
      }
      for a in p.pads {
        if a.net == "RT5" && p.group.has_prefix("CAN") {
          assert_true(a.x > 96500)
        }
      }
    }
    let zones = @opt.zones(t.width, t.height)
    assert_eq(zones.length(), 6)
    assert_true(
      zones.all(z => {
        z.polygon.all(pt => pt.0 <= t.width - 500 && pt.1 <= t.height - 500)
      }),
    )
    assert_eq(zones[0].polygon, zones[1].polygon)
  }
}

///|
test "ground witness uses only through contacts and ground vias" {
  let p = @t1.carrier()[0]
  let t = trace("RX0", "via", 0, 0, 0, 0)
  let via = trace("GND", "via", 3000, 4000, 3000, 4000)
  assert_true(@opt.reference_gap(t, [p], [t]) is None)
  assert_eq(@opt.reference_gap(t, [], [t, via]), Some(5.0))
  let a = { ..p.pads[0], net: "GND", x: 0, y: 1000, drill: 400, }
  assert_eq(
    @opt.nearest_ground(t, [{ ..p, pads: [a], }], [via]),
    Some((0, 1000, 1.0)),
  )
  assert_eq(
    @opt.reference_gap(t, [{ ..p, pads: [{ ..a, drill: 0, }], }], [via]),
    Some(5.0),
  )
}

///|
test "refilled plane sampling respects returns on the adjacent face and a slit with a doubled cut" {
  let intact = "M0 0 10000 0 10000 2000 0 2000Z"
  let gap = "M0 0 4000 0 4000 500 4000 1500 6000 1500 6000 500 4000 500 4000 0 10000 0 10000 2000 0 2000Z"
  let a = trace("RX1", "F.Cu", 0, 1000, 10000, 1000)
  let b = { ..a, layer: "B.Cu", net: "TX1", }
  let sample = @opt.coverage(
    [a, b, { ..a, net: "RT5", }, { ..a, layer: "via", }],
    gap,
    intact,
  )
  assert_eq(sample.signal_mm, 20.0)
  assert_eq(sample.uncovered_mm, 2.0)
  assert_eq(sample.by_net["RX1"], 2.0)
  assert_eq(sample.by_net["TX1"], 0.0)
  assert_eq(@opt.coverage([a, b], intact, gap).by_net["RX1"], 0.0)
  assert_eq(@opt.coverage([a, b], intact, gap).by_net["TX1"], 2.0)
}

///|
test "absent or invalid ground reference cannot look like a passing plane" {
  for bad in ["", "M10 0Z", "M0 0 10 10 20Z", "M0 0 1 2 3 QZ"] {
    let ok = try {
      ignore(@opt.coverage([], bad, bad))
      true
    } catch {
      _ => false
    }
    assert_false(ok)
  }
}

///|
test "signal and power measurements use centreline length rather than Manhattan distance" {
  assert_eq(@opt.length(trace("RX1", "F.Cu", 3000, 4000, 0, 0)), 5.0)
  for n in ["HOST33", "AUX5", "VIO", "RT5", "CTRL_IN", "SOM12", "GND"] {
    assert_false(@opt.is_signal(n))
  }
  for n in ["SLEW", "RX0", "IMU_CS", "CARRIER_EN", "TICK", "CAN0_L"] {
    assert_true(@opt.is_signal(n))
  }
}

///|
test "fine reference sampling resolves a slit between the original midpoints" {
  let slit = "M0 0 380 0 380 500 380 1500 420 1500 420 500 380 500 380 0 1000 0 1000 2000 0 2000Z"
  let a = trace("DATA", "F.Cu", 0, 1000, 1000, 1000)
  assert_eq(@opt.coverage([a], slit, slit).uncovered_mm, 0.0)
  for pitch in [10, 20] {
    let v = @opt.coverage([a], slit, slit, pitch_um=pitch)
    assert_eq(v.signal_mm, 1.0)
    assert_eq(v.uncovered_mm, 0.04)
  }
  for pitch in [-1, 0] {
    let invalid = Some(@opt.coverage([a], slit, slit, pitch_um=pitch)) catch {
      _ => None
    }
    assert_true(invalid is None)
  }
}
