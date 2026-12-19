///|
/// Power selection is separate from the original desk. Never substitute ELF offsets
/// for the inspector's open file (the built-in example has just two nets).
#derive(Eq)
struct PowerStudy {
  bypass : String
  project : Bool
  scan : Bool
  choices : Map[String, String]
  scope : ScopeDesk?
  active : Bool
  rails : Array[Json]
  copper : Json
  rail : Json
  site : Json
  focus : String
  layer : String
  leg : String
  detail : Bool
  verified_only : Bool
}

///|
fn PowerStudy::new() -> PowerStudy {
  {
    bypass: "",
    project: false,
    scan: false,
    scope: None,
    choices: Map([]),
    active: false,
    rails: [],
    copper: @json.null,
    rail: @json.null,
    site: @json.null,
    focus: "",
    layer: "All",
    leg: "Loop",
    detail: false,
    verified_only: false,
  }
}

///|
let elf_power_hash = "88d1d355e00f98e0229e377a48d6b95bfea8fbecf3a297ea4e008cce1b5ca65d"

///|
fn PowerStudy::sites(s : PowerStudy) -> Array[Json] {
  pa(pg(s.rail, "sites"))
}

///|
fn PowerStudy::pad(s : PowerStudy, key : String) -> Json {
  pg(pg(s.copper, "pads"), key)
}

///|
fn PowerStudy::face(s : PowerStudy) -> String {
  if ps(s.pad(s.focus), "side") == "B.Cu" {
    "back"
  } else {
    "front"
  }
}

///|
fn PowerStudy::ends(s : PowerStudy, returning : Bool) -> (String, String) {
  if returning {
    (ps(s.site, "b"), s.loop_source(true))
  } else {
    (s.loop_source(false), ps(s.site, "a"))
  }
}

///|
fn PowerStudy::regions(s : PowerStudy, returning : Bool) -> Array[Json] {
  let (a, b) = s.ends(returning)
  let geometry = pg(s.copper, "geometry")
  pa(pg(pg(s.copper, "paths"), a + ">" + b)).filter_map(id => {
    guard id is Number(n, ..) else { return None }
    let piece = pg(geometry, n.to_int().to_string())
    if piece == @json.null {
      None
    } else {
      Some(piece)
    }
  })
}

///|
fn PowerStudy::select(s : PowerStudy, row : Json, site : Json) -> PowerStudy {
  {
    ..s,
    bypass: "",
    scan: false,
    rail: row,
    site,
    focus: ps(site, "a"),
    layer: "All",
    leg: "Loop",
    scope: s.scope.map(lab => { ..lab, open: false, }),
  }
}

///|
fn PowerStudy::choose(s : PowerStudy, key : String) -> PowerStudy {
  if key.has_prefix("loop/") {
    let id = key[5:].to_owned()
    if id == "" {
      return { ..s, bypass: "", focus: ps(s.site, "a"), }
    }
    for c in s.near_caps() {
      if ps(c, "cap") == id {
        return { ..s, bypass: id, focus: ps(c, "a"), }
      }
    }
    return s
  }
  match key {
    "projection" => return { ..s, project: !s.project, scan: false, }
    "rail-scan" =>
      return {
        ..s,
        project: true,
        scan: !s.scan,
        detail: false,
        layer: "All",
        leg: "Loop",
      }
    "detail" => return { ..s, detail: !s.detail, }
    "verified" => return { ..s, verified_only: !s.verified_only, }
    "Loop" | "Supply" | "Return" => return { ..s, leg: key, }
    "All" | "F.Cu" | "B.Cu" | "In1.Cu" | "In2.Cu" => return { ..s, layer: key, }
    _ => ()
  }
  for r in s.rails {
    if ps(r, "net") == key && pa(pg(r, "sites")).get(0) is Some(site) {
      return s.select(r, site)
    }
  }
  for site in s.sites() {
    if ps(site, "a") == key || power_site_id(site) == key {
      if site == s.site && s.bypass != "" {
        return { ..s, focus: ps(site, "a"), }
      }
      return s.select(s.rail, site)
    }
  }
  if s.pad(key) != @json.null {
    return { ..s, focus: key, }
  }
  s
}

///|
fn PowerStudy::locate(s : PowerStudy, key : String) -> PowerStudy? {
  if key == "" {
    return None
  }
  fn matches(label : String) -> Bool {
    label == key || label.has_prefix(key + ":")
  }
  for row in [s.rail] + s.rails {
    for site in pa(pg(row, "sites")) {
      let a = ps(site, "a")
      let b = ps(site, "b")
      if matches(a) || matches(b) {
        let chosen = s.select(row, site)
        return Some(if matches(a) { chosen } else { { ..chosen, focus: b, } })
      }
    }
    if matches(ps(row, "source")) && pa(pg(row, "sites")).get(0) is Some(site) {
      return Some({ ..s.select(row, site), focus: ps(row, "source"), })
    }
  }
  // A converter may be listed by its stage rather than an accessible pin.
  for row in s.rails {
    if ps(row, "stage").has_prefix(key + " ") {
      return Some(s.choose(ps(row, "net")))
    }
  }
  None
}

///|
fn PcbInspector::toggle_power(
  m : PcbInspector,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let d = m.desk
  let study = d.power
  if m.catalog_only() && study.rails.is_empty() {
    let start = catalog_power(d.family, Map([]))
    let chosen = start
      .locate(m.reference + ":" + d.pin)
      .unwrap_or_else(() => {
        if d.pin == "" {
          start.locate(m.reference).unwrap_or(start)
        } else {
          start
        }
      })
    return (
      {
        ..m,
        desk: {
          ..d,
          power: chosen,
          popup: "",
          collapsed: false,
          fit: d.fit + 1,
        },
      },
      @rabbita.none,
    )
  }
  if study.rails.is_empty() {
    return (
      { ..m, busy: true, error: "", desk: { ..d, popup: "", }, },
      pcb_effect({ "command": "elf-power" }, emit),
    )
  }
  (
    {
      ..m,
      desk: {
        ..d,
        power: { ..study, active: !study.active, },
        popup: "",
        collapsed: false,
        fit: d.fit + 1,
      },
    },
    @rabbita.none,
  )
}

///|
fn PcbInspector::receive_power(m : PcbInspector, packet : Json) -> PcbInspector {
  let rails = pa(pg(packet, "rails"))
  let copper = pg(packet, "copper")
  guard ps(copper, "sha256") == elf_power_hash &&
    !rails.is_empty() &&
    rails.all(r => !pa(pg(r, "sites")).is_empty()) else {
    return {
      ..m,
      busy: false,
      error: "ELF power file does not match the reviewed carrier. Reload and retry Power.",
    }
  }
  let start = { ..PowerStudy::new(), active: true, rails, copper, }.choose(
    "VCC12V_DCIN",
  )
  let study = start
    .locate(m.reference + ":" + m.desk.pin)
    .unwrap_or_else(() => {
      start.locate(m.reference).unwrap_or(start.choose("C9:2"))
    })
  // The default UART pin has no supply designation. Start at the buck input.
  let study = if m.reference == "P26" &&
    m.desk_choice() is Some(pin) &&
    !rails.any(r => ps(r, "net") == ps(pin, "net")) {
    start.choose("C9:2")
  } else {
    study
  }
  {
    ..m,
    busy: false,
    error: "",
    desk: {
      ..m.desk,
      power: study,
      collapsed: false,
      popup: "",
      fit: m.desk.fit + 1,
    },
  }
}

///|
fn PowerStudy::display(s : PowerStudy, m : PcbInspector) -> PcbInspector {
  let (id, pin) = match s.focus.split(":").to_array() {
    [id, pin] => (id.to_owned(), pin.to_owned())
    [id] if m.catalog_only() => (id.to_owned(), "")
    _ => return m
  }
  {
    ..m,
    reference: id,
    desk: {
      ..m.desk,
      pin,
      side: if m.desk.camera == "component" {
        s.face()
      } else {
        m.desk.side
      },
    },
  }
}

///|
/// Sum markings only. Ignore explicitly unpopulated shunts and never
/// substitute a DC-bias or frequency correction without part data.
fn power_cap_total(caps : Array[Json]) -> String {
  let mut total = 0.0
  for c in caps {
    if power_excluded(c) {
      continue
    }
    guard @lab.electrical_value(ps(c, "value"), "capacitor") is Some(f) else {
      return "unknown"
    }
    total += f
  }
  ((total * 1.0e9).round() / 1000).to_string()
}

///|
fn power_internal(row : Json) -> Bool {
  pg(row, "inferred_parent") == Json::boolean(true)
}

///|
fn PowerStudy::parent(s : PowerStudy, row : Json) -> String {
  if s.verified_only && power_internal(row) {
    ""
  } else {
    ps(row, "parent")
  }
}

///|
/// ELF marks DNP explicitly. A PRX star is unresolved population.
/// Both are omitted by default, for different reasons.
fn power_excluded(site : Json) -> Bool {
  pg(site, "dnp") == Json::boolean(true) ||
  pg(site, "starred") == Json::boolean(true)
}
