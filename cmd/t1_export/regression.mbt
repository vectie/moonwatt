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
fn comparison_kind(c : Finding, d : Finding) -> String? {
  guard c.value is Some(x) else {
    return if d.value is Some(_) { Some("available") } else { None }
  }
  guard d.value is Some(y) else { return Some("lost") }
  if c.unit != d.unit || c.rule != d.rule || c.limit != d.limit {
    return Some("incompatible")
  }
  if d.level < c.level {
    return Some("downgraded")
  }
  // Apply the report resolution only to changes inside one status band.
  // A real crossing always takes precedence over display precision.
  if (x - y).abs() < 0.0001 && c.state == d.state {
    return if d.level > c.level { Some("upgraded") } else { None }
  }
  if c.rule == "inventory" {
    Some("changed")
  } else if (c.rule == "floor" || c.rule == "max") == (y > x) {
    Some("better")
  } else {
    Some("worse")
  }
}

///|
fn reading(value : Double?) -> Json {
  match value {
    Some(x) => @json.to_json(x)
    None => @json.null
  }
}

///|
fn delta(a : SheetReview, b : SheetReview) -> Json raise {
  let old = check_map(a)
  let current = check_map(b)
  let changes : Array[Json] = []
  for c in a.checks {
    let id = c.domain + "/" + c.key
    guard current.get(id) is Some(d) else {
      changes.push({
        "key": id,
        "before": reading(c.value),
        "before_unit": c.unit,
        "before_level": c.level,
        "before_state": c.state,
        "result": if c.value is None {
          "removed"
        } else {
          "lost"
        },
      })
      continue
    }
    if comparison_kind(c, d) is Some(status) {
      changes.push({
        "key": id,
        "before": reading(c.value),
        "after": reading(d.value),
        "before_unit": c.unit,
        "unit": d.unit,
        "before_rule": c.rule,
        "rule": d.rule,
        "before_limit": reading(c.limit),
        "limit": reading(d.limit),
        "before_state": c.state,
        "state": d.state,
        "before_level": c.level,
        "level": d.level,
        "result": status,
      })
    }
  }
  for c in b.checks {
    let id = c.domain + "/" + c.key
    if !old.contains(id) {
      changes.push({
        "key": id,
        "result": "new",
        "state": c.state,
        "after": reading(c.value),
        "unit": c.unit,
        "level": c.level,
      })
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
    let ep = "public/t2-e/T2."
    if @fs.path_exists(ep + "compile.json") {
      guard @json.parse(@fs.read_file_to_string(ep + "compile.json"))
        is {
          "board": "T2-E",
          "joint": {
            "source": String(hash),
            "copper": String(copper),
            "rules": rules,
            ..
          },
          ..
        } &&
        hash == review_hash(dir + "/T2.json") &&
        copper == review_hash(dir + "/T2.copper.json") &&
        @json.to_json(e_rules()) == rules else {
        fail("Stale Rev E evidence")
      }
      sources.push(("T2-E", ep))
      let fp = "public/t2-f/T2."
      if @fs.path_exists(fp + "compile.json") {
        guard @json.parse(@fs.read_file_to_string(fp + "compile.json"))
          is {
            "board": "T2-F",
            "joint": {
              "source": String(digest),
              "copper": String(fill),
              "rules": policy,
              ..
            },
            ..
          } &&
          digest == review_hash(ep + "json") &&
          fill == review_hash(ep + "copper.json") &&
          @json.to_json(e_rules()) == policy else {
          fail("Stale Rev F evidence")
        }
        sources.push(("T2-F", fp))
        let gp = "public/t2-g/T2."
        if @fs.path_exists(gp + "compile.json") {
          guard @json.parse(@fs.read_file_to_string(gp + "compile.json"))
            is {
              "board": "T2-G",
              "joint": {
                "source": String(digest),
                "copper": String(fill),
                "rules": rules,
                ..
              },
              ..
            } &&
            digest == review_hash(fp + "json") &&
            fill == review_hash(fp + "copper.json") &&
            @json.to_json(e_rules()) == rules else {
            fail("Stale Rev G evidence")
          }
          sources.push(("T2-G", gp))
          let hp = "public/t2-h/T2."
          if @fs.path_exists(hp + "compile.json") {
            guard @json.parse(@fs.read_file_to_string(hp + "compile.json"))
              is {
                "board": "T2-H",
                "joint": {
                  "source": String(parent),
                  "copper": String(cu),
                  "rules": checks,
                  ..
                },
                ..
              } &&
              parent == review_hash(gp + "json") &&
              cu == review_hash(gp + "copper.json") &&
              checks == @json.to_json(e_rules()) else {
              fail("Stale Rev H evidence")
            }
            sources.push(("T2-H", hp))
            let ip = "public/t2-i/T2."
            if @fs.path_exists(ip + "compile.json") {
              guard @json.parse(@fs.read_file_to_string(ip + "compile.json"))
                is {
                  "board": "T2-I",
                  "joint": {
                    "source": String(h_source),
                    "copper": String(h_copper),
                    "rules": i_checks,
                    ..
                  },
                  ..
                } &&
                h_source == review_hash(hp + "json") &&
                h_copper == review_hash(hp + "copper.json") &&
                i_checks == @json.to_json(e_rules()) else {
                fail("Stale Rev I evidence")
              }
              sources.push(("T2-I", ip))
              let jp = "public/t2-j/T2."
              if @fs.path_exists(jp + "compile.json") {
                guard @json.parse(@fs.read_file_to_string(jp + "compile.json"))
                  is {
                    "board": "T2-J",
                    "joint": {
                      "source": String(parent),
                      "copper": String(cu),
                      "rules": checks,
                      ..
                    },
                    ..
                  } &&
                  parent == review_hash(ip + "json") &&
                  cu == review_hash(ip + "copper.json") &&
                  checks == @json.to_json(e_rules()) else {
                  fail("Stale Rev J evidence")
                }
                sources.push(("T2-J", jp))
                let kp = "public/t2-k/T2."
                if @fs.path_exists(kp + "compile.json") {
                  guard @json.parse(
                      @fs.read_file_to_string(kp + "compile.json"),
                    )
                    is {
                      "board": "T2-K",
                      "joint": {
                        "source": String(parent_j),
                        "copper": String(copper_j),
                        "rules": k_rules,
                        ..
                      },
                      ..
                    } &&
                    parent_j == review_hash(jp + "json") &&
                    copper_j == review_hash(jp + "copper.json") &&
                    k_rules == @json.to_json(e_rules()) else {
                    fail("Stale Rev K evidence")
                  }
                  sources.push(("T2-K", kp))
                  let lp = "public/t2-l/T2."
                  if @fs.path_exists(lp + "compile.json") {
                    guard @json.parse(
                        @fs.read_file_to_string(lp + "compile.json"),
                      )
                      is {
                        "board": "T2-L",
                        "joint": {
                          "source": String(parent_k),
                          "copper": String(copper_k),
                          "rules": l_rules,
                          ..
                        },
                        ..
                      } &&
                      parent_k == review_hash(kp + "json") &&
                      copper_k == review_hash(kp + "copper.json") &&
                      l_rules == @json.to_json(e_rules()) else {
                      fail("Stale Rev L evidence")
                    }
                    sources.push(("T2-L", lp))
                    let mp = "public/t2-m/T2."
                    if @fs.path_exists(mp + "compile.json") {
                      guard @json.parse(
                          @fs.read_file_to_string(mp + "compile.json"),
                        )
                        is {
                          "board": "T2-M",
                          "joint": {
                            "source": String(parent_l),
                            "copper": String(copper_l),
                            "rules": m_rules,
                            "profile": { "parent": "T2-L", .. },
                            ..
                          },
                          ..
                        } &&
                        parent_l == review_hash(lp + "json") &&
                        copper_l == review_hash(lp + "copper.json") &&
                        m_rules == @json.to_json(e_rules()) else {
                        fail("Stale Rev M evidence")
                      }
                      sources.push(("T2-M", mp))
                      let np = "public/t2-n/T2."
                      if @fs.path_exists(np + "compile.json") {
                        guard @json.parse(
                            @fs.read_file_to_string(np + "compile.json"),
                          )
                          is {
                            "board": "T2-N",
                            "joint": {
                              "source": String(parent_m),
                              "copper": String(copper_m),
                              "rules": n_rules,
                              "profile": { "parent": "T2-M", .. },
                              "corridor": _,
                              ..
                            },
                            ..
                          } &&
                          parent_m == review_hash(mp + "json") &&
                          copper_m == review_hash(mp + "copper.json") &&
                          n_rules == @json.to_json(e_rules()) else {
                          fail("Stale Rev N evidence")
                        }
                        sources.push(("T2-N", np))
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  let comparisons : Array[Json] = []
  guard @json.parse(@fs.read_file_to_string("public/t2/T2.compile.json"))
    is { "spec": raw_spec, .. } else {
    fail("Missing common T2 measurement scope")
  }
  let spec : @compiler.Spec = @json.from_json(raw_spec)
  let mut contacts = []
  for i, (name, prefix) in sources {
    let (sheet, pins) = assess_t(power_carrier(name, prefix), prefix, spec)
    if name == "T2-D" {
      contacts = pins
    }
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
  let mut assembly = @json.null
  if extra is Some(dir) {
    guard @json.parse(@fs.read_file_to_string(dir + "/T2.compile.json"))
      is {
        "winner": String(winner),
        "robust": { "profile": profile, "parent": parent, "search": search, .. },
        ..
      } &&
      search is { "source": String(digest), "copper": String(copper), .. } &&
      digest == review_hash("public/t2-c/T2.json") &&
      copper == review_hash("public/t2-c/T2.copper.json") &&
      @json.parse(@fs.read_file_to_string("public/t2-c/T2.compile.json"))
      is { "compiled": stats, .. } &&
      parent == stats &&
      robust_bank(search, @json.from_json(profile)) == winner else {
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
    assembly = assembly_summary(actual.parts)
    layout.push(analysis)
  }
  let wolong = @json.parse(@fs.read_file_to_string("knowledge/wolong.json"))
  wl_validate(wolong, packets)
  let data : Json = {
    "contract": "moonwatt.assessment.v1",
    "wolong": wolong,
    "transcript_sha256": hash,
    "lessons": lessons,
    "boards": packets,
    "regression": comparisons,
    "elf_drc_sha256": review_hash(drc),
    "layout": layout,
    "t2_d_assembly": assembly,
    "t2_d_contacts": contacts,
  }
  @fs.write_string_to_file(out, data.stringify(indent=2))
}
