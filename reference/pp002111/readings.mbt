///|
/// Meter entries are observations on a single specimen. Keep the two
/// directions and lead reference verbatim, independent of any package pose.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Reading {
  a : String
  b : String
  lead : String
  forward : String
  reverse : String
  margin : String
  note : String
}

///|
fn ordered_key(a : String, b : String) -> String {
  if a < b {
    a + " ↔ " + b
  } else {
    b + " ↔ " + a
  }
}

///|
let standard_checks : Map[String, String] = Map(
  probe_pairs.map(p => (ordered_key(p.a, p.b), p.id)),
)

///|
/// Reversing the leads or choosing a preset through the custom picker
/// addresses the same measurement, including for hand-picked controls.
pub fn Reading::key(r : Reading) -> String {
  let k = ordered_key(r.a, r.b)
  standard_checks.get(k).unwrap_or(k)
}

///|
pub fn Reading::orient(r : Reading, a : String) -> Reading {
  if r.b == a {
    { ..r, a: r.b, b: r.a, forward: r.reverse, reverse: r.forward, }
  } else {
    r
  }
}

///|
pub fn Reading::pair(r : Reading) -> ProbePair {
  probe_pair(r.key()).unwrap_or({
    id: r.key(),
    area: "Custom",
    title: "Manual comparison",
    a: r.a,
    b: r.b,
    basis: "User-selected surface sites.",
    limit: "No signal function is assigned.",
    related: [],
  })
}

///|
fn ohms(s : String) -> Double? {
  let v = @string.parse_double(s.trim().to_owned()) catch { _ => return None }
  if v.is_finite() && v >= 0 {
    Some(v)
  } else {
    None
  }
}

///|
fn over(s : String) -> Bool {
  s.trim().to_owned().to_upper() == "OL"
}

///|
pub fn Reading::problem(r : Reading) -> String {
  if r.a == r.b || probe_site(r.a) is None || probe_site(r.b) is None {
    return "Choose two different surface sites on PP002111.02."
  }
  guard ohms(r.lead) is Some(lead) else {
    return "Enter the shorted-lead resistance in Ω, including zero if nulled."
  }
  guard ohms(r.margin) is Some(margin) && (lead + margin).is_finite() else {
    return "Enter a finite, nonnegative tolerance in Ω."
  }
  if r.forward.trim() == "" && r.reverse.trim() == "" {
    return "Enter at least one reading or OL."
  }
  for v in [r.forward, r.reverse] {
    if v.trim() != "" && !over(v) && ohms(v) is None {
      return "Use nonnegative ohms or OL. Convert kΩ to Ω first."
    }
  }
  ""
}

///|
/// The band is a per-reading comparison setting, never a test for a net.
///
/// ```mbt check
/// test {
///   let r : @pp002111.Reading = {
///     a: "H.W",
///     b: "R.W",
///     lead: "0.2",
///     margin: "0.5",
///     forward: "0.3",
///     reverse: "0.4",
///     note: "",
///   }
///   assert_eq(r.key(), "H01")
///   assert_eq(r.status(), "Low Ω")
/// }
/// ```
pub fn Reading::status(r : Reading) -> String {
  if r.problem() != "" {
    return "Invalid"
  }
  if r.forward.trim() == "" || r.reverse.trim() == "" {
    return "One way"
  }
  if over(r.forward) && over(r.reverse) {
    return "OL both ways"
  }
  guard ohms(r.forward) is Some(x) && ohms(r.reverse) is Some(y) else {
    return "Recheck"
  }
  let lead = ohms(r.lead).unwrap()
  let m = ohms(r.margin).unwrap()
  if x < lead - m || y < lead - m {
    return "Recheck"
  }
  if x <= lead + m && y <= lead + m {
    return "Low Ω"
  }
  if x > lead + m && y > lead + m {
    "Above band"
  } else {
    "Recheck"
  }
}

///|
/// Only the observations are stored. Recompute all findings on read.
pub fn reading_log(rows : Array[Reading]) -> Json {
  {
    "schema": "moonwatt.pp002111.readings.v1",
    "board": "PP002111.02",
    "front": photo_hash(false),
    "back": photo_hash(true),
    "ohms": rows,
  }
}

///|
pub fn restore_readings(value : Json) -> Array[Reading]? {
  guard value
    is {
      "schema": "moonwatt.pp002111.readings.v1",
      "board": "PP002111.02",
      "front": String(front),
      "back": String(back),
      "ohms": arr,
      ..
    } &&
    front == photo_hash(false) &&
    back == photo_hash(true) else {
    return None
  }
  let rows : Array[Reading] = @json.from_json(arr) catch { _ => return None }
  let seen : Map[String, Bool] = Map([])
  for r in rows {
    if r.problem() != "" || seen.contains(r.key()) {
      return None
    }
    seen[r.key()] = true
  }
  Some(rows)
}
