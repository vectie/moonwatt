///|
test "R retains six declared copper layers, Q geometry and fixed control copper" {
  let q = i_baseline("public/t1-q/T1-Q.")
  let r = i_baseline("public/t1-r/T1-R.")
  assert_true(r.planes == q.planes)
  assert_eq(r.planes[0].polygon[2], (121500, 112500))
  assert_true(r.traces[:q.traces.length()].to_owned() == q.traces)
  for i, p in q.parts {
    if i >= 4 {
      assert_true(p == r.parts[i])
    } else {
      for k, a in p.pads {
        let b = r.parts[i].pads[k]
        assert_true(a == { ..b, name: a.name, net: a.net, })
        if a.net != "" {
          assert_eq(b.net, a.net)
        }
      }
    }
  }
  for tag in ["Q", "R"] {
    let pcb = board(r.parts, r.traces, rev=tag, width=122000, height=113000)
    assert_false(pcb.contains("In5.Cu"))
    assert_true(pcb.contains("In4.Cu"))
    if tag == "R" {
      assert_eq(pcb, @fs.read_file_to_string("public/t1-r/T1-R.kicad_pcb"))
    }
  }
}

///|
test "R dual MAC voltage selection, port roles and SSD sidebands are independent" {
  let board = i_baseline("public/t1-r/T1-R.")
  let r = RAudit::new(board.parts, Set([]))
  r.resources(i_baseline("public/t1-q/T1-Q.").parts)
  assert_eq(r.faults.length(), 0)
  for
    (pin, n) in [
      ("P4:38", "GMAC1_TXD3"),
      ("P4:62", "GMAC1_RXCLK"),
      ("P4:10", "GMAC0_TXD3_M0"),
      ("P4:21", "RK_TX"),
      ("P2:89", "TX_P"),
      ("P2:76", "PCIE20_1_TX_N"),
      ("P1:86", "HOST0_P"),
      ("P3:6", "SERVICE_P"),
      ("P3:20", "USB2_OTG0_D_P"),
      ("P1:64", "SSD_PERST_L"),
      ("P1:74", "SSD_WAKE_L"),
      ("P1:78", "SSD_CLKREQ_L"),
      ("U407:29", "IO33"),
      ("U207:29", "ETH0_VDDIO_1.8V"),
      ("R471:2", "GND"),
      ("R271:2", "IO33"),
      ("P2:21", "GMAC1_RESET"),
      ("P3:92", "GMAC0_RESET"),
      ("R336:1", "VBUS_SERVICE"),
      ("R601:1", "VBUS_TYPEC0"),
      ("J39:50", "SSD_PERST_L"),
      ("J39:52", "SSD_CLKREQ_L"),
      ("J39:54", "SSD_WAKE_L"),
    ] {
    assert_eq(r.pins[pin], n)
  }
  for n, xs in r.hits {
    assert_true(xs.length() >= 2, msg=n)
  }
  assert_eq(r.parts["R356"].value, "100nF")
  assert_eq(r.parts["R358"].value, "100nF")
  assert_false(r.parts["J32"].pads.any(a => a.net.has_prefix("USB3")))
}

///|
test "R checker reports removed support parts, double assignment and discontinuous pairs" {
  let board = i_baseline("public/t1-r/T1-R.")
  let r = RAudit::new(
    board.parts.filter(p => p.id != "U407" && p.id != "X202"),
    Set(["PCIE20_1_TX_N"]),
  )
  r.pins["P2:89"] = "PCIE20_1_TX_N"
  r.pins["P1:1"] = ""
  r.pins["P4:38"] = "GND"
  r.resources(i_baseline("public/t1-q/T1-Q.").parts)
  assert_true(r.faults.contains("P2:89"))
  assert_true(r.faults.contains("P1:1"))
  assert_true(r.faults.contains("P4:38"))
  r.interfaces()
  assert_true(
    r.rows.any(x => {
      x is { "state": "Missing", "info": String(s), .. } && s.contains("U407")
    }),
  )
  assert_true(
    r.rows.any(x => {
      x is { "state": "Missing", "info": String(s), .. } && s.contains("X202")
    }),
  )
  r.pairs(board)
  assert_true(
    r.rows.any(x => {
      x is { "name": "PCIE20_1_TX", "state": "Open", "info": String(s), .. } &&
      s.contains("incomplete")
    }),
  )
}

///|
test "R native ELF rotations reproduce the original P1 contact side and 400 um pitch" {
  let src : Array[RSource] = @json.from_json(
    @json.parse(
      @fs.read_file_to_string("web/elf-placements.json").replace_all(
        old="\"ref\":",
        new="\"source_id\":",
      ),
    ),
  )
  let q = i_baseline("public/t1-q/T1-Q.")
  for p in q.parts[:4] {
    let s = src
      .iter()
      .find_first(x => x.source_id == p.id)
      .unwrap()
      .part("Compute", p.id, p.x, p.y, false, 0)
    for i, a in s.pads[:100] {
      assert_eq(
        (a.x, a.y, a.w, a.h),
        (p.pads[i].x, p.pads[i].y, p.pads[i].w, p.pads[i].h),
      )
    }
  }
  assert_eq(r_rotate(200, 400, -90), (-400, 200))
  assert_eq(r_rotate(200, 400, 90), (400, -200))
}

///|
test "R refilled copper has no hidden shorts, partial connectivity remains explicit" {
  let data = @json.parse(
    @fs.read_file_to_string("public/t1-r/T1-R.copper.json"),
  )
  guard data
    is {
      "attempted": Number(n, ..),
      "connections": Number(ok, ..),
      "partial_nets": Number(bad, ..),
      "nets": Object(nets),
      ..
    } else {
    fail("Missing partial audit")
  }
  assert_true(ok < n && bad > 0)
  assert_eq(nets.length(), 424)
  for _, report in nets {
    assert_true(report is { "shorts": 0, "unsupported": 0, .. })
  }
  for name in ["GND", "FP10", "FP18", "FP33", "SOM12", "RT5", "AUX5"] {
    assert_true(
      nets[name] is { "islands": 1, "status": "connected", .. },
      msg=name,
    )
  }
}

///|
test "R catches a swapped USB lane, wrong PHY strap and broken NVMe coupler with identical device counts" {
  let r = RAudit::new(i_baseline("public/t1-r/T1-R.").parts, Set([]))
  r.interfaces()
  assert_true(r.rows.all(x => x is { "state": "Review", .. }))
  r.rows.clear()
  r.pins["J33:A2"] = "TYPEC0_TX1_N"
  r.pins["J33:A3"] = "TYPEC0_TX1_P"
  r.pins["R471:2"] = "IO33"
  r.pins["R358:1"] = "S_PCIE_TX_P"
  r.interfaces()
  let failed = r.rows.filter(x => x is { "state": "Missing", .. })
  assert_eq(failed.length(), 3)
  for k in ["J33:A2", "J33:A3", "R471:2", "R358:1"] {
    assert_true(
      failed.any(x => x is { "info": String(s), .. } && s.contains(k)),
    )
  }
}

///|
test "R schematic has distinct IDs and thermal barrels are not component terminals" {
  let g = i_baseline("public/t1-r/T1-R.")
  let s = schematic(g.parts, rev="R")
  assert_eq(s, @fs.read_file_to_string("public/t1-r/T1-R.kicad_sch"))
  let seen : Set[String] = Set([])
  for i, field in s.split("(uuid \"").collect() {
    if i == 0 {
      continue
    }
    let uuid = field[:36].to_owned()
    assert_false(seen.contains(uuid), msg=uuid)
    seen.insert(uuid)
  }
  assert_true(seen.length() > 8000)
  assert_eq(
    g.traces
    .filter(t => t.layer == "via" && t.net == "GND" && t.width == 600)
    .length(),
    41,
  )
  for p in g.parts {
    if ["U207", "U407", "U217"].contains(p.id) {
      assert_true(p.pads.all(a => a.drill == 0))
      assert_eq(p.pads.length(), if p.id == "U217" { 33 } else { 49 })
    }
  }
}

///|
test "R readback covers every control net in Q and reconciles all open branches" {
  let d = @json.parse(@fs.read_file_to_string("public/t1-r/T1-R.copper.json"))
  guard d is { "nets": Object(nets), .. } else { fail("No copper data") }
  for name, _ in net_ids(i_baseline("public/t1-q/T1-Q.").parts) {
    assert_true(
      nets[name] is { "islands": 1, "status": "connected", .. },
      msg=name,
    )
  }
  let gaps : Array[RGap] = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-r/T1-R.gaps.json")),
  )
  let board = RAudit::new(i_baseline("public/t1-r/T1-R.").parts, Set([]))
  for a in gaps {
    assert_eq(board.pins[a.pin], a.net)
    assert_eq(board.pins[a.to], a.net)
    assert_true(nets[a.net] is { "islands": Number(n, ..), .. } && n > 1)
  }
  guard @json.parse(@fs.read_file_to_string("public/t1-r/drc.json"))
    is {
      "violations": [],
      "unconnected_items": Array(items),
      "schematic_parity": [],
      ..
    } else {
    fail("Check KiCad findings")
  }
  assert_eq(items.length(), gaps.length())
}
