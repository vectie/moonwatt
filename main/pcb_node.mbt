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
  let settings = c.settings.copy()
  settings[key] = value
  { ..c, settings, }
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
/// One physical island with separate ideal terminations at the far pads.
/// Never use a net name as the identity of a node in a local solve.
fn node_solve(pin : Json, settings : Map[String, String]) -> Json {
  let status = ps(pin, "status")
  guard pg(pin, "groups") is [{ "neighbors": Array(others), .. }] &&
    ["connected", "disconnected"].contains(status) else {
    return { "state": "unresolved", "reading": "Check copper · \{status}" }
  }
  let lands = [pg(pin, "land")] + others
  let members : Map[String, Bool] = Map([])
  for p in lands {
    members[ps(p, "offset")] = true
  }
  let parts : Array[@lab.ElectricalPart] = []
  let bounds : Array[@lab.NetReading] = []
  let rows : Array[Json] = []
  let omitted : Array[Json] = []
  let mut incomplete = false
  let mut invalid = false
  for land in lands {
    let key = ps(land, "offset")
    let kind = ps(land, "kind")
    let far = pg(land, "far")
    if kind == "" || members.contains(ps(far, "offset")) {
      omitted.push({
        "land": land,
        "reason": if kind == "" {
          "No device model"
        } else {
          "Both pads on this island"
        },
      })
      continue
    }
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
      .unwrap_or(suggested_boundary(ps(far, "net")))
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
    } else if b.trim() == "" {
      "Open boundary"
    } else {
      let input = Some(@string.parse_double(b.trim().to_owned())) catch {
        _ => None
      }
      if input is Some(v) && v.is_finite() && v.abs() <= 1000 {
        let node = "terminal-" + key
        parts.push({
          id: key,
          kind,
          value: spec.nominal.unwrap(),
          a: node,
          b: "probe",
        })
        bounds.push({ net: node, volts: Some(v), })
        if kind == "capacitor" {
          "Open at DC"
        } else {
          "Included"
        }
      } else {
        invalid = true
        "Enter a finite boundary from −1000 to 1000 V"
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
  } else if rows.is_empty() {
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
  {
    "state": state,
    "reading": reading,
    "volts": if state == "solved" {
      Json::number(v.unwrap())
    } else {
      @json.null
    },
    "rows": rows,
    "omitted": omitted,
    "issues": result.issues,
    "range": if state == "solved" {
      divider_range(parts, bounds, rows)
    } else {
      @json.null
    },
    "rc": if state == "solved" && rows.length() == 2 {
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
  let after = node_solve(pin, c.settings)
  let before = if c.settings.is_empty() {
    after
  } else {
    node_solve(pin, Map([]))
  }
  Some({
    "solver": "island-dc/1",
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
    "boundary": "One saved copper island. Each far pad has an independent ideal voltage or is left open. Other devices are unloaded.",
  })
}
