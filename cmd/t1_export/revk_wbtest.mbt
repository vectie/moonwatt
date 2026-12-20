///|
fn k_file(name : String) -> String raise {
  @fs.read_file_to_string("public/t1-k/T1-K." + name)
}

///|
test "K regenerates from J retaining six layers and all contacts" {
  let j = i_baseline("public/t1-j/T1-J.")
  let g = i_baseline("public/t1-k/T1-K.")
  let r = k_selected(j)
  assert_true(
    r.parts == g.parts && r.traces == g.traces && g.planes == j.planes,
  )
  assert_eq(r.parts.length(), 251)
  assert_eq(net_ids(r.parts).length(), 122)
  for i, p in r.parts {
    let q = j.parts[i]
    assert_eq(
      (p.id, p.value, p.fit, p.pads.length()),
      (q.id, q.value, q.fit, q.pads.length()),
    )
    for z, a in p.pads {
      let b = q.pads[z]
      assert_eq(
        (a.id, a.net, a.name, a.w, a.h),
        (b.id, b.net, b.name, b.w, b.h),
      )
    }
    if p.id != "J3" && !p.id.has_prefix("CF0") && p.id != "TP_OUT0" {
      assert_true(p.pads == q.pads)
    }
  }
  let width = r.width
  let height = r.height
  assert_eq((width, height), (122000, 113000))
  assert_true(
    k_file("kicad_pcb") == board(r.parts, r.traces, rev="K", width~, height~),
  )
  assert_true(k_file("kicad_sch") == schematic(r.parts, rev="K"))
  assert_true(k_file("kicad_pro") == dense_rules("K"))
  assert_eq(k_file("placement.csv"), positions(r.parts))
  assert_eq(k_file("pins.csv"), pinmap(r.parts))
  assert_eq(k_file("bom.csv"), bom(r.parts, rev="K", width~, height~))
  assert_true(k_file("bom.csv").contains("JLC06161H-3313"))
  assert_false(k_file("kicad_pcb").contains("In5.Cu"))
  assert_eq(k_stack().split("0.0994").count(), 3)
  assert_eq(k_stack().split("0.0152").count(), 5)
  assert_true(k_stack().contains("ENIG"))
}

///|
test "K keeps J thermal openings and all non USB signal paths byte identical" {
  let j = i_baseline("public/t1-j/T1-J.")
  let k = i_baseline("public/t1-k/T1-K.")
  fn frozen(t : @t1.Track) -> Bool {
    ![
      "FP10", "GND", "VBUS", "D_P", "D_N", "RX_P", "RX_N", "TX_P", "TX_N", "SSRX_P",
      "SSRX_N", "SSTX_P", "SSTX_N",
    ].contains(t.net)
  }
  assert_true(k.traces.filter(frozen) == j.traces.filter(frozen))
  assert_eq(@opt.drill_stats(k.parts, k.traces).through_smd, 9)
  assert_true(
    j_openings(k.parts, k.traces, true) == j_openings(j.parts, j.traces, true),
  )
  assert_true(
    k.traces
    .filter(t => t.layer == "via")
    .all(t => t.width == 450 && @opt.via_drill(t.width) == 200),
  )
  assert_true(
    @json.parse(k_file("copper.json"))
    is { "connections": 709, "contours": Array(a), .. } &&
    a.length() == 11,
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t1-k/drc.json"))
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
}

///|
test "K checks every supply, capacitor pair and actual refilled ground contact" {
  let j = "public/t1-j/T1-J."
  let k = "public/t1-k/T1-K."
  let jr = k_router(i_baseline(j))
  let kr = k_router(i_baseline(k))
  assert_true(k_better(jr, kr))
  assert_false(k_better(kr, jr))
  assert_true(k_length(kr) < 10.94 && k_sum(k_rails(kr)) < 4.8)
  let report = i_review(j, k, j=true, k=true)
  assert_true(
    report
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
  assert_true(@opt.core_max(@opt.core_returns(kr.parts, kr.traces)) <= 0.60001)
  let data = @json.parse(k_file("compare.json"))
  guard data
    is { "standard_k": { "j": before, "k": after, .. }, "standard": saved, .. } else {
    fail("Missing review")
  }
  assert_true(
    before == k_compare_power(jr) &&
    after == k_compare_power(kr) &&
    saved == report,
  )
  assert_true(
    @json.parse(k_file("search.json"))
    is { "selected": 3, "runs": Array(rows), .. } &&
    rows.length() == 5,
  )
  assert_true(
    review_returns(k).all(row => {
      row.outside_mm == 0 && row.changes.all(t => t.mm <= 0.8)
    }),
  )
}

///|
test "K detects connector hole, pin and orientation errors" {
  let r = i_baseline("public/t1-k/T1-K.")
  let text = k_contacts(r.parts)
  assert_eq(text, k_file("contacts.csv"))
  assert_eq(text.split("\n").count(), 429)
  for (id, pin) in [("P1", "1"), ("P4", "104"), ("J3", "S2"), ("J3", "9")] {
    let changed = r.parts.map(p => {
      if p.id != id {
        return p
      }
      {
        ..p,
        pads: p.pads.map(a => {
          if a.id != pin {
            return a
          }
          if a.drill > 0 {
            { ..a, drill: a.drill + 100, }
          } else {
            { ..a, x: a.x + 100, }
          }
        }),
      }
    })
    assert_true((Some(k_contacts(changed)) catch { _ => None }) is None)
  }
}

///|
test "K field solver has consistent units, coupling and grid refinement" {
  let z = k_z(160, 240)
  assert_true(z > 90 && z < 92)
  assert_true((z - k_z(160, 240, pitch=3)).abs() < 0.25)
  assert_true(k_z(190, 240) < z && k_z(160, 610) > z)
  let air = k_cap(160, 240, 99.4, 1, 1, 5)
  let uniform = k_cap(160, 240, 99.4, 4, 4, 5)
  // The upper air region remains uncoated, so C0 < C < 4 C0.
  assert_true(uniform > air && uniform < 4 * air)
  assert_true((Some(k_z(0, 240)) catch { _ => None }) is None)
}

///|
test "K USB lengths span the series parts and detect broken pairing" {
  let k = i_baseline("public/t1-k/T1-K.")
  let lost = k.traces.filter(t => t.net != "SSRX_N")
  assert_true((Some(k_usb(lost)) catch { _ => None }) is None)
  let usb = k_usb(k.traces)
  guard @json.parse(k_file("compare.json"))
    is { "standard_k": { "usb": saved, .. }, .. } else {
    fail("Missing USB report")
  }
  assert_true(usb == saved)
  guard usb
    is {
      "corners": Array(corners),
      "sections": Array(sections),
      "measured": false,
      ..
    } else {
    fail("Missing impedance")
  }
  assert_eq(corners.length(), 4)
  assert_eq(sections.length(), 4)
  for item in corners {
    assert_true(
      item is { "low": Number(lo, ..), "high": Number(hi, ..), .. } &&
      lo > 81 &&
      hi < 99,
    )
  }
}
