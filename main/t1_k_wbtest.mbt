///|
fn k_load(name : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-k/T1-K." + name))
}

///|
test "K opens its own comparison and leaves all earlier reports selectable" {
  let d : T1Layout = @json.from_json(k_load("json"))
  let m = t1_initial("compare", rev="K").change(OpenT1(Some(d)))
  assert_eq((m.net, m.selection, m.rev), ("FP10", "U22", "K"))
  assert_eq(t1_plot_url(m), "/?source=t1&view=compare&rev=K")
  assert_eq(t1_previous("K"), "J")
  for rev in ["B", "C", "D", "E", "F", "G", "H", "I", "J", "K"] {
    assert_eq(t1_initial("compare", rev~).rev, rev)
    assert_true(@fs.path_exists("public" + t1_path(rev) + "json"))
  }
  assert_eq(t1_layers("K"), t1_layers("J"))
  assert_eq(m.change(SetT1("view", "pilot")).view, "compare")
  let s = t1_standard(k_load("compare.json"), rev="K")
  let title = t1_k_heading(s).render_to_string()
  assert_true(title.contains("Rev K") && title.contains("10.933"))
  let design = s.design.unwrap()
  assert_eq(design.usb.stack, "JLC06161H-3313")
  assert_eq(design.usb.sections.length(), 4)
  assert_true(design.usb.sections.all(z => z.ohm >= 81 && z.ohm <= 99))
  for p in design.usb.pairs {
    assert_true((p.plus_mm - p.minus_mm).abs() < 0.001)
  }
  for site in s.after.core {
    let picked = m.change(SetT1("escape", site.ball))
    assert_true(t1_return_sites(picked, d).contains(site.ground))
  }
  for c in design.k.caps {
    let cap = m.change(SetT1("inspect", c.id + ":1"))
    assert_eq(
      (cap.view, cap.net, cap.rear, cap.plot.pad),
      ("layout", "FP10", true, "1"),
    )
    assert_eq(m.change(SetT1("escape", c.ball)).selection, "U22")
  }
}

///|
test "K links USB and probe contacts to the actual copper side" {
  let d : T1Layout = @json.from_json(k_load("json"))
  let m = t1_initial("compare", rev="K").change(OpenT1(Some(d)))
  for
    (pin, net) in [
      ("J3:9", "SSTX_P"),
      ("P2:89", "TX_P"),
      ("J3:S1", "GND"),
      ("TP_OUT0:1", "FP10"),
      ("U23:57", "GND"),
    ] {
    let hit = m.change(SetT1("inspect", pin))
    assert_eq((hit.net, hit.rear, hit.view), (net, false, "layout"))
    assert_eq(hit.selection + ":" + hit.plot.pad, pin)
  }
  assert_eq(m.change(SetT1("inspect", "J3:10")).view, "compare")
  assert_true(
    t1_download("contacts.csv", "Contacts", rev="K")
    .render_to_string()
    .contains("/t1-k/T1-K.contacts.csv"),
  )
}

///|
test "K cannot borrow a J report or present measured results for a model" {
  fn missing(doc : Json) -> Bool {
    (Some(t1_standard(doc, rev="K")) catch { _ => None }) is None
  }
  assert_true(missing(j_review_file("compare.json")))
  let report = k_load("compare.json")
  guard report is { "standard_k": { "usb": Object(usb), .. }, .. } else {
    fail("No stackup")
  }
  usb["measured"] = true
  assert_true(missing(report))
}

///|
test "K contextual notes distinguish bypass, regulator and relocated probe" {
  let d : T1Layout = @json.from_json(k_load("json"))
  fn note(id : String) -> String {
    t1_context(d.parts.iter().find_first(p => p.id == id).unwrap())
  }
  assert_true(note("CF01").contains("FP10 and GND"))
  assert_true(note("TP_OUT0").contains("72.9, 33.7"))
  assert_true(note("U1").contains("5 V / 2 A"))
}
