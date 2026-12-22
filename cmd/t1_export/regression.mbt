///|
fn check_map(a : SheetReview) -> Map[String, Finding] raise {
  let index = Map([])
  for c in a.checks {
    let id = c.domain + "/" + c.key
    guard !index.contains(id) else { fail("Duplicate check " + id) }
    index[id] = c
  }
  index
}

///|
fn delta(a : SheetReview, b : SheetReview) -> Json raise {
  let old = check_map(a)
  let current = check_map(b)
  let changes : Array[Json] = []
  for c in a.checks {
    let id = c.domain + "/" + c.key
    guard current.get(id) is Some(d) &&
      d.unit == c.unit &&
      d.rule == c.rule &&
      d.limit == c.limit &&
      d.level >= c.level else {
      changes.push({ "key": id, "result": "lost" })
      continue
    }
    if c.value is Some(x) && d.value is Some(y) && (x - y).abs() > 0.000001 {
      let status = if c.rule == "inventory" {
        "changed"
      } else if (c.rule == "floor" || c.rule == "max") == (y > x) {
        "better"
      } else {
        "worse"
      }
      changes.push({
        "key": id,
        "before": x,
        "after": y,
        "unit": c.unit,
        "result": status,
      })
    } else if c.value is Some(_) && d.value is None {
      changes.push({ "key": id, "result": "lost" })
    }
  }
  for c in b.checks {
    let id = c.domain + "/" + c.key
    if !old.contains(id) {
      changes.push({ "key": id, "result": "new", "state": c.state })
    }
  }
  { "from": a.board, "to": b.board, "changes": changes }
}

///|
fn assessment(
  library : String,
  elf : String,
  drc : String,
  out : String,
  extra : String?,
) -> Unit raise {
  let links = review_lessons(library)
  guard links is { "lessons": Array(lessons), "sha256": String(hash), .. } else {
    fail("Lessons missing")
  }
  let lessons = lessons.map(l => {
    guard l
      is { "check": String(s), "cue": Number(n, ..), "timing": String(t), .. } else {
      fail("Bad lesson")
    }
    let brief : Json = { "rule": s, "cue": n, "time": t }
    brief
  })
  let sheets = [assess_elf(review_elf(elf), drc)]
  let sources = [
    ("T1-U", "public/t1-u/T1-U."),
    ("T2", "public/t2/T2."),
    ("T2-B", "public/t2-b/T2."),
    ("T2-C", "public/t2-c/T2."),
  ]
  if extra is Some(dir) {
    sources.push(("T2-D", dir + "/T2."))
  }
  let comparisons : Array[Json] = []
  for i, (name, prefix) in sources {
    let sheet = assess_t(power_carrier(name, prefix), prefix)
    if i > 0 {
      comparisons.push(delta(sheets[i], sheet))
    }
    sheets.push(sheet)
  }
  let packets : Array[Json] = []
  for a in sheets {
    ignore(check_map(a))
    let unknown = a.checks.filter(c => c.state == "unknown").length()
    let blocked = a.checks.filter(c => c.state == "block").length()
    let risks = a.checks.filter(c => c.state == "review").length()
    guard a.checks.all(c => {
      c.lesson == "" ||
      lessons.any(l => l is { "rule": String(r), .. } && r == c.lesson)
    }) else {
      fail("Unbound rule")
    }
    packets.push({
      "board": a.board,
      "source": a.source,
      "checks": a.checks,
      "unknown": unknown,
      "blocked": blocked,
      "review": risks,
      "decision": if blocked > 0 || unknown > 0 || risks > 0 {
        "HOLD"
      } else {
        "REVIEW"
      },
    })
    println(
      "\{a.board} \{a.checks.length()} findings, \{blocked} blocked, \{unknown} unknown, \{risks} review",
    )
  }
  let layout : Array[Json] = []
  if extra is Some(dir) {
    guard @json.parse(@fs.read_file_to_string(dir + "/T2.compile.json"))
      is { "robust": { "profile": profile, .. }, .. } else {
      fail("No D recipe")
    }
    let (expected, analysis) = width_tradeoff(
      i_baseline("public/t2-c/T2."),
      @json.from_json(profile),
    )
    let actual = i_baseline(dir + "/T2.")
    guard actual.traces == expected.traces &&
      actual.parts == expected.parts &&
      expected.planes == actual.planes else {
      fail("D is not the selected layout")
    }
    layout.push(analysis)
  }
  let data : Json = {
    "contract": "moonwatt.assessment.v1",
    "transcript_sha256": hash,
    "lessons": lessons,
    "boards": packets,
    "regression": comparisons,
    "elf_drc_sha256": review_hash(drc),
    "layout": layout,
  }
  @fs.write_string_to_file(out, data.stringify(indent=2))
}
