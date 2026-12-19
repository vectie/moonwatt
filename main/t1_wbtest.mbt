///|
fn reviewed_t1() -> T1Layout raise {
  @json.from_json(@json.parse(@fs.read_file_to_string("public/t1/T1-A.json")))
}

///|
test "the reviewed file and the current carrier use identical contacts and stack" {
  let d = reviewed_t1()
  assert_true(d.parts == @t1.carrier())
  assert_true(d.planes == @t1.planes())
  let evidence = @json.parse(
    @fs.read_file_to_string("public/t1/T1-A.copper.json"),
  )
  let contours : Array[T1Fill] = @json.from_json(pg(evidence, "contours"))
  assert_eq(contours.length(), 6)
  let nets = pg(evidence, "nets")
  let mut pads = 0
  let names : Set[String] = Set([])
  for p in d.parts {
    for a in p.pads {
      if a.net != "" {
        names.insert(a.net)
        pads += 1
      }
    }
  }
  assert_eq(pads, 442)
  assert_eq(pn(evidence, "connections"), (pads - names.length()).to_double())
  for n in names {
    assert_true(
      pg(nets, n)
      is {
        "status": "connected",
        "islands": 1,
        "unsupported": 0,
        "shorts": 0,
        ..
      },
    )
  }
  for z in d.planes {
    assert_true(
      contours.any(f => {
        f.layer == z.layer &&
        f.net == z.net &&
        f.d.has_prefix("M") &&
        f.d.has_suffix("Z")
      }),
    )
  }
}

///|
test "all three T1 panes retain the physical contact, network and evidence" {
  let d = reviewed_t1()
  let m = t1_initial("board").change(OpenT1(Some(d)))
  for p in d.parts {
    let selected = m.change(PickT1(p.id))
    assert_eq(selected.selection, p.id)
    assert_true(p.pads.any(a => a.net == selected.net))
    for a in p.pads {
      if a.net == "" {
        continue
      }
      let at = selected.change(SetT1("net", a.net))
      for page in ["copper", "circuit", "board"] {
        let next = at.change(SetT1("view", page))
        assert_eq(next.selection, p.id)
        assert_eq(next.net, a.net)
      }
    }
  }
  assert_true(m.change(PickT1("unknown")) == m)
  assert_true(m.change(SetT1("net", "not-a-net")) == m)
  assert_true(t1_initial("bad").change(OpenT1(None)).error)
  let bus = m.change(SetT1("net", "CAN5_L")).change(PickT1("J25"))
  assert_eq(bus.selection, "J25")
  assert_true(
    t1_context(d.parts.iter().find_first(p => p.id == "J25").unwrap()).contains(
      "no local termination",
    ),
  )
}

///|
test "negative 5 V margin survives tab switches and reset restores the independent inputs" {
  let m = t1_initial("power")
  let high = m.change(LoadT1(1, "800")).change(SetT1("view", "board"))
  assert_eq(high.budget().unwrap().margin_ma, -300)
  assert_false(high.budget().unwrap().within)
  assert_true(high.change(LoadT1(7, "")).budget() is None)
  assert_true(high.change(LoadT1(7, "101")).budget() is None)
  assert_true(high.change(SetT1("mode", "reset")).budget() == m.budget())
  assert_true(m.budget().unwrap().within)
}

///|
test "USB pair length, layer changes and component polarity are independent checks" {
  let d = reviewed_t1()
  fn length(net : String) -> Double raise {
    let mut total = 0.0
    for t in d.traces {
      if t.net != net {
        continue
      }
      let x = (t.x - t.u).to_double()
      let y = (t.y - t.v).to_double()
      total += (x * x + y * y).sqrt()
      assert_eq(t.width, if t.layer == "via" { 500 } else { 160 })
    }
    total
  }
  for prefix in ["D", "TX", "RX", "SSTX", "SSRX"] {
    let p = length(prefix + "_P")
    let n = length(prefix + "_N")
    assert_true(p > 8000 && (p - n).abs() < 1)
    for suffix in ["_P", "_N"] {
      let paths = d.traces.filter(t => t.net == prefix + suffix)
      assert_eq(
        paths.filter(t => t.layer == "via").length(),
        if prefix == "D" {
          1
        } else {
          0
        },
      )
    }
  }
  let usb = d.parts.iter().find_first(p => p.id == "J3").unwrap()
  for
    i, n in [
      "VBUS", "D_N", "D_P", "GND", "SSRX_N", "SSRX_P", "GND", "SSTX_N", "SSTX_P",
    ] {
    assert_true(usb.pads.any(a => a.id == (i + 1).to_string() && a.net == n))
  }
}
