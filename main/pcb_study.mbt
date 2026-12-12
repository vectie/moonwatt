///|
#derive(Eq)
struct Study {
  start : String
  finish : String
  route : Json
  change : String
  target : String
  prediction : String
  experiment : Json
  resistance : String
  load : String
}

///|
fn Study::new() -> Study {
  {
    start: "",
    finish: "",
    route: @json.null,
    change: "segment",
    target: "",
    prediction: "",
    experiment: @json.null,
    resistance: "",
    load: "open",
  }
}

///|
fn Study::with_route(self : Study, route : Json) -> Study {
  let ends = pg(route, "endpoints")
  let next = {
    ..self,
    route,
    start: ps(ends, "start"),
    finish: ps(ends, "end"),
  }
  let kind = if !next.targets("segment").is_empty() { "segment" } else { "via" }
  next.select_change(kind)
}

///|
fn Study::targets(self : Study, kind : String) -> Array[(String, String)] {
  let seen : Map[String, Bool] = Map([])
  let choices = []
  for i, step in pa(pg(self.route, "steps")) {
    let r = pg(step, "region")
    let ev = pg(r, "evidence")
    let offset = ps(ev, "start_utf16")
    if ps(r, "kind") == kind && !seen.contains(offset) {
      seen[offset] = true
      choices.push(
        (
          offset,
          "Step \{i+1} · \{kind} · \{ps(r,"layer")} · L\{ps(ev,"line")}",
        ),
      )
    }
  }
  choices
}

///|
fn Study::select_change(s : Study, kind : String) -> Study {
  let target = if kind == "bridge" {
    "-1"
  } else {
    s.targets(kind).get(0).map(pair => pair.0).unwrap_or("")
  }
  { ..s, change: kind, target, prediction: "", experiment: @json.null, }
}

///|
fn Study::clear_route(s : Study) -> Study {
  {
    ..s,
    route: @json.null,
    experiment: @json.null,
    prediction: "",
    target: "",
  }
}

///|
fn PcbInspector::net_request(m : PcbInspector, context~ : Bool = false) -> Json {
  {
    "context": context,
    "command": "net",
    "retain_report": m.report != @json.null &&
    m.schematic != @json.null &&
    pcb_digest(m.catalog) == pcb_digest(m.report),
    "retain_drawing": m.copper_svg != "" || m.overview != "",
    "net": m.net,
    "layer": m.layer,
    "start": @string.parse_int(m.study.start) catch {
      _ => -1
    },
    "finish": @string.parse_int(m.study.finish) catch {
      _ => -1
    },
  }
}

///|
fn PcbInspector::copper_trial(m : PcbInspector) -> Json {
  {
    "kind": "copper",
    "scope": "pair",
    "net": m.net,
    "change": m.study.change,
    "offset": m.study.target,
    "prediction": m.study.prediction,
    "start": m.study.start,
    "finish": m.study.finish,
  }
}

///|
fn known_elf(hash : String) -> Bool {
  [
    "6251b1e04417970c50053541265ccbd2d7930807e1d9ccd6bdb5454cc1190fce", "88d1d355e00f98e0229e377a48d6b95bfea8fbecf3a297ea4e008cce1b5ca65d",
    "9e1283e3a40fc0da8ac686c36f97d6ff98a2ba0d95132225645a78d9c8ebd5fb",
  ].contains(hash)
}

///|
extern "js" fn pcb_encode(s : String) -> String =
  #| s=>encodeURIComponent(s)

///|
fn pcb_link(reference : String, pin : String) -> String {
  "/?inspect=pcb#land=\{pcb_encode(reference)}&pin=\{pcb_encode(pin)}"
}

///|
fn pcb_lab_link(m : Model) -> String {
  if m.board == "elf" && m.page == "explore" {
    for c in @lab.elf_components() {
      if c.id != m.hardware_id || c.id.has_prefix("CORE.") {
        continue
      }
      let pins = c.pins.filter(p => p.net != "" && p.net == m.hardware_net)
      return pcb_link(c.id, if pins is [p] { p.number } else { "" }) +
        lab_fragment(m)
    }
  }
  "/?inspect=pcb"
}

///|
fn pcb_lab_entry(reference : String, pin : String) -> PcbInspector {
  let m = pcb_initial()
  if reference.is_empty() {
    return m
  }
  for c in @lab.elf_components() {
    if c.id != reference || c.id.has_prefix("CORE.") {
      continue
    }
    let pins = c.pins.filter(p => p.number == pin && p.net != "")
    if pins is [p] && pin != "" {
      return {
        ..m,
        reference,
        net: p.net,
        lab_pin: pin,
        notice: "Lab selection · \{reference}:\{pin} on \{p.net}. Load the matching ELF source to verify this land.",
      }
    }
    return {
      ..m,
      reference,
      lab_pin: "*",
      notice: "Lab selection · \{reference}. Select an exact land after importing ELF.",
    }
  }
  m
}

///|
fn pcb_after_load(
  m : PcbInspector,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  if m.circuit.left == "R1" && m.circuit.right == "C1" {
    return { ..m, lab_pin: "", }.circuit_action("neighborhood", -1, emit)
  }
  if m.lab_pin == "" {
    return (m, @rabbita.none)
  }
  if !known_elf(pcb_digest(m.catalog)) {
    return (
      {
        ..m,
        lab_pin: "",
        notice: "Different design. Lab selection left unbound. Inspect the original source records manually.",
      },
      @rabbita.none,
    )
  }
  pcb_action(m, "component", emit)
}

///|
fn pcb_after_component(
  m : PcbInspector,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  if m.lab_pin == "" || m.lab_pin == "*" {
    return ({ ..m, lab_pin: "", }, @rabbita.none)
  }
  let part = pg(m.component, "result")
  let pins = pa(pg(part, "pads")).filter(p => ps(p, "number") == m.lab_pin)
  if known_elf(pcb_digest(m.catalog)) &&
    ps(part, "reference") == m.reference &&
    pg(part, "next_offset") == @json.null &&
    pins is [p] &&
    ps(p, "net") == m.net &&
    m.net == pcb_lab_entry(m.reference, m.lab_pin).net {
    return pcb_locate(
      m,
      [{ "offset": pg(pg(p, "evidence"), "start_utf16") }],
      -1,
      "",
      emit,
    )
  }
  (
    {
      ..m,
      lab_pin: "",
      notice: "Ambiguous or missing lab land. Choose the physical record in the component table.",
    },
    @rabbita.none,
  )
}

///|
fn pcb_resistor(study : Study, value : String) -> @lab.ElectricalResult? {
  let raw = if study.resistance.is_empty() { value } else { study.resistance }
  guard @lab.electrical_value(raw, "resistor") is Some(r) &&
    r > 0 &&
    r.is_finite() else {
    return None
  }
  let sources : Array[@lab.NetReading] = [{ net: "rail", volts: Some(3.3), }]
  if study.load == "low" || study.load == "removed-low" {
    sources.push({ net: "node", volts: Some(0.0), })
  }
  let parts : Array[@lab.ElectricalPart] = []
  if !study.load.has_prefix("removed") {
    parts.push({
      id: "pull-up",
      a: "rail",
      b: "node",
      kind: "resistor",
      value: r,
    })
  }
  Some(@lab.solve_electrical(parts, sources, [], 0.0))
}
