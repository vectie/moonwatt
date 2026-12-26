///|
test "review escapes labels and distinguishes unknown from measured zero" {
  assert_eq(safe("<x & \"y\">"), "&lt;x &amp; &quot;y&quot;&gt;")
  let unknown = cell({ "level": 0, "state": "unknown" })
  let pass = cell({ "level": 3, "state": "pass", "value": 0, "unit": "mV" })
  assert_true(unknown.contains("待验证") && !unknown.contains("通过"))
  assert_true(pass.contains("0 mV") && pass.contains("通过"))
}

///|
test "review preserves small threshold crossings and reports one-sided data" {
  let cross = change_values({
    "before": 0.5000001,
    "after": 0.4999999,
    "before_unit": "mV",
    "unit": "mV",
    "state": "review",
  })
  assert_true(
    cross.contains("0.5000001") &&
    cross.contains("0.4999999") &&
    cross.contains("复核"),
  )
  let one = change_values({ "after": 0, "unit": "脚", "state": "block" })
  assert_true(one.contains("0 脚") && one.contains("阻断"))
  assert_true(
    cell({
      "state": "review",
      "level": 4,
      "value": 0.4999999,
      "unit": "mV",
      "limit": 0.5,
    }).contains("0.4999999"),
  )
}

///|
test "bank cells use actual retention, profile and failures" {
  fn corner(r : Double, m : Double, v : Int32) -> Json {
    {
      "retain": r,
      "margin_mv": m,
      "phase_deg": 50,
      "voltage_masks_outside": v,
      "loop_masks_outside": 0,
    }
  }
  let samples = [corner(0.4, 0.7, 0), corner(0.35, 0.6, 0), corner(0.5, 1.2, 0)]
  assert_true(bank_result(samples, 0.5, 45).1)
  assert_false(bank_result(samples, 0.65, 45).1)
  samples[0] = corner(0.4, 0.7, 1)
  let (html, ok) = bank_result(samples, 0.5, 45)
  assert_false(ok)
  assert_true(
    html.contains("电压越界 1") &&
    html.has_prefix("<td class=\"pass\">1.2 mV"),
  )
}

///|
test "published review is reproducible and links every blank ELF contact to its pad" {
  let data = @json.parse(@fs.read_file_to_string("public/assessment.json"))
  let build = @json.parse(
    @fs.read_file_to_string("public/t2-d/T2.compile.json"),
  )
  let html = render(data, build)
  assert_true(html == @fs.read_file_to_string("public/review.html"))
  assert_true(
    html.contains("走线中心线净长") &&
    html.contains("11854.6478") &&
    html.contains("电源树走线净长"),
  )
  assert_false(html.contains(">总线长<"))
  guard data
    is { "t2_d_contacts": Array(pads), "regression": Array(changes), .. } else {
    fail("Missing pin evidence")
  }
  let blank = pads.filter(p => p is { "elf": "", .. })
  assert_eq(blank.length(), 99)
  for row in blank {
    guard row
      is {
        "ref": String(port),
        "pin": Number(n, ..),
        "net": "",
        "module": { "signal": String(s), .. },
        ..
      } else {
      fail("No module signal for blank contact")
    }
    let pin = n.to_int().to_string()
    assert_true(
      html.contains(
        "ref=" +
        port +
        "&amp;pad=" +
        pin +
        "\">" +
        port +
        ":" +
        pin +
        "</a></td><td>" +
        safe(s) +
        "</td>",
      ),
    )
  }
  assert_true(html.contains("P3:88 · PWRON_L") && html.contains("T2.som.csv"))
  assert_true(
    changes[0] is { "changes": Array(items), .. } &&
    items.any(v => v is { "result": "available", "after": 18, .. }),
  )
  assert_true(
    changes[2] is { "changes": Array(items), .. } &&
    items.any(v => {
      v is { "result": "better", "before": 1, "after": 0, "unit": "个", .. }
    }),
  )
}

///|
test "D sourcing reports actual risks, both exports and all divider pairs" {
  let data = @json.parse(@fs.read_file_to_string("public/assessment.json"))
  guard data is { "t2_d_assembly": assembly, .. } else {
    fail("Missing assembly data")
  }
  let html = sourcing_table(assembly)
  for
    item in [
      "射频 · 装配开路", "ref=LM1&amp;pad=1", "T2.sourcing.csv", "T2.candidates.csv",
      "56 个候选料号", "ref=C209", "ref=R358", "ref=RP30", "1.7617", "3.3715",
      "RT0402BRD0736KL",
    ] {
    assert_true(html.contains(item))
  }
  assert_false(html.contains("\\{"))
}

///|
test "Rev E review compares against D, with assembly separate from RF qualification" {
  let data = @json.parse(@fs.read_file_to_string("public/assessment.json"))
  guard data is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.iter().find_first(b => b is { "board": "T2-E", .. })
    is Some({ "board": "T2-E", "decision": "HOLD", "checks": Array(rows), .. }) &&
    changes.iter().find_first(c => c is { "to": "T2-E", .. })
    is Some({ "from": "T2-D", "to": "T2-E", "changes": Array(deltas), .. }) else {
    fail("No E assessment")
  }
  assert_true(
    rows.any(r => {
      r is { "key": "U23 → LM1 → J6 装配开路", "value": 0, .. }
    }),
  )
  assert_true(
    rows.any(r => {
      r
      is {
        "key": "射频匹配、阻抗与天线实测",
        "state": "unknown",
        ..
      }
    }),
  )
  assert_true(
    deltas.any(c => c is { "before": 21, "after": 20, "result": "better", .. }),
  )
  let html = @fs.read_file_to_string("public/review.html")
  assert_true(
    html.contains("t2-e/T2.review.zip") &&
    html.contains("source=t2-e&amp;view=compare"),
  )
}

///|
test "Rev F retains HOLD while reducing asymmetric paths and unused barrels" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => b is { "board": "T2-F", "decision": "HOLD", .. }) &&
    changes.iter().find_first(c => c is { "from": "T2-E", "to": "T2-F", .. })
    is Some({ "from": "T2-E", "to": "T2-F", "changes": Array(deltas), .. }) else {
    fail("No F assessment")
  }
  assert_true(
    deltas.any(c => c is { "before": 20, "after": 18, "result": "better", .. }),
  )
  assert_true(
    deltas.any(c => c is { "before": 63, "after": 59, "result": "better", .. }),
  )
  let html = @fs.read_file_to_string("public/review.html")
  assert_true(
    html.contains("t2-f/T2.review.zip") &&
    html.contains("source=t2-f&amp;view=compare"),
  )
}

///|
test "G retains the measured F baseline and labels the prototype HOLD" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(v => v is { "board": "T2-G", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-G", .. })
    is Some({ "from": "T2-F", "to": "T2-G", "changes": Array(rows), .. }) else {
    fail("Missing G comparison")
  }
  for
    (label, n) in [
      ("信号/差分过孔残桩", 59),
      ("信号/两腿过孔数不同的通道", 18),
      ("信号/阻抗筛查", 10),
    ] {
    assert_true(
      rows.any(c => {
        c
        is {
          "key": String(key),
          "before": Number(x, ..),
          "after": Number(y, ..),
          "result": "better",
          ..
        } &&
        key == label &&
        x == n.to_double() &&
        y == 0.0
      }),
    )
  }
  let html = @fs.read_file_to_string("public/review.html")
  assert_true(
    html.contains("t2-g/T2.review.zip") &&
    html.contains("source=t2-g&amp;view=compare"),
  )
}

///|
test "H reports drilling and missing samples separately from impedance failures" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(v => v is { "board": "T2-H", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-H", .. })
    is Some({ "from": "T2-G", "to": "T2-H", "changes": Array(rows), .. }) else {
    fail("Missing H comparison")
  }
  for
    (label, value) in [
      ("信号/差分换层顺序不一致", 13),
      ("信号/无外层平行采样的区段", 3),
      ("制造/盲孔数量", 70),
    ] {
    assert_true(
      rows.any(row => {
        row
        is { "key": String(k), "before": Number(n, ..), "result": "better", .. } &&
        k == label &&
        n == value.to_double()
      }),
      msg=label,
    )
  }
  let html = @fs.read_file_to_string("public/review.html")
  assert_true(
    html.contains("t2-h/T2.review.zip") &&
    html.contains("source=t2-h&amp;view=compare"),
  )
}

///|
test "Rev I retains H as the comparison parent and exposes manufacturing changes" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(v => v is { "board": "T2-I", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-I", .. })
    is Some({ "from": "T2-H", "to": "T2-I", "changes": Array(rows), .. }) else {
    fail("Missing comparison")
  }
  assert_true(
    rows.any(item => {
      item
      is {
        "key": "制造/盲孔数量",
        "before": 64,
        "after": Number(m, ..),
        "result": "better",
        ..
      } &&
      m < 64
    }),
  )
  let html = @fs.read_file_to_string("public/review.html")
  assert_true(
    html.contains("t2-i/T2.review.zip") &&
    html.contains("source=t2-i&amp;view=compare"),
  )
}

///|
test "Rev J reports its own blind drill count and links both revisions" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => b is { "board": "T2-J", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-J", .. })
    is Some({ "from": "T2-I", "changes": Array(rows), .. }) else {
    fail("Missing I to J comparison")
  }
  guard @json.parse(@fs.read_file_to_string("public/t2-j/T2.json"))
    is { "bores": Array(bores), .. } else {
    fail("Missing drill data")
  }
  assert_true(
    rows.any(c => {
      c
      is {
        "key": "制造/盲孔数量",
        "before": 42,
        "after": Number(n, ..),
        "result": "better",
        ..
      } &&
      n == bores.length().to_double() &&
      n < 42
    }),
  )
  let report = @fs.read_file_to_string("public/review.html")
  for rev in ["i", "j"] {
    assert_true(
      report.contains("t2-" + rev + "/T2.review.zip") &&
      report.contains("source=t2-" + rev + "&amp;view=compare"),
    )
  }
}

///|
test "Rev K reports its own blind drill count and links both revisions" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => b is { "board": "T2-K", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-K", .. })
    is Some({ "from": "T2-J", "changes": Array(rows), .. }) else {
    fail("Missing J to K comparison")
  }
  guard @json.parse(@fs.read_file_to_string("public/t2-k/T2.json"))
    is { "bores": Array(bores), .. } else {
    fail("Missing drill data")
  }
  assert_true(
    rows.any(c => {
      c
      is {
        "key": "制造/盲孔数量",
        "before": 34,
        "after": Number(n, ..),
        "result": "better",
        ..
      } &&
      n == bores.length().to_double() &&
      n == 22
    }),
  )
  let report = @fs.read_file_to_string("public/review.html")
  for rev in ["j", "k"] {
    assert_true(
      report.contains("t2-" + rev + "/T2.review.zip") &&
      report.contains("source=t2-" + rev + "&amp;view=compare"),
    )
  }
}

///|
test "Rev L reports its own blind drill count and links both revisions" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => b is { "board": "T2-L", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-L", .. })
    is Some({ "from": "T2-K", "changes": Array(rows), .. }) else {
    fail("Missing K to L comparison")
  }
  guard @json.parse(@fs.read_file_to_string("public/t2-l/T2.json"))
    is { "bores": Array(bores), .. } else {
    fail("Missing drill data")
  }
  assert_true(
    rows.any(c => {
      c
      is {
        "key": "制造/盲孔数量",
        "before": 22,
        "after": Number(n, ..),
        "result": "better",
        ..
      } &&
      n == bores.length().to_double() &&
      n == 8
    }),
  )
  let report = @fs.read_file_to_string("public/review.html")
  for rev in ["k", "l"] {
    assert_true(
      report.contains("t2-" + rev + "/T2.review.zip") &&
      report.contains("source=t2-" + rev + "&amp;view=compare"),
    )
  }
}

///|
test "Rev M reports its own blind drill count and links both revisions" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => b is { "board": "T2-M", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-M", .. })
    is Some({ "from": "T2-L", "changes": Array(rows), .. }) else {
    fail("Missing L to M comparison")
  }
  guard @json.parse(@fs.read_file_to_string("public/t2-m/T2.json"))
    is { "bores": Array(bores), .. } else {
    fail("Missing drill data")
  }
  assert_true(
    rows.any(c => {
      c
      is {
        "key": "制造/盲孔数量",
        "before": 8,
        "after": Number(n, ..),
        "result": "better",
        ..
      } &&
      n == bores.length().to_double() &&
      n == 0
    }),
  )
  let report = @fs.read_file_to_string("public/review.html")
  for rev in ["l", "m"] {
    assert_true(
      report.contains("t2-" + rev + "/T2.review.zip") &&
      report.contains("source=t2-" + rev + "&amp;view=compare"),
    )
  }
}

///|
test "N remains on hold and compares zero blind holes with M" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => b is { "board": "T2-N", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-N", .. })
    is Some({ "from": "T2-M", "changes": Array(rows), .. }) else {
    fail("Missing M to N comparison")
  }
  // Comparisons contain only changes. Verify both absolute values and
  // guard against displaying unchanged spans as a new improvement.
  assert_false(rows.any(r => r is { "key": "制造/盲孔数量", .. }))
  assert_true(
    rows.any(r => {
      r
      is {
        "key": "制造/过孔数",
        "before": 1768,
        "after": 1761,
        "result": "better",
        ..
      }
    }),
  )
  for name in ["T2-M", "T2-N"] {
    guard boards
      .iter()
      .find_first(b => b is { "board": String(id), .. } && id == name)
      is Some({ "checks": Array(checks), .. }) else {
      fail("Missing board " + name)
    }
    assert_true(
      checks.any(c => {
        c is { "domain": "制造", "key": "盲孔数量", "value": 0, .. }
      }),
    )
    let path = "public/" + name.to_lower() + "/T2.json"
    assert_true(
      @json.parse(@fs.read_file_to_string(path)) is { "bores": [], .. },
    )
  }
  let html = @fs.read_file_to_string("public/review.html")
  for rev in ["m", "n"] {
    assert_true(html.contains("t2-" + rev + "/T2.review.zip"))
    assert_true(html.contains("source=t2-" + rev + "&amp;view=compare"))
  }
}

///|
test "Rev O review uses N, keeps drilling fixed and links the current review and BOM" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => b is { "board": "T2-O", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-O", .. })
    is Some({ "from": "T2-N", "changes": Array(rows), .. }) else {
    fail("Missing N to O comparison")
  }
  assert_false(
    rows.any(r => r is { "key": "制造/盲孔数量" | "制造/过孔数", .. }),
  )
  let html = @fs.read_file_to_string("public/review.html")
  for
    link in [
      "t2-o/T2.review.zip", "source=t2-o&amp;view=compare", "source=t2-o&amp;view=bom",
    ] {
    assert_true(html.contains(link), msg=link)
  }
}

///|
test "Rev P review uses O, keeps drilling fixed and links the current review and BOM" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => b is { "board": "T2-P", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-P", .. })
    is Some({ "from": "T2-O", "changes": Array(rows), .. }) else {
    fail("Missing O to P comparison")
  }
  assert_false(
    rows.any(r => r is { "key": "制造/盲孔数量" | "制造/过孔数", .. }),
  )
  let html = @fs.read_file_to_string("public/review.html")
  for
    link in [
      "t2-p/T2.review.zip", "source=t2-p&amp;view=compare", "source=t2-p&amp;view=bom",
    ] {
    assert_true(html.contains(link), msg=link)
  }
}

///|
test "Rev Q review uses P, keeps drilling fixed and links the current review and BOM" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => b is { "board": "T2-Q", "decision": "HOLD", .. }) &&
    changes.iter().find_first(v => v is { "to": "T2-Q", .. })
    is Some({ "from": "T2-P", "changes": Array(rows), .. }) else {
    fail("Missing P to Q comparison")
  }
  assert_false(
    rows.any(r => r is { "key": "制造/盲孔数量" | "制造/过孔数", .. }),
  )
  for
    metric in [
      "电源/J33 · 1 A 触点电流极差", "电源/J33 · 1 A 正向压降含触点",
      "电源/J33 · 1 A 铜损单独引起的峰值温升", "回流/R309 · 换层至最近地孔",
    ] {
    assert_true(
      rows.any(r => {
        r is { "key": String(k), "result": "better", .. } && k == metric
      }),
      msg=metric,
    )
  }
  let html = @fs.read_file_to_string("public/review.html")
  for
    link in [
      "t2-q/T2.review.zip", "source=t2-q&amp;view=compare", "source=t2-q&amp;view=bom",
    ] {
    assert_true(html.contains(link), msg=link)
  }
}

///|
test "R keeps all evidence holds visible while resolving BOM placeholders" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => {
      b
      is {
        "board": "T2-R",
        "blocked": 1,
        "unknown": 20,
        "decision": "HOLD",
        ..
      }
    }) &&
    changes.iter().find_first(v => v is { "to": "T2-R", .. })
    is Some({ "from": "T2-Q", "changes": Array(rows), .. }) else {
    fail("Missing R disposition")
  }
  for
    m in [
      "电源/J33 · 1 A 触点电流极差", "电源/J33 · 1 A 局部全回路压降仿真",
      "热/J33 壳体 · 1 A 局部温升仿真",
    ] {
    assert_true(
      rows.any(r => r is { "key": String(k), "result": "better", .. } && k == m),
      msg=m,
    )
  }
  for
    m in [
      "回流/J33 · 1 A 地针电流极差", "电源/J33 · 1 A B9 接触电阻加倍时的供电极差",
    ] {
    assert_true(
      rows.any(r => r is { "key": String(k), "result": "worse", .. } && k == m),
      msg=m,
    )
  }
  assert_true(
    rows.any(r => {
      r
      is {
        "key": "热/U215 · 高温高阻重载结温外推",
        "state": "review",
        "level": 4,
        ..
      }
    }),
  )
  let html = @fs.read_file_to_string("public/review.html")
  for
    link in [
      "t2-r/T2.review.zip", "source=t2-r&amp;view=compare", "source=t2-r&amp;view=bom",
    ] {
    assert_true(html.contains(link), msg=link)
  }
}

///|
test "S improves the switch and B9 while preserving the off-state reviews and unmeasured holds" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => {
      b is { "board": "T2-S", "unknown": 20, "decision": "HOLD", .. }
    }) &&
    changes.iter().find_first(v => v is { "to": "T2-S", .. })
    is Some({ "from": "T2-R", "changes": Array(rows), .. }) else {
    fail("Missing S disposition")
  }
  for
    key in [
      "电源/J33 · 1 A 局部全回路压降仿真", "回流/J33 · 1 A 地针电流极差",
      "电源/J33 · 1 A B9 接触电阻加倍时的供电极差", "热/J33 壳体 · 1 A 局部温升仿真",
      "热/U215 · 高温高阻重载结温外推",
    ] {
    assert_true(
      rows.any(r => {
        r is { "key": String(k), "result": "better", .. } && k == key
      }),
      msg=key,
    )
  }
  assert_true(
    rows.any(r => {
      r
      is {
        "key": "热/U215 · 高温高阻重载结温外推",
        "state": "pass",
        ..
      }
    }),
  )
  assert_eq(
    rows.filter(r => r is { "state": "review", "result": "new", .. }).length(),
    2,
  )
  let html = @fs.read_file_to_string("public/review.html")
  for
    link in [
      "t2-s/T2.review.zip", "source=t2-s&amp;view=compare", "source=t2-s&amp;view=bom",
    ] {
    assert_true(html.contains(link), msg=link)
  }
}

///|
test "T compares port capacitance and both heat margins without promoting simulation to evidence" {
  guard @json.parse(@fs.read_file_to_string("public/assessment.json"))
    is { "boards": Array(boards), "regression": Array(changes), .. } &&
    boards.any(b => {
      b is { "board": "T2-T", "unknown": 20, "decision": "HOLD", .. }
    }) &&
    changes.iter().find_first(v => v is { "to": "T2-T", .. })
    is Some({ "from": "T2-S", "changes": Array(rows), .. }) else {
    fail("Missing S to T report")
  }
  for
    key in [
      "电源/J33 · 1 A 局部全回路压降仿真", "电源/J33 · 1 A B9 接触电阻加倍时的供电极差",
      "电源/J33 · 若作双角色端口的未供电 VBUS 标称电容",
    ] {
    assert_true(
      rows.any(r => {
        r is { "key": String(k), "result": "better", .. } && k == key
      }),
      msg=key,
    )
  }
  assert_true(
    rows.any(r => {
      r
      is {
        "key": "热/U215 · 热阻上浮 20% 的高阻角点",
        "state": "review",
        ..
      }
    }),
  )
  assert_true(
    rows.any(r => {
      r
      is {
        "key": "热/J33 · 高阻角点壳温与 85 °C 保守筛查线",
        "state": "review",
        ..
      }
    }),
  )
  let html = @fs.read_file_to_string("public/review.html")
  for
    link in [
      "t2-t/T2.review.zip", "source=t2-t&amp;view=compare", "source=t2-t&amp;view=bom",
    ] {
    assert_true(html.contains(link), msg=link)
  }
}
