///|
fn CircuitStudy::pin(c : CircuitStudy) -> Json? {
  for col in c.columns() {
    for pin in pa(pg(col, "pins")) {
      if c.probe == ps(pin, "offset") {
        return Some(pin)
      }
    }
  }
  None
}

///|
fn CircuitStudy::set(
  c : CircuitStudy,
  key : String,
  value : String,
) -> CircuitStudy {
  if c.settings.get(key) == Some(value) {
    return c
  }
  let settings = c.settings.copy()
  if settings.contains("node-observe-match") &&
    !["node-explanation", "node-prediction", "node-observe-match"].contains(key) &&
    settings.get(key) != Some(value) {
    settings["node-observe-match"] = ""
  }
  settings[key] = value
  c.edited(settings)
}

///|
/// All edit paths, including reset and clearing an observation, preserve
/// lineage without changing the historical settings in a stored draft.
fn CircuitStudy::edited(
  c : CircuitStudy,
  settings : Map[String, String],
) -> CircuitStudy {
  let origin = if c.parent != "" {
    c.parent
  } else {
    c.settings.get("node-parent").unwrap_or("")
  }
  if origin != "" {
    settings["node-parent"] = origin
  }
  { ..c, settings, parent: "", }
}

///|
fn suggested_boundary(name : String) -> String {
  match name {
    "GND" => "0"
    "VCC_3V3" => "3.3"
    _ => ""
  }
}

///|
fn node_voltage(value : Double?) -> String {
  match value {
    None => "Floating"
    Some(v) => "\{(v*1000000).round()/1000000} V"
  }
}

///|
/// Historical island-dc/1 experiments intentionally treat terminals independently.
fn independent_scope(pin : Json, others : Array[Json]) -> Json {
  let lands = [pg(pin, "land")] + others
  let members : Map[String, Bool] = Map([])
  for land in lands {
    members[ps(land, "offset")] = true
  }
  let links : Array[Json] = []
  let omitted : Array[Json] = []
  for land in lands {
    let same = members.contains(ps(pg(land, "far"), "offset"))
    if ps(land, "kind") == "" || same {
      omitted.push({
        "land": land,
        "reason": if same {
          "Both pads on this island"
        } else {
          "No device model"
        },
      })
    } else {
      links.push({
        "land": land,
        "from": "probe",
        "to": "terminal-" + ps(land, "offset"),
      })
    }
  }
  { "root": "probe", "links": links, "omitted": omitted }
}

///|
fn voltage_input(s : String) -> Double? {
  let v = @string.parse_double(s.trim().to_owned()) catch { _ => return None }
  if v.is_finite() && v.abs() <= 1000 {
    Some(v)
  } else {
    None
  }
}

///|
/// Use the same value reader, solver and branch edits for both versions.
/// Only observed land membership may give two terminals a common identity.
fn node_solve(
  pin : Json,
  settings : Map[String, String],
  physical~ : Json = @json.null,
) -> Json {
  let status = ps(pin, "status")
  guard pg(pin, "groups") is [group] &&
    ["connected", "disconnected"].contains(status) else {
    return { "state": "unresolved", "reading": "Check copper · " + status }
  }
  let bound = physical != @json.null
  let scope = if bound {
    physical
  } else {
    independent_scope(pin, pa(pg(group, "neighbors")))
  }
  let root = ps(scope, "root")
  if root == "" {
    return {
      "state": "unresolved",
      "reading": "Ambiguous copper · check the selected land",
    }
  }
  let nodes = pa(pg(scope, "nodes"))
  let links = pa(pg(scope, "links"))
  let destinations : Map[String, Int32] = Map([])
  let expanded : Map[String, Bool] = Map([])
  for n in nodes {
    expanded[ps(n, "id")] = true
  }
  for link in links {
    let id = ps(link, "to")
    destinations[id] = destinations.get(id).unwrap_or(0) + 1
  }
  fn name(id : String) -> String {
    if id == root {
      "probe"
    } else {
      id
    }
  }
  let parts : Array[@lab.ElectricalPart] = []
  let bounds : Array[@lab.NetReading] = []
  let rows : Array[Json] = []
  let omitted = pa(pg(scope, "omitted"))
  let mut incomplete = false
  let mut invalid = false
  let drives : Map[String, String] = Map([])
  let conflicts : Array[String] = []
  fn drive(node : String, b : String, pad : String) -> Unit {
    if voltage_input(b) is Some(v) {
      if @lab.net_voltage(bounds, node) is Some(old) {
        if (old - v).abs() <= 1.0e-9 {
          return
        }
        conflicts.push(
          drives[node] +
          " and " +
          pad +
          " share copper. Clear one drive or use the same voltage.",
        )
      }
      drives[node] = pad
      bounds.push({ net: node, volts: Some(v), })
    } else {
      invalid = true
    }
  }
  let fixed = settings.get("node-drive").unwrap_or("")
  if bound && fixed.trim() != "" {
    drive("probe", fixed, land_title(pg(pin, "land")))
  }
  for link in links {
    let land = pg(link, "land")
    let key = ps(land, "offset")
    let kind = ps(land, "kind")
    let far = pg(land, "far")
    let dest = ps(link, "to")
    let from_node = name(ps(link, "from"))
    let node = name(dest)
    let raw = ps(land, "value")
    let source = @lab.passive_spec(raw, kind)
    let draft = settings.get("node-value-" + key).unwrap_or("")
    let spec = if draft.trim() == "" {
      source
    } else {
      @lab.passive_spec(draft, kind)
    }
    let b = settings
      .get("node-volts-" + key)
      .unwrap_or(
        if dest == "" {
          ""
        } else {
          suggested_boundary(ps(far, "net"))
        },
      )
    let removed = settings.get("node-remove-" + key) == Some("yes")
    let dnp = pg(land, "dnp") == Json::boolean(true) ||
      ["DNP", "NC"].contains(source.reason)
    let reason = if dnp {
      "DNP / NC"
    } else if removed {
      "Removed in model"
    } else if spec.nominal is None {
      incomplete = true
      if draft.trim() != "" {
        invalid = true
      }
      spec.reason
    } else if dest == "" {
      incomplete = true
      "Far pad unresolved · " + ps(link, "reason")
    } else if !bound && b.trim() == "" {
      "Open boundary"
    } else if b.trim() != "" && voltage_input(b) is None {
      invalid = true
      "Enter a finite boundary from −1000 to 1000 V"
    } else {
      if b.trim() != "" {
        drive(node, b, ps(land, "reference") + ":" + ps(far, "pin"))
      }
      parts.push({
        id: key,
        kind,
        value: spec.nominal.unwrap(),
        a: node,
        b: from_node,
      })
      if kind == "capacitor" {
        "Open at DC"
      } else if b.trim() == "" && !expanded.contains(dest) {
        "No local drive"
      } else {
        "Included"
      }
    }
    rows.push({
      "land": land,
      "value": draft,
      "boundary": b,
      "reason": reason,
      "removed": removed,
      "dnp": dnp,
      "nominal": spec.nominal.map(n => Json::number(n)).unwrap_or(@json.null),
      "tolerance": spec.tolerance
      .map(n => Json::number(n))
      .unwrap_or(@json.null),
      "display": nominal_text(spec, kind),
    })
  }
  let result = @lab.solve_electrical(parts, bounds, [], 0)
  let v = @lab.net_voltage(result.nets, "probe")
  let state = if invalid || !result.issues.is_empty() {
    "invalid"
  } else if incomplete {
    "incomplete"
  } else if rows.is_empty() && v is None {
    "no branches"
  } else if v is None {
    "floating"
  } else {
    "solved"
  }
  let reading = match state {
    "invalid" => "Check the edited values and sources"
    "incomplete" => "Missing passive model · review exclusions"
    "no branches" => "No supported passive branches"
    _ => node_voltage(v)
  }
  let simple = !bound ||
    (
      nodes.length() == 1 &&
      fixed.trim() == "" &&
      parts.all(p => p.b == "probe")
    )
  let outcome : Json = {
    "state": state,
    "reading": reading,
    "volts": if state == "solved" {
      Json::number(v.unwrap())
    } else {
      @json.null
    },
    "rows": rows,
    "omitted": omitted,
    "issues": if conflicts.is_empty() {
      result.issues
    } else {
      conflicts
    },
    "range": if simple && state == "solved" {
      divider_range(parts, bounds, rows)
    } else {
      @json.null
    },
    "rc": if simple && state == "solved" && rows.length() == 2 {
      rc_response(parts, bounds, settings)
    } else {
      @json.null
    },
    "currents": if state == "solved" {
      result.branches
    } else {
      []
    },
  }
  if bound && outcome is Object(m) {
    m["nodes"] = Json::array(
      nodes.map(n => {
        let key = name(ps(n, "id"))
        let volts = if state == "solved" || state == "floating" {
          @lab.net_voltage(result.nets, key)
        } else {
          None
        }
        let info : Json = {
          "net": pg(n, "net"),
          "id": pg(n, "id"),
          "number": pg(n, "number"),
          "count": pg(n, "count"),
          "volts": volts.map(v => Json::number(v)).unwrap_or(@json.null),
          "driven": drives.contains(key),
        }
        info
      }),
    )
    for i, r in rows {
      if r is Object(fields) {
        let link = links[i]
        for k in ["from", "to", "number", "next"] {
          fields[k] = pg(link, k)
        }
        fields["expanded"] = Json::boolean(expanded.contains(ps(link, "to")))
        fields["shared"] = Json::boolean(
          ps(link, "to") != "" && destinations[ps(link, "to")] > 1,
        )
      }
    }
  }
  outcome
}

///|
/// Independent extreme values for an unloaded two-resistor divider.
fn divider_range(
  parts : Array[@lab.ElectricalPart],
  bounds : Array[@lab.NetReading],
  rows : Array[Json],
) -> Json {
  guard parts is [a, b] &&
    a.kind == "resistor" &&
    b.kind == "resistor" &&
    a.value >= 0.001 &&
    b.value >= 0.001 &&
    bounds is [{ volts: Some(x), .. }, { volts: Some(y), .. }] else {
    return @json.null
  }
  let tolerances : Map[String, Double] = Map([])
  for r in rows {
    if pg(r, "tolerance") is Number(t, ..) {
      tolerances[ps(pg(r, "land"), "offset")] = t / 100
    }
  }
  guard tolerances.get(a.id) is Some(ta) && tolerances.get(b.id) is Some(tb) else {
    return @json.null
  }
  fn corner(d : Double) -> Double {
    let r = a.value * (1 + ta * d)
    let s = b.value * (1 - tb * d)
    (x * s + y * r) / (r + s)
  }
  let u = corner(1)
  let v = corner(-1)
  [u.min(v), u.max(v)]
}

///|
fn CircuitStudy::view(c : CircuitStudy) -> Json {
  {
    "left": c.left.trim().to_owned(),
    "right": c.right.trim().to_owned(),
    "expanded": c.expanded,
    "probe": c.probe,
    "settings": c.settings,
  }
}

///|
fn CircuitStudy::node_record(c : CircuitStudy) -> Json? {
  guard c.pin() is Some(pin) else { return None }
  let physical = c.settings.get("node-mode") == Some("copper")
  let scope = if physical {
    pg(pg(c.report, "result"), "model")
  } else {
    @json.null
  }
  if physical && ps(scope, "probe") != c.probe {
    return None
  }
  let selected = if physical {
    pin
  } else {
    guard pin is Object(fields) else { return None }
    let copy = fields.copy()
    copy["groups"] = Json::array(
      pa(pg(pin, "groups")).map(g => {
        let group : Json = { "neighbors": c.neighbors(pin, g) }
        group
      }),
    )
    Json::object(copy)
  }
  let after = node_solve(selected, c.settings, physical=scope)
  let before = if c.settings
    .keys()
    .all(k => {
      k == "node-mode" ||
      k == "node-parent" ||
      k == "node-explanation" ||
      k == "node-prediction" ||
      k.has_prefix("node-observe-") ||
      k.has_prefix("node-expand-")
    }) {
    after
  } else {
    node_solve(selected, Map([]), physical=scope)
  }
  let item : Json = {
    "solver": if physical {
      "copper-dc/1"
    } else {
      "island-dc/1"
    },
    "question": "What sets the voltage on \{ps(pin,"net")} at \{land_title(pg(pin,"land"))}?",
    "trial": {
      "kind": "island",
      "view": c.view(),
      "net": ps(pin, "net"),
      "status": ps(pin, "status"),
      "source": pcb_digest(c.report),
    },
    "before": before,
    "after": after,
    "boundary": if physical {
      "Saved copper defines the nodes. Ideal drives apply to an entire island. Device pins without models draw no current."
    } else {
      "One saved copper island. Each far pad has an independent ideal voltage or is left open. Other devices are unloaded."
    },
  }
  if physical && item is Object(m) {
    m["observation"] = c.observation(after)
  }
  Some(item)
}
