///|
fn u_panel() -> (T1Layout, RPanel, T1Desk) raise {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-u/T1-U.json")),
  )
  let r : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-u/T1-U.compare.json")),
  )
  (
    d,
    r,
    t1_initial("compare", rev="U")
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(r))),
  )
}

///|
test "U opens end-to-end channels and preserves B through T, group screens and return history" {
  let (d, r, m) = u_panel()
  assert_eq(t1_previous("U"), "T")
  assert_eq(t1_path("U"), "/t1-u/T1-U.")
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=U")
  assert_eq(m.io_tab, "Channels")
  assert_eq(t1_layers("U"), t1_layers("T"))
  assert_eq(r.filtered("History", "").filter(x => x.net != "").length(), 20)
  for
    (section, count) in [
      ("T → U", 55),
      ("Coupling", 55),
      ("Pairs", 55),
      ("Channels", 42),
      ("Search", 42),
      ("Reference", 55),
      ("Stubs", 63),
      ("S risks", 84),
      ("Returns", 378),
      ("Copper", 424),
      ("Interfaces", 14),
    ] {
    assert_eq(r.filtered(section, "").length(), count, msg=section)
  }
  for tab in ["Returns", "Channels", "Search", "Fit"] {
    assert_eq(r.filtered(tab, "Risk").length(), 0, msg=tab)
  }
  assert_eq(r.filtered("S risks", "Clear").length(), 84)
  assert_eq(r.filtered("T → U", "Risk").length(), 38)
  assert_eq(r.filtered("Pairs", "no outer coupling").length(), 4)
  assert_eq(r.connected, 1680)
  assert_eq(r.nets + r.gaps + r.unwired + r.violations + r.parity + r.faults, 0)
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  for
    tab in [
      "Channels", "T → U", "Coupling", "Search", "Pairs", "History", "S risks",
      "Returns", "Reference", "Stubs", "Copper",
    ] {
    let html = t1_r_view(emit, m.change(SetT1("io-tab", tab)), d).render_to_string()
    assert_true(
      html.contains("Do not fabricate") && !html.contains("No matches"),
      msg=tab,
    )
    if tab == "History" {
      assert_true(html.contains("rev=T") && html.contains("rev=B"))
    }
    if tab == "Channels" {
      assert_true(
        html.contains("Trace pair") &&
        html.contains("34 → 0 of 42") &&
        !html.contains("u-channel"),
      )
    }
  }
  let (_, old, _) = t_panel()
  assert_true(old.channels is None)
}

///|
test "All 84 U leg drawings reproduce the measured length including nominal barrel depth" {
  let (_, r, m) = u_panel()
  let channels = r.channels.unwrap()
  assert_eq(channels.length(), 42)
  let mut series = 0
  for row in r.filtered("Channels", "") {
    let paths = channels[row.name]
    assert_eq(paths.length(), 2)
    if paths[0].nets.length() == 2 {
      series += 1
    }
    for i, leg in paths {
      assert_true(
        leg.nets.all(n => n.has_suffix(if i == 0 { "_P" } else { "_N" })),
      )
      let mut length = leg.vertical.to_double()
      let mut rings = 0
      for (layer, x, y, u, v) in leg.lines {
        if layer == "via" {
          assert_eq((x, y), (u, v))
          rings += 1
        } else {
          assert_true(["F.Cu", "B.Cu", "In2.Cu", "In3.Cu"].contains(layer))
          let dx = (x - u).to_double()
          let dy = (y - v).to_double()
          length += (dx * dx + dy * dy).sqrt()
        }
      }
      assert_true((length / 1000 - leg.mm).abs() < 0.001, msg=row.name)
      assert_true(leg.vertical <= rings * 1600 && leg.vertical >= rings * 140)
      for address in [leg.first, leg.last] {
        let focus = m.change(SetT1("inspect", address))
        assert_eq(focus.view, "layout")
        assert_true(leg.nets.contains(focus.net), msg=address)
        assert_true(paths[1 - i].nets.contains(t1_mate(focus)), msg=row.name)
      }
    }
  }
  assert_eq(series, 16)
  for (name, j) in [("SERVICE", "J34"), ("USB2_OTG0_D + TYPEC0_OTG", "J33")] {
    for side in ["A", "B"] {
      let legs = channels[name + " · " + side]
      assert_eq(legs[0].last, j + ":" + side + "6")
      assert_eq(legs[1].last, j + ":" + side + "7")
    }
  }
}

///|
test "U traces expand only one filtered row and link directly to both connector pins" {
  let (d, r, m) = u_panel()
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let name = "USB2_OTG0_D + TYPEC0_OTG · B"
  let filtered = m.change(SetT1("io-find", "TYPEC0_OTG"))
  assert_eq(r.filtered("Channels", filtered.io_filter).length(), 2)
  let pick = filtered.change(SetT1("channel", name))
  assert_eq((pick.selection, pick.plot.pad, pick.view), ("P3", "20", "compare"))
  let keep = filtered
    .change(SetT1("pad", "J33:B7"))
    .change(SetT1("channel", name))
  assert_eq(keep.plot.pad, "B7")
  let part = d.parts.iter().find_first(p => p.id == "J33").unwrap()
  let detail = t1_sidebar(emit, d, keep, part).render_to_string()
  assert_true(detail.contains("J33:B7 · TYPEC0_OTG_N"))
  assert_eq(detail.split("aria-pressed=\"true\"").count(), 2)
  let updated = keep.change(SetT1("channel", "HOST0"))
  assert_eq((updated.selection, updated.plot.pad), ("P1", "86"))
  let html = t1_r_view(emit, pick, d).render_to_string()
  for
    word in [
      "u-channel", "Close trace", "#72fff2", "#ffd184", "J33:B6 →", "J33:B7 →",
      "P3:20 →", "P3:18 →", "rings mark vias", "vertical", "USB2_OTG0_D_N → TYPEC0_OTG_N",
    ] {
    assert_true(html.contains(word), msg=word)
  }
  assert_false(html.contains("J33:A6 →"))
  assert_eq(pick.change(SetT1("channel", name)).channel, "")
  assert_eq(pick.change(SetT1("channel", "D")).channel, "D")
  assert_true(
    u_channel_view(emit, []).render_to_string().contains("geometry missing"),
  )
}

///|
test "Swapping the mate on USB-C keeps the same A or B contact in both directions" {
  let (d, _, m) = u_panel()
  for id in ["J33", "J34"] {
    let part = d.parts.iter().find_first(p => p.id == id).unwrap()
    for side in ["A", "B"] {
      for (a, b) in [("6", "7"), ("7", "6")] {
        let focus = m.change(SetT1("inspect", id + ":" + side + a))
        let mate = t1_mate(focus)
        let dest = t1_mate_pin(focus, part, mate).unwrap()
        assert_eq(dest.id, side + b)
        let after = focus
          .change(SetT1("plot", "isolate"))
          .change(SetT1("inspect", id + ":" + dest.id))
        assert_eq(after.net, mate)
        assert_true(after.plot.isolate)
        assert_eq(t1_mate_pin(after, part, focus.net).unwrap().id, side + a)
      }
    }
  }
}
