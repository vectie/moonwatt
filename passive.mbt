///|
/// Nominal SI value and percentage points. A missing value has an explicit reason.
#derive(Eq, Debug)
pub(all) struct PassiveSpec {
  nominal : Double?
  tolerance : Double?
  reason : String
}

///|
fn excluded(reason : String) -> PassiveSpec {
  { nominal: None, tolerance: None, reason, }
}

///|
fn decimal(s : String) -> Double? {
  if s.is_empty() || !s.iter().all(c => (c >= '0' && c <= '9') || c == '.') {
    return None
  }
  let x = @string.parse_double(s) catch { _ => return None }
  if x.is_finite() && x >= 0.0 {
    Some(x)
  } else {
    None
  }
}

///|
/// Consume the entire token. A multiplier can replace a decimal point
/// in 4K7, but cannot consume a second suffix or truncate trailing junk.
fn si_nominal(s : String, capacitance : Bool) -> Double? {
  let lower = s.to_lower()
  let explicit = !capacitance &&
    (
      lower.has_suffix("Ω") ||
      lower.has_suffix("ω") ||
      lower.has_suffix("ohm")
    )
  let body = if lower.has_suffix("ohm") && explicit {
    s[:s.length() - 3].trim().to_owned()
  } else if explicit || (capacitance && lower.has_suffix("f")) {
    s[:s.length() - 1].trim().to_owned()
  } else {
    s
  }
  if decimal(body) is Some(n) {
    return Some(n)
  }
  let tokens = if capacitance {
    [("p", 1.0e-12), ("n", 1.0e-9), ("u", 1.0e-6), ("m", 1.0e-3)]
  } else {
    [("meg", 1.0e6), ("k", 1.0e3), ("r", 1.0), ("M", 1.0e6), ("m", 1.0e-3)]
  }
  for (suffix, factor) in tokens {
    let input = if !capacitance && (suffix == "M" || suffix == "m") {
      body
    } else {
      body.to_lower()
    }
    if input.split(suffix).to_array() is [a, b] {
      if suffix == "m" && !capacitance && (!explicit || !b.is_empty()) {
        return None
      }
      let v = if b.is_empty() { a.trim().to_owned() } else { "\{a}.\{b}" }
      guard decimal(v) is Some(n) else { return None }
      return Some(n * factor)
    }
  }
  None
}

///|
/// Parse one nominal component marking, keeping population and tolerance separate.
///
/// ```mbt check
/// test {
///   let r = @moonwatt.passive_spec("44.2K_1%", "resistor")
///   assert_eq(r.nominal, Some(44200.0))
///   assert_eq(r.tolerance, Some(1.0))
/// }
/// ```
pub fn passive_spec(raw : String, kind : String) -> PassiveSpec {
  if kind != "resistor" && kind != "capacitor" {
    return excluded("Device behavior not modeled")
  }
  let s = raw
    .trim()
    .to_owned()
    .replace_all(old="µ", new="u")
    .replace_all(old="μ", new="u")
    .replace_all(old="％", new="%")
  let lower = s.to_lower()
  if lower == "dnp" || lower.has_suffix("_dnp") || lower.has_suffix(" dnp") {
    return excluded("DNP")
  }
  if lower == "nc" || lower.has_suffix("_nc") {
    return excluded("NC")
  }
  if s == "" || lower.contains("unspecified") || lower.contains("unresolved") {
    return excluded("Value unresolved")
  }
  let (body, tolerance) = match s.split("_").to_array() {
    [v] => (v.to_owned(), None)
    [v, t] if t.has_suffix("%") => {
      guard decimal(t[:t.length() - 1].to_owned()) is Some(p) && p < 100 else {
        return excluded("Invalid tolerance")
      }
      (v.to_owned(), Some(p))
    }
    _ => return excluded("Unrecognized marking")
  }
  if kind == "resistor" &&
    body.has_suffix("m") &&
    !body.to_lower().has_suffix("ohm") {
    return excluded("Ambiguous unit · use mΩ or MΩ")
  }
  guard si_nominal(body, kind == "capacitor") is Some(n) &&
    n <= 1.0e15 &&
    (n > 0 || kind == "resistor") else {
    return excluded("Invalid value or unit")
  }
  { nominal: Some(n), tolerance, reason: "Included", }
}

///|
pub fn electrical_value(raw : String, kind : String) -> Double? {
  passive_spec(raw, kind).nominal
}

///|
/// Use the same exclusion decision for branch assembly and user inspection.
pub fn HardwareComponent::passive_spec(
  c : HardwareComponent,
  edits : Array[HardwareEdit],
) -> PassiveSpec {
  if !hardware_enabled(c.id, edits) {
    return excluded("Removed in model")
  }
  if c.pins.length() != 2 || c.pins.any(p => p.net == "") {
    return excluded("Missing two assigned terminals")
  }
  passive_spec(hardware_value(c, edits), c.kind)
}
