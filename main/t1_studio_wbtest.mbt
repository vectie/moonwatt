///|
fn u_loaded() -> (T1Layout, T1Desk) raise {
  let (d, report, _) = u_panel()
  let data = @json.parse(
    @fs.read_file_to_string("public/t1-u/T1-U.copper.json"),
  )
  let fills : Array[T1Fill] = @json.from_json(pg(data, "contours"))
  (
    d,
    t1_initial("board", rev="U")
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(report)))
    .change(T1Fills(Some(fills))),
  )
}

///|
test "U board loads front and all six foils link to exact USB-C contacts, even with shared nets" {
  let (d, m) = u_loaded()
  assert_eq(m.selection, "U22")
  assert_eq(m.net, "FP10")
  assert_false(m.rear)
  let scene = m.u_scene().unwrap()
  assert_eq(scene.parts.length(), 609)
  assert_eq(scene.tracks.length(), 10208)
  assert_eq(scene.fills.length(), 21)
  assert_true(scene.mask && scene.silk && scene.bodies && !scene.paste)
  let picked = m
    .change(SetT1("pad", "J33:B6"))
    .change(SetT1("net", "TYPEC0_OTG_P"))
  for layer in @studio.foils {
    let copper = picked
      .change(SetT1("view", "copper"))
      .change(SetT1("foil", layer))
    let s = copper.u_scene().unwrap()
    assert_false(s.assembly || s.mask || s.silk)
    assert_eq(@studio.foils[s.face], layer)
    let circuit = copper.change(SetT1("view", "circuit"))
    assert_true(circuit.u_scene() is None)
    let roundtrip = circuit.change(SetT1("view", "board"))
    assert_eq(roundtrip.plot.pad, "B6")
    assert_eq(roundtrip.net, "TYPEC0_OTG_P")
    assert_eq(roundtrip.selection, "J33")
    assert_eq(roundtrip.layer, layer)
    assert_true(
      u_share_url(copper).contains(
        "layer=" + layer + "&ref=J33&net=TYPEC0_OTG_P&pad=B6",
      ),
    )
  }
  let nc = picked.change(SetT1("pad", "U22:A2"))
  assert_eq(nc.net, "")
  assert_eq(nc.plot.pad, "A2")
  let rear = nc.change(PickT1("J39")).change(SetT1("view", "copper"))
  assert_eq(rear.u_face(), 5)
  assert_true(rear.rear)
  assert_true(d.parts.any(p => p.id == "J39" && @opt.rear(p)))
  assert_true(
    t1_initial("board", rev="T").change(OpenT1(Some(d))).u_scene() is None,
  )
}

///|
test "U exploded peel and film controls are independent of electrical selection" {
  let (_, m) = u_loaded()
  let opened = m
    .change(SetT1("studio", "explode"))
    .change(SetT1("spread", "90"))
    .change(SetT1("foil", "In3.Cu"))
  let s = opened.u_scene().unwrap()
  assert_eq(s.spread, 90)
  assert_eq(s.face, 3)
  assert_true(u_share_url(opened).contains("side=front&spread=90&layer=In3.Cu"))
  let back = opened.change(SetT1("side", "back"))
  assert_eq(back.u_face(), 5)
  assert_eq(back.net, "FP10")
  let peeled = back.change(SetT1("foil", "In1.Cu"))
  assert_eq(peeled.u_face(), 1)
  let flat = peeled.change(SetT1("studio", "explode"))
  assert_eq(flat.u_face(), 5)
  let mask = flat.change(SetT1("studio", "mask"))
  assert_false(mask.u_scene().unwrap().mask)
  let pcb = mask
    .change(SetT1("view", "copper"))
    .change(SetT1("foil", "F.Cu"))
    .change(SetT1("studio", "paste"))
    .change(SetT1("studio", "coat"))
  assert_true(pcb.u_scene().unwrap().mask && pcb.u_scene().unwrap().paste)
  let off = pcb.change(SetT1("studio", "highlight"))
  assert_eq(off.u_scene().unwrap().net, "")
  assert_eq(off.net, "FP10")
  assert_false(off.change(SetT1("view", "board")).u_scene().unwrap().mask)
}

///|
test "U section distinguishes drilled rings, copper contacts, and absent plane evidence" {
  let (d, m) = u_loaded()
  let pin = m.change(SetT1("pad", "U22:E10"))
  let v = pin
    .change(SetT1("view", "copper"))
    .change(SetT1("foil", "In3.Cu"))
    .change(SetT1("via", "355"))
  assert_eq(v.studio.via, 355)
  assert_eq(v.net, "FP10")
  assert_eq(v.plot.pad, "E10")
  assert_eq(v.u_face(), 3)
  let leg = d.traces[355]
  let states = u_contacts(d, v, leg)
  assert_eq(states, ["", "", "", "Fill", "", "Trace"])
  assert_eq(u_span(states), Some((3, 5)))
  let unproven = u_contacts(d, { ..v, fills: None, }, leg)
  assert_eq(unproven[3], "Fill?")
  assert_eq(u_span(unproven), None)
  let circuit = v.change(SetT1("view", "circuit"))
  assert_eq(circuit.studio.via, 355)
  assert_true(u_share_url(circuit).contains("pad=E10&via=355"))
  let thermal = circuit.change(SetT1("via", "387"))
  assert_eq(thermal.net, "GND")
  assert_eq(thermal.plot.pad, "")
  let contact = u_contacts(d, thermal, d.traces[387])
  assert_true(contact[0].contains("Pad"))
  assert_eq(contact[1], "Fill")
  assert_eq(contact[4], "Fill")
  assert_eq(thermal.change(SetT1("pad", "U22:E10")).studio.via, -1)
  assert_eq(thermal.change(SetT1("via", "-1")).studio.via, -1)
  assert_eq(v.change(SetT1("via", "0")).studio.via, 0)
  for bad in ["2", "-3", "8000000", "not a via", ""] {
    assert_true(v.change(SetT1("via", bad)) == v)
  }
}

///|
test "U via cross sections reproduce the contacted layers in all published stub rows" {
  let (d, m) = u_loaded()
  let table = @fs.read_file_to_string("public/t1-u/T1-U.stubs.csv")
  let mut checked = 0
  for row in table.split("\n") {
    if !row.has_prefix("\"") || row.has_prefix("\"Net\"") {
      continue
    }
    let f = row.split("\"").to_array()
    let net = f[1].to_owned()
    let x = (@string.parse_double(f[3]) * 1000).round().to_int()
    let y = (@string.parse_double(f[5]) * 1000).round().to_int()
    let via = d.traces
      .iter()
      .find_first(t => t.layer == "via" && t.net == net && t.x == x && t.y == y)
      .unwrap()
    let span = u_span(u_contacts(d, m, via))
    assert_eq(
      span,
      Some((@string.parse_int(f[7]) - 1, @string.parse_int(f[9]) - 1)),
      msg=row.to_owned(),
    )
    checked += 1
  }
  assert_eq(checked, 63)
}

///|
test "All three U workspaces, secondary sheets and prior reviews remain accessible" {
  let (d, m) = u_loaded()
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  let selected = m.change(SetT1("pad", "U22:E10")).change(SetT1("via", "355"))
  for name in ["board", "copper", "circuit"] {
    let page = t1_workspace(emit, selected.change(SetT1("view", name))).render_to_string()
    for
      term in [
        "3D Board", "PCB layout", "Circuit", "Compare", "Power", "BOM", "U22:E10",
        "Through via", "Ring only", "0.45 land", "L4–L6", "rev=T",
      ] {
      assert_true(page.contains(term), msg=name + " / " + term)
    }
    if name == "circuit" {
      assert_true(
        page.contains("VCCBRAM") &&
        page.contains("CF00") &&
        page.contains("22 pads · 14 footprints"),
      )
      assert_false(page.contains("u-stage"))
    } else {
      assert_true(page.contains("u-stage"))
      if name == "copper" {
        for layer in @studio.foils {
          assert_true(page.contains(layer))
        }
        assert_true(page.contains("Overlay") && page.contains("Net map"))
      }
    }
  }
  let nc = selected.change(SetT1("pad", "U22:A2"))
  let part = d.parts.iter().find_first(p => p.id == "U22").unwrap()
  let no_net = u_circuit(emit, d, nc, part).render_to_string()
  assert_true(no_net.contains("Unassigned pad") && !no_net.contains("u-bus"))
}

///|
test "Every Rev U via can be addressed by its saved index with a real net and pad endpoint" {
  let (d, m) = u_loaded()
  let mut count = 0
  for i, t in d.traces {
    if t.layer != "via" {
      continue
    }
    let selected = m.change(SetT1("via", i.to_string()))
    assert_eq(selected.studio.via, i)
    assert_eq(selected.net, t.net)
    assert_true(
      d.parts.any(p => {
        p.id == selected.selection && p.pads.any(a => a.net == t.net)
      }),
    )
    count += 1
  }
  assert_eq(count, 1834)
}

///|
test "An inner-layer net pick stays on the clicked foil while the component can be revealed" {
  let (_, m) = u_loaded()
  let open = m.change(SetT1("see-foil", "In2.Cu")).change(SetT1("net", "AUX5"))
  assert_eq(open.view, "copper")
  assert_eq(open.u_face(), 2)
  assert_eq(open.net, "AUX5")
  let reveal = open.change(PickT1("J39"))
  assert_true(reveal.rear)
  assert_eq(reveal.u_face(), 5)
  let pin = reveal.change(SetT1("pad", "J33:B6"))
  assert_eq(pin.u_face(), 0)
  assert_eq(pin.change(SetT1("unpin", "")).plot.pad, "")
  assert_eq(pin.change(SetT1("unpin", "")).net, pin.net)
}
