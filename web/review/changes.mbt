///|
fn change_values(c : Json) -> String {
  let exact = c is { "before": Number(x, ..), "after": Number(y, ..), .. } &&
    x != y &&
    number(x) == number(y)
  fn format(v : Double, u : String) {
    (if exact { v.to_string() } else { number(v) }) + " " + safe(u)
  }
  let before = if c is { "before": Number(x, ..), "before_unit": String(u), .. } {
    format(x, u)
  } else {
    "—"
  }
  let after = if c is { "after": Number(y, ..), "unit": String(u), .. } {
    format(y, u)
  } else {
    "—"
  }
  let levels = c
    is { "before_level": Number(a, ..), "level": Number(b, ..), .. } &&
    a != b
  let old_level = if levels && c is { "before_level": Number(a, ..), .. } {
    "<small>L" + number(a) + "</small>"
  } else {
    ""
  }
  let new_level = if levels && c is { "level": Number(b, ..), .. } {
    "<small>L" + number(b) + "</small>"
  } else {
    ""
  }
  let status = match c {
    { "state": "block", .. } => "<small class=\"block\">阻断</small>"
    { "state": "unknown", .. } => "<small>未知</small>"
    { "state": "review", .. } => "<small class=\"review\">复核</small>"
    _ => ""
  }
  let (old_hint, new_hint) = if c
    is {
      "result": "incompatible",
      "before_rule": String(a),
      "rule": String(b),
      "before_limit": x,
      "limit": y,
      ..
    } {
    (rule_label(a, x), rule_label(b, y))
  } else {
    ("", "")
  }
  before +
  old_level +
  old_hint +
  "</td><td>" +
  after +
  new_level +
  new_hint +
  status
}

///|
fn rule_label(rule : String, limit : Json) -> String {
  let label = match rule {
    "floor" => "下限"
    "gate" => "阻断上限"
    "screen" => "复核上限"
    "min" => "越低越好"
    "max" => "越高越好"
    _ => "记录"
  }
  "<small>" +
  label +
  (if limit is Number(v, ..) { " " + v.to_string() } else { "" }) +
  "</small>"
}

///|
fn bank_result(
  cs : Array[Json],
  floor_mv : Double,
  floor_deg : Double,
) -> (String, Bool) raise {
  guard cs.length() == 3 else { fail("Incomplete bank coverage") }
  let out = StringBuilder()
  let mut all = true
  for rate in [0.5, 0.4, 0.35] {
    guard cs
      .iter()
      .find_first(c => c is { "retain": Number(r, ..), .. } && r == rate)
      is Some(
        {
          "margin_mv": Number(m, ..),
          "phase_deg": Number(p, ..),
          "voltage_masks_outside": Number(v, ..),
          "loop_masks_outside": Number(l, ..),
          ..
        },
      ) else {
      fail("Missing FP10 bank case")
    }
    let pass = m >= floor_mv && p >= floor_deg && v == 0 && l == 0
    if !pass {
      all = false
    }
    let reason = if v != 0 || l != 0 {
      "<small>电压越界 " +
      number(v) +
      " · 环路越界 " +
      number(l) +
      "</small>"
    } else if !pass {
      "<small>低于筛选门槛</small>"
    } else {
      ""
    }
    out.write_string(
      "<td class=\"" +
      (if pass { "pass" } else { "review" }) +
      "\">" +
      number(m) +
      " mV · " +
      number(p) +
      "°" +
      reason +
      "</td>",
    )
  }
  (out.to_string(), all)
}
