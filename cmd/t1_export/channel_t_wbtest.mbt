///|
test "T channel paths include used barrel depth with verified series part identities for S and T" {
  let s = i_baseline("public/t1-s/T1-S.")
  let t = i_baseline("public/t1-t/T1-T.")
  let report = RAudit::new(t.parts, Set([]))
  report.channels(s, t)
  assert_eq(
    report.rows.filter(x => x is { "section": "Channels", .. }).length(),
    42,
  )
  for g in [s, t] {
    let channels = t_channels(g)
    let tx = channels["TX + SSTX"]
    assert_true(tx[0].first.has_prefix("P2:") && tx[0].last.has_prefix("J3:"))
    for side in ["A", "B"] {
      let usb = channels["USB2_OTG0_D + TYPEC0_OTG · " + side]
      assert_eq(usb[0].last, "J33:" + side + "6")
      assert_eq(usb[1].last, "J33:" + side + "7")
    }
    let d = t_pair(g, "D")
    let legs = channels["D"]
    assert_true(
      (legs[0].length + legs[1].length - (d.n + d.p + 1.6 * d.vias.to_double())).abs() <
      0.003,
    )
  }
}

///|
test "T refuses a broken via path and ambiguous USB contact instead of reporting zero skew" {
  let g = i_baseline("public/t1-t/T1-T.")
  let broken = {
    ..g,
    traces: g.traces.filter(t => t.net != "D_P" || t.layer != "via"),
  }
  let connected = try {
    ignore(t_leg(broken, "D_P", ""))
    true
  } catch {
    _ => false
  }
  assert_false(connected)
  let unambiguous = try {
    ignore(t_leg(g, "TYPEC0_OTG_P", ""))
    true
  } catch {
    _ => false
  }
  assert_false(unambiguous)
  let bad = {
    ..g,
    traces: g.traces.map(t => {
      if t.net == "D_P" && t.layer != "via" {
        { ..t, u: t.u + 10, }
      } else {
        t
      }
    }),
  }
  let on_grid = try {
    ignore(t_leg(bad, "D_P", ""))
    true
  } catch {
    _ => false
  }
  assert_false(on_grid)
}

///|
test "T branches and repeated copper do not double count the end-to-end length" {
  let g = i_baseline("public/t1-t/T1-T.")
  let leg = t_leg(g, "HOST0_P", "")
  let copy = { ..g, traces: g.traces + g.traces, }
  assert_eq(leg.length, t_leg(copy, "HOST0_P", "").length)
  let delta = (leg.length - t_leg(g, "HOST0_N", "").length).abs()
  let gross = t_pair(g, "HOST0")
  assert_true(delta > 8 && (gross.p - gross.n).abs() < 0.25)
  let s = i_baseline("public/t1-s/T1-S.")
  let a = RAudit::new(g.parts, Set([]))
  let b = RAudit::new(s.parts, Set([]))
  a.pairs(g)
  b.pairs(s)
  let mut total_s = 0.0
  let mut total_t = 0.0
  for root in t_pairs(g.parts) {
    total_s += b.screens[root].spacing
    total_t += a.screens[root].spacing
  }
  assert_true(total_t < total_s * 0.92)
}
