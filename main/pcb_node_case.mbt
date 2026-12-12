///|
/// Restore settings only. Resolve columns and pad identities from a fresh
/// worker report before computing or displaying any saved model.
fn CircuitStudy::restore(view : Json) -> CircuitStudy? {
  guard view
    is {
      "left": String(left),
      "right": String(right),
      "expanded": Array(items),
      "probe": String(probe),
      "settings": Object(fields),
      ..
    } &&
    left.trim() != "" else {
    return None
  }
  let expanded = []
  for item in items {
    guard item is Number(n, ..) && n >= 0 && n.to_int().to_double() == n else {
      return None
    }
    expanded.push(n.to_int())
  }
  let settings : Map[String, String] = Map([])
  for key, value in fields {
    guard key.has_prefix("node-") && value is String(raw) else { return None }
    settings[key] = raw
  }
  Some({ ..CircuitStudy::new(), left, right, expanded, probe, settings, })
}

///|
fn PcbInspector::reopen_circuit(
  m : PcbInspector,
  view : Json,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  guard !m.busy && m.can_replay() && CircuitStudy::restore(view) is Some(c) else {
    return (
      {
        ..m,
        error: "Open the matching design and check the saved circuit settings.",
      },
      @rabbita.none,
    )
  }
  let c = m.with_origin({ ..c, drafts: m.circuit.stash(), })
  { ..m, circuit: c, }.circuit_action("neighborhood", -1, emit)
}

///|
fn PcbInspector::keep_node(m : PcbInspector) -> PcbInspector {
  guard m.loaded &&
    !m.busy &&
    pcb_digest(m.catalog) == pcb_digest(m.circuit.report) &&
    m.circuit.node_record() is Some(e) &&
    ps(pg(e, "after"), "state") != "invalid" else {
    return m
  }
  {
    ..m,
    journal: m.journal.remember(e),
    notice: "Model and explanation kept. Export under Compare & reopen to save this case.",
  }
}

///|
fn node_summary(item : Json) -> String {
  let view = pg(pg(item, "trial"), "view")
  let fields = pg(view, "settings")
  let after = pg(item, "after")
  let pieces = [
    ps(pg(item, "before"), "reading") + " → " + ps(after, "reading"),
  ]
  if ps(fields, "node-drive") != "" {
    pieces.push("Probe fixed at " + ps(fields, "node-drive") + " V")
  }
  let nodes = pa(pg(after, "nodes"))
  if !nodes.is_empty() {
    pieces.push(
      "Islands · " +
      nodes.map(n => ps(n, "net") + " #" + ps(n, "id")).join(", "),
    )
  }
  if pg(after, "rc") is { "dt": Number(dt, ..), "window": Number(w, ..), .. } {
    pieces.push("RC · \{w}τ · Δt \{time_label(dt)}")
  }
  for r in pa(pg(after, "rows")) {
    let land = pg(r, "land")
    let name = ps(land, "reference")
    if pg(r, "removed") == Json::boolean(true) {
      pieces.push(name + " removed")
    } else {
      if ps(r, "value") != "" {
        pieces.push(name + " = " + ps(r, "value"))
      }
      if pg(fields, "node-volts-" + ps(land, "offset")) != @json.null {
        pieces.push(
          name +
          " far pad " +
          (if ps(r, "boundary") == "" {
            "open"
          } else {
            ps(r, "boundary") + " V"
          }),
        )
      }
    }
  }
  if ps(fields, "node-prediction") != "" {
    pieces.push("Prediction · " + ps(fields, "node-prediction"))
  }
  if ps(fields, "node-explanation") != "" {
    pieces.push("Explanation · " + ps(fields, "node-explanation"))
  }
  let observation = pg(item, "observation")
  if observation != @json.null {
    pieces.push(
      "Manual DC · " +
      ps(observation, "state") +
      " · " +
      ps(observation, "message"),
    )
  }
  pieces.join(" · ")
}
