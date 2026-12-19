///|
fn j_file(ext : String) -> String raise {
  @fs.read_file_to_string("public/t1-j/T1-J." + ext)
}

///|
test "J regenerates six layers without changing circuit identity, connectors or differential pairs" {
  let i = i_baseline("public/t1-i/T1-I.")
  let j = i_baseline("public/t1-j/T1-J.")
  assert_true(j.parts == j_parts())
  assert_true(j.planes == dense_planes("J"))
  assert_eq(j.parts.length(), 251)
  assert_eq(j.parts.filter(p => @opt.rear(p)).length(), 105)
  fn shape(text : String) -> Array[String] {
    text
    .split("\n")
    .filter(s => !s.has_prefix("(property "))
    .map(s => s.to_owned())
    .to_array()
  }
  for k, p in j.parts {
    let q = i.parts[k]
    assert_eq(
      (p.id, p.value, p.mpn, p.fit, p.footprint),
      (q.id, q.value, q.mpn, q.fit, q.footprint),
    )
    assert_eq(p.pads.length(), q.pads.length())
    for n, a in p.pads {
      let b = q.pads[n]
      assert_eq(
        (a.id, a.name, a.net, a.drill, a.w * a.h),
        (b.id, b.name, b.net, b.drill, b.w * b.h),
      )
    }
    if !j_bypass(p.id) &&
      !["RF0", "RF3", "TP_TDO", "RP22", "TP_PG2"].contains(p.id) {
      assert_true(p == q)
    }
    let file = "public/t1-j/T1.pretty/" + land_name(p) + ".kicad_mod"
    assert_true(
      shape(@fs.read_file_to_string(file)) ==
      shape(footprint(p, k, Map([]), true, rev="J")),
    )
  }
  for
    net in [
      "D_P", "D_N", "SSTX_N", "SSTX_P", "SSRX_N", "SSRX_P", "SW0", "SW1", "SW2",
      "SW3",
    ] {
    assert_true(
      j.traces.filter(t => t.net == net) == i.traces.filter(t => t.net == net),
    )
  }
  let width = @opt.D_WIDTH
  let height = @opt.D_HEIGHT
  assert_true(j.traces == route(j.parts, width~, height~, mode=9))
  assert_true(
    j_file("kicad_pcb") == board(j.parts, j.traces, width~, height~, rev="J"),
  )
  assert_true(j_file("kicad_pro") == dense_rules("J"))
  assert_true(j_file("kicad_sch") == schematic(j.parts, rev="J"))
  assert_true(j_file("placement.csv") == positions(j.parts))
  assert_true(j_file("pins.csv") == pinmap(j.parts))
  assert_true(j_file("bom.csv") == bom(j.parts, rev="J", width~, height~))
  assert_true(j_file("bom.csv").contains("6-layer 0.20 drill / 0.45 land"))
  assert_false(j_file("kicad_pcb").contains("In5.Cu"))
}

///|
test "J raw holes, annular lands, mask and stencil are independent checks" {
  let i = i_baseline("public/t1-i/T1-I.")
  let j = i_baseline("public/t1-j/T1-J.")
  assert_true(j_valid(i, j.parts, j.traces))
  assert_true(
    j_openings(i.parts, i.traces, false)
    is { "exposed": 111, "hits": Array(hits), .. } &&
    hits.length() == 103,
  )
  assert_true(
    j_openings(j.parts, j.traces, true)
    is {
      "exposed": 0,
      "land_touches": 0,
      "hits": Array(hits),
      "mask_um": 126,
      "paste_um": 156,
      "land_um": 31,
      ..
    } &&
    hits.length() == 9 &&
    hits.all(v => {
      v is { "pins": ["U23:57"], "mask_um": 182, "paste_um": 218, .. }
    }),
  )
  assert_true(j_openings(j.parts, j.traces, false) is { "exposed": 9, .. })
  let no_ep = j.traces.filter(t => t.x != 109000 || t.y != 21600)
  assert_false(j_valid(i, j.parts, no_ep))
  let wrong = j.traces.map(t => {
    if t.layer == "via" {
      { ..t, width: 400, }
    } else {
      t
    }
  })
  assert_false(j_valid(i, j.parts, wrong))
  let c = j.parts.iter().find_first(p => p.id == "U23").unwrap()
  let fp = footprint(c, 0, Map([]), true, rev="J")
  assert_eq(fp.split("(fp_poly").count(), 33)
  assert_true(fp.contains("(size 4.8 4.8) (layers \"F.Cu\")"))
  assert_false(footprint(c, 0, Map([]), true, rev="I").contains("fp_poly"))
  assert_eq(j_ep_distance(600, 600, false), 0.0)
  assert_eq(j_ep_distance(75, 325, false), 0.0)
  assert_eq(j_ep_distance(-1200, 1200, false).floor().to_int(), 282)
  assert_eq(j_ep_distance(0, 0, true).floor().to_int(), 318)
}

///|
test "J verifies refilled ground, both FPGA feeds and all 709 pad paths" {
  let file = "public/t1-j/T1-J."
  let j = i_baseline(file)
  let core = @opt.core_returns(j.parts, j.traces)
  assert_eq(core.length(), 9)
  assert_true(@opt.core_max(core) <= 0.85001)
  for row in core {
    assert_eq(core.filter(o => o.supply == row.supply).length(), 1)
    assert_false(j.parts.any(p => @opt.crosses_land(row.supply, p)))
  }
  for p in j.parts.filter(p => p.id.has_prefix("LP")) {
    let a = p.pads[1]
    let bank = j.traces.filter(t => {
      t.layer == "via" &&
      t.net == a.net &&
      (t.x - a.x).abs() <= 1400 &&
      (t.y - a.y).abs() <= 1450
    })
    assert_eq(bank.length(), 3)
    for v in bank {
      assert_true(
        j.traces.any(t => {
          t.layer == "F.Cu" &&
          t.net == v.net &&
          t.width >= 400 &&
          (t.u, t.v) == (v.x, v.y)
        }),
      )
    }
  }
  let result = i_review("public/t1-i/T1-I.", file, j=true)
  assert_true(
    result
    is {
      "after": {
        "fp10_um": 22370,
        "fp18_um": 490,
        "bga": 0,
        "conflicts": [],
        ..
      },
      ..
    },
  )
  assert_true(
    @json.parse(j_file("copper.json"))
    is { "connections": 709, "contours": Array(fills), .. } &&
    fills.length() == 11,
  )
  let rows = review_returns(file)
  assert_true(
    rows.all(row => {
      row.outside_mm == 0.0 && row.changes.all(site => site.mm <= 0.80)
    }),
  )
  assert_eq(rows.fold(init=0, fn(n, r) { n + r.changes.length() }), 8)
  assert_true(
    @json.parse(j_file("search.json"))
    is {
      "selected": 0,
      "runs": [
        { "eligible": true, .. },
        { "eligible": false, .. },
        { "eligible": false, .. },
        { "eligible": false, .. },
      ],
      ..
    },
  )
}

///|
test "J rejects missing, shifted or flashed thermal windows even when copper is continuous" {
  fn rejected(plot : String, paste : Bool) -> Bool {
    try {
      check_j_windows(plot, paste)
      false
    } catch {
      _ => true
    }
  }
  for paste in [true, false] {
    let layer = if paste { "Paste,Top" } else { "Soldermask,Top" }
    let header = "%MOMM*%\n%FSLAX46Y46*%\n%TF.FileFunction," + layer + "*%\n"
    let regions = @opt.ep_windows(paste).map(poly => {
      let lines = ["G36*"]
      for k in 0..<=poly.length() {
        let (x, y) = poly[k % poly.length()]
        let cmd = if k == 0 { "D02*" } else { "D01*" }
        lines.push("X\{109000000+x*1000}Y-\{21600000+y*1000}" + cmd)
      }
      lines.push("G37*")
      lines.join("\n")
    })
    let plot = header + regions.join("\n")
    check_j_windows(plot, paste)
    assert_true(rejected(plot, !paste))
    assert_true(rejected(plot + "\nX109000000Y-21600000D03*", paste))
    assert_true(rejected(plot.replace_all(old="X107", new="X106"), paste))
    assert_true(rejected(header + regions[1:].to_owned().join("\n"), paste))
    assert_true(rejected(plot + "\n" + regions[0], paste))
  }
}
