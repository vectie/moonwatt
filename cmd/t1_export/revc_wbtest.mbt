///|
fn c_data(suffix : String) -> Json raise {
  @json.parse(@fs.read_file_to_string("public/t1-c/" + suffix))
}

///|
test "Rev C route, pad identity and KiCad geometry replay at the selected outline" {
  let report = c_data("T1-C.search.json")
  guard report
    is {
      "selected": selected,
      "mode": Number(mode, ..),
      "runs": Array(runs),
      "score": Number(score, ..),
      ..
    } else {
    fail("no result")
  }
  assert_eq(runs.length(), 12)
  for r in runs {
    guard r is { "score": Number(value, ..), "metrics": data, .. } else {
      fail("incomplete route")
    }
    assert_true(score <= value)
    assert_eq(@opt.rank(@json.from_json(data), "balanced"), value)
  }
  let t : @opt.Trial = @json.from_json(selected)
  let ps = @opt.candidate(t)
  let traces = route(ps, width=t.width, height=t.height, mode=mode.to_int())
  let drawing : Geometry = @json.from_json(c_data("T1-C.json"))
  assert_true(ps == drawing.parts)
  assert_true(traces == drawing.traces)
  assert_true(@opt.zones(t.width, t.height) == drawing.planes)
  let base = "public/t1-c/T1-C."
  assert_true(
    board(ps, traces, rev="C", width=t.width, height=t.height) ==
    @fs.read_file_to_string(base + "kicad_pcb"),
  )
  assert_true(
    schematic(ps, rev="C") == @fs.read_file_to_string(base + "kicad_sch"),
  )
  assert_true(
    bom(ps, rev="C", width=t.width, height=t.height) ==
    @fs.read_file_to_string(base + "bom.csv"),
  )
  assert_true(
    template(ps, rev="C", width=t.width, height=t.height) ==
    @fs.read_file_to_string(base + "fit.svg"),
  )
  assert_true(positions(ps) == @fs.read_file_to_string(base + "placement.csv"))
  assert_true(pinmap(ps) == @fs.read_file_to_string(base + "pins.csv"))
  let (bom_c, cpl) = assembly(ps)
  assert_true(bom_c == @fs.read_file_to_string("public/t1/T1-B.JLC-BOM.csv"))
  assert_true(cpl == @fs.read_file_to_string(base + "JLC-CPL.csv"))
  assert_true(cpl.contains("\"U10\",\"126.25\",\"-43.6\",\"Top\",\"270\""))
  assert_true(
    traces.all(tk => {
      tk.x >= 400 &&
      tk.u >= 400 &&
      tk.y >= 400 &&
      tk.v >= 400 &&
      tk.x <= t.width - 400 &&
      tk.u <= t.width - 400 &&
      tk.y <= t.height - 400 &&
      tk.v <= t.height - 400
    }),
  )
}

///|
test "signal transfers have nearby GND witnesses and both USB breakouts are invariant" {
  let base : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1/T1-B.json")),
  )
  let c : Geometry = @json.from_json(c_data("T1-C.json"))
  let usb = [
    "D_P", "D_N", "TX_P", "TX_N", "RX_P", "RX_N", "SSRX_P", "SSRX_N", "SSTX_P", "SSTX_N",
  ]
  assert_true(
    base.traces.filter(t => usb.contains(t.net)) ==
    c.traces.filter(t => usb.contains(t.net)),
  )
  let transfers = c.traces.filter(t => t.layer == "via" && @opt.is_signal(t.net))
  assert_eq(transfers.length(), 18)
  for t in transfers {
    assert_true(@opt.reference_gap(t, c.parts, c.traces).unwrap() <= 2.5)
  }
  for i in 0..<6 {
    let phy = c.parts.iter().find_first(p => p.id == "U\{i+10}").unwrap()
    let cap = c.parts.iter().find_first(p => p.id == "C\{i*2+30}").unwrap()
    for k in 0..<2 {
      let a = phy.pads[2 - k]
      let b = cap.pads[k]
      assert_eq(a.net, b.net)
      assert_true(
        c.traces.any(t => {
          t.net == a.net &&
          t.layer == "F.Cu" &&
          t.x == a.x &&
          t.y == a.y &&
          t.u == b.x &&
          t.v == b.y &&
          t.width >= 300
        }),
      )
    }
  }
}

///|
test "published comparison derives from both refills and the same manufacturing source" {
  let audit = c_data("T1-C.compare.json")
  for (key, prefix) in [("b", "public/t1/T1-B."), ("c", "public/t1-c/T1-C.")] {
    guard audit is Object(m) else { fail("missing comparison") }
    assert_true(m[key] == compare_packet(prefix, prefix + "copper.json"))
  }
  guard c_data("cam.json")
    is {
      "source": { "sha256": String(sha), .. },
      "result": {
        "structural_check_passed": true,
        "actual_drills": 456,
        "matched_drills": 456,
        "files": Array(files),
        ..
      },
      ..
    } else {
    fail("CAM mismatch")
  }
  assert_eq(files.length(), 13)
  guard c_data("T1-C.copper.json")
    is {
      "nets": Object(nets),
      "refilled_sha256": String(cu),
      "connections": 376,
      ..
    } else {
    fail("copper missing")
  }
  assert_eq(sha, cu)
  assert_eq(nets.length(), 81)
  for _, n in nets {
    assert_true(
      n
      is {
        "islands": 1,
        "status": "connected",
        "shorts": 0,
        "unsupported": 0,
        ..
      },
    )
  }
  assert_true(
    c_data("drc.json")
    is { "violations": [], "schematic_parity": [], "unconnected_items": [], .. },
  )
  assert_true(
    c_data("erc.json") is { "sheets": [{ "violations": [], .. }], .. },
  )
}
