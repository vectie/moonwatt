///|
#derive(Eq)
struct Review {
  features : Json
  feature : String
  rows : Array[Json]
  search : Array[String]
  by_object : Map[String, Array[Int32]]
  rules : Array[(String, String)]
  rule : String
  query : String
  page : Int32
  research : Json
  inventory : String
  part_page : Int32
  part_terms : Array[String]
}

///|
fn Review::new(report : Json) -> Review {
  let rows = pa(pg(pg(report, "drc"), "violations"))
  let by_object : Map[String, Array[Int32]] = Map([])
  let counts : Map[String, Int32] = Map([])
  let search = []
  for index, row in rows {
    let key = pcb_rule(row)
    counts[key] = counts.get(key).unwrap_or(0) + 1
    search.push(row.stringify().to_lower())
    for item in pa(pg(row, "items")) {
      let id = ps(item, "uuid")
      if !id.is_empty() {
        by_object.get_or_init(id, () => []).push(index)
      }
    }
  }
  let rules = [
    ("errors", "All errors"),
    ("all", "All findings · \{rows.length()}"),
  ]
  for key, count in counts {
    rules.push((key, "\{key} · \{count}"))
  }
  let parts = pa(pg(pg(report, "assembly"), "parts"))
  {
    rows,
    features: @json.null,
    feature: "",
    by_object,
    rules,
    search,
    rule: "errors",
    query: "",
    page: 0,
    research: @investigation.research_groups(parts),
    inventory: "all",
    part_page: 0,
    part_terms: parts.map(p => p.stringify().to_lower()),
  }
}

///|
fn pcb_rule(row : Json) -> String {
  ps(row, "severity") + " / " + ps(row, "type")
}

///|
fn Review::matches(self : Review) -> Array[Int32] {
  let q = self.query.to_lower()
  let indices = []
  let members = self.feature_rows()
  for i, row in self.rows {
    if self.feature != "" && !members.contains(i) {
      continue
    }
    if (
        self.rule == "all" ||
        (self.rule == "errors" && ps(row, "severity") == "error") ||
        self.rule == pcb_rule(row)
      ) &&
      self.search[i].contains(q) {
      indices.push(i)
    }
  }
  indices
}

///|
fn pcb_digest(value : Json) -> String {
  ps(pg(value, "source"), "sha256")
}

///|
fn PcbInspector::matched(self : PcbInspector) -> Bool {
  self.loaded &&
  !pcb_digest(self.catalog).is_empty() &&
  pcb_digest(self.catalog) == pcb_digest(self.fabrication)
}

///|
fn PcbInspector::objects(self : PcbInspector) -> Array[Json] {
  pa(pg(pg(self.focus, "result"), "objects"))
}

///|
fn PcbInspector::related(self : PcbInspector) -> Array[Int32] {
  let result = []
  if self.matched() {
    for obj in self.objects() {
      if pg(obj, "unique_uuid") == Json::boolean(true) &&
        self.review.by_object.get(ps(obj, "uuid")) is Some(ids) {
        for id in ids {
          if !result.contains(id) {
            result.push(id)
          }
        }
      }
    }
  }
  result
}

///|
fn pcb_locate(
  model : PcbInspector,
  items : Array[Json],
  finding : Int32,
  layer : String,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  if model.busy || !model.loaded || (finding >= 0 && !model.matched()) {
    return (model, @rabbita.none)
  }
  let req : Json = {
    "command": "locate",
    "items": if finding >= 0 {
      Json::array(
        items.map(item => {
          "uuid": ps(item, "uuid"),
          "description": ps(item, "description"),
          "pos": pg(item, "pos"),
        }),
      )
    } else {
      Json::array(items)
    },
    "digest": pcb_digest(model.catalog),
    "finding": finding,
    "layer": layer,
  }
  (
    {
      ..model,
      busy: true,
      error: "",
      notice: "Resolving exact source objects…",
    },
    pcb_effect(req, emit),
  )
}

///|
fn pcb_located(
  model : PcbInspector,
  reply : Json,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let focus = pg(reply, "selection")
  if !model.loaded || pcb_digest(focus) != pcb_digest(model.catalog) {
    return (
      { ..model, busy: false, error: "Source changed. Select again.", },
      @rabbita.none,
    )
  }
  let component = pg(reply, "component")
  let result = pg(component, "result")
  let next = {
    ..model,
    study: if ps(pg(model.component, "result"), "reference") ==
      ps(result, "reference") {
      model.study
    } else {
      { ..model.study, resistance: "", load: "open", }
    },
    focus,
    component,
    raw_panel: "",
    journal: { ..model.journal, note: "", alternative: "", },
    tab: "copper",
    busy: false,
    error: "",
    excerpt: "",
    pick_layer: ps(reply, "layer"),
    finding: pn(reply, "finding").to_int(),
    notice: "Select a source line to inspect the original declaration.",
  }
  let related = next.related()
  let first = next.objects().get(0).unwrap_or(@json.null)
  let net = ps(first, "net")
  // The restored path can belong to the second item in a paired finding.
  let selected = if !model.follow_after_pick && net != "" && net != model.net {
    pcb_field(next, "net", net)
  } else {
    next
  }
  let finding = if next.finding >= 0 {
    next.finding
  } else if related.contains(model.finding) {
    model.finding
  } else {
    related.get(0).unwrap_or(-1)
  }
  let chosen = {
    ..selected,
    follow_after_pick: false,
    finding,
    reference: ps(result, "reference"),
    lab_pin: "",
  }
  if model.follow_after_pick && model.net != "" {
    return pcb_action(chosen, "analyze", emit)
  }
  if model.lab_pin != "" &&
    ps(first, "pin") == model.lab_pin &&
    ps(first, "net") == model.net {
    return pcb_action(
      pcb_field(chosen, "start", ps(pg(first, "evidence"), "start_utf16")),
      "analyze",
      emit,
    )
  }
  (chosen, pcb_jump("pcb-focus"))
}

///|
fn pcb_jump(id : String) -> @rabbita.Cmd {
  @commands.custom_cmd(_ => pcb_scroll_to(id))
}

///|
extern "js" fn pcb_scroll_to(id : String) -> Unit =
  #| id => { if(typeof window==="undefined")return;requestAnimationFrame(()=>requestAnimationFrame(()=>{const el=document.getElementById(id); if(el){el.focus({preventScroll:true});if(window.pcbReturnRow?.id===id) window.scrollBy(0,el.getBoundingClientRect().top-window.pcbReturnRow.top);else el.scrollIntoView({block:"center"})}})) }
