///|
fn SheetReview::population(a : SheetReview, parts : Array[@t1.Part]) -> Unit {
  let r = @compiler.assembly_review(parts)
  a.add(
    "供应链",
    "装配计划中标为 TBD",
    r.fitted_tbd.to_double(),
    "处",
    2,
    rule="gate",
    limit=0,
  )
  a.add("供应链", "不装配的 TBD", r.dnp_tbd.to_double(), "处", 2)
  a.add(
    "供应链",
    "HOLD 中仅有阻容规格",
    r.hold_specs.to_double(),
    "处",
    2,
  )
  a.add(
    "供应链",
    "补充选型候选",
    r.offers.length().to_double(),
    "处",
    2,
  )
  a.add(
    "供应链",
    "审查范围内无候选",
    r.missing.length().to_double(),
    "处",
    2,
    rule="screen",
    limit=0,
  )
  a.add(
    "机械",
    "候选电容超高度预留",
    r.offers.values().filter(o => o.action == "Height").count().to_double(),
    "处",
    2,
    rule="screen",
    limit=0,
  )
  a.add(
    "装配",
    "容值与原电阻焊盘需对照",
    r.offers.values().filter(o => o.action == "Land").count().to_double(),
    "处",
    2,
    rule="screen",
    limit=0,
  )
  let path = "U23 → LM1 → J6 装配开路"
  match r.rf {
    "Open" => a.add("电气", path, 1, "条", 2, rule="gate", limit=0)
    "Populated" => a.add("电气", path, 0, "条", 2, rule="gate", limit=0)
    _ => a.missing("电气", path)
  }
  a.missing("信号", "射频匹配、阻抗与天线实测")
}

///|
fn source_groups(r : @compiler.AssemblyReview) -> Map[String, Array[String]] {
  let groups = Map([])
  for id, p in r.offers {
    groups.get_or_init(p.offer.mpn, () => []).push(id)
  }
  groups
}

///|
fn assembly_summary(parts : Array[@t1.Part]) -> Json {
  let r = @compiler.assembly_review(parts)
  let groups = source_groups(r)
  let candidates : Array[Json] = []
  for mpn, ids in groups {
    let p = r.offers[ids[0]]
    candidates.push({
      "mpn": mpn,
      "value": p.value,
      "size": p.package_name,
      "rating": p.offer.rating,
      "source": p.offer.url,
      "refs": ids,
    })
  }
  {
    "rf": r.rf,
    "dividers": r.pairs,
    "fitted_tbd": r.fitted_tbd,
    "dnp_tbd": r.dnp_tbd,
    "hold_specs": r.hold_specs,
    "proposed": r.offers.length(),
    "groups": candidates,
    "missing": r.missing,
    "exceptions": r.offers.values().filter(o => o.action != "Review").collect(),
  }
}

///|
fn sourcing_csv(parts : Array[@t1.Part]) -> (String, String) {
  let r = @compiler.assembly_review(parts)
  let detail = StringBuilder()
  detail.write_string(
    row([
      "Ref", "Source fit", "Original value", "Original MPN or alias", "Land", "Height budget mm",
      "Nets", "Candidate only", "Proposed value", "Package", "Rating", "Review",
      "Source",
    ]),
  )
  for p in parts {
    let columns = [
      p.id,
      p.fit,
      p.value,
      p.mpn,
      p.footprint,
      mm(p.height),
      p.pads.map(a => a.net).filter(n => n != "").join(" "),
    ]
    if r.offers.get(p.id) is Some(o) {
      columns.append([
        o.offer.mpn,
        o.value,
        o.package_name,
        o.offer.rating,
        o.action,
        o.offer.url,
      ])
    } else {
      let note = r.action(p.id, p.fit)
      columns.append(["", "", "", "", note, ""])
    }
    detail.write_string(row(columns))
  }
  let grouped = StringBuilder()
  grouped.write_string(
    row([
      "Candidate only - HOLD", "Sites", "References", "Value", "Package", "Rating",
      "Check by reference", "Source",
    ]),
  )
  for mpn, ids in source_groups(r) {
    let p = r.offers[ids[0]]
    grouped.write_string(
      row([
        mpn,
        ids.length().to_string(),
        ids.join(" "),
        p.value,
        p.package_name,
        p.offer.rating,
        ids.map(id => id + "=" + r.offers[id].action).join(" "),
        p.offer.url,
      ]),
    )
  }
  (detail.to_string(), grouped.to_string())
}

///|
fn write_sourcing(source : String, dir : String) -> Unit raise {
  let g = i_baseline(source + "/T2.")
  if @fs.path_exists(source + "/T2.compile.json") &&
    @json.parse(@fs.read_file_to_string(source + "/T2.compile.json"))
    is { "board": String(name), .. } &&
    ["T2-R", "T2-S", "T2-T"].contains(name) {
    rr_ledgers(g.parts, dir, switching=name == "T2-S", dual=name == "T2-T")
  }
  let (detail, grouped) = sourcing_csv(g.parts)
  @fs.write_string_to_file(dir + "/T2.sourcing.csv", detail)
  @fs.write_string_to_file(dir + "/T2.candidates.csv", grouped)
  let plan = assembly_summary(g.parts)
  guard plan
    is {
      "groups": Array(groups),
      "missing": Array(missing),
      "proposed": Number(n, ..),
      ..
    } else {
    fail("Missing sourcing summary")
  }
  println(
    "Carrier sourcing · \{n} sites, \{groups.length()} candidates, unresolved \{missing.length()}",
  )
}
