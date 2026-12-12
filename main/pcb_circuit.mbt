///|
#derive(Eq)
struct CircuitStudy {
  left : String
  right : String
  expanded : Array[Int32]
  report : Json
  back : Array[(String, String)]
  drafts : Map[String, (Map[String, String], String)]
  parent : String
  probe : String
  settings : Map[String, String]
}

///|
fn CircuitStudy::new() -> CircuitStudy {
  {
    left: "",
    right: "",
    expanded: [],
    report: @json.null,
    back: [],
    drafts: Map([]),
    parent: "",
    probe: "",
    settings: Map([]),
  }
}

///|
fn CircuitStudy::change(
  c : CircuitStudy,
  left : String,
  right : String,
) -> CircuitStudy {
  { ..CircuitStudy::new(), left, right, back: c.back, drafts: c.stash(), }
}

///|
fn CircuitStudy::stash(
  c : CircuitStudy,
) -> Map[String, (Map[String, String], String)] {
  let drafts = c.drafts.copy()
  if c.probe != "" {
    drafts[c.probe] = (c.settings, c.parent)
  }
  drafts
}

///|
fn CircuitStudy::switch_probe(c : CircuitStudy, probe : String) -> CircuitStudy {
  let drafts = c.stash()
  let (settings, parent) = drafts
    .get(probe)
    .unwrap_or((Map([("node-mode", "copper")]), ""))
  let next = { ..c, probe, drafts, settings, parent, }
  // Returning to a saved draft is navigation. Only the explicit conversion
  // on the active legacy probe changes the model or creates a child.
  if probe == c.probe && settings.get("node-mode") != Some("copper") {
    next.set("node-mode", "copper")
  } else {
    next
  }
}

///|
fn CircuitStudy::columns(c : CircuitStudy) -> Array[Json] {
  pa(pg(pg(c.report, "result"), "columns"))
}

///|
fn CircuitStudy::neighbors(
  c : CircuitStudy,
  pin : Json,
  group : Json,
) -> Array[Json] {
  let key = ps(group, "shared")
  if key == "" {
    return pa(pg(group, "neighbors"))
  }
  let all = pg(pg(c.report, "result"), "members")
  pa(pg(all, key)).filter(p => ps(p, "offset") != ps(pin, "offset"))
}

///|
fn CircuitStudy::neighbor(c : CircuitStudy, id : Int32) -> String? {
  for column in c.columns() {
    for pin in pa(pg(column, "pins")) {
      for group in pa(pg(pin, "groups")) {
        for p in c.neighbors(pin, group) {
          if pn(p, "offset").to_int() == id {
            return Some(ps(p, "reference"))
          }
        }
      }
    }
  }
  None
}

///|
fn PcbInspector::circuit_request(m : PcbInspector) -> Json {
  let fields : Map[String, String] = Map([])
  for k, v in m.circuit.settings {
    if k == "node-mode" || k.has_prefix("node-expand-") {
      fields[k] = v
    }
  }
  {
    "command": "neighborhood",
    "probe": m.circuit.probe,
    "settings": fields,
    "digest": pcb_digest(m.catalog),
    "left": m.circuit.left.trim().to_owned(),
    "right": m.circuit.right.trim().to_owned(),
    "expanded": m.circuit.expanded,
  }
}

///|
fn PcbInspector::circuit_action(
  m : PcbInspector,
  action : String,
  index : Int32,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  guard m.loaded && !m.busy else { return (m, @rabbita.none) }
  let c = m.circuit
  let previous = c.back.copy()
  if action != "circuit-back" &&
    !c.columns().is_empty() &&
    action != "expand-net" &&
    action != "neighborhood" {
    previous.push((c.left, c.right))
  }
  let next = match action {
    "explore-component" =>
      c.change(ps(pg(m.component, "result"), "reference"), "")
    "open-chain" => c.change("R37", "R36")
    "open-divider" => c.change("R29", "R32")
    "compare-pullups" => c.change("R81", "R83")
    "circuit-back" => {
      guard previous.pop() is Some((l, r)) else { return (m, @rabbita.none) }
      c.change(l, r)
    }
    "expand-net" => { ..c, expanded: c.expanded + [index], }
    "branch-left" | "branch-right" => {
      guard c.neighbor(index) is Some(name) else { return (m, @rabbita.none) }
      if action == "branch-left" {
        c.change(name, c.right)
      } else {
        c.change(c.left, name)
      }
    }
    _ => c
  }
  let model = {
    ..m,
    tab: "circuit",
    busy: true,
    error: "",
    circuit: { ..next, back: previous, },
    notice: "Following each pad on its own copper island…",
  }
  (model, pcb_effect(model.circuit_request(), emit))
}

///|
fn PcbInspector::receive_circuit(
  m : PcbInspector,
  reply : Json,
) -> (PcbInspector, @rabbita.Cmd) {
  let report = pg(reply, "report")
  guard m.loaded &&
    m.circuit_request() == pg(reply, "request") &&
    pcb_digest(report) == pcb_digest(m.catalog) else {
    return (
      {
        ..m,
        busy: false,
        notice: "Circuit selection changed. Read the new selection.",
      },
      @rabbita.none,
    )
  }
  (
    {
      ..m,
      busy: false,
      circuit: { ..m.circuit, report, },
      notice: "Local circuit ready. Select a neighbor to follow its other pins.",
    },
    pcb_jump(if m.circuit.probe == "" { "local-circuit" } else { "node-study" }),
  )
}
