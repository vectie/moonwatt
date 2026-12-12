///|
fn nominal_text(spec : @lab.PassiveSpec, kind : String) -> String {
  guard spec.nominal is Some(n) else { return spec.reason }
  let unit = if kind == "capacitor" { "F" } else { "Ω" }
  let accuracy = match spec.tolerance {
    Some(pct) => " ±\{pct}%"
    None => ""
  }
  "\{n} \{unit}\{accuracy}"
}

///|
fn passive_note(
  c : @lab.HardwareComponent,
  edits : Array[@lab.HardwareEdit],
) -> Html {
  let applied = @lab.hardware_value(c, edits)
  let source = @lab.passive_spec(c.value, c.kind)
  let current = c.passive_spec(edits)
  let population = if source.reason == "DNP" || source.reason == "NC" {
    source.reason
  } else {
    "No exclusion marking"
  }
  div(class="hardware-note", [
    p("Source · \{c.value} · \{population}"),
    if applied != c.value {
      p("Model override · \{applied}")
    } else {
      span("")
    },
    p(
      if current.nominal is Some(_) {
        "Included · \{nominal_text(current,c.kind)}"
      } else {
        "Excluded · \{current.reason}"
      },
    ),
  ])
}

///|
fn coverage_note(
  catalog : Array[@lab.HardwareComponent],
  edits : Array[@lab.HardwareEdit],
) -> Html {
  let reasons : Map[String, Array[String]] = Map([])
  let mut count = 0
  for c in catalog {
    if !["resistor", "capacitor"].contains(c.kind) {
      continue
    }
    count += 1
    let spec = c.passive_spec(edits)
    if spec.nominal is None {
      reasons.get_or_init(spec.reason, () => []).push(c.id)
    }
  }
  let groups = reasons.keys().collect()
  let skipped = groups.fold(init=0, fn(n, k) { n + reasons[k].length() })
  if count == 0 {
    return p(
      class="muted",
      "No catalog resistor or capacitor positions available. Only explicit models can be solved.",
    )
  }
  details(
    class="hardware-note",
    [
      summary("Catalog passives · \{count-skipped} of \{count} included"),
      p(
        "Select any component to inspect its source and model value. Jumpers and external wires are counted separately.",
      ),
      ..groups.map(reason => {
        p(
          "\{reason} · \{reasons[reason].length()} · \{reasons[reason].join(", ")}",
        )
      }),
    ],
  )
}
