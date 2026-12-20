///|
fn q_load(s : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-q/T1-Q." + s))
}

///|
test "Q preserves P, reports independent limits and links the DRL pads" {
  let s = t1_standard(q_load("compare.json"), rev="Q").pdn.unwrap()
  let d : T1Layout = @json.from_json(q_load("json"))
  let m = t1_initial("scope", rev="Q").change(OpenT1(Some(d)))
  assert_eq(t1_plot_url(m), "/?source=t1&view=scope&rev=Q")
  assert_eq((t1_previous("Q"), t1_path("Q")), ("P", "/t1-q/T1-Q."))
  assert_eq(t1_layers("Q"), t1_layers("P"))
  assert_true(s.prior() == t1_pdn(p_load("compare.json"), rev="P").current())
  assert_true(
    (Some(t1_pdn(p_load("compare.json"), rev="Q")) catch { _ => None }) is None,
  )
  for
    (id, net) in [
      ("U30:3", "AUX5"),
      ("U30:4", "GND"),
      ("U30:5", "FB0"),
      ("U30:6", "PG0"),
      ("U30:7", "SW0"),
      ("U30:8", "GND"),
    ] {
    let next = m.change(SetT1("inspect", id))
    assert_eq((next.net, next.rear, next.view), (net, false, "layout"))
  }
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let html = t1_l_heading(emit, s).render_to_string()
  for
    label in [
      "Rev Q", "TPS628503DRLR", "114 µF", "Cold limits", "Outside", "HOLD", "Q-mixed",
      "P-mixed", "Phase margin",
    ] {
    assert_true(html.contains(label))
  }
  let power = t1_power_d(emit, m).render_to_string()
  assert_true(power.contains("1.021 V") && !power.contains("TPS62A02APDDCR"))
}

///|
test "Q scope retains the P regulator, supports startup and replays failing assumptions" {
  let s = t1_pdn(q_load("compare.json"), rev="Q")
  let t = T1Instrument::new(s)
  assert_false(t.lab.dirty)
  assert_true((t.before.minimum_v - s.before.minimum_v).abs() < 1.0e-9)
  assert_true((t.after.maximum_v - s.after.maximum_v).abs() < 1.0e-9)
  let detail = t.detail.unwrap()
  assert_true((detail.base.milliohms[182] - s.at_282_p.unwrap()).abs() < 1.0e-8)
  assert_true(
    (detail.actual.milliohms[182] - s.at_282_q.unwrap()).abs() < 1.0e-8,
  )
  let edit = t.update("scope-edit-pwm", "2.475").update("run", "")
  assert_true(t.before == edit.before && t.after != edit.after)
  assert_true(
    t.ripple20.unwrap().0 == edit.ripple20.unwrap().0 &&
    t.ripple20.unwrap().1 != edit.ripple20.unwrap().1,
  )
  for a in [t.lab.held.unwrap(), t.lab.trace.unwrap()] {
    for i, v in a.signals["RDM0 drop"] {
      assert_true((v - 0.033 * a.signals["CFB0 current"][i]).abs() < 1.0e-10)
    }
  }
  for
    id in [
      "step", "heavy", "reduced", "steady", "stress", "cold-low", "cold-high", "mixed",
    ] {
    let k = t.update("preset", id)
    assert_true(
      !k.lab.dirty && k.after.minimum_v >= 0.98 && k.after.maximum_v <= 1.05,
    )
    if id == "mixed" {
      assert_true(k.before.maximum_v > 1.05 && k.start.unwrap().local_uf == 16)
    }
  }
  assert_true(t.update("preset", "delay").after.minimum_v < 0.98)
  let low = t.update("preset", "worst-low")
  let high = t.update("preset", "worst-high")
  let rows = s.cold.unwrap()
  let lo = rows.fold(init=2.0, fn(x, r) { x.min(r.low.minimum_v) })
  let hi = rows.fold(init=0.0, fn(x, r) { x.max(r.high.maximum_v) })
  assert_true((low.after.minimum_v - lo).abs() < 1.0e-8)
  assert_true((high.after.maximum_v - hi).abs() < 1.0e-8)
  assert_true(t.update("preset", "slope-limit").after.minimum_v < 0.98)
  assert_eq(t.update("preset", "fast-start").start.unwrap().pg_us, 935)
  assert_eq(t.update("preset", "slow-start").start.unwrap().pg_us, 2320)
  let moved = t.update("startup-cursor", "123")
  assert_true(moved.start_cursor == 123 && moved.after == t.after)
  assert_false(
    t.update("scope-edit-CP01", "8").update("run", "").start.unwrap().cap_ok,
  )
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let m = t1_initial("scope", rev="Q").change(Instrument(Some(moved)))
  let html = t1_scope(emit, m).render_to_string()
  for
    label in [
      "Startup cursor", "Solid Q · dashed P", "Run P + Q", "Q · PWM", "PG0  low",
      "123 µs", "Mixed high", "Soft start",
    ] {
    assert_true(html.contains(label))
  }
  let z = t1_scope(emit, m.change(Probe("mode", "z"))).render_to_string()
  assert_true(z.contains("282 kHz") && z.contains("Wideband impedance"))
}
