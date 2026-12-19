///|
test "G candidates keep the exact pin graph, board datum, mounting holes and active ICs" {
  let old = @opt.rev_f()
  assert_eq(@opt.placements_g().length(), 6)
  for i, cell in @opt.placements_g() {
    let ps = @opt.rev_g(index=i)
    assert_eq(ps.length(), 251)
    assert_eq(ps.filter(p => @opt.rear(p)).length(), 100)
    assert_true(@opt.fits(ps.filter(p => !@opt.rear(p)), 122000, 113000))
    assert_true(
      @opt.fits(
        ps.filter(p => @opt.rear(p) || p.pads[0].drill > 0),
        122000,
        113000,
      ),
    )
    for j, p in ps {
      let base = old[j]
      assert_true(p == @opt.place(base, p.x, p.y))
      if ![
          "C15", "C24", "C25", "C30", "C32", "C34", "C36", "C38", "C40", "R4", "R5",
          "TP11",
        ].contains(p.id) {
        assert_true(p == base)
      }
      if p.id == "TP11" {
        assert_eq((p.x, p.y), (63800, cell.2))
      }
      if p.id == "R4" {
        assert_eq(p.y, cell.0)
      }
    }
    for id in ["U20", "U21", "U22", "U23"] {
      assert_eq(@opt.bypass_spans(ps, id), @opt.bypass_spans(old, id))
    }
  }
  assert_true(@opt.rev_f() == old)
}

///|
test "G drill metric uses the hole disc and counts one via across two faces" {
  let ps = @opt.rev_g()
  let p = ps.iter().find_first(p => p.id == "C30").unwrap()
  let a = p.pads[0]
  let y = a.y - a.h / 2 - 99
  let t : @t1.Track = {
    net: "RT5",
    layer: "via",
    x: a.x,
    y,
    u: a.x,
    v: y,
    width: 400,
  }
  assert_true(@opt.crosses_land(t, p))
  assert_false(@opt.crosses_land({ ..t, y: y - 1, v: y - 1, }, p))
  assert_false(@opt.crosses_land({ ..t, layer: "B.Cu", }, p))
  assert_eq(@opt.drill_stats([p, p], [t]).through_smd, 1)
  let fp = ps.iter().find_first(p => p.id == "U22").unwrap()
  let pad = fp.pads[0]
  assert_true(@opt.crosses_land({ ..t, x: pad.x + 200, y: pad.y + 200, }, fp))
  assert_false(@opt.crosses_land({ ..t, x: pad.x + 240, y: pad.y + 240, }, fp))
}

///|
test "local return analysis rejects absent vias, absent references and incomplete refill" {
  let t : @t1.Track = {
    net: "AB",
    layer: "via",
    x: 2000,
    y: 2000,
    u: 2000,
    v: 2000,
    width: 400,
  }
  let g = { ..t, net: "GND", x: 2600, u: 2600, }
  assert_true((Some(@opt.transfers([], [t], "AB")) catch { _ => None }) is None)
  let rows = @opt.transfers([], [t, g], "AB")
  assert_eq(rows[0].mm, 0.6)
  let full = "M0 0 8000 0 8000 8000 0 8000Z"
  let notch = "M0 0 1000 0 1000 8000 0 8000Z"
  let ts = []
  for n in @opt.local_returns() {
    ts.push({ ..t, net: n, })
    ts.push({ ..t, net: n, layer: "F.Cu", u: 5200, })
  }
  ts.push(g)
  let ok = @opt.local_audit([], ts, full, full)
  assert_eq(ok.length(), 6)
  assert_true(ok.all(r => r.outside_mm == 0.0 && r.gap_mm == 0.0))
  assert_true(
    (Some(@opt.local_audit([], ts, full, notch)) catch { _ => None }) is None,
  )
  assert_true(
    (Some(@opt.local_audit([], ts, notch, full)) catch { _ => None }) is None,
  )
  assert_true(
    (Some(@opt.local_audit([], ts.filter(t => t.net != "AB"), full, full)) catch {
      _ => None
    })
    is None,
  )
  let cut = "M0 0 3200 0 3200 5000 4000 5000 4000 0 8000 0 8000 8000 0 8000Z"
  let broken = @opt.local_audit([], ts, cut, full)
  assert_true(broken.all(r => r.outside_mm > 0.77 && r.outside_mm < 0.83))
}
